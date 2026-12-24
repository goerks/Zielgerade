import Foundation

// UC-05 v1.1 «Kontakt einem Vorhaben zuordnen» (FA-KON-01 bis FA-KON-17, ADR-0011).
// Grundsatz (Minimalgarantie): zuerst im Adressbuch anlegen, erst bei Erfolg in Zielgerade übernehmen;
// schlägt ein Schritt fehl, bleibt alles wie vorher.

/// Fehler im Umgang mit Kontakten. Fehler des Adressbuchs selbst sind `Adressbuchfehler`.
public enum Kontaktfehler: Error, Equatable, Sendable {
    /// Weder Vorname oder Spitzname noch Firma (UC-05.5b2a, A-58).
    case nameFehlt
    case kontaktNichtGefunden
    case vorhabenNichtGefunden
    /// Angaben verlinkter Kontakte werden im Adressbuch geändert (A-49).
    case verlinktNichtAenderbar
    /// Verlinkte Kontakte werden im Adressbuch gelöscht (UC-05*j, A-60).
    case verlinktNichtLoeschbar
    /// Der Kontakt ist noch anderswo verwendet; Löschen braucht die ausdrückliche Bestätigung (UC-05*i2a, FA-KON-16).
    case nochVerwendet

    public var meldung: String {
        switch self {
        case .nameFehlt: "Bitte Vorname (oder Spitzname) oder Firma angeben."
        case .kontaktNichtGefunden: "Der Kontakt wurde nicht gefunden."
        case .vorhabenNichtGefunden: "Das Vorhaben wurde nicht gefunden."
        case .verlinktNichtAenderbar: "Dieser Kontakt ist verlinkt. Bitte ändern Sie ihn im Adressbuch."
        case .verlinktNichtLoeschbar: "Dieser Kontakt ist verlinkt. Bitte löschen Sie ihn im Adressbuch."
        case .nochVerwendet: "Dieser Kontakt wird noch verwendet. Bitte bestätigen Sie das Löschen ausdrücklich."
        }
    }
}

/// Die Angaben eines neuen oder lokalen Kontakts (UC-05.5b1, *h2).
public struct KontaktAngaben: Equatable, Sendable {
    /// Vorname oder Spitzname (A-58).
    public var vorname: String
    public var nachname: String
    public var firma: String
    public var telefon: String
    public var email: String

    public init(vorname: String = "", nachname: String = "", firma: String = "", telefon: String = "", email: String = "") {
        self.vorname = vorname
        self.nachname = nachname
        self.firma = firma
        self.telefon = telefon
        self.email = email
    }

    public init(_ kontakt: Kontakt) {
        self.init(vorname: kontakt.vorname ?? "", nachname: kontakt.nachname ?? "", firma: kontakt.firma ?? "",
                  telefon: kontakt.telefon ?? "", email: kontakt.email ?? "")
    }

    /// «Vorname Nachname», ohne Person die Firma.
    public var name: String {
        personenname.isEmpty ? bereinigt(firma) : personenname
    }

    var personenname: String {
        [vorname, nachname].map(bereinigt).filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Pflichtprüfung (FA-KON-03, A-58): Vorname oder Firma.
    public func pruefen() -> Kontaktfehler? {
        bereinigt(vorname).isEmpty && bereinigt(firma).isEmpty ? .nameFehlt : nil
    }

    /// Nur die Firma ist erfasst: Hinweis, dass eine Kontaktperson hilfreich wäre; kein Fehler (UC-05.5b2d).
    public var kontaktpersonFehlt: Bool {
        !bereinigt(firma).isEmpty && personenname.isEmpty
    }

    /// Ohne Leerzeichen am Rand.
    var bereinigte: KontaktAngaben {
        KontaktAngaben(vorname: bereinigt(vorname), nachname: bereinigt(nachname), firma: bereinigt(firma),
                       telefon: bereinigt(telefon), email: bereinigt(email))
    }
}

/// Vergleichsregeln der Suche (A-56) und der Namensgleichheit (A-55), ohne Gross-/Kleinschreibung und Randleerzeichen.
public enum Kontaktregel {
    /// Trifft das Stichwort Vorname, Nachname, Firma oder den ganzen Namen? Ohne Stichwort trifft alles.
    public static func trifft(_ stichwort: String, vorname: String = "", nachname: String = "", firma: String = "") -> Bool {
        let wort = wert(stichwort)
        if wort.isEmpty { return true }
        let person = KontaktAngaben(vorname: vorname, nachname: nachname).personenname
        return [vorname, nachname, firma, person].contains { wert($0).contains(wort) }
    }

    static func wert(_ text: String) -> String {
        Bezeichnungsregel.vergleichswert(text)
    }

    /// Nach Name, ohne Gross-/Kleinschreibung; Umlaute bei ihrem Grundbuchstaben.
    static func vor(_ a: String, _ b: String) -> Bool {
        a.compare(b, options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_CH")) == .orderedAscending
    }
}

/// Ergebnis der einen Suche (UC-05.2–4, FA-KON-05).
public struct Kontaktsuche: Equatable, Sendable {
    /// Gruppe «In Zielgerade»: bekannte Kontakte, die dem Vorhaben noch nicht zugeordnet sind.
    public var inZielgerade: [Kontakt]
    /// Gruppe «Adressbuch»: Treffer, die Zielgerade noch nicht kennt.
    public var adressbuch: [Adressbucheintrag]
    /// Für den Hinweis in der Gruppe «Adressbuch» (UC-05.2a2, 2a3).
    public var zugriff: Adressbuchzugriff
}

/// Ein bestehender Kontakt mit demselben Namen (FA-KON-14, A-55).
public enum Namensvetter: Equatable, Sendable {
    /// `bereitsZugeordnet`: ein Verwenden entfällt (UC-05.5b2b3).
    case zielgerade(Kontakt, bereitsZugeordnet: Bool)
    case adressbuch(Adressbucheintrag)
}

/// Eine Zeile unter «Kontakte» eines Vorhabens (FA-KON-09).
public struct Beteiligter: Identifiable, Equatable, Sendable {
    public var kontakt: Kontakt
    public var rolle: String?

    public var id: Kontakt.ID { kontakt.id }
    public var name: String { kontakt.name }
    public var herkunft: Kontaktherkunft { kontakt.herkunft }
    public var nichtImAdressbuch: Bool { kontakt.nichtImAdressbuch }
}

/// Wo ein Kontakt noch verwendet ist (UC-05*i2a, A-79).
public struct Kontaktverwendung: Equatable, Sendable {
    public struct InVorhaben: Equatable, Sendable {
        public var vorhaben: Vorhaben.ID
        public var bezeichnung: String
        public var rolle: String?
    }

    public struct ImLogbuch: Equatable, Sendable, Identifiable {
        public var vorhaben: Vorhaben.ID
        /// Bezeichnung des Vorhabens.
        public var bezeichnung: String
        public var eintrag: Logbucheintrag

        public var id: Logbucheintrag.ID { eintrag.id }
    }

    /// Andere Vorhaben, denen der Kontakt zugeordnet ist.
    public var vorhaben: [InVorhaben] = []
    /// Logbuch-Einträge aller Vorhaben, an denen er beteiligt ist.
    public var eintraege: [ImLogbuch] = []

    public var istVerwendet: Bool { !vorhaben.isEmpty || !eintraege.isEmpty }
}

/// Hinweis, dass neue Einträge nicht über iCloud abgeglichen werden (FA-KON-17, A-61).
public struct Kontohinweis: Equatable, Sendable {
    public var kontoName: String

    public var meldung: String {
        "Der Kontakt wird im Konto «\(kontoName)» angelegt, nicht in iCloud. Er kommt deshalb nicht über iCloud auf Ihre anderen Geräte."
    }
}

extension Bestand {
    public func kontakt(_ id: Kontakt.ID) -> Kontakt? {
        kontakte.first { $0.id == id }
    }

    /// Stand der Berechtigung, ohne nachzufragen; ohne Adressbuch `verweigert`.
    public var adressbuchZugriff: Adressbuchzugriff {
        adressbuch?.zugriff ?? .verweigert
    }

    /// Die Beteiligten eines Vorhabens, nach Name geordnet (FA-KON-01, FA-KON-09).
    public func beteiligte(in id: Vorhaben.ID) -> [Beteiligter] {
        (vorhaben(id)?.beteiligungen ?? [])
            .compactMap { b in kontakt(b.kontaktID).map { Beteiligter(kontakt: $0, rolle: b.rolle) } }
            .sorted { Kontaktregel.vor($0.name, $1.name) }
    }

    // MARK: Suchen und zuordnen

    /// UC-05.2–4: eine Suche über beide Gruppen (FA-KON-05, A-56). Bittet beim ersten Mal um Zugriff (A-53).
    public func kontakteSuchen(_ stichwort: String, fuer id: Vorhaben.ID) async -> Kontaktsuche {
        let zugriff = await adressbuch?.zugriffErbitten() ?? .verweigert
        let eintraege = zugriff.moeglich ? await adressbuch?.suchen(stichwort) ?? [] : []
        // Nach dem Warten den aktuellen Stand verwenden.
        let zugeordnet = Set(vorhaben(id)?.beteiligungen.map(\.kontaktID) ?? [])
        let bekannt = Set(kontakte.compactMap(\.adressbuchKennung))
        let getroffen = Set(eintraege.map(\.kennung))
        let inZielgerade = kontakte.filter { k in
            guard !zugeordnet.contains(k.id) else { return false }
            if k.istVerlinkt {  // Vorname, Nachname, Firma kennt nur das Adressbuch.
                return Kontaktregel.trifft(stichwort, firma: k.name) || k.adressbuchKennung.map(getroffen.contains) == true
            }
            return Kontaktregel.trifft(stichwort, vorname: k.vorname ?? "", nachname: k.nachname ?? "", firma: k.firma ?? "")
        }
        return Kontaktsuche(inZielgerade: inZielgerade.sorted { Kontaktregel.vor($0.name, $1.name) },
                            adressbuch: eintraege.filter { !bekannt.contains($0.kennung) }.sorted { Kontaktregel.vor($0.anzeigename, $1.anzeigename) },
                            zugriff: zugriff)
    }

    /// UC-05.5–6: Eintrag des Adressbuchs verlinken und zuordnen (FA-KON-02). Kennt Zielgerade die Kennung schon,
    /// wird dieser Kontakt verwendet; ist er schon zugeordnet, bleibt alles (A-56).
    @discardableResult
    public func verlinken(_ eintrag: Adressbucheintrag, mit id: Vorhaben.ID) throws -> Kontakt {
        if let vorhanden = kontakte.first(where: { $0.adressbuchKennung == eintrag.kennung }) {
            try zuordnen(kontakt: vorhanden.id, zu: id)
            return vorhanden
        }
        let neu = Kontakt(herkunft: .verlinkt, adressbuchKennung: eintrag.kennung, anzeigename: eintrag.anzeigename)
        try aufnehmen(neu, rolle: nil, in: id)
        return neu
    }

    /// UC-05.5a: denselben Kontakt auch diesem Vorhaben zuordnen, Rolle noch leer (FA-KON-06, A-57).
    public func zuordnen(kontakt kontaktID: Kontakt.ID, zu id: Vorhaben.ID) throws {
        guard kontakt(kontaktID) != nil else { throw Kontaktfehler.kontaktNichtGefunden }
        guard let v = vorhaben.firstIndex(where: { $0.id == id }) else { throw Kontaktfehler.vorhabenNichtGefunden }
        guard !vorhaben[v].beteiligungen.contains(where: { $0.kontaktID == kontaktID }) else { return }
        var neu = vorhaben
        neu[v].beteiligungen.append(Beteiligung(kontaktID: kontaktID))
        try uebernehmen(neu)
    }

    /// Neuen Kontakt und seine Beteiligung in einem Schritt speichern.
    private func aufnehmen(_ kontakt: Kontakt, rolle: String?, in id: Vorhaben.ID) throws {
        guard let v = vorhaben.firstIndex(where: { $0.id == id }) else { throw Kontaktfehler.vorhabenNichtGefunden }
        var neu = vorhaben
        neu[v].beteiligungen.append(Beteiligung(kontaktID: kontakt.id, rolle: rolle))
        try uebernehmen(neu, kontakte: kontakte + [kontakt])
    }

    // MARK: Neu anlegen

    /// UC-05.5b2b: bestehende Kontakte mit demselben Namen, in Zielgerade und im Adressbuch (FA-KON-14, A-55).
    /// Verglichen wird «Vorname Nachname», ohne Person die Firma. Fragt nicht nach Zugriff.
    public func gleichnamige(_ angaben: KontaktAngaben, fuer id: Vorhaben.ID) async -> [Namensvetter] {
        let person = Kontaktregel.wert(angaben.personenname)
        let firma = Kontaktregel.wert(angaben.firma)
        guard !person.isEmpty || !firma.isEmpty else { return [] }
        func gleich(_ andere: KontaktAngaben) -> Bool {
            person.isEmpty ? andere.personenname.isEmpty && Kontaktregel.wert(andere.firma) == firma
                : Kontaktregel.wert(andere.personenname) == person
        }
        var eintraege: [Adressbucheintrag] = []
        if let adressbuch, adressbuch.zugriff.moeglich { eintraege = await adressbuch.suchen("") }
        let zugeordnet = Set(vorhaben(id)?.beteiligungen.map(\.kontaktID) ?? [])
        let treffer = eintraege.filter { gleich(KontaktAngaben(vorname: $0.vorname, nachname: $0.nachname, firma: $0.firma)) }
        let kennungen = Set(treffer.map(\.kennung))
        let bekannt = Set(kontakte.compactMap(\.adressbuchKennung))
        let eigene = kontakte.filter { k in
            if k.istVerlinkt {  // ohne Zugriff bleibt nur der Anzeigename
                return k.adressbuchKennung.map(kennungen.contains) == true || Kontaktregel.wert(k.name) == (person.isEmpty ? firma : person)
            }
            return gleich(KontaktAngaben(k))
        }
        return eigene.map { .zielgerade($0, bereitsZugeordnet: zugeordnet.contains($0.id)) }
            + treffer.filter { !bekannt.contains($0.kennung) }.map { .adressbuch($0) }
    }

    /// UC-05.5b: neuen Kontakt anlegen und zuordnen (FA-KON-03). Mit `insAdressbuch` («Gleich ins Adressbuch», FA-KON-08)
    /// zuerst im Adressbuch; scheitert das, wird nichts gespeichert (UC-05.5b2c2).
    @discardableResult
    public func kontaktAnlegen(_ angaben: KontaktAngaben, rolle: String = "", zu id: Vorhaben.ID, insAdressbuch: Bool = false) async throws -> Kontakt {
        let angaben = angaben.bereinigte
        if let fehler = angaben.pruefen() { throw fehler }
        var kontakt = Kontakt(vorname: ohneLeeres(angaben.vorname), nachname: ohneLeeres(angaben.nachname), firma: ohneLeeres(angaben.firma),
                              telefon: ohneLeeres(angaben.telefon), email: ohneLeeres(angaben.email))
        if insAdressbuch {
            let adressbuch = try await adressbuchMitZugriff()
            // Vor dem Anlegen prüfen, damit im Adressbuch nichts entsteht, was Zielgerade nicht speichern kann.
            if ladefehler != nil { throw Speicherfehler.schreibschutz }
            guard vorhaben(id) != nil else { throw Kontaktfehler.vorhabenNichtGefunden }
            kontakt = Kontakt(id: kontakt.id, herkunft: .verlinkt, adressbuchKennung: try adressbuch.anlegen(angaben), anzeigename: angaben.name)
        }
        try aufnehmen(kontakt, rolle: ohneLeeres(rolle), in: id)
        return kontakt
    }

    private func adressbuchMitZugriff() async throws(Adressbuchfehler) -> any Adressbuch {
        guard let adressbuch, await adressbuch.zugriffErbitten().moeglich else { throw .keinZugriff }
        return adressbuch
    }

    // MARK: Übernehmen ins Adressbuch

    /// UC-05*a1, *a6: vor dem Übernehmen und bei «Gleich ins Adressbuch» zu zeigen, falls das Standardkonto
    /// nicht iCloud ist; sonst `nil` (FA-KON-17).
    public var kontohinweis: Kontohinweis? {
        guard let adressbuch, adressbuch.zugriff.moeglich, !adressbuch.standardkontoIstICloud else { return nil }
        return Kontohinweis(kontoName: adressbuch.standardkontoName)
    }

    /// UC-05*a: lokalen Kontakt ins Adressbuch übernehmen (FA-KON-04). Nicht umkehrbar; die Rückfrage (A-51)
    /// stellt die Oberfläche vorher. Die Rollen bleiben, die lokalen Angaben werden verworfen (A-49).
    public func insAdressbuchUebernehmen(_ kontaktID: Kontakt.ID) async throws {
        guard let vorher = kontakt(kontaktID) else { throw Kontaktfehler.kontaktNichtGefunden }
        guard !vorher.istVerlinkt else { return }
        let adressbuch = try await adressbuchMitZugriff()
        if ladefehler != nil { throw Speicherfehler.schreibschutz }
        // Nach dem Warten den aktuellen Stand verwenden (kein zweiter Eintrag bei doppeltem Antippen).
        guard let index = kontakte.firstIndex(where: { $0.id == kontaktID }), !kontakte[index].istVerlinkt else { return }
        let angaben = KontaktAngaben(kontakte[index])
        let kennung = try adressbuch.anlegen(angaben)
        var neu = kontakte
        neu[index] = Kontakt(id: kontaktID, herkunft: .verlinkt, adressbuchKennung: kennung, anzeigename: angaben.name)
        try uebernehmen(vorhaben, kontakte: neu)
    }

    // MARK: Ändern, entfernen, löschen

    /// UC-05*c: Rolle für dieses Vorhaben ändern; leer = keine (FA-KON-07).
    public func rolleAendern(kontakt kontaktID: Kontakt.ID, in id: Vorhaben.ID, rolle: String) throws {
        guard let v = vorhaben.firstIndex(where: { $0.id == id }) else { throw Kontaktfehler.vorhabenNichtGefunden }
        guard let b = vorhaben[v].beteiligungen.firstIndex(where: { $0.kontaktID == kontaktID }) else { throw Kontaktfehler.kontaktNichtGefunden }
        var neu = vorhaben
        neu[v].beteiligungen[b].rolle = ohneLeeres(rolle)
        try uebernehmen(neu)
    }

    /// UC-05*d: nur die Zuordnung lösen, ohne Rückfrage; der Kontakt bleibt (FA-KON-10, A-52).
    public func kontaktEntfernen(_ kontaktID: Kontakt.ID, aus id: Vorhaben.ID) throws {
        try aendern(id) { $0.beteiligungen.removeAll { $0.kontaktID == kontaktID } }
    }

    /// UC-05*h2: Angaben eines lokalen Kontakts ändern, für alle Vorhaben gleich (FA-KON-15, A-57).
    public func kontaktAendern(_ kontaktID: Kontakt.ID, _ angaben: KontaktAngaben) throws {
        guard let index = kontakte.firstIndex(where: { $0.id == kontaktID }) else { throw Kontaktfehler.kontaktNichtGefunden }
        guard !kontakte[index].istVerlinkt else { throw Kontaktfehler.verlinktNichtAenderbar }
        let angaben = angaben.bereinigte
        if let fehler = angaben.pruefen() { throw fehler }
        var neu = kontakte
        neu[index] = Kontakt(id: kontaktID, vorname: ohneLeeres(angaben.vorname), nachname: ohneLeeres(angaben.nachname),
                             firma: ohneLeeres(angaben.firma), telefon: ohneLeeres(angaben.telefon), email: ohneLeeres(angaben.email))
        try uebernehmen(vorhaben, kontakte: neu)
    }

    /// UC-05*i2: in wie vielen Vorhaben kommt der Kontakt vor? Für die Rückfrage vor dem Löschen (A-60).
    public func anzahlVorhaben(mitKontakt kontaktID: Kontakt.ID) -> Int {
        vorhaben.filter { $0.beteiligungen.contains { $0.kontaktID == kontaktID } }.count
    }

    /// UC-05*i2a: Wo ist der Kontakt noch verwendet (A-79)? In anderen Vorhaben als `id` zugeordnet oder an
    /// irgendeinem Logbuch-Eintrag beteiligt, auch im selben Vorhaben.
    public func verwendung(vonKontakt kontaktID: Kontakt.ID, ausser id: Vorhaben.ID? = nil) -> Kontaktverwendung {
        var verwendung = Kontaktverwendung()
        for v in vorhaben {
            if v.id != id, let b = v.beteiligungen.first(where: { $0.kontaktID == kontaktID }) {
                verwendung.vorhaben.append(.init(vorhaben: v.id, bezeichnung: v.bezeichnung, rolle: b.rolle))
            }
            for e in v.logbuchGeordnet where e.beteiligte.contains(kontaktID) {
                verwendung.eintraege.append(.init(vorhaben: v.id, bezeichnung: v.bezeichnung, eintrag: e))
            }
        }
        return verwendung
    }

    /// UC-05*i3, *i2a3: lokalen Kontakt endgültig löschen, aus allen Vorhaben (FA-KON-16). Die Rückfrage stellt die Oberfläche.
    /// Ist er noch anderswo verwendet, braucht es `trotzVerwendung` (die ausdrückliche Bestätigung, Q-INT-01-108).
    /// In den Logbuch-Einträgen bleibt sein Name als Text stehen (UC-17*f, A-79).
    public func kontaktLoeschen(_ kontaktID: Kontakt.ID, aus id: Vorhaben.ID? = nil, trotzVerwendung: Bool = false) throws {
        guard let kontakt = kontakt(kontaktID) else { throw Kontaktfehler.kontaktNichtGefunden }
        guard !kontakt.istVerlinkt else { throw Kontaktfehler.verlinktNichtLoeschbar }
        guard trotzVerwendung || !verwendung(vonKontakt: kontaktID, ausser: id).istVerwendet else { throw Kontaktfehler.nochVerwendet }
        var neu = vorhaben
        for v in neu.indices {
            neu[v].beteiligungen.removeAll { $0.kontaktID == kontaktID }
            for e in neu[v].logbuch.indices where neu[v].logbuch[e].beteiligte.contains(kontaktID) {
                neu[v].logbuch[e].beteiligte.removeAll { $0 == kontaktID }
                if !kontakt.name.isEmpty { neu[v].logbuch[e].ehemaligeBeteiligte.append(kontakt.name) }
            }
        }
        try uebernehmen(neu, kontakte: kontakte.filter { $0.id != kontaktID })
    }

    // MARK: Abgleich

    /// UC-05*e, *f: Anzeigenamen verlinkter Kontakte nachführen; gelöschte kennzeichnen, nicht entfernen
    /// (FA-KON-13, A-49, A-54). Fragt nicht nach Zugriff. Als gelöscht gilt ein Eintrag nur bei vollem Zugriff:
    /// bei eingeschränktem Zugriff kann er bloss nicht freigegeben sein.
    public func kontakteAbgleichen() async {
        guard let adressbuch, adressbuch.zugriff.moeglich, ladefehler == nil else { return }
        let voll = adressbuch.zugriff == .erlaubt
        var gelesen: [String: Adressbucheintrag?] = [:]
        for kennung in kontakte.compactMap(\.adressbuchKennung) {
            // Konnte nicht gelesen werden: Stand behalten.
            do { gelesen.updateValue(try await adressbuch.eintrag(kennung: kennung), forKey: kennung) } catch {}
        }
        var neu = kontakte
        for i in neu.indices {
            guard let kennung = neu[i].adressbuchKennung, let ergebnis = gelesen[kennung] else { continue }
            if let eintrag = ergebnis {
                if !eintrag.anzeigename.isEmpty { neu[i].anzeigename = eintrag.anzeigename }
                neu[i].nichtImAdressbuch = false
            } else if voll {
                neu[i].nichtImAdressbuch = true
            }
        }
        if neu != kontakte {
            try? uebernehmen(vorhaben, kontakte: neu)
        }
    }
}
