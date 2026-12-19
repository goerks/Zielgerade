import Foundation

// Entitäten gemäss docs/30-datenmodell/datenmodell.md (v0.3), Umfang Inkrement 1.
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
    public var startdatum: Kalendertag?
    public var geplantesEnde: Kalendertag?
    public var kritikalitaet: Kritikalitaet
    public var abschlusskriterien: [Abschlusskriterium]
    public var aufgaben: [Aufgabe]
    public var termine: [Termin]
    public var abgeschlossenAm: Kalendertag?
    public let erstelltAm: Date

    public init(id: UUID = UUID(), bezeichnung: String, ziel: String? = nil, startdatum: Kalendertag? = nil, geplantesEnde: Kalendertag? = nil,
                kritikalitaet: Kritikalitaet = .anfangswert, abschlusskriterien: [Abschlusskriterium] = [],
                aufgaben: [Aufgabe] = [], termine: [Termin] = [], abgeschlossenAm: Kalendertag? = nil, erstelltAm: Date = .now) {
        self.id = id
        self.bezeichnung = bezeichnung
        self.ziel = ziel
        self.startdatum = startdatum
        self.geplantesEnde = geplantesEnde
        self.kritikalitaet = kritikalitaet
        self.abschlusskriterien = abschlusskriterien
        self.aufgaben = aufgaben
        self.termine = termine
        self.abgeschlossenAm = abgeschlossenAm
        self.erstelltAm = erstelltAm
    }

    /// *geplant* ohne oder vor dem Startdatum, *laufend* ab dem Startdatum (Q-INT-01-44, FA-VOR-15).
    public func stand(heute: Kalendertag) -> Stand {
        if abgeschlossenAm != nil { return .abgeschlossen }
        guard let startdatum, startdatum <= heute else { return .geplant }
        return .laufend
    }

    /// «Ziel noch offen» (A-08).
    public var zielOffen: Bool { (ziel ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Aufgaben zeitlich geordnet, solche ohne Fälligkeitsdatum am Schluss (UC-02.6, A-12).
    public var aufgabenGeordnet: [Aufgabe] {
        aufgaben.enumerated().sorted { a, b in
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

/// DM-Aufgabe (Umfang Inkrement 1: Bezeichnung, Fälligkeitsdatum, Stand).
public struct Aufgabe: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var bezeichnung: String
    public var faelligkeitsdatum: Kalendertag?
    public var stand: Aufgabenstand

    public init(id: UUID = UUID(), bezeichnung: String, faelligkeitsdatum: Kalendertag? = nil, stand: Aufgabenstand = .offen) {
        self.id = id
        self.bezeichnung = bezeichnung
        self.faelligkeitsdatum = faelligkeitsdatum
        self.stand = stand
    }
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
