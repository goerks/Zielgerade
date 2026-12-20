import XCTest

/// Inkrement 3 «Bearbeiten und Bedienung» (freigegeben 2026-12-20, B-50; ADR-0009) an der echten App,
/// auf dem Mac, im iPhone- und im iPad-Simulator. Nur lokale Aufgaben; Erinnerungen prüft ErinnerungenUITests.
@MainActor
final class Inkrement3UITests: UITestBasis {
    /// UC-04.1–2 und 1a: abhaken und wieder öffnen.
    /// Wartezeit 15 s: Im langsameren iPad-Lauf 61f7672 reichten 5 s nicht (die App war dort unverändert).
    func test_UC04_AbhakenUndWiederOeffnen() {
        vorhabenMitAufgabe("Bedienung Abhaken", "Abhaken Eins")
        let kaestchen = app.descendants(matching: .any)["art.lokal"].firstMatch
        XCTAssertTrue(kaestchen.waitForExistence(timeout: 5))
        kaestchen.druecken()
        XCTAssertTrue(waitForLabel(kaestchen, "Wieder öffnen", timeout: 15), "Aufgabe ist nicht erledigt (UC-04.2)")
        XCTAssertTrue(text("1 von 1 Aufgaben erledigt").waitForExistence(timeout: 5), "Fortschritt fehlt (A-44)")
        foto("UC04-erledigt")
        kaestchen.druecken()
        XCTAssertTrue(waitForLabel(kaestchen, "Abhaken", timeout: 15), "Aufgabe ist nicht wieder offen (UC-04.1a)")
    }

    /// UC-13.3a: Bezeichnung direkt in der Zeile ändern.
    func test_UC13_UmbenennenInDerZeile() {
        vorhabenMitAufgabe("Bedienung Umbenennen", "Alter Name")
        aktion("Alter Name", "Umbenennen")
        let feld = app.textFields["zeile.bezeichnung"].firstMatch
        XCTAssertTrue(feld.waitForExistence(timeout: 5), "Kein Eingabefeld in der Zeile (UC-13.3a)")
        leeren(feld, laenge: "Alter Name".count)
        feld.typeText("Neuer Name\n")
        XCTAssertTrue(text("Neuer Name").waitForExistence(timeout: 5), "Neue Bezeichnung fehlt (UC-13.5)")
        XCTAssertFalse(text("Alter Name").exists)
        foto("UC13-umbenannt")
    }

    /// UC-13: Priorität direkt in der Zeile.
    func test_UC13_PrioritaetInDerZeile() {
        vorhabenMitAufgabe("Bedienung Priorität", "Wichtig")
        let menue = app.descendants(matching: .any)["prioritaet.Wichtig"].firstMatch
        XCTAssertTrue(menue.waitForExistence(timeout: 5))
        menue.druecken()
        #if os(macOS)
        let hoch = app.menuItems["hoch"].firstMatch
        #else
        let hoch = app.buttons["hoch"].firstMatch
        #endif
        XCTAssertTrue(hoch.waitForExistence(timeout: 5))
        hoch.druecken()
        XCTAssertTrue(text("Priorität hoch").waitForExistence(timeout: 5), "Prioritätszeichen «!!!» fehlt (A-32)")
        foto("UC13-prioritaet")
    }

    /// UC-14.2 und 2a: lokale Aufgabe ohne Rückfrage entfernen, dann rückgängig machen.
    func test_UC14_EntfernenUndRueckgaengig() {
        vorhabenMitAufgabe("Bedienung Entfernen", "Wegwerfen")
        // «Rückgängig» verschwindet nach wenigen Sekunden (A-42): sofort tippen, ohne Zwischenschritte
        // (im überlasteten Lauf c5a43d8 war der Hinweis nach Prüfung und Foto schon weg).
        aktion("Wegwerfen", "Entfernen")
        let rueckgaengig = knopf("rueckgaengig")
        XCTAssertTrue(rueckgaengig.waitForExistence(timeout: 5), "Kein «Rückgängig» (A-42)")
        rueckgaengig.druecken()
        let zeile = app.descendants(matching: .any)["aktionen.Wegwerfen"].firstMatch
        XCTAssertTrue(zeile.waitForExistence(timeout: 5), "Rückgängig stellt die Aufgabe nicht wieder her (UC-14.2a)")
        // Erneut entfernen, diesmal ohne Rückgängig: Die Aufgabe ist weg (UC-14.2).
        aktion("Wegwerfen", "Entfernen")
        let weg = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: zeile)
        XCTAssertEqual(XCTWaiter().wait(for: [weg], timeout: 5), .completed, "Aufgabe ist noch da (UC-14.2)")
        foto("UC14-entfernt")
    }

    /// UC-08.5a: Die Bezeichnung des Vorhabens wird schon während der Eingabe geprüft (mindestens 2 Zeichen).
    func test_UC08_BezeichnungPruefen() {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", "Bedienung Vorhaben")
        knopf("Sichern").druecken()
        let bearbeiten = knopf("vorhaben.bearbeiten")
        XCTAssertTrue(bearbeiten.waitForExistence(timeout: 5), "Knopf «Vorhaben bearbeiten» fehlt (UC-08.2)")
        bearbeiten.druecken()
        let feld = app.textFields["inspektor.vorhaben.bezeichnung"].firstMatch
        XCTAssertTrue(feld.waitForExistence(timeout: 5), "Inspektor zeigt das Vorhaben nicht (UC-08.3)")
        feld.druecken()
        leeren(feld, laenge: "Bedienung Vorhaben".count)
        feld.typeText("X")
        XCTAssertTrue(app.descendants(matching: .any)["feldhinweis"].waitForExistence(timeout: 5), "Keine Meldung bei zu kurzer Bezeichnung (UC-08.5a)")
        foto("UC08-5a-zu-kurz")
        feld.typeText("y Vorhaben")
        XCTAssertFalse(app.descendants(matching: .any)["feldhinweis"].waitForExistence(timeout: 2))
        foto("UC08-inspektor")
    }

    /// ADR-0009: Gerüst je Gerät (Seitenleiste und Inspektor auf iPad und Mac, Stapel auf dem iPhone), als Bildschirmfoto.
    func test_ADR0009_Geruest() {
        vorhabenMitAufgabe("Bedienung Gerüst", "Erste Aufgabe")
        knopf("Aufgabe hinzufügen").druecken()
        eingeben("aufgabe.bezeichnung", "Zweite Aufgabe")
        knopf("Sichern").druecken()
        XCTAssertTrue(text("Zweite Aufgabe").waitForExistence(timeout: 5))
        let info = app.descendants(matching: .any)["info.Erste Aufgabe"].firstMatch
        XCTAssertTrue(info.waitForExistence(timeout: 5))
        info.druecken()
        XCTAssertTrue(app.textFields["inspektor.aufgabe.bezeichnung"].waitForExistence(timeout: 5), "Inspektor zeigt die Aufgabe nicht (UC-13.2)")
        foto("ADR0009-geruest")
        #if os(macOS)
        // Gewählte Zeile in der aktiven Seitenleiste (farbige Auswahl): Markierungen müssen lesbar bleiben.
        let zeile = app.descendants(matching: .any)["vorhaben.Bedienung Gerüst"].firstMatch
        if zeile.waitForExistence(timeout: 5) {
            zeile.click()
            foto("ADR0009-seitenleiste-gewaehlt")
        }
        #endif
    }

    // MARK: Hilfen

    private func waitForLabel(_ element: XCUIElement, _ label: String, timeout: TimeInterval = 5) -> Bool {
        let erwartung = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", label), object: element)
        return XCTWaiter().wait(for: [erwartung], timeout: timeout) == .completed
    }

    private func leeren(_ feld: XCUIElement, laenge: Int) {
        #if os(macOS)
        feld.typeKey("a", modifierFlags: .command)
        feld.typeText(XCUIKeyboardKey.delete.rawValue)
        #else
        feld.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: laenge + 2))
        #endif
    }
}
