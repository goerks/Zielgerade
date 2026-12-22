import Foundation

// Verknüpfung mit dem Adressbuch (UC-05, ADR-0011). Der Kern kennt das Adressbuch nur über die Schnittstelle `Adressbuch`:
// In der App steckt das Contacts-Framework dahinter, in den Tests eine Nachbildung.

/// Wie weit die App auf das Adressbuch zugreifen darf (FA-KON-12, A-53).
public enum Adressbuchzugriff: Equatable, Sendable {
    case erlaubt
    /// Nur auf ausgewählte Kontakte (UC-05.2a3).
    case eingeschraenkt
    case verweigert
    case nichtGefragt

    /// Lässt sich das Adressbuch durchsuchen und darin anlegen?
    public var moeglich: Bool { self == .erlaubt || self == .eingeschraenkt }
}

/// Fehler im Umgang mit dem Adressbuch.
public enum Adressbuchfehler: Error, Equatable, Sendable {
    case keinZugriff
    /// Das Adressbuch hat das Lesen oder Anlegen abgelehnt (UC-05.5b2c2, *a4).
    case adressbuch(String)

    public var meldung: String {
        switch self {
        case .keinZugriff: "Zielgerade darf nicht auf das Adressbuch zugreifen. Sie können das in den Systemeinstellungen unter Datenschutz → Kontakte erlauben."
        case let .adressbuch(text): "Das Adressbuch hat die Änderung nicht angenommen: \(text)"
        }
    }
}

/// Ein aus dem Adressbuch gelesener Eintrag. Zielgerade speichert davon nur Kennung und Anzeigename (A-49).
public struct Adressbucheintrag: Identifiable, Equatable, Sendable {
    public var kennung: String
    public var vorname: String
    public var nachname: String
    public var firma: String
    public var anzeigename: String

    public var id: String { kennung }

    public init(kennung: String, vorname: String = "", nachname: String = "", firma: String = "", anzeigename: String? = nil) {
        self.kennung = kennung
        self.vorname = vorname
        self.nachname = nachname
        self.firma = firma
        self.anzeigename = anzeigename ?? KontaktAngaben(vorname: vorname, nachname: nachname, firma: firma).name
    }
}

/// Zugang zum Adressbuch. Die App ändert und löscht dort nichts; sie legt nur auf Wunsch neue Einträge an (UC-05, Minimalgarantie).
@MainActor
public protocol Adressbuch: AnyObject {
    /// Stand der Berechtigung. Fragt nicht nach.
    var zugriff: Adressbuchzugriff { get }
    /// Bittet um Zugriff, falls noch nicht entschieden (UC-05.2a1); liefert den Stand danach.
    func zugriffErbitten() async -> Adressbuchzugriff
    /// Einträge, deren Vorname, Nachname oder Firma das Stichwort enthält (`Kontaktregel.trifft`, A-56);
    /// ohne Stichwort alle. Leer ohne Zugriff.
    func suchen(_ stichwort: String) async -> [Adressbucheintrag]
    /// Der Eintrag mit dieser Kennung; `nil`, wenn es ihn nicht (mehr) gibt. Wirft, wenn nicht gelesen werden konnte.
    func eintrag(kennung: String) async throws(Adressbuchfehler) -> Adressbucheintrag?
    /// Legt einen Eintrag im Standardkonto an und liefert seine Kennung.
    func anlegen(_ angaben: KontaktAngaben) throws(Adressbuchfehler) -> String
    /// Ist das Standardkonto, in dem neue Einträge landen, iCloud? (FA-KON-17)
    var standardkontoIstICloud: Bool { get }
    var standardkontoName: String { get }
}

/// Nachbildung des Adressbuchs für Tests, Vorschauen und UI-Tests. Keine echten Daten.
@MainActor
public final class AdressbuchFake: Adressbuch {
    public var zugriff: Adressbuchzugriff
    /// Was die Nachfrage ergibt, solange `zugriff` noch `.nichtGefragt` ist.
    public var antwortAufAnfrage: Adressbuchzugriff = .erlaubt
    /// Bei eingeschränktem Zugriff sichtbare Kennungen.
    public var freigegeben: Set<String> = []
    public var anlegenScheitert = false
    public var lesenScheitert = false
    public var standardkontoIstICloud = true
    public var standardkontoName = "iCloud"
    public private(set) var eintraege: [Adressbucheintrag]
    /// Angaben der über `anlegen` erzeugten Einträge, je Kennung.
    public private(set) var angelegt: [String: KontaktAngaben] = [:]
    public private(set) var anfragen = 0
    private var zaehler = 0

    public init(eintraege: [Adressbucheintrag] = [], zugriff: Adressbuchzugriff = .erlaubt) {
        self.eintraege = eintraege
        self.zugriff = zugriff
    }

    private var sichtbar: [Adressbucheintrag] {
        switch zugriff {
        case .erlaubt: eintraege
        case .eingeschraenkt: eintraege.filter { freigegeben.contains($0.kennung) }
        case .verweigert, .nichtGefragt: []
        }
    }

    public func zugriffErbitten() async -> Adressbuchzugriff {
        if zugriff == .nichtGefragt {
            anfragen += 1
            zugriff = antwortAufAnfrage
        }
        return zugriff
    }

    public func suchen(_ stichwort: String) async -> [Adressbucheintrag] {
        sichtbar.filter { Kontaktregel.trifft(stichwort, vorname: $0.vorname, nachname: $0.nachname, firma: $0.firma) }
    }

    public func eintrag(kennung: String) async throws(Adressbuchfehler) -> Adressbucheintrag? {
        guard zugriff.moeglich else { throw .keinZugriff }
        guard !lesenScheitert else { throw .adressbuch("Nachbildung: Lesen scheitert") }
        return sichtbar.first { $0.kennung == kennung }
    }

    public func anlegen(_ angaben: KontaktAngaben) throws(Adressbuchfehler) -> String {
        guard zugriff.moeglich else { throw .keinZugriff }
        guard !anlegenScheitert else { throw .adressbuch("Nachbildung: Anlegen scheitert") }
        zaehler += 1
        let kennung = "adr-neu-\(zaehler)"
        eintraege.append(Adressbucheintrag(kennung: kennung, vorname: angaben.vorname, nachname: angaben.nachname, firma: angaben.firma))
        angelegt[kennung] = angaben
        freigegeben.insert(kennung)
        return kennung
    }

    /// Wie der Nutzer einen Eintrag direkt im Adressbuch ändert (UC-05*f).
    public func aendern(_ eintrag: Adressbucheintrag) {
        guard let index = eintraege.firstIndex(where: { $0.kennung == eintrag.kennung }) else { return }
        eintraege[index] = eintrag
    }

    /// Wie der Nutzer einen Eintrag direkt im Adressbuch löscht (UC-05*e).
    public func entfernen(kennung: String) {
        eintraege.removeAll { $0.kennung == kennung }
    }
}
