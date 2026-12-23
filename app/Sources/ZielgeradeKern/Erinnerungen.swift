import Foundation

// Verknüpfung mit Apple Erinnerungen (UC-12 v1.0, ADR-0008). Der Kern kennt Erinnerungen nur über die Schnittstelle
// `Erinnerungsquelle`: In der App steckt EventKit dahinter, in den Tests eine Nachbildung.

/// Fehler im Umgang mit Apple Erinnerungen.
public enum Erinnerungsfehler: Error, Equatable, Sendable {
    /// Die App darf nicht auf Erinnerungen zugreifen (UC-12.2a, UC-02.6b).
    case keinZugriff
    /// Erinnerungen hat das Speichern oder Löschen abgelehnt (UC-12.2b).
    case erinnerungen(String)
    /// Die Erinnerung existiert in Erinnerungen nicht (mehr).
    case nichtGefunden

    public var meldung: String {
        switch self {
        case .keinZugriff: "Zielgerade darf nicht auf Apple Erinnerungen zugreifen. Sie können das in den Systemeinstellungen unter Datenschutz → Erinnerungen erlauben."
        case let .erinnerungen(text): "Apple Erinnerungen hat die Änderung nicht angenommen: \(text)"
        case .nichtGefunden: "Die Erinnerung wurde in Apple Erinnerungen nicht gefunden."
        }
    }
}

/// Die gemeinsamen Angaben einer Aufgabe und einer Erinnerung (UC-12, Datenvariationen).
public struct ErinnerungsDaten: Equatable, Sendable {
    public var titel: String
    public var notizen: String?
    public var faellig: Kalendertag?
    public var prioritaet: Prioritaet
    public var erledigt: Bool

    public init(titel: String, notizen: String? = nil, faellig: Kalendertag? = nil, prioritaet: Prioritaet = .keine, erledigt: Bool = false) {
        self.titel = titel
        self.notizen = notizen
        self.faellig = faellig
        self.prioritaet = prioritaet
        self.erledigt = erledigt
    }

    public init(_ aufgabe: Aufgabe) {
        self.init(titel: aufgabe.bezeichnung, notizen: aufgabe.beschreibung, faellig: aufgabe.faelligkeitsdatum,
                  prioritaet: aufgabe.prioritaet, erledigt: aufgabe.stand == .erledigt)
    }
}

/// Eine aus Apple Erinnerungen gelesene Erinnerung.
public struct GeleseneErinnerung: Identifiable, Equatable, Sendable {
    public var kennung: ErinnerungsKennung
    public var daten: ErinnerungsDaten
    public var listenKennung: String
    public var listenName: String
    /// Inhalt des URL-Felds, z. B. der Rückverweis `zielgerade://aufgabe/<Kennung>` (ADR-0008).
    public var url: URL?

    public var id: String { kennung.lokal }

    public init(kennung: ErinnerungsKennung, daten: ErinnerungsDaten, listenKennung: String, listenName: String, url: URL? = nil) {
        self.kennung = kennung
        self.daten = daten
        self.listenKennung = listenKennung
        self.listenName = listenName
        self.url = url
    }
}

/// Zugang zu Apple Erinnerungen (ADR-0008, Punkt 9).
@MainActor
public protocol Erinnerungsquelle: AnyObject {
    /// Ist der Zugriff schon erlaubt? Fragt nicht nach.
    var hatZugriff: Bool { get }
    /// Bittet um Zugriff, falls noch nicht entschieden (UC-12.2a1); liefert, ob er erlaubt ist.
    func zugriffErbitten() async -> Bool
    /// Die Liste mit dieser Kennung; gibt es sie nicht, wird eine Liste mit diesem Namen angelegt (FA-INT-04, A-33).
    func liste(kennung: String?, name: String) throws(Erinnerungsfehler) -> (kennung: String, name: String)
    /// Legt eine Erinnerung in der Liste an, mit Rückverweis im URL-Feld.
    func anlegen(_ daten: ErinnerungsDaten, liste: String, rueckverweis: URL) throws(Erinnerungsfehler) -> GeleseneErinnerung
    func loeschen(_ kennung: ErinnerungsKennung) throws(Erinnerungsfehler)
    /// Schreibt die gemeinsamen Angaben in die Erinnerung (UC-13.5b1, UC-04.2a1). Angaben, die nur Erinnerungen kennt
    /// (z. B. Uhrzeit, Ort, Unteraufgaben), bleiben unberührt (A-37).
    func speichern(_ kennung: ErinnerungsKennung, daten: ErinnerungsDaten) throws(Erinnerungsfehler)
    /// Entfernt den Rückverweis aus dem URL-Feld der Erinnerung (UC-14.1a2, A-41).
    func rueckverweisEntfernen(_ kennung: ErinnerungsKennung) throws(Erinnerungsfehler)
    /// Benennt eine Liste um (UC-08.7a, A-45).
    func listeUmbenennen(kennung: String, name: String) throws(Erinnerungsfehler)
    /// Verschiebt alle Erinnerungen der Liste `von` in die Liste `nach` und löscht `von`, wenn sie danach leer ist
    /// (UC-16.7d2–3, Q-INT-01-101). Ist eine der Listen auf diesem Gerät unbekannt, geschieht nichts.
    func listeZusammenlegen(von: String, nach: String) async throws(Erinnerungsfehler)
    /// Alle Erinnerungen der Listen und die mit diesen Kennungen; wo eine Kennung nichts findet, auch Erinnerungen mit
    /// Rückverweis (ADR-0008, Punkt 3). `nil`, wenn nicht gelesen werden konnte.
    func lesen(listen: [String], kennungen: [ErinnerungsKennung]) async -> [GeleseneErinnerung]?
    /// Erinnerungen aus allen Listen mit dem Stichwort in Titel oder Notizen (UC-12.1b2, A-35);
    /// ohne Stichwort alle (UC-12.1b1 v1.1, A-43).
    func suchen(_ stichwort: String, auchErledigte: Bool) async -> [GeleseneErinnerung]
}

/// Rückverweis im URL-Feld einer Erinnerung (ADR-0008, Punkt 3).
public enum Rueckverweis {
    public static let schema = "zielgerade"

    public static func url(aufgabe: Aufgabe.ID) -> URL {
        URL(string: "\(schema)://aufgabe/\(aufgabe.uuidString)")!
    }

    /// Die Aufgabe, auf die eine URL verweist, sonst `nil`.
    public static func aufgabe(aus url: URL?) -> Aufgabe.ID? {
        guard let url, url.scheme == schema, url.host == "aufgabe" else { return nil }
        return UUID(uuidString: url.lastPathComponent)
    }
}

/// Nachbildung von Apple Erinnerungen für Tests und Vorschauen. Keine echten Daten.
@MainActor
public final class NachgebildeteErinnerungen: Erinnerungsquelle {
    public var zugriff: Bool
    /// Zum Prüfen von UC-12.2b und NFA-DAT-04.
    public var anlegenScheitert = false
    public var loeschenScheitert = false
    public var speichernScheitert = false
    public private(set) var listen: [String: String] = [:]
    public private(set) var erinnerungen: [GeleseneErinnerung] = []
    private var zaehler = 0

    public init(zugriff: Bool = true) {
        self.zugriff = zugriff
    }

    public var hatZugriff: Bool { zugriff }

    public func zugriffErbitten() async -> Bool { zugriff }

    public func liste(kennung: String?, name: String) throws(Erinnerungsfehler) -> (kennung: String, name: String) {
        guard zugriff else { throw .keinZugriff }
        if let kennung, let vorhanden = listen[kennung] { return (kennung, vorhanden) }
        return (listeAnlegen(name), name)
    }

    @discardableResult
    public func listeAnlegen(_ name: String) -> String {
        zaehler += 1
        let kennung = "liste-\(zaehler)"
        listen[kennung] = name
        return kennung
    }

    public func anlegen(_ daten: ErinnerungsDaten, liste: String, rueckverweis: URL) throws(Erinnerungsfehler) -> GeleseneErinnerung {
        try neu(daten, liste: liste, url: rueckverweis)
    }

    /// Wie der Nutzer direkt in Erinnerungen eine Erinnerung erfasst (UC-12*c).
    @discardableResult
    public func neu(_ daten: ErinnerungsDaten, liste: String, url: URL? = nil) throws(Erinnerungsfehler) -> GeleseneErinnerung {
        guard zugriff else { throw .keinZugriff }
        guard !anlegenScheitert else { throw .erinnerungen("Nachbildung: Anlegen scheitert") }
        guard let name = listen[liste] else { throw .erinnerungen("Liste fehlt") }
        zaehler += 1
        let erinnerung = GeleseneErinnerung(kennung: ErinnerungsKennung(lokal: "e-\(zaehler)", extern: "x-\(zaehler)"), daten: daten,
                                            listenKennung: liste, listenName: name, url: url)
        erinnerungen.append(erinnerung)
        return erinnerung
    }

    public func loeschen(_ kennung: ErinnerungsKennung) throws(Erinnerungsfehler) {
        guard zugriff else { throw .keinZugriff }
        guard !loeschenScheitert else { throw .erinnerungen("Nachbildung: Löschen scheitert") }
        guard let index = erinnerungen.firstIndex(where: { $0.kennung.gleicheErinnerung(wie: kennung) }) else { throw .nichtGefunden }
        erinnerungen.remove(at: index)
    }

    public func lesen(listen: [String], kennungen: [ErinnerungsKennung]) async -> [GeleseneErinnerung]? {
        guard zugriff else { return nil }
        return erinnerungen.filter { e in
            listen.contains(e.listenKennung) || kennungen.contains { $0.gleicheErinnerung(wie: e.kennung) } || Rueckverweis.aufgabe(aus: e.url) != nil
        }
    }

    public func suchen(_ stichwort: String, auchErledigte: Bool) async -> [GeleseneErinnerung] {
        let wort = stichwort.trimmingCharacters(in: .whitespaces)
        guard zugriff else { return [] }
        return erinnerungen.filter { e in
            (auchErledigte || !e.daten.erledigt)
                && (wort.isEmpty || e.daten.titel.localizedCaseInsensitiveContains(wort) || (e.daten.notizen ?? "").localizedCaseInsensitiveContains(wort))
        }
    }

    public func speichern(_ kennung: ErinnerungsKennung, daten: ErinnerungsDaten) throws(Erinnerungsfehler) {
        guard zugriff else { throw .keinZugriff }
        guard !speichernScheitert else { throw .erinnerungen("Nachbildung: Speichern scheitert") }
        guard let index = erinnerungen.firstIndex(where: { $0.kennung.gleicheErinnerung(wie: kennung) }) else { throw .nichtGefunden }
        erinnerungen[index].daten = daten
    }

    public func rueckverweisEntfernen(_ kennung: ErinnerungsKennung) throws(Erinnerungsfehler) {
        guard zugriff else { throw .keinZugriff }
        guard let index = erinnerungen.firstIndex(where: { $0.kennung.gleicheErinnerung(wie: kennung) }) else { throw .nichtGefunden }
        erinnerungen[index].url = nil
    }

    public func listeUmbenennen(kennung: String, name: String) throws(Erinnerungsfehler) {
        guard zugriff else { throw .keinZugriff }
        guard listen[kennung] != nil else { throw .nichtGefunden }
        listen[kennung] = name
        for index in erinnerungen.indices where erinnerungen[index].listenKennung == kennung { erinnerungen[index].listenName = name }
    }

    public func listeZusammenlegen(von: String, nach: String) async throws(Erinnerungsfehler) {
        guard zugriff else { throw .keinZugriff }
        guard von != nach, listen[von] != nil, let name = listen[nach] else { return }
        for index in erinnerungen.indices where erinnerungen[index].listenKennung == von {
            erinnerungen[index].listenKennung = nach
            erinnerungen[index].listenName = name
        }
        listen[von] = nil
    }

    /// Wie der Nutzer eine Erinnerung direkt in Erinnerungen ändert (UC-12*a).
    public func aendern(_ kennung: ErinnerungsKennung, _ aenderung: (inout ErinnerungsDaten) -> Void) {
        guard let index = erinnerungen.firstIndex(where: { $0.kennung.gleicheErinnerung(wie: kennung) }) else { return }
        aenderung(&erinnerungen[index].daten)
    }

    /// Wie der Abgleich über iCloud die gerätebezogene Kennung ändert (ADR-0008, Punkt 3).
    public func kennungWechseln(_ kennung: ErinnerungsKennung, ohneExterne: Bool = false) {
        guard let index = erinnerungen.firstIndex(where: { $0.kennung.gleicheErinnerung(wie: kennung) }) else { return }
        zaehler += 1
        erinnerungen[index].kennung = ErinnerungsKennung(lokal: "e-\(zaehler)", extern: ohneExterne ? nil : erinnerungen[index].kennung.extern)
    }

    /// Wie der Nutzer eine Erinnerung direkt in Erinnerungen löscht (UC-12*b).
    public func entfernen(_ kennung: ErinnerungsKennung) {
        erinnerungen.removeAll { $0.kennung.gleicheErinnerung(wie: kennung) }
    }
}
