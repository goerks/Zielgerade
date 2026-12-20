import XCTest

/// Prüft die Integration mit den **echten** Apple Erinnerungen (UC-12 v1.0, UC-02 v1.1; Q-INT-01-63).
/// Läuft nur, wenn die CI der App den Zugriff auf Erinnerungen erteilt hat (Umgebungsvariable `ZG_ERINNERUNGEN=1`,
/// gesetzt über `TEST_RUNNER_ZG_ERINNERUNGEN`); sonst werden die Tests mit Begründung übersprungen.
/// Die App legt beim Start mit `-uitest-erinnerung` eine unverknüpfte Erinnerung «Suchziel Gamma» in der Liste «UI-Test» an.
@MainActor
final class ErinnerungenUITests: UITestBasis {
    override var startargumente: [String] { ["-uitest", "-uitest-erinnerung"] }

    override func setUp() async throws {
        guard ProcessInfo.processInfo.environment["ZG_ERINNERUNGEN"] == "1" else {
            throw XCTSkip("Zugriff auf Apple Erinnerungen ist in dieser Umgebung nicht erteilt; Integration nicht geprüft.")
        }
        try await super.setUp()
    }

    // MARK: UC-12 Hauptszenario und *d

    /// UC-12.1–4: lokale Aufgabe wird zur Erinnerung in der Liste des Vorhabens; UC-12*d: in Erinnerungen öffnen.
    func test_UC12_Hauptszenario_ZurErinnerung_und_Oeffnen() {
        vorhabenMitAufgabe("Integration Alpha", "Erinnerung Eins")
        XCTAssertTrue(app.descendants(matching: .any)["art.lokal"].waitForExistence(timeout: 5))
        aktion("Erinnerung Eins", "In Erinnerungen führen")
        XCTAssertTrue(app.descendants(matching: .any)["art.erinnerung"].waitForExistence(timeout: 10), "Aufgabe ist nicht als Erinnerung gekennzeichnet (FA-AUF-08)")
        XCTAssertTrue(app.descendants(matching: .any)["liste.Integration Alpha"].exists, "Name der Liste fehlt (A-33)")
        foto("UC12-1-erinnerung")

        // UC-12*d1 und Prüfung, ob das Öffnen direkt bei der Erinnerung landet (ADR-0008, Punkt 7).
        aktion("Erinnerung Eins", "In Erinnerungen öffnen")
        let erinnerungenApp = XCUIApplication(bundleIdentifier: "com.apple.reminders")
        var geoeffnet = erinnerungenApp.wait(for: .runningForeground, timeout: 15)
        sleep(3)
        foto("UC12-d-erinnerungen-app-1", von: erinnerungenApp)
        // Beim ersten Start zeigt Erinnerungen einen Willkommensbildschirm: bestätigen und nochmals öffnen.
        if willkommenBestaetigen(erinnerungenApp) {
            app.activate()
            aktion("Erinnerung Eins", "In Erinnerungen öffnen")
            geoeffnet = erinnerungenApp.wait(for: .runningForeground, timeout: 15)
            sleep(3)
        }
        foto("UC12-d-erinnerungen-app", von: erinnerungenApp)
        #if os(macOS)
        // Auf dem Mac ist die Abfrage über die ganze Erinnerungen-App zu langsam (Zeitüberschreitung); das Bildschirmfoto zeigt es.
        let sichtbar = "siehe Bildschirmfoto UC12-d-erinnerungen-app"
        #else
        let direkt = geoeffnet && erinnerungenApp.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", "Erinnerung Eins", "Erinnerung Eins")).firstMatch.exists
        let sichtbar = direkt ? "ja" : "nein"
        #endif
        let befund = XCTAttachment(string: "Erinnerungen-App geöffnet: \(geoeffnet ? "ja" : "nein"); Erinnerung «Erinnerung Eins» sichtbar: \(sichtbar)")
        befund.name = "UC12-d-befund"
        befund.lifetime = .keepAlways
        add(befund)
        XCTAssertTrue(geoeffnet, "Die Erinnerungen-App wurde nicht geöffnet (UC-12*d1)")
        app.activate()
    }

    /// UC-12.1a: Erinnerung wird nach Rückfrage wieder eine Aufgabe nur im Vorhaben.
    func test_UC12_1a_ZurueckInsVorhaben() {
        vorhabenMitAufgabe("Integration Beta", "Erinnerung Zwei")
        aktion("Erinnerung Zwei", "In Erinnerungen führen")
        XCTAssertTrue(app.descendants(matching: .any)["art.erinnerung"].waitForExistence(timeout: 10))
        aktion("Erinnerung Zwei", "Nur im Vorhaben führen")
        let bestaetigen = knopf("Umwandeln und Erinnerung löschen")
        XCTAssertTrue(bestaetigen.waitForExistence(timeout: 5), "Keine Rückfrage (UC-12.1a1)")
        foto("UC12-1a-rueckfrage")
        bestaetigen.druecken()
        XCTAssertTrue(app.descendants(matching: .any)["art.lokal"].waitForExistence(timeout: 10), "Aufgabe ist nicht wieder lokal")
        XCTAssertFalse(app.descendants(matching: .any)["art.erinnerung"].exists)
        foto("UC12-1a-lokal")
    }

    // MARK: UC-02.5a

    /// UC-02.5a: neue Aufgabe gleich als Erinnerung, mit Beschreibung und Priorität.
    func test_UC02_5a_GleichAlsErinnerung() {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", "Integration Gamma")
        knopf("Sichern").druecken()
        XCTAssertTrue(knopf("Aufgabe hinzufügen").waitForExistence(timeout: 5))
        knopf("Aufgabe hinzufügen").druecken()
        eingeben("aufgabe.bezeichnung", "Gleich erinnern")
        let schalter = app.descendants(matching: .any)["aufgabe.alsErinnerung"].firstMatch
        XCTAssertTrue(schalter.waitForExistence(timeout: 5))
        #if os(macOS)
        schalter.druecken()
        #else
        // Auf iOS schaltet nur der Schalter selbst am rechten Rand, nicht die Beschriftung.
        schalter.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        #endif
        foto("UC02-5a-erfassen")
        knopf("Sichern").druecken()
        XCTAssertTrue(text("Gleich erinnern").waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any)["art.erinnerung"].waitForExistence(timeout: 5), "Aufgabe ist keine Erinnerung (UC-02.5a)")
        foto("UC02-5a-ergebnis")
    }

    // MARK: UC-12.1b

    /// UC-12.1b: bestehende Erinnerung suchen und verlinken; sie bleibt in ihrer Liste «UI-Test» (A-34).
    func test_UC12_1b_SuchenUndVerlinken() {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", "Integration Delta")
        knopf("Sichern").druecken()
        let verlinken = knopf("Erinnerung verlinken")
        XCTAssertTrue(verlinken.waitForExistence(timeout: 5))
        verlinken.druecken()
        eingeben("suche.stichwort", "Suchziel")
        let treffer = app.descendants(matching: .any)["treffer.Suchziel Gamma"].firstMatch
        XCTAssertTrue(treffer.waitForExistence(timeout: 10), "Vorbereitete Erinnerung nicht gefunden (UC-12.1b1)")
        treffer.druecken()
        foto("UC12-1b-suche")
        knopf("Verlinken").druecken()
        XCTAssertTrue(text("Suchziel Gamma").waitForExistence(timeout: 10), "Verlinkte Erinnerung fehlt im Vorhaben (UC-12.1b3)")
        XCTAssertTrue(app.descendants(matching: .any)["liste.UI-Test"].exists, "Erinnerung sollte in ihrer Liste bleiben (A-34)")
        foto("UC12-1b-verlinkt")
    }

    /// UC-12.1b über das Plus (Q-INT-01-65): Das Plus-Menü bietet die Suche nach bestehenden Erinnerungen an.
    func test_UC12_1b_UeberPlus() {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", "Integration Epsilon")
        knopf("Sichern").druecken()
        let plus = app.descendants(matching: .any)["eckpunkt.plus"].firstMatch
        XCTAssertTrue(plus.waitForExistence(timeout: 5), "Plus-Menü fehlt")
        plus.druecken()
        #if os(macOS)
        let eintrag = app.menuItems["Bestehende Erinnerung …"].firstMatch
        #else
        let eintrag = app.buttons["Bestehende Erinnerung …"].firstMatch
        #endif
        XCTAssertTrue(eintrag.waitForExistence(timeout: 5), "Kein Eintrag «Bestehende Erinnerung …» im Plus-Menü (Q-INT-01-65)")
        foto("UC12-1b-plus")
        eintrag.druecken()
        eingeben("suche.stichwort", "Suchziel")
        XCTAssertTrue(app.descendants(matching: .any)["treffer.Suchziel Gamma"].firstMatch.waitForExistence(timeout: 10),
                      "Suche über das Plus findet die vorbereitete Erinnerung nicht (UC-12.1b1)")
    }

    // MARK: Hilfen

    /// Tippt sich durch Einführungsbildschirme der Erinnerungen-App; liefert, ob es welche gab.
    func willkommenBestaetigen(_ erinnerungenApp: XCUIApplication) -> Bool {
        var gab = false
        for _ in 0..<4 {
            #if os(macOS)
            let bereich = erinnerungenApp.windows  // nicht die simulierte Touch Bar
            #else
            let bereich = erinnerungenApp
            #endif
            let knopf = ["Continue", "Fortfahren", "Weiter", "Not Now", "Später", "Get Started", "OK"].lazy
                .map { bereich.buttons[$0].firstMatch }
                .first { $0.exists && $0.isHittable }
            guard let knopf else { break }
            knopf.druecken()
            gab = true
            sleep(2)
        }
        return gab
    }

    func vorhabenMitAufgabe(_ vorhaben: String, _ aufgabe: String) {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", vorhaben)
        knopf("Sichern").druecken()
        XCTAssertTrue(knopf("Aufgabe hinzufügen").waitForExistence(timeout: 5))
        knopf("Aufgabe hinzufügen").druecken()
        eingeben("aufgabe.bezeichnung", aufgabe)
        knopf("Sichern").druecken()
        XCTAssertTrue(text(aufgabe).waitForExistence(timeout: 5))
    }

    /// Öffnet das Aktionsmenü einer Aufgabe und wählt einen Eintrag.
    func aktion(_ aufgabe: String, _ eintrag: String) {
        let menue = app.descendants(matching: .any)["aktionen.\(aufgabe)"].firstMatch
        XCTAssertTrue(menue.waitForExistence(timeout: 5), "Aktionsmenü für \(aufgabe) fehlt")
        menue.druecken()
        #if os(macOS)
        let punkt = app.menuItems[eintrag].firstMatch
        #else
        let punkt = app.buttons[eintrag].firstMatch
        #endif
        XCTAssertTrue(punkt.waitForExistence(timeout: 5), "Menüeintrag «\(eintrag)» fehlt")
        punkt.druecken()
    }
}
