import Foundation

// UC-17 v1.0 «Logbuch eines Vorhabens führen» (FA-LOG-01 bis FA-LOG-11).
// Grundsatz (Minimalgarantie): Das System legt nie von sich aus eine Aufgabe an und verlinkt nie von sich aus
// einen Kontakt; Vorschläge gelten erst, wenn der Nutzer sie annimmt.

/// Fehler beim Führen des Logbuchs.
public enum Logbuchfehler: Error, Equatable, Sendable {
    /// Ein Eintrag braucht einen Titel (UC-17.3a, A-71).
    case titelFehlt
    case eintragNichtGefunden
    case vorhabenNichtGefunden

    public var meldung: String {
        switch self {
        case .titelFehlt: "Bitte einen Titel angeben."
        case .eintragNichtGefunden: "Der Eintrag wurde nicht gefunden."
        case .vorhabenNichtGefunden: "Das Vorhaben wurde nicht gefunden."
        }
    }
}

/// Wo etwas Neues aus einem Logbuch-Eintrag landet (FA-LOG-05, A-74). Frist folgt mit FA-TER-03.
public enum Eckpunktziel: String, CaseIterable, Sendable {
    case lokaleAufgabe, erinnerung, termin

    public static let anfangswert: Eckpunktziel = .lokaleAufgabe

    public var bezeichnung: String {
        switch self {
        case .lokaleAufgabe: "Aufgabe"
        case .erinnerung: "Erinnerung"
        case .termin: "Termin"
        }
    }
}

/// Eine Aufgabe oder ein Termin, der aus einem Logbuch-Eintrag entstehen soll (UC-17.5, 5b, 5c).
public struct NeuerEckpunkt: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var bezeichnung: String
    public var ziel: Eckpunktziel
    /// Für Aufgaben und Erinnerungen, freiwillig.
    public var faelligkeitsdatum: Kalendertag?
    /// Für Termine, Pflicht (UC-17.5c1).
    public var beginn: Date?

    public init(id: UUID = UUID(), bezeichnung: String = "", ziel: Eckpunktziel = .anfangswert, faelligkeitsdatum: Kalendertag? = nil, beginn: Date? = nil) {
        self.id = id
        self.bezeichnung = bezeichnung
        self.ziel = ziel
        self.faelligkeitsdatum = faelligkeitsdatum
        self.beginn = beginn
    }

    public func pruefen() -> [Erfassungsfehler] {
        switch ziel {
        case .termin: TerminEntwurf(bezeichnung: bezeichnung, beginn: beginn).pruefen()
        case .lokaleAufgabe, .erinnerung: AufgabeEntwurf(bezeichnung: bezeichnung).pruefen()
        }
    }

    var aufgabeEntwurf: AufgabeEntwurf { AufgabeEntwurf(bezeichnung: bezeichnung, faelligkeitsdatum: faelligkeitsdatum) }
}

/// Die Angaben eines Logbuch-Eintrags beim Erfassen und Ändern (UC-17.2, *a1).
public struct LogbuchEntwurf: Equatable, Sendable {
    public var art: Logbuchart = .anfangswert
    public var titel = ""
    public var beschreibung = ""
    /// Vorbelegt mit «jetzt», änderbar (A-72).
    public var zeitpunkt: Date
    public var beteiligte: [Kontakt.ID] = []
    /// Verknüpfungen mit Bestehendem (UC-17.5a).
    public var verknuepfungen: [Logbuchverknuepfung] = []
    /// Was beim Sichern neu entsteht (UC-17.5).
    public var neu: [NeuerEckpunkt] = []

    public init(zeitpunkt: Date = .now) {
        self.zeitpunkt = zeitpunkt
    }

    public init(_ eintrag: Logbucheintrag) {
        art = eintrag.art
        titel = eintrag.titel
        beschreibung = eintrag.beschreibung ?? ""
        zeitpunkt = eintrag.zeitpunkt
        beteiligte = eintrag.beteiligte
        verknuepfungen = eintrag.verknuepfungen
    }

    /// Titel fehlt (UC-17.3a)?
    public func pruefen() -> Logbuchfehler? {
        bereinigt(titel).isEmpty ? .titelFehlt : nil
    }
}

/// Eine Aufgabe oder ein Termin, wie sie beim Eintrag gezeigt werden (FA-LOG-06).
public enum VerknuepfterEckpunkt: Identifiable, Equatable, Sendable {
    case aufgabe(Aufgabe, entstanden: Bool)
    case termin(Termin, entstanden: Bool)

    public var id: UUID {
        switch self {
        case let .aufgabe(a, _): a.id
        case let .termin(t, _): t.id
        }
    }

    public var bezeichnung: String {
        switch self {
        case let .aufgabe(a, _): a.bezeichnung
        case let .termin(t, _): t.bezeichnung
        }
    }

    /// Aus dem Eintrag entstanden (sonst: verknüpft).
    public var entstanden: Bool {
        switch self {
        case let .aufgabe(_, e), let .termin(_, e): e
        }
    }
}

/// Ein Logbuch-Eintrag, in dem eine Aufgabe oder ein Termin vorkommt (FA-LOG-07).
public struct Logbucherwaehnung: Identifiable, Equatable, Sendable {
    public var vorhaben: Vorhaben.ID
    public var eintrag: Logbucheintrag
    public var entstanden: Bool

    public var id: Logbucheintrag.ID { eintrag.id }
}

/// Vorschlag, aus einem Satz eine Aufgabe anzulegen (UC-17.7b, FA-LOG-10).
public struct Aufgabenvorschlag: Identifiable, Equatable, Sendable {
    /// Der Satz, wie er im Eintrag steht; Schlüssel des Vorschlags.
    public var satz: String
    public var bezeichnung: String
    public var faelligkeitsdatum: Kalendertag?
    public var ziel: Eckpunktziel

    public var id: String { satz }

    /// Vorbelegung für die Rückfrage (UC-17.7b2). Ein Termin ist auf 9 Uhr des erkannten Tages vorbelegt.
    public func eckpunkt(kalender: Calendar = .current) -> NeuerEckpunkt {
        let beginn = faelligkeitsdatum.flatMap { kalender.date(from: DateComponents(year: $0.jahr, month: $0.monat, day: $0.tag, hour: 9)) }
        return NeuerEckpunkt(bezeichnung: bezeichnung, ziel: ziel, faelligkeitsdatum: faelligkeitsdatum, beginn: ziel == .termin ? beginn : nil)
    }
}

/// Die Vorschläge zu einem Eintrag (UC-17.7a, 7b).
public struct Logbuchvorschlaege: Equatable, Sendable {
    public var kontakte: [Kontakt] = []
    public var aufgaben: [Aufgabenvorschlag] = []

    public init(kontakte: [Kontakt] = [], aufgaben: [Aufgabenvorschlag] = []) {
        self.kontakte = kontakte
        self.aufgaben = aufgaben
    }

    public var istLeer: Bool { kontakte.isEmpty && aufgaben.isEmpty }
}

/// Ergebnis des Sicherns: der Eintrag und Hinweise an den Nutzer (UC-17.4a1, 5b1).
public struct Logbuchergebnis: Equatable, Sendable {
    public var eintrag: Logbucheintrag
    public var hinweise: [String]
}

/// Erkennung für die Vorschläge (A-77): nur auf dem Gerät, mit einfachen Mustern, ohne KI (RB-KI-01).
public enum Logbucherkennung {
    static let ausloeser: Set<String> = [
        "bis", "muss", "müssen", "soll", "sollen", "sollte", "sollten", "nachfassen", "anrufen", "zurückrufen", "bestellen", "klären",
        "abklären", "schicken", "senden", "prüfen", "vereinbaren", "organisieren", "erledigen", "rückmeldung", "todo",
    ]
    static let terminwoerter: Set<String> = ["termin", "treffen", "sitzung", "besichtigung", "begehung", "besprechung"]
    static let wochentage = ["sonntag", "montag", "dienstag", "mittwoch", "donnerstag", "freitag", "samstag"]
    static let datumsmuster = #"(\d{1,2})\.\s?(\d{1,2})\.(\d{4}|\d{2})?"#
    static let mindestlaengeName = 3

    static func schluessel(kontakt: Kontakt.ID) -> String { "kontakt:\(kontakt.uuidString)" }
    static func schluessel(satz: String) -> String { "satz:\(satz)" }

    /// UC-17.7a: Kontakte, deren Name im Titel oder in der Beschreibung vorkommt und die noch nicht beteiligt sind.
    public static func kontakte(in eintrag: Logbucheintrag, kontakte: [Kontakt]) -> [Kontakt] {
        let text = Bezeichnungsregel.vergleichswert(eintrag.titel + "\n" + (eintrag.beschreibung ?? ""))
        return kontakte.filter { k in
            guard !eintrag.beteiligte.contains(k.id), !eintrag.verworfeneVorschlaege.contains(schluessel(kontakt: k.id)) else { return false }
            let name = Bezeichnungsregel.vergleichswert(k.name)
            return name.count >= mindestlaengeName && enthaeltWort(text, name)
        }
    }

    /// Kommt `gesucht` in `text` vor, ohne Teil eines längeren Wortes zu sein?
    static func enthaeltWort(_ text: String, _ gesucht: String) -> Bool {
        var bereich = text.startIndex..<text.endIndex
        while let fund = text.range(of: gesucht, range: bereich) {
            let davor = fund.lowerBound == text.startIndex ? nil : text[text.index(before: fund.lowerBound)]
            let danach = fund.upperBound == text.endIndex ? nil : text[fund.upperBound]
            if davor?.isLetter != true, danach?.isLetter != true { return true }
            bereich = fund.upperBound..<text.endIndex
        }
        return false
    }

    /// UC-17.7b: Sätze der Beschreibung, die nach etwas zu Erledigendem klingen.
    public static func aufgaben(in eintrag: Logbucheintrag, heute: Kalendertag, kalender: Calendar = .current) -> [Aufgabenvorschlag] {
        var gesehen: Set<String> = []
        return saetze(eintrag.beschreibung ?? "").compactMap { satz in
            guard satz.count > 7, !eintrag.verworfeneVorschlaege.contains(schluessel(satz: satz)), gesehen.insert(satz).inserted else { return nil }
            let alle = woerter(satz)
            guard !alle.isDisjoint(with: ausloeser) else { return nil }
            // Der Teilsatz mit dem Auslöser trägt Bezeichnung und Datum («Sie ruft morgen an, ich muss die Pläne schicken»).
            let teil = satz.split(whereSeparator: { $0 == "," || $0 == ";" }).map { bereinigt(String($0)) }
                .first { !woerter($0).isDisjoint(with: ausloeser) } ?? satz
            let tag = datum(in: teil, heute: heute, kalender: kalender)
            let bezeichnung = self.bezeichnung(aus: teil)
            guard !bezeichnung.isEmpty else { return nil }
            let alsTermin = tag != nil && !alle.isDisjoint(with: terminwoerter)
            return Aufgabenvorschlag(satz: satz, bezeichnung: bezeichnung, faelligkeitsdatum: tag, ziel: alsTermin ? .termin : .lokaleAufgabe)
        }
    }

    /// Zerlegt Text in Sätze. Ein Punkt nach einer Ziffer beendet keinen Satz («bis 12.1. melden»).
    static func saetze(_ text: String) -> [String] {
        var ergebnis: [String] = []
        var satz = ""
        var vorher: Character?
        for zeichen in text {
            let ende = zeichen == "!" || zeichen == "?" || zeichen.isNewline || (zeichen == "." && vorher?.isNumber != true)
            if ende {
                ergebnis.append(satz)
                satz = ""
            } else {
                satz.append(zeichen)
            }
            vorher = zeichen
        }
        ergebnis.append(satz)
        return ergebnis.map(bereinigt).filter { !$0.isEmpty }
    }

    static func woerter(_ text: String) -> Set<String> {
        Set(text.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init))
    }

    /// Ein Datum im Text: «12.1.», «12.01.2027», «morgen», «übermorgen», ein Wochentag (der nächste), «diese Woche» (Freitag).
    public static func datum(in text: String, heute: Kalendertag, kalender: Calendar = .current) -> Kalendertag? {
        func inTagen(_ n: Int) -> Kalendertag? {
            kalender.date(byAdding: .day, value: n, to: heute.datum(kalender: kalender)).map { Kalendertag($0, kalender: kalender) }
        }
        if let muster = try? Regex(datumsmuster), let treffer = text.firstMatch(of: muster),
           let tag = treffer.output[1].substring.flatMap({ Int($0) }), let monat = treffer.output[2].substring.flatMap({ Int($0) }),
           (1...31).contains(tag), (1...12).contains(monat) {
            if let jahrText = treffer.output[3].substring, let jahr = Int(jahrText) {
                return Kalendertag(jahr: jahr < 100 ? 2000 + jahr : jahr, monat: monat, tag: tag)
            }
            // Ohne Jahr: das nächste Vorkommen ab heute.
            let dieses = Kalendertag(jahr: heute.jahr, monat: monat, tag: tag)
            return dieses < heute ? Kalendertag(jahr: heute.jahr + 1, monat: monat, tag: tag) : dieses
        }
        let alle = woerter(text)
        if alle.contains("übermorgen") { return inTagen(2) }
        // «morgen» nur klein geschrieben, nicht «am Morgen».
        if text.split(whereSeparator: { !$0.isLetter }).contains("morgen") { return inTagen(1) }
        let wochentag = kalender.component(.weekday, from: heute.datum(kalender: kalender)) - 1  // 0 = Sonntag
        if let ziel = wochentage.firstIndex(where: alle.contains) {
            let abstand = (ziel - wochentag + 7) % 7
            return inTagen(abstand == 0 ? 7 : abstand)
        }
        if text.lowercased().contains("diese woche") { return inTagen((5 - wochentag + 7) % 7) }
        return nil
    }

    /// Bezeichnung der Aufgabe aus einem Teilsatz: ohne «ich muss …» am Anfang und ohne die Datumsangabe.
    static func bezeichnung(aus teil: String) -> String {
        var text = teil
        let tage = wochentage.joined(separator: "|")
        let muster = [
            #"(?i)\s*\b(bis zum|bis am|bis|am)?\s*("# + datumsmuster + "|übermorgen|" + tage + #")"#,
            #"\s*\b(bis|am)?\s*\bmorgen\b"#,
            #"(?i)\s*\bdiese woche\b"#,
            #"(?i)^\s*(ich|wir|man)\s+(muss|müssen|soll|sollen|sollte|sollten)\s+"#,
        ]
        for m in muster {
            if let regex = try? Regex(m) { text.replace(regex, with: " ") }
        }
        text = text.split(separator: " ").joined(separator: " ")
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}

extension Bestand {
    /// Wo steht der Eintrag? (Vorhaben-Index, Logbuch-Index)
    func ort(eintrag id: Logbucheintrag.ID) -> (Int, Int)? {
        for (v, vorhaben) in vorhaben.enumerated() {
            if let e = vorhaben.logbuch.firstIndex(where: { $0.id == id }) { return (v, e) }
        }
        return nil
    }

    public func logbucheintrag(_ id: Logbucheintrag.ID) -> Logbucheintrag? {
        ort(eintrag: id).map { vorhaben[$0.0].logbuch[$0.1] }
    }

    public func vorhaben(zuEintrag id: Logbucheintrag.ID) -> Vorhaben.ID? {
        ort(eintrag: id).map { vorhaben[$0.0].id }
    }

    // MARK: Erfassen und ändern

    /// UC-17.6–7 und *a3: Eintrag prüfen und speichern, Neues anlegen und verknüpfen (FA-LOG-01 bis FA-LOG-05, FA-LOG-08).
    /// Mit `eintrag` wird ein bestehender geändert. Fehlt der Titel oder eine Pflichtangabe von etwas Neuem, wird nichts gespeichert.
    /// Eine Erinnerung, die sich nicht anlegen lässt, wird zur lokalen Aufgabe, mit Hinweis (UC-17.5b1).
    @discardableResult
    public func logbuchSichern(_ entwurf: LogbuchEntwurf, eintrag eintragID: Logbucheintrag.ID? = nil, in id: Vorhaben.ID) async throws -> Logbuchergebnis {
        if let fehler = entwurf.pruefen() { throw fehler }
        if let fehler = entwurf.neu.flatMap({ $0.pruefen() }).first { throw fehler }
        if ladefehler != nil { throw Speicherfehler.schreibschutz }
        guard vorhaben(id) != nil else { throw Logbuchfehler.vorhabenNichtGefunden }
        if let eintragID {
            guard let ort = ort(eintrag: eintragID), vorhaben[ort.0].id == id else { throw Logbuchfehler.eintragNichtGefunden }
        }

        var hinweise: [String] = []
        var entstanden: [UUID] = []
        var lokaleAufgaben: [Aufgabe] = []
        var termine: [Termin] = []
        for neu in entwurf.neu {
            switch neu.ziel {
            case .termin:
                let termin = try TerminEntwurf(bezeichnung: neu.bezeichnung, beginn: neu.beginn).termin()
                termine.append(termin)
                entstanden.append(termin.id)
            case .lokaleAufgabe:
                let aufgabe = try neu.aufgabeEntwurf.aufgabe()
                lokaleAufgaben.append(aufgabe)
                entstanden.append(aufgabe.id)
            case .erinnerung:
                do {
                    entstanden.append(try await alsErinnerungHinzufuegen(neu.aufgabeEntwurf, zu: id).id)
                } catch let fehler as Speicherfehler {
                    throw fehler
                } catch {
                    let aufgabe = try neu.aufgabeEntwurf.aufgabe()
                    lokaleAufgaben.append(aufgabe)
                    entstanden.append(aufgabe.id)
                    hinweise.append("Die Erinnerung «\(aufgabe.bezeichnung)» liess sich nicht anlegen. Sie ist als Aufgabe im Vorhaben gespeichert.")
                }
            }
        }

        // Nach dem Warten den aktuellen Stand verwenden.
        guard let v = vorhaben.firstIndex(where: { $0.id == id }) else { throw Logbuchfehler.vorhabenNichtGefunden }
        var neu = vorhaben
        neu[v].aufgaben.append(contentsOf: lokaleAufgaben)
        neu[v].termine.append(contentsOf: termine)

        var beteiligte: [Kontakt.ID] = []
        for k in entwurf.beteiligte where !beteiligte.contains(k) {
            guard let kontakt = kontakt(k) else { continue }
            beteiligte.append(k)
            if !neu[v].beteiligungen.contains(where: { $0.kontaktID == k }) {  // UC-17.4a
                neu[v].beteiligungen.append(Beteiligung(kontaktID: k))
                hinweise.append("«\(kontakt.name)» ist jetzt auch Kontakt dieses Vorhabens.")
            }
        }
        var verknuepfungen: [Logbuchverknuepfung] = []
        for verknuepfung in entwurf.verknuepfungen + entstanden.map({ Logbuchverknuepfung(ziel: $0, entstanden: true) })
        where !verknuepfungen.contains(where: { $0.ziel == verknuepfung.ziel }) {
            verknuepfungen.append(verknuepfung)
        }

        let vorher = eintragID.flatMap { e in neu[v].logbuch.first { $0.id == e } }
        let eintrag = Logbucheintrag(id: vorher?.id ?? UUID(), titel: bereinigt(entwurf.titel), beschreibung: ohneLeeres(entwurf.beschreibung),
                                     art: entwurf.art, zeitpunkt: entwurf.zeitpunkt, beteiligte: beteiligte, verknuepfungen: verknuepfungen,
                                     ehemaligeBeteiligte: vorher?.ehemaligeBeteiligte ?? [], verworfeneVorschlaege: vorher?.verworfeneVorschlaege ?? [])
        if let e = neu[v].logbuch.firstIndex(where: { $0.id == eintrag.id }) {
            neu[v].logbuch[e] = eintrag
        } else {
            neu[v].logbuch.append(eintrag)
        }
        try uebernehmen(neu)
        return Logbuchergebnis(eintrag: eintrag, hinweise: hinweise)
    }

    /// UC-17*b2: Eintrag löschen. Daraus entstandene Aufgaben und Termine bleiben (A-76). Die Rückfrage stellt die Oberfläche.
    public func logbuchLoeschen(_ id: Logbucheintrag.ID) throws {
        guard let (v, e) = ort(eintrag: id) else { throw Logbuchfehler.eintragNichtGefunden }
        var neu = vorhaben
        neu[v].logbuch.remove(at: e)
        try uebernehmen(neu)
    }

    // MARK: Anzeigen und Rückverweise

    /// Die verknüpften Aufgaben und Termine eines Eintrags mit ihrem Stand (FA-LOG-06). Entferntes erscheint nicht (UC-17*e).
    public func eckpunkte(zu id: Logbucheintrag.ID) -> [VerknuepfterEckpunkt] {
        guard let (v, e) = ort(eintrag: id) else { return [] }
        return vorhaben[v].logbuch[e].verknuepfungen.compactMap { verknuepfung in
            if let aufgabe = vorhaben[v].aufgaben.first(where: { $0.id == verknuepfung.ziel }) {
                return .aufgabe(aufgabe, entstanden: verknuepfung.entstanden)
            }
            if let termin = vorhaben[v].termine.first(where: { $0.id == verknuepfung.ziel }) {
                return .termin(termin, entstanden: verknuepfung.entstanden)
            }
            return nil
        }
    }

    /// UC-17*c1: die Logbuch-Einträge, in denen eine Aufgabe oder ein Termin vorkommt, neueste zuerst (FA-LOG-07).
    public func logbuchEintraege(mitEckpunkt id: UUID) -> [Logbucherwaehnung] {
        vorhaben.flatMap { v in
            v.logbuchGeordnet.compactMap { e in
                e.verknuepfungen.first { $0.ziel == id }.map { Logbucherwaehnung(vorhaben: v.id, eintrag: e, entstanden: $0.entstanden) }
            }
        }
    }

    /// UC-17*d1: die Logbuch-Einträge aller Vorhaben, an denen ein Kontakt beteiligt ist (FA-LOG-07).
    public func logbuchEintraege(mitKontakt id: Kontakt.ID) -> [Kontaktverwendung.ImLogbuch] {
        verwendung(vonKontakt: id).eintraege
    }

    /// Aufgaben und Termine des Vorhabens, die sich mit einem Eintrag verknüpfen lassen (UC-17.5a1), ohne die `ausser`.
    public func verknuepfbare(in id: Vorhaben.ID, ausser: [UUID] = []) -> [VerknuepfterEckpunkt] {
        guard let v = vorhaben(id) else { return [] }
        return (v.aufgabenGeordnet.map { VerknuepfterEckpunkt.aufgabe($0, entstanden: false) }
            + v.termineGeordnet.map { .termin($0, entstanden: false) }).filter { !ausser.contains($0.id) }
    }

    // MARK: Vorschläge

    /// UC-17.7a, 7b: Vorschläge zu einem Eintrag (FA-LOG-09, FA-LOG-10). Nur Angebote; nichts wird geändert.
    public func vorschlaege(zu id: Logbucheintrag.ID, jetzt: Date = .now, kalender: Calendar = .current) -> Logbuchvorschlaege {
        guard let eintrag = logbucheintrag(id) else { return Logbuchvorschlaege() }
        return Logbuchvorschlaege(
            kontakte: Logbucherkennung.kontakte(in: eintrag, kontakte: kontakte).sorted { Kontaktregel.vor($0.name, $1.name) },
            aufgaben: Logbucherkennung.aufgaben(in: eintrag, heute: .heute(jetzt, kalender: kalender), kalender: kalender))
    }

    /// UC-17.7a2: vorgeschlagenen Kontakt als beteiligt verlinken; es gilt 4a.
    /// - Returns: Hinweis, falls der Kontakt dabei dem Vorhaben zugeordnet wurde.
    @discardableResult
    public func beteiligen(_ kontaktID: Kontakt.ID, an id: Logbucheintrag.ID) throws -> String? {
        guard let kontakt = kontakt(kontaktID) else { throw Kontaktfehler.kontaktNichtGefunden }
        guard let (v, e) = ort(eintrag: id) else { throw Logbuchfehler.eintragNichtGefunden }
        guard !vorhaben[v].logbuch[e].beteiligte.contains(kontaktID) else { return nil }
        var neu = vorhaben
        neu[v].logbuch[e].beteiligte.append(kontaktID)
        var hinweis: String?
        if !neu[v].beteiligungen.contains(where: { $0.kontaktID == kontaktID }) {
            neu[v].beteiligungen.append(Beteiligung(kontaktID: kontaktID))
            hinweis = "«\(kontakt.name)» ist jetzt auch Kontakt dieses Vorhabens."
        }
        try uebernehmen(neu)
        return hinweis
    }

    /// UC-17.7a2, 7b3: Vorschlag verwerfen; er erscheint für diesen Eintrag nicht mehr (A-77).
    public func vorschlagVerwerfen(kontakt kontaktID: Kontakt.ID, bei id: Logbucheintrag.ID) throws {
        try verwerfen(Logbucherkennung.schluessel(kontakt: kontaktID), bei: id)
    }

    public func vorschlagVerwerfen(_ vorschlag: Aufgabenvorschlag, bei id: Logbucheintrag.ID) throws {
        try verwerfen(Logbucherkennung.schluessel(satz: vorschlag.satz), bei: id)
    }

    private func verwerfen(_ schluessel: String, bei id: Logbucheintrag.ID) throws {
        guard let (v, e) = ort(eintrag: id) else { throw Logbuchfehler.eintragNichtGefunden }
        guard !vorhaben[v].logbuch[e].verworfeneVorschlaege.contains(schluessel) else { return }
        var neu = vorhaben
        neu[v].logbuch[e].verworfeneVorschlaege.append(schluessel)
        try uebernehmen(neu)
    }

    /// UC-17.7b2: aus einem bestehenden Eintrag etwas Neues anlegen und verknüpfen, nachdem der Nutzer bestätigt hat.
    /// Mit `vorschlag` erscheint dieser danach nicht mehr.
    /// - Returns: Hinweis, falls eine Erinnerung als lokale Aufgabe gespeichert wurde (UC-17.5b1).
    @discardableResult
    public func anlegen(_ neu: NeuerEckpunkt, aus id: Logbucheintrag.ID, vorschlag: Aufgabenvorschlag? = nil) async throws -> String? {
        guard let eintrag = logbucheintrag(id), let vorhabenID = vorhaben(zuEintrag: id) else { throw Logbuchfehler.eintragNichtGefunden }
        var entwurf = LogbuchEntwurf(eintrag)
        entwurf.neu = [neu]
        let ergebnis = try await logbuchSichern(entwurf, eintrag: id, in: vorhabenID)
        if let vorschlag { try? vorschlagVerwerfen(vorschlag, bei: id) }
        return ergebnis.hinweise.first
    }
}
