import XCTest

/// UC-16 «Datenstand zwischen Geräten abgleichen» v1.0: die Ansicht «Abgleich» in der echten App.
/// Die App startet mit `-uitest` und gleicht dabei nie ab; die Ordnerwahl des Systems lässt sich nicht fernsteuern.
/// Das Zusammenführen selbst prüfen die Tests im Kern (UC16AbgleichTests).
@MainActor
final class AbgleichUITests: UITestBasis {
    /// UC-16.1–2: ohne gewählten Ordner bietet das System die Ordnerwahl und den Namen des Geräts an (FA-ABG-01, A-55).
    func test_UC16_AbgleichOhneOrdner() {
        let symbol = knopf("abgleich")
        XCTAssertTrue(symbol.waitForExistence(timeout: 10), "Knopf «Abgleich» fehlt")
        symbol.druecken()
        XCTAssertTrue(app.buttons["abgleich.ordnerWaehlen"].firstMatch.waitForExistence(timeout: 5), "Ordnerwahl fehlt (UC-16.2)")
        XCTAssertTrue(app.textFields["abgleich.geraetename"].firstMatch.exists, "Name des Geräts fehlt (UC-16.2)")
        foto("UC16-1-ohne-ordner")
        knopf("abgleich.fertig").druecken()
        XCTAssertTrue(knopf("neuesVorhaben").waitForExistence(timeout: 5), "Ansicht schliesst nicht")
    }
}
