import Foundation

/// Was beim Erfassen fehlt (UC-01.5a, UC-02.6a).
public enum Erfassungsfehler: Error, Equatable, Sendable {
    /// Ein Vorhaben oder Eckpunkt braucht eine Bezeichnung (A-09, A-13).
    case bezeichnungFehlt
    /// Ein Termin braucht Datum und Zeit (A-13).
    case beginnFehlt
    /// Die Bezeichnung eines Vorhabens hat mindestens 2 Zeichen (FA-VOR-18, A-38).
    case bezeichnungZuKurz
    /// Ein anderes Vorhaben trägt diese Bezeichnung schon (FA-VOR-18, UC-08.5b); enthält dessen Bezeichnung.
    case bezeichnungVergeben(String)

    public var meldung: String {
        switch self {
        case .bezeichnungFehlt: "Bitte eine Bezeichnung angeben."
        case .beginnFehlt: "Ein Termin braucht Datum und Zeit."
        case .bezeichnungZuKurz: "Die Bezeichnung braucht mindestens 2 Zeichen."
        case let .bezeichnungVergeben(andere): "Name bereits vergeben: «\(andere)» gibt es schon."
        }
    }
}

func bereinigt(_ text: String) -> String {
    text.trimmingCharacters(in: .whitespacesAndNewlines)
}

/// Regel für die Bezeichnung eines Vorhabens (FA-VOR-18): nicht leer, mindestens 2 Zeichen, eindeutig.
/// Verglichen wird ohne Gross-/Kleinschreibung und ohne Leerzeichen am Rand, auch mit abgeschlossenen Vorhaben (A-38, A-39).
public enum Bezeichnungsregel {
    public static let mindestlaenge = 2

    /// Der erste Verstoss, sonst `nil`. `ausser` ist das Vorhaben, das gerade bearbeitet wird (UC-08).
    public static func pruefen(_ bezeichnung: String, in vorhaben: [Vorhaben], ausser: Vorhaben.ID? = nil) -> Erfassungsfehler? {
        let text = bereinigt(bezeichnung)
        if text.isEmpty { return .bezeichnungFehlt }
        if text.count < mindestlaenge { return .bezeichnungZuKurz }
        let schluessel = vergleichswert(text)
        if let andere = vorhaben.first(where: { $0.id != ausser && vergleichswert($0.bezeichnung) == schluessel }) {
            return .bezeichnungVergeben(andere.bezeichnung)
        }
        return nil
    }

    static func vergleichswert(_ text: String) -> String {
        bereinigt(text).folding(options: [.caseInsensitive], locale: Locale(identifier: "de_CH"))
    }
}

/// Angaben, die der Nutzer beim Aufsetzen eines Vorhabens macht (UC-01.2, UC-01.3).
public struct VorhabenEntwurf: Equatable, Sendable {
    public var bezeichnung = ""
    public var ziel = ""
    /// Freiwillig (FA-VOR-17, A-40).
    public var beschreibung = ""
    public var startdatum: Kalendertag?
    public var geplantesEnde: Kalendertag?
    public var abschlusskriterien: [String] = []
    /// Ohne Angabe gilt der Anfangswert *hoch* (UC-01.3a).
    public var kritikalitaet: Kritikalitaet = .anfangswert

    public init() {}

    /// Hat der Nutzer schon etwas eingegeben? Dann fragt das System beim Abbrechen nach (UC-01.*a1).
    public var hatEingaben: Bool {
        !bereinigt(bezeichnung).isEmpty || !bereinigt(ziel).isEmpty || !bereinigt(beschreibung).isEmpty || startdatum != nil || geplantesEnde != nil
            || abschlusskriterien.contains { !bereinigt($0).isEmpty } || kritikalitaet != .anfangswert
    }

    /// Pflichtangaben prüfen (UC-01.5, UC-01.5a v1.2). Einzige Pflichtangabe ist die Bezeichnung (A-09);
    /// sie folgt der Bezeichnungsregel, auch gegenüber den `vorhandenen` Vorhaben (FA-VOR-18, A-39).
    public func pruefen(vorhandene: [Vorhaben] = []) -> [Erfassungsfehler] {
        Bezeichnungsregel.pruefen(bezeichnung, in: vorhandene).map { [$0] } ?? []
    }

    /// Erzeugt das Vorhaben, sofern alle Pflichtangaben vorhanden sind; sonst entsteht keines (Q-INT-01-42).
    public func vorhaben(jetzt: Date = .now, vorhandene: [Vorhaben] = []) throws(Erfassungsfehler) -> Vorhaben {
        if let fehler = pruefen(vorhandene: vorhandene).first { throw fehler }
        let ziel = bereinigt(self.ziel)
        let beschreibung = bereinigt(self.beschreibung)
        return Vorhaben(
            bezeichnung: bereinigt(bezeichnung),
            ziel: ziel.isEmpty ? nil : ziel,
            beschreibung: beschreibung.isEmpty ? nil : beschreibung,
            startdatum: startdatum,
            geplantesEnde: geplantesEnde,
            kritikalitaet: kritikalitaet,
            abschlusskriterien: abschlusskriterien.map(bereinigt).filter { !$0.isEmpty }.map { Abschlusskriterium(beschreibung: $0) },
            erstelltAm: jetzt
        )
    }
}

/// Angaben zu einer neuen Aufgabe (UC-02.4 v1.1: FA-AUF-01, FA-AUF-02, FA-AUF-06, FA-AUF-07).
public struct AufgabeEntwurf: Equatable, Sendable {
    public var bezeichnung = ""
    /// Freiwillig (FA-AUF-06).
    public var beschreibung = ""
    /// Freiwillig (A-22).
    public var faelligkeitsdatum: Kalendertag?
    /// Anfangswert *keine* (A-32).
    public var prioritaet: Prioritaet = .anfangswert

    public init(bezeichnung: String = "", beschreibung: String = "", faelligkeitsdatum: Kalendertag? = nil, prioritaet: Prioritaet = .anfangswert) {
        self.bezeichnung = bezeichnung
        self.beschreibung = beschreibung
        self.faelligkeitsdatum = faelligkeitsdatum
        self.prioritaet = prioritaet
    }

    public var hatEingaben: Bool {
        !bereinigt(bezeichnung).isEmpty || !bereinigt(beschreibung).isEmpty || faelligkeitsdatum != nil || prioritaet != .anfangswert
    }

    public func pruefen() -> [Erfassungsfehler] {
        bereinigt(bezeichnung).isEmpty ? [.bezeichnungFehlt] : []
    }

    public func aufgabe() throws(Erfassungsfehler) -> Aufgabe {
        if let fehler = pruefen().first { throw fehler }
        let beschreibung = bereinigt(self.beschreibung)
        return Aufgabe(bezeichnung: bereinigt(bezeichnung), beschreibung: beschreibung.isEmpty ? nil : beschreibung,
                       faelligkeitsdatum: faelligkeitsdatum, prioritaet: prioritaet)
    }
}

/// Angaben zu einem neuen Termin (UC-02.4, FA-TER-01).
public struct TerminEntwurf: Equatable, Sendable {
    public var bezeichnung = ""
    /// Pflicht: Datum und Zeit (A-13).
    public var beginn: Date?

    public init(bezeichnung: String = "", beginn: Date? = nil) {
        self.bezeichnung = bezeichnung
        self.beginn = beginn
    }

    public var hatEingaben: Bool { !bereinigt(bezeichnung).isEmpty || beginn != nil }

    public func pruefen() -> [Erfassungsfehler] {
        var fehler: [Erfassungsfehler] = []
        if bereinigt(bezeichnung).isEmpty { fehler.append(.bezeichnungFehlt) }
        if beginn == nil { fehler.append(.beginnFehlt) }
        return fehler
    }

    public func termin() throws(Erfassungsfehler) -> Termin {
        if let fehler = pruefen().first { throw fehler }
        return Termin(bezeichnung: bereinigt(bezeichnung), beginn: beginn!)
    }
}
