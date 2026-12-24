import Foundation

// Entitäten gemäss docs/30-datenmodell/datenmodell.md, Umfang Inkrement 5.
// Noch nicht enthalten (spätere Inkremente): Frist, Arbeitsblock, Dokument- und Mailverweis.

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
    /// Beteiligte Kontakte mit ihrer Rolle in diesem Vorhaben (DM-Beteiligung); je Kontakt höchstens eine (A-56).
    public var beteiligungen: [Beteiligung]
    /// Logbuch des Vorhabens (DM-Logbucheintrag, UC-17).
    public var logbuch: [Logbucheintrag]

    public init(id: UUID = UUID(), bezeichnung: String, ziel: String? = nil, beschreibung: String? = nil, startdatum: Kalendertag? = nil, geplantesEnde: Kalendertag? = nil,
                kritikalitaet: Kritikalitaet = .anfangswert, abschlusskriterien: [Abschlusskriterium] = [],
                aufgaben: [Aufgabe] = [], termine: [Termin] = [], abgeschlossenAm: Kalendertag? = nil, erstelltAm: Date = .now,
                erinnerungsliste: String? = nil, geloesteErinnerungen: [ErinnerungsKennung] = [], beteiligungen: [Beteiligung] = [],
                logbuch: [Logbucheintrag] = []) {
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
        self.beteiligungen = beteiligungen
        self.logbuch = logbuch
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

    /// Logbuch nach Zeitpunkt, neueste zuerst (FA-LOG-06, A-75).
    public var logbuchGeordnet: [Logbucheintrag] {
        logbuch.enumerated().sorted { a, b in
            a.element.zeitpunkt == b.element.zeitpunkt ? a.offset > b.offset : a.element.zeitpunkt > b.element.zeitpunkt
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

/// Herkunft eines Kontakts (DM-Kontakt.herkunft, FA-KON-09). Wechsel nur von *lokal* zu *verlinkt* (FA-KON-04).
public enum Kontaktherkunft: String, Codable, Sendable {
    /// Nur in Zielgerade geführt.
    case lokal
    /// Mit einem Eintrag im Adressbuch verlinkt (ADR-0011).
    case verlinkt
}

/// DM-Kontakt. Gehört dem Bestand, nicht einem Vorhaben; er kann in mehreren vorkommen (FA-KON-06).
public struct Kontakt: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var herkunft: Kontaktherkunft
    /// Vorname oder Spitzname (A-58). Die folgenden fünf Angaben gibt es nur bei lokalen Kontakten (A-49).
    public var vorname: String?
    public var nachname: String?
    public var firma: String?
    public var telefon: String?
    public var email: String?
    /// Kennung des Eintrags im Adressbuch, nur bei verlinkten.
    public var adressbuchKennung: String?
    /// Zuletzt gelesener Name, nur bei verlinkten; Rückfall ohne Zugriff oder nach dem Löschen (A-54).
    public var anzeigename: String?
    /// Im Adressbuch gelöscht; der Kontakt wird nicht stillschweigend entfernt (FA-KON-13).
    public var nichtImAdressbuch: Bool

    public init(id: UUID = UUID(), herkunft: Kontaktherkunft = .lokal, vorname: String? = nil, nachname: String? = nil, firma: String? = nil,
                telefon: String? = nil, email: String? = nil, adressbuchKennung: String? = nil, anzeigename: String? = nil,
                nichtImAdressbuch: Bool = false) {
        self.id = id
        self.herkunft = herkunft
        self.vorname = vorname
        self.nachname = nachname
        self.firma = firma
        self.telefon = telefon
        self.email = email
        self.adressbuchKennung = adressbuchKennung
        self.anzeigename = anzeigename
        self.nichtImAdressbuch = nichtImAdressbuch
    }

    public var istVerlinkt: Bool { herkunft == .verlinkt }

    /// Anzeigename: verlinkt der zuletzt gelesene, lokal «Vorname Nachname», sonst die Firma.
    public var name: String {
        if istVerlinkt { return anzeigename ?? "" }
        return KontaktAngaben(self).name
    }
}

/// DM-Beteiligung: verbindet einen Kontakt mit einem Vorhaben.
public struct Beteiligung: Codable, Equatable, Sendable {
    public var kontaktID: Kontakt.ID
    /// Freier Text, freiwillig (FA-KON-07, A-57).
    public var rolle: String?

    public init(kontaktID: Kontakt.ID, rolle: String? = nil) {
        self.kontaktID = kontaktID
        self.rolle = rolle
    }
}

/// Art eines Logbuch-Eintrags (DM-Logbucheintrag.art, FA-LOG-02, A-72). Anfangswert *Notiz*.
public enum Logbuchart: String, Codable, CaseIterable, Sendable {
    case telefonat, email, gespraech, notiz

    public static let anfangswert: Logbuchart = .notiz

    public var bezeichnung: String {
        switch self {
        case .telefonat: "Telefonat"
        case .email: "E-Mail"
        case .gespraech: "Gespräch"
        case .notiz: "Notiz"
        }
    }
}

/// Verknüpfung eines Logbuch-Eintrags mit einer Aufgabe oder einem Termin desselben Vorhabens (FA-LOG-04, FA-LOG-05).
public struct Logbuchverknuepfung: Codable, Hashable, Sendable {
    /// Kennung der Aufgabe oder des Termins.
    public var ziel: UUID
    /// Die Aufgabe bzw. der Termin wurde aus dem Eintrag angelegt (FA-LOG-07).
    public var entstanden: Bool

    public init(ziel: UUID, entstanden: Bool = false) {
        self.ziel = ziel
        self.entstanden = entstanden
    }
}

/// DM-Logbucheintrag (UC-17): was in einem Vorhaben geschehen ist, wer beteiligt war und was daraus folgt.
public struct Logbucheintrag: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    /// Pflicht (A-71).
    public var titel: String
    public var beschreibung: String?
    public var art: Logbuchart
    /// Wann es geschah; ordnet das Logbuch (A-72).
    public var zeitpunkt: Date
    /// Beteiligte Kontakte, jeder höchstens einmal (FA-LOG-03).
    public var beteiligte: [Kontakt.ID]
    /// Verknüpfte Aufgaben und Termine. Zeigt eine Verknüpfung auf etwas Entferntes, wird sie nicht angezeigt;
    /// sie bleibt gespeichert, damit «Rückgängig» sie wiederherstellt (UC-17*e).
    public var verknuepfungen: [Logbuchverknuepfung]
    /// Namen beteiligter Kontakte, die gelöscht wurden (UC-17*f, A-79).
    public var ehemaligeBeteiligte: [String]
    /// Verworfene Vorschläge, damit sie nicht wieder erscheinen (UC-17.7a2, 7b3, A-77).
    public var verworfeneVorschlaege: [String]

    public init(id: UUID = UUID(), titel: String, beschreibung: String? = nil, art: Logbuchart = .anfangswert, zeitpunkt: Date,
                beteiligte: [Kontakt.ID] = [], verknuepfungen: [Logbuchverknuepfung] = [], ehemaligeBeteiligte: [String] = [],
                verworfeneVorschlaege: [String] = []) {
        self.id = id
        self.titel = titel
        self.beschreibung = beschreibung
        self.art = art
        self.zeitpunkt = zeitpunkt
        self.beteiligte = beteiligte
        self.verknuepfungen = verknuepfungen
        self.ehemaligeBeteiligte = ehemaligeBeteiligte
        self.verworfeneVorschlaege = verworfeneVorschlaege
    }
}
