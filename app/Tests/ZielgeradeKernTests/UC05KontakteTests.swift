import Foundation
import Testing
@testable import ZielgeradeKern

/// Tests zu UC-05 «Kontakt einem Vorhaben zuordnen» v1.1 (freigegeben 2026-12-24; v1.0 freigegeben 2026-12-22).
/// Das Adressbuch ist nachgebildet; alle Namen sind erfunden.
@MainActor
@Suite("UC-05 Kontakt einem Vorhaben zuordnen")
struct UC05KontakteTests {
    final class WackelSpeicher: Speicher, @unchecked Sendable {
        private let innen = ArbeitsspeicherSpeicher()
        var scheitert = false

        func laden() throws(Speicherfehler) -> Data? { try innen.laden() }
        func sichern(_ daten: Data) throws(Speicherfehler) {
            if scheitert { throw .schreiben("Test") }
            try innen.sichern(daten)
        }
    }

    @MainActor
    struct Umgebung {
        let bestand: Bestand
        let adressbuch: AdressbuchFake
        let speicher: WackelSpeicher
        let renovation: Vorhaben.ID
        let reise: Vorhaben.ID
    }

    static let lea = Adressbucheintrag(kennung: "adr-1", vorname: "Lea", nachname: "Muster", firma: "Büro Beispiel")
    static let tom = Adressbucheintrag(kennung: "adr-2", vorname: "Tom", nachname: "Probe")

    func umgebung(_ zugriff: Adressbuchzugriff = .erlaubt) throws -> Umgebung {
        let speicher = WackelSpeicher()
        let adressbuch = AdressbuchFake(eintraege: [Self.tom, Self.lea], zugriff: zugriff)
        let bestand = Bestand(speicher: speicher, adressbuch: adressbuch)
        var a = VorhabenEntwurf()
        a.bezeichnung = "Renovation Gemeinschaftsraum"
        var b = VorhabenEntwurf()
        b.bezeichnung = "Testreise"
        return Umgebung(bestand: bestand, adressbuch: adressbuch, speicher: speicher,
                        renovation: try bestand.anlegen(a).id, reise: try bestand.anlegen(b).id)
    }

    let holzwerk = KontaktAngaben(firma: "Schreinerei Holzwerk")

    // MARK: Hauptszenario, 2a, 3a

    @Test("UC-05.1–7: Eintrag aus dem Adressbuch verlinken; nur Kennung und Anzeigename werden gespeichert (FA-KON-01, FA-KON-02, FA-KON-09, A-49)")
    func hauptszenario() async throws {
        let u = try umgebung()
        let suche = await u.bestand.kontakteSuchen("  mUs ", fuer: u.renovation)
        #expect(suche.inZielgerade.isEmpty && suche.zugriff == .erlaubt)
        #expect(suche.adressbuch == [Self.lea])
        let kontakt = try u.bestand.verlinken(Self.lea, mit: u.renovation)
        #expect(kontakt.istVerlinkt && kontakt.adressbuchKennung == "adr-1" && kontakt.anzeigename == "Lea Muster")
        #expect(kontakt.vorname == nil && kontakt.nachname == nil && kontakt.firma == nil)
        let zeile = try #require(u.bestand.beteiligte(in: u.renovation).first)
        #expect(zeile.name == "Lea Muster" && zeile.rolle == nil && zeile.herkunft == .verlinkt)
        let geladen = Bestand(speicher: u.speicher)
        #expect(geladen.kontakte == u.bestand.kontakte && geladen.beteiligte(in: u.renovation) == u.bestand.beteiligte(in: u.renovation))
    }

    @Test("UC-05.4: Stichwort trifft Vorname, Nachname und Firma in beiden Gruppen (FA-KON-05, A-56)")
    func stichwort() async throws {
        let u = try umgebung()
        try await u.bestand.kontaktAnlegen(KontaktAngaben(vorname: "Kim", nachname: "Test", firma: "Holzbau"), zu: u.reise)
        for wort in ["kim", " TEST ", "holz", "Kim Te"] {
            let suche = await u.bestand.kontakteSuchen(wort, fuer: u.renovation)
            #expect(suche.inZielgerade.map(\.name) == ["Kim Test"], "\(wort)")
        }
        #expect(await u.bestand.kontakteSuchen("büro", fuer: u.renovation).adressbuch == [Self.lea])
        let nichts = await u.bestand.kontakteSuchen("xyz", fuer: u.renovation)
        #expect(nichts.inZielgerade.isEmpty && nichts.adressbuch.isEmpty)
    }

    @Test("UC-05.2: bekannte Kontakte nur unter «In Zielgerade», zugeordnete gar nicht; verlinkte auch über die Firma (FA-KON-05, A-56)")
    func gruppen() async throws {
        let u = try umgebung()
        try u.bestand.verlinken(Self.lea, mit: u.reise)
        let suche = await u.bestand.kontakteSuchen("büro", fuer: u.renovation)
        #expect(suche.inZielgerade.map(\.name) == ["Lea Muster"] && suche.adressbuch.isEmpty)
        let beimEigenen = await u.bestand.kontakteSuchen("", fuer: u.reise)
        #expect(beimEigenen.inZielgerade.isEmpty && beimEigenen.adressbuch == [Self.tom])
    }

    @Test("UC-05.2a1: beim ersten Mal bittet die Suche um Zugriff (FA-KON-12, A-53)")
    func zugriffErbitten() async throws {
        let u = try umgebung(.nichtGefragt)
        let suche = await u.bestand.kontakteSuchen("", fuer: u.renovation)
        #expect(u.adressbuch.anfragen == 1 && suche.zugriff == .erlaubt && suche.adressbuch.count == 2)
    }

    @Test("UC-05.2a2: ohne Zugriff gehen «In Zielgerade» und Neu-Anlegen weiter, «Gleich ins Adressbuch» ist gesperrt (FA-KON-12)")
    func ohneZugriff() async throws {
        let u = try umgebung(.verweigert)
        try await u.bestand.kontaktAnlegen(holzwerk, zu: u.reise)
        let suche = await u.bestand.kontakteSuchen("", fuer: u.renovation)
        #expect(suche.zugriff == .verweigert && suche.adressbuch.isEmpty && suche.inZielgerade.count == 1)
        await #expect(throws: Adressbuchfehler.keinZugriff) {
            try await u.bestand.kontaktAnlegen(KontaktAngaben(vorname: "Kim"), zu: u.renovation, insAdressbuch: true)
        }
        #expect(u.bestand.kontakte.count == 1 && u.bestand.beteiligte(in: u.renovation).isEmpty)
        #expect(u.bestand.kontohinweis == nil)
    }

    @Test("UC-05.2a3: bei eingeschränktem Zugriff nur die freigegebenen Einträge (FA-KON-12, A-53)")
    func eingeschraenkt() async throws {
        let u = try umgebung(.eingeschraenkt)
        u.adressbuch.freigegeben = ["adr-2"]
        let suche = await u.bestand.kontakteSuchen("", fuer: u.renovation)
        #expect(suche.zugriff == .eingeschraenkt && suche.adressbuch == [Self.tom])
    }

    @Test("UC-05.3a: ohne Stichwort erscheinen alle noch nicht zugeordneten, nach Name (FA-KON-05)")
    func ohneStichwort() async throws {
        let u = try umgebung()
        try await u.bestand.kontaktAnlegen(holzwerk, zu: u.reise)
        let suche = await u.bestand.kontakteSuchen("  ", fuer: u.renovation)
        #expect(suche.inZielgerade.map(\.name) == ["Schreinerei Holzwerk"])
        #expect(suche.adressbuch.map(\.anzeigename) == ["Lea Muster", "Tom Probe"])
    }

    // MARK: 5a, 5b

    @Test("UC-05.5a: derselbe Kontakt in zwei Vorhaben, Rolle zuerst leer, höchstens einmal (FA-KON-06, A-56, A-57)")
    func wiederverwenden() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, rolle: "Anbieter", zu: u.reise)
        try u.bestand.zuordnen(kontakt: kontakt.id, zu: u.renovation)
        try u.bestand.zuordnen(kontakt: kontakt.id, zu: u.renovation)
        #expect(u.bestand.kontakte.count == 1)
        #expect(u.bestand.beteiligte(in: u.renovation).map(\.rolle) == [nil])
        #expect(u.bestand.beteiligte(in: u.reise).map(\.rolle) == ["Anbieter"])
        try u.bestand.verlinken(Self.lea, mit: u.renovation)
        try u.bestand.verlinken(Self.lea, mit: u.renovation)
        try u.bestand.verlinken(Self.lea, mit: u.reise)
        #expect(u.bestand.kontakte.count == 2 && u.bestand.beteiligte(in: u.renovation).count == 2)
    }

    @Test("UC-05.5b: neuen Kontakt nur in Zielgerade anlegen, mit allen Angaben und Rolle (FA-KON-03)")
    func neuLokal() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(
            KontaktAngaben(vorname: " Kim ", nachname: "Test", firma: " ", telefon: "000 000 00 00", email: "kim@example.org"),
            rolle: " Planung ", zu: u.renovation)
        #expect(!kontakt.istVerlinkt && kontakt.vorname == "Kim" && kontakt.firma == nil && kontakt.email == "kim@example.org")
        #expect(u.bestand.beteiligte(in: u.renovation).first?.rolle == "Planung")
        #expect(u.adressbuch.angelegt.isEmpty, "FA-KON-08: Anfangswert aus")
        #expect(Bestand(speicher: u.speicher).kontakte == [kontakt])
    }

    @Test("UC-05.5b2a: ohne Vorname/Spitzname und Firma wird nichts gespeichert (FA-KON-03, A-58)")
    func pflicht() async throws {
        let u = try umgebung()
        await #expect(throws: Kontaktfehler.nameFehlt) {
            try await u.bestand.kontaktAnlegen(KontaktAngaben(vorname: " ", nachname: "Muster", telefon: "1"), zu: u.renovation, insAdressbuch: true)
        }
        #expect(u.bestand.kontakte.isEmpty && u.adressbuch.angelegt.isEmpty)
    }

    @Test("UC-05.5b2d: nur Firma – Hinweis auf Kontaktperson, speichert trotzdem (FA-KON-03, A-58)")
    func nurFirma() async throws {
        let u = try umgebung()
        #expect(holzwerk.kontaktpersonFehlt && holzwerk.pruefen() == nil)
        #expect(!KontaktAngaben(vorname: "Kim", firma: "Holzwerk").kontaktpersonFehlt)
        #expect(!KontaktAngaben(nachname: "Test", firma: "Holzwerk").kontaktpersonFehlt)
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, zu: u.renovation)
        #expect(kontakt.name == "Schreinerei Holzwerk")
    }

    @Test("UC-05.5b2b: Hinweis auf gleichen Namen in Zielgerade und im Adressbuch, ohne Gross/Klein (FA-KON-14, A-55)")
    func gleichnamig() async throws {
        let u = try umgebung()
        let kim = try await u.bestand.kontaktAnlegen(KontaktAngaben(vorname: "Kim", nachname: "Test"), zu: u.reise)
        let firma = try await u.bestand.kontaktAnlegen(holzwerk, zu: u.reise)
        #expect(await u.bestand.gleichnamige(KontaktAngaben(vorname: " kim", nachname: "TEST"), fuer: u.renovation)
            == [.zielgerade(kim, bereitsZugeordnet: false)])
        #expect(await u.bestand.gleichnamige(KontaktAngaben(vorname: "lea", nachname: "muster"), fuer: u.renovation) == [.adressbuch(Self.lea)])
        #expect(await u.bestand.gleichnamige(KontaktAngaben(firma: "schreinerei holzwerk"), fuer: u.renovation)
            == [.zielgerade(firma, bereitsZugeordnet: false)])
        #expect(await u.bestand.gleichnamige(KontaktAngaben(vorname: "Kim"), fuer: u.renovation).isEmpty)
        #expect(await u.bestand.gleichnamige(KontaktAngaben(firma: "Büro Beispiel"), fuer: u.renovation).isEmpty, "Person ist nicht die Firma")
        #expect(await u.bestand.gleichnamige(KontaktAngaben(), fuer: u.renovation).isEmpty)
    }

    @Test("UC-05.5b2b3: ist der gleichnamige schon zugeordnet, wird das gesagt; verlinkte zählen nicht doppelt (FA-KON-14)")
    func gleichnamigZugeordnet() async throws {
        let u = try umgebung()
        let lea = try u.bestand.verlinken(Self.lea, mit: u.renovation)
        let angaben = KontaktAngaben(vorname: "Lea", nachname: "Muster")
        #expect(await u.bestand.gleichnamige(angaben, fuer: u.renovation) == [.zielgerade(lea, bereitsZugeordnet: true)])
        u.adressbuch.zugriff = .verweigert
        #expect(await u.bestand.gleichnamige(angaben, fuer: u.reise) == [.zielgerade(lea, bereitsZugeordnet: false)])
    }

    @Test("UC-05.5b2c1: «Gleich ins Adressbuch» legt an und verlinkt (FA-KON-08)")
    func gleichInsAdressbuch() async throws {
        let u = try umgebung()
        let angaben = KontaktAngaben(vorname: "Kim", nachname: "Test", telefon: "000")
        let kontakt = try await u.bestand.kontaktAnlegen(angaben, rolle: "Planung", zu: u.renovation, insAdressbuch: true)
        let kennung = try #require(kontakt.adressbuchKennung)
        #expect(kontakt.istVerlinkt && kontakt.anzeigename == "Kim Test" && kontakt.telefon == nil)
        #expect(u.adressbuch.angelegt[kennung] == angaben)
        #expect(u.bestand.beteiligte(in: u.renovation).first?.rolle == "Planung")
    }

    @Test("UC-05.5b2c2: scheitert das Anlegen im Adressbuch, wird nichts gespeichert (FA-KON-08)")
    func anlegenScheitert() async throws {
        let u = try umgebung()
        u.adressbuch.anlegenScheitert = true
        await #expect(throws: Adressbuchfehler.self) {
            try await u.bestand.kontaktAnlegen(holzwerk, zu: u.renovation, insAdressbuch: true)
        }
        #expect(u.bestand.kontakte.isEmpty && u.bestand.beteiligte(in: u.renovation).isEmpty)
    }

    // MARK: *a Übernehmen

    @Test("UC-05*a3: Übernehmen verlinkt in allen Vorhaben, Rollen bleiben, lokale Angaben entfallen (FA-KON-04, A-49)")
    func uebernehmen() async throws {
        let u = try umgebung()
        let angaben = KontaktAngaben(vorname: "Kim", firma: "Holzwerk", email: "kim@example.org")
        let kontakt = try await u.bestand.kontaktAnlegen(angaben, rolle: "Anbieter", zu: u.reise)
        try u.bestand.zuordnen(kontakt: kontakt.id, zu: u.renovation)
        try u.bestand.rolleAendern(kontakt: kontakt.id, in: u.renovation, rolle: "Planung")
        try await u.bestand.insAdressbuchUebernehmen(kontakt.id)
        try await u.bestand.insAdressbuchUebernehmen(kontakt.id)  // schon verlinkt: nichts Zweites
        let neu = try #require(u.bestand.kontakt(kontakt.id))
        #expect(neu.istVerlinkt && neu.name == "Kim" && neu.vorname == nil && neu.email == nil)
        #expect(u.adressbuch.angelegt.count == 1 && u.adressbuch.angelegt[neu.adressbuchKennung ?? ""] == angaben)
        #expect(u.bestand.beteiligte(in: u.reise).map(\.rolle) == ["Anbieter"])
        #expect(u.bestand.beteiligte(in: u.renovation).map(\.rolle) == ["Planung"])
        #expect(Bestand(speicher: u.speicher).kontakte == [neu])
    }

    @Test("UC-05*a4, *a5: scheitert das Anlegen oder fehlt der Zugriff, bleibt der Kontakt wie vorher (FA-KON-04, FA-KON-12)")
    func uebernehmenScheitert() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, zu: u.reise)
        u.adressbuch.anlegenScheitert = true
        await #expect(throws: Adressbuchfehler.self) { try await u.bestand.insAdressbuchUebernehmen(kontakt.id) }
        u.adressbuch.zugriff = .verweigert
        await #expect(throws: Adressbuchfehler.keinZugriff) { try await u.bestand.insAdressbuchUebernehmen(kontakt.id) }
        #expect(u.bestand.kontakte == [kontakt])
    }

    @Test("UC-05 Minimalgarantie: scheitert das Speichern in Zielgerade, bleibt der Bestand unverändert")
    func speichernScheitert() async throws {
        let u = try umgebung()
        u.speicher.scheitert = true
        await #expect(throws: Speicherfehler.self) { try await u.bestand.kontaktAnlegen(holzwerk, zu: u.renovation) }
        #expect(throws: Speicherfehler.self) { try u.bestand.verlinken(Self.lea, mit: u.renovation) }
        #expect(u.bestand.kontakte.isEmpty && u.bestand.beteiligte(in: u.renovation).isEmpty)
    }

    @Test("UC-05*a6: Hinweis mit Kontoname nur, wenn das Standardkonto nicht iCloud ist (FA-KON-17, A-61)")
    func kontohinweis() throws {
        let u = try umgebung()
        #expect(u.bestand.kontohinweis == nil)
        u.adressbuch.standardkontoIstICloud = false
        u.adressbuch.standardkontoName = "Beispielkonto"
        #expect(u.bestand.kontohinweis?.kontoName == "Beispielkonto")
        #expect(u.bestand.kontohinweis?.meldung.contains("«Beispielkonto»") == true)
    }

    // MARK: *b bis *j

    @Test("UC-05*b: ein verlinkter Kontakt kennt die Kennung zum Öffnen im Adressbuch (FA-KON-11)")
    func oeffnen() throws {
        let u = try umgebung()
        try u.bestand.verlinken(Self.lea, mit: u.renovation)
        #expect(u.bestand.beteiligte(in: u.renovation).first?.kontakt.adressbuchKennung == "adr-1")
    }

    @Test("UC-05*c: Rolle je Vorhaben ändern oder leeren (FA-KON-07, A-15)")
    func rolle() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, rolle: "Anbieter", zu: u.reise)
        try u.bestand.zuordnen(kontakt: kontakt.id, zu: u.renovation)
        try u.bestand.rolleAendern(kontakt: kontakt.id, in: u.renovation, rolle: "Planung")
        #expect(u.bestand.beteiligte(in: u.reise).first?.rolle == "Anbieter")
        try u.bestand.rolleAendern(kontakt: kontakt.id, in: u.reise, rolle: "  ")
        #expect(u.bestand.beteiligte(in: u.reise).first?.rolle == nil)
        #expect(u.bestand.beteiligte(in: u.renovation).first?.rolle == "Planung")
    }

    @Test("UC-05*d: aus dem Vorhaben entfernen; der Kontakt bleibt und ist wieder wählbar (FA-KON-10, A-52)")
    func entfernen() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, zu: u.reise)
        try u.bestand.zuordnen(kontakt: kontakt.id, zu: u.renovation)
        try u.bestand.kontaktEntfernen(kontakt.id, aus: u.reise)
        #expect(u.bestand.beteiligte(in: u.reise).isEmpty && u.bestand.beteiligte(in: u.renovation).count == 1)
        try u.bestand.kontaktEntfernen(kontakt.id, aus: u.renovation)
        #expect(u.bestand.kontakte == [kontakt])
        #expect(await u.bestand.kontakteSuchen("", fuer: u.reise).inZielgerade == [kontakt])
    }

    @Test("UC-05*e: im Adressbuch gelöscht – Zeile bleibt mit letztem Namen und Hinweis (FA-KON-13, A-54)")
    func geloescht() async throws {
        let u = try umgebung()
        let kontakt = try u.bestand.verlinken(Self.lea, mit: u.renovation)
        u.adressbuch.entfernen(kennung: "adr-1")
        await u.bestand.kontakteAbgleichen()
        let zeile = try #require(u.bestand.beteiligte(in: u.renovation).first)
        #expect(zeile.name == "Lea Muster" && zeile.nichtImAdressbuch && zeile.herkunft == .verlinkt)
        #expect(Bestand(speicher: u.speicher).kontakt(kontakt.id)?.nichtImAdressbuch == true)
        try u.bestand.rolleAendern(kontakt: kontakt.id, in: u.renovation, rolle: "Planung")
        try u.bestand.kontaktEntfernen(kontakt.id, aus: u.renovation)
        #expect(u.bestand.beteiligte(in: u.renovation).isEmpty)
    }

    @Test("UC-05*e: ohne Zugriff, bei Lesefehler oder eingeschränktem Zugriff gilt nichts als gelöscht (FA-KON-13, ADR-0011)")
    func nichtFaelschlichGeloescht() async throws {
        let u = try umgebung()
        try u.bestand.verlinken(Self.lea, mit: u.renovation)
        u.adressbuch.zugriff = .verweigert
        await u.bestand.kontakteAbgleichen()
        u.adressbuch.zugriff = .erlaubt
        u.adressbuch.lesenScheitert = true
        await u.bestand.kontakteAbgleichen()
        u.adressbuch.lesenScheitert = false
        u.adressbuch.zugriff = .eingeschraenkt
        await u.bestand.kontakteAbgleichen()
        #expect(u.bestand.kontakte.map(\.nichtImAdressbuch) == [false] && u.bestand.kontakte.map(\.name) == ["Lea Muster"])
    }

    @Test("UC-05*f: Änderungen im Adressbuch erscheinen beim nächsten Lesen (A-49)")
    func geaendert() async throws {
        let u = try umgebung()
        try u.bestand.verlinken(Self.lea, mit: u.renovation)
        u.adressbuch.aendern(Adressbucheintrag(kennung: "adr-1", vorname: "Lea", nachname: "Beispiel"))
        await u.bestand.kontakteAbgleichen()
        #expect(u.bestand.beteiligte(in: u.renovation).map(\.name) == ["Lea Beispiel"])
    }

    @Test("UC-05*g: Suchen und Prüfen allein speichern nichts")
    func abbrechen() async throws {
        let u = try umgebung()
        let vorher = try u.speicher.laden()
        _ = await u.bestand.kontakteSuchen("lea", fuer: u.renovation)
        _ = await u.bestand.gleichnamige(holzwerk, fuer: u.renovation)
        #expect(try u.speicher.laden() == vorher)
    }

    @Test("UC-05*h2: lokale Angaben ergänzen, für alle Vorhaben gleich, mit Pflichtprüfung (FA-KON-15, A-57)")
    func aendern() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, rolle: "Anbieter", zu: u.reise)
        try u.bestand.zuordnen(kontakt: kontakt.id, zu: u.renovation)
        var angaben = KontaktAngaben(kontakt)
        angaben.vorname = "Kim"
        angaben.telefon = "000"
        try u.bestand.kontaktAendern(kontakt.id, angaben)
        for vorhaben in [u.reise, u.renovation] {
            #expect(u.bestand.beteiligte(in: vorhaben).first?.kontakt.telefon == "000")
        }
        #expect(u.bestand.beteiligte(in: u.reise).first?.rolle == "Anbieter")
        #expect(throws: Kontaktfehler.nameFehlt) { try u.bestand.kontaktAendern(kontakt.id, KontaktAngaben(telefon: "1")) }
        #expect(u.bestand.kontakt(kontakt.id)?.vorname == "Kim")
    }

    @Test("UC-05*h3: Angaben verlinkter Kontakte werden nicht in Zielgerade geändert (FA-KON-15, A-49)")
    func verlinktNichtAendern() throws {
        let u = try umgebung()
        let kontakt = try u.bestand.verlinken(Self.lea, mit: u.renovation)
        #expect(throws: Kontaktfehler.verlinktNichtAenderbar) { try u.bestand.kontaktAendern(kontakt.id, holzwerk) }
    }

    @Test("UC-05*i1–3: ein nirgends sonst verwendeter lokaler Kontakt wird nach der einfachen Rückfrage gelöscht (FA-KON-16, A-60)")
    func loeschen() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, zu: u.reise)
        #expect(!u.bestand.verwendung(vonKontakt: kontakt.id, ausser: u.reise).istVerwendet)
        try u.bestand.kontaktLoeschen(kontakt.id, aus: u.reise)
        #expect(u.bestand.kontakte.isEmpty && u.bestand.vorhaben.allSatisfy { $0.beteiligungen.isEmpty })
        #expect(Bestand(speicher: u.speicher).kontakte.isEmpty)
    }

    @Test("UC-05*i2a: in einem anderen Vorhaben verwendet – Löschen erst nach ausdrücklicher Bestätigung, dann aus allen Vorhaben (FA-KON-16, Q-INT-01-108, A-79)")
    func loeschenNochVerwendet() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, rolle: "Anbieter", zu: u.reise)
        try u.bestand.zuordnen(kontakt: kontakt.id, zu: u.renovation)
        #expect(u.bestand.anzahlVorhaben(mitKontakt: kontakt.id) == 2)
        let verwendung = u.bestand.verwendung(vonKontakt: kontakt.id, ausser: u.renovation)
        #expect(verwendung.istVerwendet && verwendung.eintraege.isEmpty)
        #expect(verwendung.vorhaben.map(\.bezeichnung) == ["Testreise"] && verwendung.vorhaben.first?.rolle == "Anbieter")
        #expect(throws: Kontaktfehler.nochVerwendet) { try u.bestand.kontaktLoeschen(kontakt.id, aus: u.renovation) }
        #expect(u.bestand.kontakte.count == 1 && u.bestand.anzahlVorhaben(mitKontakt: kontakt.id) == 2)  // nichts geändert
        try u.bestand.kontaktLoeschen(kontakt.id, aus: u.renovation, trotzVerwendung: true)
        #expect(u.bestand.kontakte.isEmpty && u.bestand.vorhaben.allSatisfy { $0.beteiligungen.isEmpty })
    }

    @Test("UC-05*i2a1, *d: statt zu löschen nur aus diesem Vorhaben entfernen; der Kontakt bleibt im anderen (FA-KON-16, FA-KON-10)")
    func stattLoeschenEntfernen() async throws {
        let u = try umgebung()
        let kontakt = try await u.bestand.kontaktAnlegen(holzwerk, zu: u.reise)
        try u.bestand.zuordnen(kontakt: kontakt.id, zu: u.renovation)
        try u.bestand.kontaktEntfernen(kontakt.id, aus: u.renovation)
        #expect(u.bestand.kontakte.count == 1 && u.bestand.beteiligte(in: u.reise).count == 1)
    }

    @Test("UC-05*j: verlinkte Kontakte lassen sich nicht löschen (FA-KON-16, A-60)")
    func verlinktNichtLoeschen() throws {
        let u = try umgebung()
        let kontakt = try u.bestand.verlinken(Self.lea, mit: u.renovation)
        #expect(throws: Kontaktfehler.verlinktNichtLoeschbar) { try u.bestand.kontaktLoeschen(kontakt.id) }
        #expect(u.bestand.kontakte.count == 1 && u.adressbuch.eintraege.count == 2)
    }
}
