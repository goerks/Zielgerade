import XCTest
#if canImport(UIKit)
import UIKit
#endif

/// Gemeinsame Grundlage der UI-Tests: startet die echte App mit `-uitest` (leerer Bestand, keine echten Daten)
/// und bietet Hilfen, die auf dem Mac und im iPhone-Simulator gleich funktionieren.
@MainActor
class UITestBasis: XCTestCase {
    var app: XCUIApplication!

    /// Startargumente der App; Unterklassen ergänzen sie.
    var startargumente: [String] { ["-uitest"] }

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = startargumente
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10), "App läuft nach dem Start nicht")
    }

    override func tearDown() async throws {
        app.terminate()
    }

    // MARK: Hilfen

    func neuesVorhabenOeffnen() {
        let plus = knopf("neuesVorhaben")
        XCTAssertTrue(plus.waitForExistence(timeout: 10), "Knopf «Neues Vorhaben» fehlt")
        plus.druecken()
        XCTAssertTrue(app.textFields["vorhaben.bezeichnung"].waitForExistence(timeout: 5), "Erfassung öffnet sich nicht (UC-01.2)")
    }

    func eingeben(_ kennung: String, _ wert: String) {
        let feld = app.textFields[kennung].firstMatch
        XCTAssertTrue(feld.waitForExistence(timeout: 5), "Feld \(kennung) fehlt")
        feld.druecken()
        feld.typeText(wert)
    }

    func knopf(_ beschriftung: String) -> XCUIElement {
        #if os(macOS)
        // Nur im Fenster suchen: Die simulierte Touch Bar hat Knöpfe mit gleicher Beschriftung.
        app.windows.buttons[beschriftung].firstMatch
        #else
        app.buttons[beschriftung].firstMatch
        #endif
    }

    func text(_ inhalt: String) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@ OR value == %@ OR title == %@", inhalt, inhalt, inhalt))
            .firstMatch
    }

    func foto(_ name: String, von andere: XCUIApplication? = nil) {
        #if os(macOS)
        let plattform = "mac"
        #else
        let plattform = UIDevice.current.userInterfaceIdiom == .pad ? "ipad" : "ios"
        #endif
        let anhang = XCTAttachment(screenshot: (andere ?? app).screenshot())
        anhang.name = "\(plattform)-\(name)"
        anhang.lifetime = .keepAlways
        add(anhang)
    }

    // MARK: Abläufe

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

extension XCUIElement {
    /// Klicken auf dem Mac, Tippen auf iPhone und iPad.
    func druecken() {
        #if os(macOS)
        click()
        #else
        tap()
        #endif
    }
}
