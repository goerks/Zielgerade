import Foundation

// Entitäten gemäss docs/30-datenmodell/datenmodell.md (v0.5), Umfang Inkrement 3.
// Noch nicht enthalten (spätere Inkremente): Frist, Arbeitsblock, Kontakt, Dokument- und Mailverweis.

/// Kritikalität eines Vorhabens (FA-VOR-13, A-26). Anfangswert *hoch* (Q-INT-01-43, UC-01.3a).
public enum Kritikalitaet: String, Codable, CaseIterable, Sendable {
    case hoch, mittel, tief

    public static let anfangswert: Kritikalitaet = .hoch
}

/// Stand eines Vorhabens (DM-Vorhaben.status, Q-INT-01-44).
public enum Stand: String, Sendable {
    case geplant, laufend, abgeschlossen
}

/// DM-Vorhaben.
public struct Vorhaben: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var bezeichnung: String
    /// Leer bzw. `nil` = «Ziel noch offen» (A-08).
    public var ziel: String?
    /// Hintergrund und Rahmen, freiwillig (FA-VOR-17, A-40).
    public var beschreibung: String?
    public var startdatum: Kalendertag?
    public var geplantesEnde: Kalendertag?
    public var kritikalitaet: Kritikalitaet
    public var abschlusskriterien: [Abschlusskriterium]
    public var aufgaben: [Aufgabe]
    public var termine: [Termin]
    public var abgeschlossenAm: Kalendertag?
    public let erstelltAm: Date
    /// Kennung der eigenen Liste in Apple Erinnerungen (FA-INT-04). Leer, bis die erste Aufgabe zur Erinnerung wird (A-33).
    public var erinnerungsliste: String?
    /// Erinnerungen, deren Verknüpfung der Nutzer gelöst hat; sie werden nicht wieder hereingeholt (UC-14.1a2, A-41).
    public var geloesteErinnerungen: [ErinnerungsKennung]

    public init(id: UUID = UUID(), bezeichnung: String, ziel: String? = nil, beschreibung: String? = nil, startdatum: Kalendertag? = nil, geplantesEnde: Kalendertag? = nil,
                kritikalitaet: Kritikalitaet = .anfangswert, abschlusskriterien: [Abschlusskriterium] = [],
                aufgaben: [Aufgabe] = [], termine: [Termin] = [], abgeschlossenAm: Kalendertag? = nil, erstelltAm: Date = .now,
                erinnerungsliste: String? = nil, geloesteErinnerungen: [ErinnerungsKennung] = []) {
        self.id = id
        self.bezeichnung = bezeichnung
        self.ziel = ziel
        self.beschreibung = beschreibung
        self.startdatum = startdatum
        self.geplantesEnde = geplantesEnde
        self.kritikalitaet = kritikalitaet
        self.abschlusskriterien = abschlusskriterien
        self.aufgaben = aufgaben
        self.termine = termine
        self.abgeschlossenAm = abgeschlossenAm
        self.erstelltAm = erstelltAm
        self.erinnerungsliste = erinnerungsliste
        self.geloesteErinnerungen = geloesteErinnerungen
    }

    /// *geplant* ohne oder vor dem Startdatum, *laufend* ab dem Startdatum (Q-INT-01-44, FA-VOR-15).
    public func stand(heute: Kalendertag) -> Stand {
        if abgeschlossenAm != nil { return .abgeschlossen }
        guard let startdatum, startdatum <= heute else { return .geplant }
        return .laufend
    }

    /// «Ziel noch offen» (A-08).
    public var zielOffen: Bool { (ziel ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Aufgaben zeitlich geordnet, solche ohne Fälligkeitsdatum am Schluss (UC-02.6, A-12);
    /// erledigte nach den offenen (UC-04.2, A-44).
    public var aufgabenGeordnet: [Aufgabe] {
        aufgaben.enumerated().sorted { a, b in
            if a.element.stand != b.element.stand { return a.element.stand == .offen }
            switch (a.element.faelligkeitsdatum, b.element.faelligkeitsdatum) {
            case let (x?, y?): return x == y ? a.offset < b.offset : x < y
            case (.some, .none): return true
            case (.none, .some): return false
            case (.none, .none): return a.offset < b.offset
            }
        }.map(\.element)
    }

    /// Termine nach Beginn geordnet (UC-02.6, A-12).
    public var termineGeordnet: [Termin] {
        termine.sorted { $0.beginn < $1.beginn }
    }
}

/// DM-Abschlusskriterium.
public struct Abschlusskriterium: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var beschreibung: String
    /// Anfangswert *nein* (A-23).
    public var erfuellt: Bool

    public init(id: UUID = UUID(), beschreibung: String, erfuellt: Bool = false) {
        self.id = id
        self.beschreibung = beschreibung
        self.erfuellt = erfuellt
    }
}

/// Stand einer Aufgabe (DM-Aufgabe.status, A-01).
public enum Aufgabenstand: String, Codable, Sendable {
    case offen, erledigt
}

/// Priorität einer Aufgabe mit den Stufen von Apple Erinnerungen (FA-AUF-07, A-32). Anfangswert *keine*.
public enum Prioritaet: String, Codable, CaseIterable, Sendable {
    case keine, tief, mittel, hoch

    public static let anfangswert: Prioritaet = .keine
}

/// Kennung einer Erinnerung in Apple Erinnerungen (ADR-0008): gerätebezogen und, falls vorhanden, geräteübergreifend.
public struct ErinnerungsKennung: Codable, Hashable, Sendable {
    /// Gerätebezogene Kennung (EventKit `calendarItemIdentifier`).
    public var lokal: String
    /// Geräteübergreifende Kennung (EventKit `calendarItemExternalIdentifier`); bleibt beim Abgleich über iCloud gleich.
    public var extern: String?

    public init(lokal: String, extern: String? = nil) {
        self.lokal = lokal
        self.extern = extern
    }

    /// Bezeichnen beide Kennungen dieselbe Erinnerung?
    public func gleicheErinnerung(wie andere: ErinnerungsKennung) -> Bool {
        if lokal == andere.lokal { return true }
        if let extern, let anderes = andere.extern { return extern == anderes }
        return false
    }
}

/// Verknüpfung einer Aufgabe mit ihrer Erinnerung (DM-Aufgabe.erinnerung, ADR-0008).
public struct Verknuepfung: Codable, Equatable, Sendable {
    public var kennung: ErinnerungsKennung
    /// Name der Liste in Erinnerungen, in der die Erinnerung liegt (Anzeige, FA-AUF-08).
    public var listenName: String
    /// Wann die Kopie der Angaben zuletzt aus Erinnerungen gelesen wurde.
    public var zuletztGelesen: Date?
    /// In Erinnerungen nicht mehr gefunden (UC-12*b); die Aufgabe wird nicht stillschweigend entfernt (NFA-DAT-04).
    public var nichtGefunden: Bool

    public init(kennung: ErinnerungsKennung, listenName: String, zuletztGelesen: Date? = nil, nichtGefunden: Bool = false) {
        self.kennung = kennung
        self.listenName = listenName
        self.zuletztGelesen = zuletztGelesen
        self.nichtGefunden = nichtGefunden
    }
}

/// DM-Aufgabe (Umfang Inkrement 2). Ohne `verknuepfung` ist sie eine *lokale Aufgabe*; mit `verknuepfung` eine *Erinnerung*,
/// deren Angaben eine Kopie aus Apple Erinnerungen sind (Erinnerungen ist massgebend, FA-AUF-05).
public struct Aufgabe: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var bezeichnung: String
    /// Freiwillig (FA-AUF-06).
    public var beschreibung: String?
    public var faelligkeitsdatum: Kalendertag?
    public var prioritaet: Prioritaet
    public var stand: Aufgabenstand
    public var verknuepfung: Verknuepfung?

    public init(id: UUID = UUID(), bezeichnung: String, beschreibung: String? = nil, faelligkeitsdatum: Kalendertag? = nil,
                prioritaet: Prioritaet = .anfangswert, stand: Aufgabenstand = .offen, verknuepfung: Verknuepfung? = nil) {
        self.id = id
        self.bezeichnung = bezeichnung
        self.beschreibung = beschreibung
        self.faelligkeitsdatum = faelligkeitsdatum
        self.prioritaet = prioritaet
        self.stand = stand
        self.verknuepfung = verknuepfung
    }

    /// Art der Aufgabe (DM-Aufgabe.art, FA-AUF-08).
    public var istErinnerung: Bool { verknuepfung != nil }
}

/// DM-Termin (Umfang Inkrement 1: Bezeichnung, Beginn).
public struct Termin: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var bezeichnung: String
    public var beginn: Date

    public init(id: UUID = UUID(), bezeichnung: String, beginn: Date) {
        self.id = id
        self.bezeichnung = bezeichnung
        self.beginn = beginn
    }
}
