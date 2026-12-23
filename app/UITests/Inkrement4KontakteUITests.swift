import XCTest

/// Inkrement 4 «Kontakte» (UC-05 v1.0, freigegeben 2026-12-22, Q-INT-01-97; ADR-0011) an der echten App,
/// auf dem Mac, im iPhone- und im iPad-Simulator. Das Adressbuch ist im UI-Test-Modus (`-uitest`) eine Nachbildung mit
/// erfundenen Einträgen («Lea Muster», «Luca Beispiel», «Elektro Funke AG», «Nora Probst»); das echte Adressbuch
/// wird nie gelesen oder verändert.
@MainActor
final class Inkrement4KontakteUITests: UITestBasis {
    // MARK: Hauptszenario

    /// UC-05.1–7: in der einen Suche einen Eintrag des Adressbuchs finden und verlinken; *j1: kein Löschen bei verlinkten.
    func test_UC05_Hauptszenario_AusAdressbuchVerlinken() {
        vorhabenAnlegen("Kontakte Alpha")
        sucheOeffnen()
        XCTAssertTrue(element("kontakt.neuLokal").waitForExistence(timeout: 10), "Neu-Anlegen fehlt in der Suche (UC-05.4)")
        eingeben("kontakt.suche", "Lea" + ende)
        let treffer = element("treffer.adressbuch.Lea Muster")
        XCTAssertTrue(treffer.waitForExistence(timeout: 10), "Eintrag des Adressbuchs nicht gefunden (UC-05.4)")
        XCTAssertFalse(element("treffer.adressbuch.Luca Beispiel").exists, "Suche filtert nicht nach dem Stichwort (A-56)")
        foto("UC05-2-suche")
        treffer.druecken()
        let zeile = element("kontaktzeile.Lea Muster")
        XCTAssertTrue(sichtbar(zeile), "Verlinkter Kontakt fehlt im Vorhaben (UC-05.7)")
        XCTAssertTrue(element("herkunft.verlinkt").exists, "Kontakt ist nicht als verlinkt gekennzeichnet (FA-KON-09)")
        XCTAssertTrue(zeileZeigt("Lea Muster", "Adressbuch"), "Untertitel «Adressbuch» fehlt (A-50)")
        foto("UC05-7-verlinkt")

        // UC-05*j1: Das Menü bietet bei verlinkten kein Löschen, sondern den Hinweis.
        kontaktMenue("Lea Muster")
        XCTAssertFalse(menuePunkt("Kontakt löschen").exists, "Verlinkte dürfen sich nicht löschen lassen (A-60)")
        XCTAssertFalse(menuePunkt("Ins Adressbuch übernehmen").exists, "Übernehmen nur bei lokalen (A-50)")
        let hinweis = menuePunkt("Im Adressbuch löschen")
        XCTAssertTrue(hinweis.waitForExistence(timeout: 5), "Hinweis «Im Adressbuch löschen» fehlt (UC-05*j1)")
        hinweis.druecken()
        let ok = knopf("OK")
        XCTAssertTrue(ok.waitForExistence(timeout: 5), "Kein Hinweis zum Löschen im Adressbuch (UC-05*j1)")
        foto("UC05-j-hinweis")
        ok.druecken()
        XCTAssertTrue(zeile.waitForExistence(timeout: 5))
    }

    /// Kontaktliste je Gerät als Bildschirmfoto: verlinkt mit Rolle, lokal mit Person, lokal nur Firma.
    func test_UC05_Kontaktliste() {
        vorhabenAnlegen("Kontakte Liste")
        sucheOeffnen()
        eingeben("kontakt.suche", "Lea" + ende)
        let lea = element("treffer.adressbuch.Lea Muster")
        XCTAssertTrue(lea.waitForExistence(timeout: 10))
        lea.druecken()
        rolleAendern("Lea Muster", "Architektin")
        neuLokal(stichwort: "Sandra Vogel", rolle: "Verwaltung")
        neuLokal(stichwort: "", firma: "Schreinerei Holzwerk", rolle: "Anbieter")
        XCTAssertTrue(sichtbar(element("kontaktzeile.Schreinerei Holzwerk")))
        XCTAssertTrue(zeileZeigt("Lea Muster", "Architektin · Adressbuch"), "Rolle des verlinkten fehlt")
        XCTAssertTrue(zeileZeigt("Sandra Vogel", "Verwaltung · nur hier"), "Rolle des lokalen fehlt")
        foto("UC05-kontakte")
    }

    // MARK: Erweiterungen 5a, 5b

    /// UC-05*d1: ohne Rückfrage aus dem Vorhaben entfernen; UC-05.5a: derselbe Kontakt erscheint danach unter
    /// «In Zielgerade» und wird wieder zugeordnet (A-52, A-56).
    func test_UC05_5a_AusZielgerade_und_d_Entfernen() {
        vorhabenAnlegen("Kontakte Beta")
        neuLokal(stichwort: "Nina Keller", rolle: "Bauleitung")
        kontaktAktion("Nina Keller", "Aus Vorhaben entfernen")
        let zeile = element("kontaktzeile.Nina Keller")
        let weg = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: zeile)
        XCTAssertEqual(XCTWaiter().wait(for: [weg], timeout: 5), .completed, "Kontakt ist noch im Vorhaben (UC-05*d1)")

        sucheOeffnen()
        eingeben("kontakt.suche", "Nina" + ende)
        let treffer = element("treffer.zielgerade.Nina Keller")
        XCTAssertTrue(treffer.waitForExistence(timeout: 10), "Entfernter Kontakt fehlt unter «In Zielgerade» (A-52, UC-05.5a)")
        foto("UC05-5a-suche")
        treffer.druecken()
        XCTAssertTrue(sichtbar(zeile), "Kontakt ist nicht wieder zugeordnet (UC-05.5a1)")
        XCTAssertTrue(zeileZeigt("Nina Keller", "nur hier"), "Herkunft fehlt")
        XCTAssertFalse(zeileZeigt("Nina Keller", "Bauleitung", timeout: 1), "Neue Zuordnung sollte ohne Rolle sein (A-57)")
    }

    /// UC-05.5b: neuer Kontakt nur in Zielgerade, Eingabe der Suche vorausgefüllt.
    func test_UC05_5b_NeuNurInZielgerade() {
        vorhabenAnlegen("Kontakte Gamma")
        sucheOeffnen()
        eingeben("kontakt.suche", "Tom Gerber" + ende)
        let neu = element("kontakt.neuLokal")
        XCTAssertTrue(neu.waitForExistence(timeout: 10))
        XCTAssertTrue(text("«Tom Gerber» neu anlegen, nur in Zielgerade").exists, "Angebot zum Neu-Anlegen fehlt (UC-05.4)")
        neu.druecken()
        let vorname = app.textFields["kontakt.vorname"].firstMatch
        XCTAssertTrue(vorname.waitForExistence(timeout: 5), "Formular «Neuer Kontakt» fehlt (UC-05.5b1)")
        XCTAssertEqual(vorname.value as? String, "Tom", "Eingabe der Suche nicht vorausgefüllt (UC-05.5b1)")
        eingeben("kontakt.rolle", "Gärtner" + ende)
        foto("UC05-5b-formular")
        knopf("Sichern").druecken()
        XCTAssertTrue(sichtbar(element("kontaktzeile.Tom Gerber")), "Neuer Kontakt fehlt im Vorhaben (UC-05.5b3)")
        XCTAssertTrue(zeileZeigt("Tom Gerber", "Gärtner · nur hier"), "Kontakt ist nicht als «nur hier» gekennzeichnet (FA-KON-09)")
        XCTAssertFalse(element("herkunft.verlinkt").exists)
    }

    /// UC-05.5b2a: ohne Vorname und Firma wird nicht gespeichert; 5b2d: nur Firma genügt, mit Hinweis auf eine Kontaktperson.
    func test_UC05_5b2a_Pflicht_und_5b2d_NurFirma() {
        vorhabenAnlegen("Kontakte Delta")
        sucheOeffnen()
        let neu = element("kontakt.neuLokal")
        XCTAssertTrue(neu.waitForExistence(timeout: 10))
        neu.druecken()
        XCTAssertTrue(app.textFields["kontakt.vorname"].waitForExistence(timeout: 5))
        knopf("Sichern").druecken()
        XCTAssertTrue(element("kontakt.feldhinweis").waitForExistence(timeout: 5), "Keine Meldung ohne Name und Firma (UC-05.5b2a1)")
        foto("UC05-5b2a-pflicht")
        eingeben("kontakt.firma", "Gerüstbau Beispiel" + ende)
        XCTAssertTrue(element("kontakt.kontaktpersonHinweis").waitForExistence(timeout: 5), "Kein Hinweis auf Kontaktperson (UC-05.5b2d1)")
        foto("UC05-5b2d-nur-firma")
        knopf("Sichern").druecken()
        XCTAssertTrue(sichtbar(element("kontaktzeile.Gerüstbau Beispiel")), "Firma allein sollte genügen (Q-INT-01-93)")
    }

    /// UC-05.5b2c: mit dem Schalter «Gleich ins Adressbuch» angelegt, verlinkt ohne weitere Rückfrage (A-51).
    func test_UC05_5b2c_GleichInsAdressbuch() {
        vorhabenAnlegen("Kontakte Epsilon")
        sucheOeffnen()
        eingeben("kontakt.suche", "Mara Berger" + ende)
        let neu = element("kontakt.neuLokal")
        XCTAssertTrue(neu.waitForExistence(timeout: 10))
        neu.druecken()
        let schalter = element("kontakt.insAdressbuch")
        XCTAssertTrue(sichtbar(schalter), "Schalter «Gleich ins Adressbuch» fehlt (FA-KON-08)")
        XCTAssertEqual(schalterWert(schalter), "0", "Anfangswert sollte «aus» sein (FA-KON-08)")
        #if os(macOS)
        schalter.druecken()
        #else
        // Auf iOS schaltet nur der Schalter selbst am rechten Rand, nicht die Beschriftung.
        schalter.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        #endif
        XCTAssertEqual(schalterWert(schalter), "1", "Schalter lässt sich nicht einschalten")
        foto("UC05-5b2c-schalter")
        knopf("Sichern").druecken()
        XCTAssertTrue(sichtbar(element("kontaktzeile.Mara Berger")), "Kontakt fehlt im Vorhaben (UC-05.5b2c1)")
        XCTAssertTrue(element("herkunft.verlinkt").exists, "Kontakt ist nicht verlinkt (UC-05.5b2c1)")
        foto("UC05-5b2c-verlinkt")
    }

    // MARK: Erweiterungen *a, *c, *h, *i

    /// UC-05*a: lokalen Kontakt nach Rückfrage ins Adressbuch übernehmen (nicht umkehrbar, A-51).
    func test_UC05_a_InsAdressbuchUebernehmen() {
        vorhabenAnlegen("Kontakte Zeta")
        neuLokal(stichwort: "Ivo Brunner", rolle: "Maler")
        XCTAssertFalse(element("herkunft.verlinkt").exists)
        kontaktAktion("Ivo Brunner", "Ins Adressbuch übernehmen")
        let bestaetigen = knopf("Übernehmen")
        XCTAssertTrue(bestaetigen.waitForExistence(timeout: 5), "Keine Rückfrage vor dem Übernehmen (UC-05*a1)")
        foto("UC05-a-rueckfrage")
        bestaetigen.druecken()
        XCTAssertTrue(element("herkunft.verlinkt").waitForExistence(timeout: 10), "Kontakt ist nicht verlinkt (UC-05*a3)")
        XCTAssertTrue(zeileZeigt("Ivo Brunner", "Maler · Adressbuch"), "Rolle sollte bleiben (UC-05*a3)")
        foto("UC05-a-uebernommen")
    }

    /// UC-05*c: Rolle für dieses Vorhaben ändern.
    func test_UC05_c_RolleAendern() {
        vorhabenAnlegen("Kontakte Eta")
        neuLokal(stichwort: "Rita Frei", rolle: "Beraterin")
        rolleAendern("Rita Frei", "Projektleitung")
        XCTAssertTrue(zeileZeigt("Rita Frei", "Projektleitung · nur hier"), "Neue Rolle fehlt (UC-05*c2)")
        XCTAssertFalse(zeileZeigt("Rita Frei", "Beraterin", timeout: 1))
        foto("UC05-c-rolle")
    }

    /// UC-05*h: Antippen öffnet die Kontaktkarte; bei lokalen lassen sich die Angaben ergänzen (*h2, A-59).
    func test_UC05_h_KontaktkarteLokal() {
        vorhabenAnlegen("Kontakte Theta")
        neuLokal(stichwort: "Hanna", rolle: "Nachbarin")
        let zeile = element("kontaktzeile.Hanna")
        XCTAssertTrue(sichtbar(zeile))
        zeile.druecken()
        let bearbeiten = element("karte.bearbeiten")
        XCTAssertTrue(bearbeiten.waitForExistence(timeout: 5), "Kontaktkarte öffnet sich nicht (UC-05*h1)")
        XCTAssertTrue(text("Nur in Zielgerade").exists, "Herkunft fehlt auf der Karte")
        foto("UC05-h-karte")
        bearbeiten.druecken()
        eingeben("kontakt.nachname", "Weber" + ende)
        eingeben("kontakt.email", "hanna@example.com" + ende)
        knopf("Sichern").druecken()
        XCTAssertTrue(text("Hanna Weber").waitForExistence(timeout: 5), "Geänderter Name fehlt auf der Karte (UC-05*h2)")
        XCTAssertTrue(emailSichtbar("hanna@example.com"), "E-Mail fehlt auf der Karte (UC-05*h2)")
        foto("UC05-h-ergaenzt")
        knopf("karte.fertig").druecken()
        XCTAssertTrue(sichtbar(element("kontaktzeile.Hanna Weber")), "Zeile zeigt den neuen Namen nicht (A-57)")
    }

    /// UC-05*i: lokalen Kontakt nach Rückfrage endgültig löschen (A-60).
    func test_UC05_i_LokalLoeschen() {
        vorhabenAnlegen("Kontakte Iota")
        neuLokal(stichwort: "Otto Wegwerf", rolle: nil)
        kontaktAktion("Otto Wegwerf", "Kontakt löschen")
        let bestaetigen = knopf("Endgültig löschen")
        XCTAssertTrue(bestaetigen.waitForExistence(timeout: 5), "Keine Rückfrage vor dem Löschen (UC-05*i2)")
        foto("UC05-i-rueckfrage")
        bestaetigen.druecken()
        let zeile = element("kontaktzeile.Otto Wegwerf")
        let weg = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: zeile)
        XCTAssertEqual(XCTWaiter().wait(for: [weg], timeout: 5), .completed, "Kontakt ist noch da (UC-05*i3)")
        // Gelöscht, nicht nur entfernt: Die Suche findet ihn nicht mehr unter «In Zielgerade».
        sucheOeffnen()
        eingeben("kontakt.suche", "Otto" + ende)
        XCTAssertTrue(element("kontakt.neuLokal").waitForExistence(timeout: 10))
        XCTAssertFalse(element("treffer.zielgerade.Otto Wegwerf").waitForExistence(timeout: 2), "Gelöschter Kontakt ist noch bekannt (UC-05*i3)")
        knopf("Abbrechen").druecken()
    }

    // MARK: Hilfen

    /// Eingabe abschliessen: auf iPhone und iPad blendet die Eingabetaste die Tastatur aus, damit nichts verdeckt ist.
    /// Auf dem Mac nicht: Dort löst sie in Blättern «Sichern» aus.
    private var ende: String {
        #if os(macOS)
        ""
        #else
        "\n"
        #endif
    }

    /// Zeigt die Zeile des Kontakts diesen Text (Name, «Rolle · Herkunft»)? Die Texte einer Zeile bilden zusammen
    /// die Beschriftung des Knopfs; je nach Plattform sind sie auch einzeln sichtbar.
    private func zeileZeigt(_ name: String, _ teil: String, timeout: TimeInterval = 5) -> Bool {
        let zeile = element("kontaktzeile.\(name)")
        let erwartung = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label CONTAINS %@", teil), object: zeile)
        if XCTWaiter().wait(for: [erwartung], timeout: timeout) == .completed { return true }
        return zeile.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", teil, teil)).firstMatch.exists
    }

    private func element(_ kennung: String) -> XCUIElement {
        app.descendants(matching: .any)[kennung].firstMatch
    }

    private func vorhabenAnlegen(_ name: String) {
        neuesVorhabenOeffnen()
        eingeben("vorhaben.bezeichnung", name)
        knopf("Sichern").druecken()
        XCTAssertTrue(knopf("Aufgabe hinzufügen").waitForExistence(timeout: 5), "Vorhaben erscheint nicht")
    }

    /// Wartet auf das Element und blättert auf iPhone und iPad nach unten, bis es antippbar ist
    /// (der Abschnitt «Kontakte» steht am Ende des Vorhabens).
    private func sichtbar(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        #if os(macOS)
        return element.waitForExistence(timeout: timeout)
        #else
        if element.waitForExistence(timeout: timeout), element.isHittable { return true }
        for _ in 0..<6 {
            app.swipeUp()
            if element.waitForExistence(timeout: 1), element.isHittable { return true }
        }
        return element.exists
        #endif
    }

    private func sucheOeffnen() {
        let hinzufuegen = knopf("Kontakt hinzufügen")
        XCTAssertTrue(sichtbar(hinzufuegen), "Zeile «Kontakt hinzufügen» fehlt (UC-05.1)")
        hinzufuegen.druecken()
        XCTAssertTrue(app.textFields["kontakt.suche"].waitForExistence(timeout: 5), "Suche öffnet sich nicht (UC-05.2)")
    }

    /// UC-05.5b über die Suche, nur in Zielgerade.
    private func neuLokal(stichwort: String, firma: String? = nil, rolle: String?) {
        sucheOeffnen()
        if !stichwort.isEmpty { eingeben("kontakt.suche", stichwort + ende) }
        let neu = element("kontakt.neuLokal")
        XCTAssertTrue(neu.waitForExistence(timeout: 10))
        neu.druecken()
        XCTAssertTrue(app.textFields["kontakt.vorname"].waitForExistence(timeout: 5), "Formular «Neuer Kontakt» fehlt")
        if let firma { eingeben("kontakt.firma", firma) }
        if let rolle { eingeben("kontakt.rolle", rolle + ende) }
        knopf("Sichern").druecken()
        let name = stichwort.isEmpty ? (firma ?? "") : stichwort
        XCTAssertTrue(sichtbar(element("kontaktzeile.\(name)"), timeout: 10), "Neuer Kontakt «\(name)» fehlt im Vorhaben")
    }

    private func kontaktMenue(_ name: String) {
        let menue = element("kontaktaktionen.\(name)")
        XCTAssertTrue(sichtbar(menue), "Menü für \(name) fehlt")
        menue.druecken()
    }

    private func menuePunkt(_ eintrag: String) -> XCUIElement {
        #if os(macOS)
        app.menuItems[eintrag].firstMatch
        #else
        app.buttons[eintrag].firstMatch
        #endif
    }

    private func kontaktAktion(_ name: String, _ eintrag: String) {
        kontaktMenue(name)
        let punkt = menuePunkt(eintrag)
        XCTAssertTrue(punkt.waitForExistence(timeout: 5), "Menüeintrag «\(eintrag)» fehlt")
        punkt.druecken()
    }

    private func rolleAendern(_ name: String, _ rolle: String) {
        kontaktAktion(name, "Rolle ändern")
        let feld = app.textFields["kontakt.rolleNeu"].firstMatch
        XCTAssertTrue(feld.waitForExistence(timeout: 5), "Feld für die Rolle fehlt (UC-05*c1)")
        feld.druecken()
        #if os(macOS)
        feld.typeKey("a", modifierFlags: .command)
        feld.typeText(XCUIKeyboardKey.delete.rawValue)
        #else
        let bisher = (feld.value as? String) ?? ""
        feld.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: bisher.count + 2))
        #endif
        feld.typeText(rolle)
        knopf("Sichern").druecken()
        XCTAssertTrue(zeileZeigt(name, "\(rolle) · "), "Rolle «\(rolle)» fehlt (UC-05*c2)")
    }

    private func schalterWert(_ schalter: XCUIElement) -> String {
        switch schalter.value {
        case let zahl as NSNumber: zahl.stringValue
        case let text as String: text == "true" ? "1" : (text == "false" ? "0" : text)
        default: ""
        }
    }

    /// Auf iOS fasst die Zeile «E-Mail» Beschriftung und Link zu einem Element zusammen, deshalb dort «enthält».
    /// «enthält» über alle Elemente ist auf dem Mac zu langsam (Zeitüberschreitung der Abfrage); dort genügt der genaue Text.
    private func emailSichtbar(_ adresse: String) -> Bool {
        #if os(macOS)
        return text(adresse).waitForExistence(timeout: 5)
        #else
        let regel = NSPredicate(format: "label CONTAINS %@", adresse)
        let frist = Date().addingTimeInterval(5)
        repeat {
            for menge in [app.buttons, app.links, app.staticTexts, app.cells] {
                if menge.matching(regel).firstMatch.exists { return true }
            }
            Thread.sleep(forTimeInterval: 0.5)
        } while Date() < frist
        return false
        #endif
    }
}
