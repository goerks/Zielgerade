import XCTest

/// Bedient die echte Mac-App wie ein Nutzer (Inkrement 1: UC-01 und UC-02, beide v1.0 freigegeben).
/// Die App startet mit `-uitest`: echter Dateispeicher in einem leeren temporären Ordner, keine echten Daten.
/// Jeder Schritt hinterlässt ein Bildschirmfoto im Testergebnis (die CI legt sie in «ci-ergebnisse» ab).
@MainActor
final class MacAppUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uitest"]
        app.launch()
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10), "Kein Fenster nach dem Start")
    }

    override func tearDown() async throws {
        app.terminate()
    }

    // MARK: UC-01 Vorhaben aufsetzen

    /// UC-01 Hauptszenario 1–5: Bezeichnung eingeben, sichern, das System zeigt das Vorhaben.
    func test_UC01_Hauptszenario_VorhabenAnlegen() {
        foto("UC01-1-leer")
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", "Testvorhaben Alpha")
        foto("UC01-2-eingabe")
        knopf("Sichern").click()
        XCTAssertTrue(knopf("Aufgabe hinzufügen").waitForExistence(timeout: 5), "Detailansicht erscheint nicht (UC-01.5)")
        XCTAssertTrue(text("Ziel noch offen").exists)
        foto("UC01-3-detail")
    }

    /// UC-01.5a: Ohne Bezeichnung entsteht kein Vorhaben; das System meldet die fehlende Angabe.
    func test_UC01_5a_OhneBezeichnungEntstehtNichts() {
        neuesVorhabenOeffnen()
        knopf("Sichern").click()
        XCTAssertTrue(app.descendants(matching: .any)["fehlermeldung"].waitForExistence(timeout: 5), "Keine Meldung (UC-01.5a)")
        foto("UC01-5a-meldung")
        knopf("Abbrechen").click()
        XCTAssertTrue(text("Noch keine Vorhaben").waitForExistence(timeout: 5), "Es wurde trotzdem ein Vorhaben erstellt (A-10)")
    }

    /// UC-01.*a: Abbrechen nach Eingaben fragt nach; nach «Verwerfen» entsteht nichts.
    func test_UC01_Abbruch_MitRueckfrage() {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", "Wird verworfen")
        knopf("Abbrechen").click()
        XCTAssertTrue(knopf("Verwerfen").waitForExistence(timeout: 5), "Keine Rückfrage beim Abbrechen (UC-01.*a)")
        foto("UC01-a-rueckfrage")
        knopf("Verwerfen").click()
        XCTAssertTrue(text("Noch keine Vorhaben").waitForExistence(timeout: 5))
    }

    // MARK: UC-02 Eckpunkte erfassen

    /// UC-02 Hauptszenario 1–6: Aufgabe und Termin zum Vorhaben erfassen.
    func test_UC02_Hauptszenario_AufgabeUndTermin() {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", "Testvorhaben Beta")
        knopf("Sichern").click()

        XCTAssertTrue(knopf("Aufgabe hinzufügen").waitForExistence(timeout: 5))
        knopf("Aufgabe hinzufügen").click()
        eingeben("aufgabe.bezeichnung", "Testaufgabe Eins")
        foto("UC02-1-aufgabe")
        knopf("Sichern").click()
        XCTAssertTrue(text("Testaufgabe Eins").waitForExistence(timeout: 5), "Aufgabe fehlt in der Detailansicht")

        knopf("Termin hinzufügen").click()
        eingeben("termin.bezeichnung", "Testtermin Eins")
        knopf("Datum und Zeit wählen").click()
        foto("UC02-2-termin")
        knopf("Sichern").click()
        XCTAssertTrue(text("Testtermin Eins").waitForExistence(timeout: 5), "Termin fehlt in der Detailansicht")
        foto("UC02-3-detail")
    }

    /// UC-02.6a: Ein Termin ohne Beginn wird nicht gesichert.
    func test_UC02_6a_TerminOhneBeginn() {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", "Testvorhaben Gamma")
        knopf("Sichern").click()
        XCTAssertTrue(knopf("Termin hinzufügen").waitForExistence(timeout: 5))
        knopf("Termin hinzufügen").click()
        eingeben("termin.bezeichnung", "Ohne Beginn")
        knopf("Sichern").click()
        XCTAssertTrue(text("Ein Termin braucht Datum und Zeit.").waitForExistence(timeout: 5), "Keine Meldung (UC-02.6a)")
        foto("UC02-6a-meldung")
    }

    // MARK: Hilfen

    private func neuesVorhabenOeffnen() {
        let plus = app.buttons["neuesVorhaben"].firstMatch
        XCTAssertTrue(plus.waitForExistence(timeout: 10), "Knopf «Neues Vorhaben» fehlt")
        plus.click()
        XCTAssertTrue(app.textFields["vorhaben.bezeichnung"].waitForExistence(timeout: 5), "Erfassung öffnet sich nicht (UC-01.2)")
    }

    private func eingeben(_ kennung: String, _ wert: String) {
        let feld = app.textFields[kennung].firstMatch
        XCTAssertTrue(feld.waitForExistence(timeout: 5), "Feld \(kennung) fehlt")
        feld.click()
        feld.typeText(wert)
    }

    private func knopf(_ beschriftung: String) -> XCUIElement {
        app.buttons[beschriftung].firstMatch
    }

    private func text(_ inhalt: String) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@ OR value == %@ OR title == %@", inhalt, inhalt, inhalt))
            .firstMatch
    }

    private func foto(_ name: String) {
        let anhang = XCTAttachment(screenshot: app.windows.firstMatch.screenshot())
        anhang.name = name
        anhang.lifetime = .keepAlways
        add(anhang)
    }
}
