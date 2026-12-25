import XCTest

/// Inkrement 5 «Logbuch» (UC-17 v1.0 und UC-05 v1.1, freigegeben 2026-12-24, Q-INT-01-110) an der echten App,
/// auf dem Mac, im iPhone- und im iPad-Simulator. Alle Namen sind erfunden; das Adressbuch ist eine Nachbildung.
@MainActor
final class Inkrement5LogbuchUITests: UITestBasis {
    // MARK: Hauptszenario

    /// UC-17.1–8: Eintrag mit Titel erfassen, Bestehendes verknüpfen (5a, FA-LOG-04) und eine neue Aufgabe anlegen
    /// (FA-LOG-05); der Eintrag steht im Logbuch (FA-LOG-01, FA-LOG-06). UC-17*c1: Die Marke bei der Aufgabe führt
    /// zum Eintrag zurück (FA-LOG-07).
    func test_UC17_Hauptszenario() {
        vorhabenMitAufgabe("Logbuch Alpha", "Raum ausmessen")
        formularOeffnen()
        eingeben("logbuch.titel", "Rückruf Elektriker" + ende)

        let neueAufgabe = knopf("Neue Aufgabe")
        XCTAssertTrue(sichtbar(neueAufgabe), "«Neue Aufgabe» fehlt im Formular (UC-17.5)")
        neueAufgabe.druecken()
        eingeben("eckpunkt.bezeichnung", "Offerte prüfen")
        XCTAssertTrue(element("eckpunkt.ziel").waitForExistence(timeout: 5), "Wahl, wo die Aufgabe landet, fehlt (FA-LOG-05, A-74)")
        foto("UC17-5-neueaufgabe")
        knopf("eckpunkt.bestaetigen").druecken()
        XCTAssertTrue(sichtbar(element("logbuch.neu.Offerte prüfen")), "Neue Aufgabe steht nicht im Formular (UC-17.5)")

        let bestehendes = knopf("Bestehendes verknüpfen")
        XCTAssertTrue(sichtbar(bestehendes), "«Bestehendes verknüpfen» fehlt (UC-17.5a)")
        bestehendes.druecken()
        let wahl = element("verknuepfen.Raum ausmessen")
        XCTAssertTrue(wahl.waitForExistence(timeout: 5), "Bestehende Aufgabe fehlt in der Auswahl (UC-17.5a1)")
        wahl.druecken()
        XCTAssertTrue(sichtbar(element("logbuch.verknuepft.Raum ausmessen")), "Verknüpfung steht nicht im Formular (UC-17.5a2)")
        foto("UC17-2-formular")
        knopf("Sichern").druecken()

        let zeile = element("logbuchzeile.Rückruf Elektriker")
        XCTAssertTrue(sichtbar(zeile, timeout: 10), "Eintrag fehlt im Logbuch (UC-17.8, FA-LOG-06)")
        foto("UC17-8-logbuch")
        zeile.druecken()
        XCTAssertTrue(element("eintrag.titel").waitForExistence(timeout: 5), "Eintrag öffnet sich nicht")
        XCTAssertTrue(sichtbar(element("eintrag.eckpunkt.Offerte prüfen")), "Entstandene Aufgabe ist nicht verknüpft (UC-17.7, FA-LOG-05)")
        XCTAssertTrue(sichtbar(element("eintrag.eckpunkt.Raum ausmessen")), "Bestehende Aufgabe ist nicht verknüpft (FA-LOG-04)")
        foto("UC17-eintrag")
        knopf("eintrag.fertig").druecken()

        // UC-17*c1: von der Aufgabe zurück zum Eintrag.
        let marke = element("logbuchmarke.Offerte prüfen")
        nachOben(zu: marke)
        XCTAssertTrue(sichtbar(marke), "Aufgabe aus dem Logbuch fehlt bei den Aufgaben oder trägt keine Marke (FA-LOG-05, FA-LOG-07)")
        foto("UC17-c-marke")
        marke.druecken()
        XCTAssertTrue(element("eintrag.titel").waitForExistence(timeout: 5), "Die Marke führt nicht zum Eintrag (UC-17*c1)")
        knopf("eintrag.fertig").druecken()
    }

    // MARK: Erweiterungen

    /// UC-17.3a: ohne Titel wird nicht gespeichert (A-71); *g: Abbrechen ohne Rückfrage, nichts entsteht (Q-INT-01-66).
    func test_UC17_3a_TitelPflicht_und_g_Abbrechen() {
        vorhabenAnlegen("Logbuch Beta")
        formularOeffnen()
        knopf("Sichern").druecken()
        XCTAssertTrue(element("logbuch.titelFehlt").waitForExistence(timeout: 5), "Hinweis beim Titel fehlt (UC-17.3a1)")
        foto("UC17-3a-titelfehlt")
        knopf("Abbrechen").druecken()
        XCTAssertTrue(sichtbar(knopf("Logbuch-Eintrag hinzufügen")), "Abbrechen führt nicht zum Vorhaben zurück (UC-17*g1)")
        let zeilen = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "logbuchzeile."))
        XCTAssertEqual(zeilen.count, 0, "Ohne Titel darf kein Eintrag entstehen (UC-17.3a)")
    }

    /// UC-17.7a, 7b: Die App schlägt einen im Text genannten Kontakt und eine Aufgabe vor (FA-LOG-09, FA-LOG-10, A-77);
    /// annehmen verlinkt bzw. legt nach der Rückfrage an (7a2, 7b2).
    func test_UC17_7a_7b_Vorschlaege() {
        vorhabenAnlegen("Logbuch Gamma")
        neuLokal("Nora Probst")
        formularOeffnen()
        eingeben("logbuch.titel", "Farbkonzept" + ende)
        let beschreibung = element("logbuch.beschreibung")
        XCTAssertTrue(sichtbar(beschreibung), "Feld «Beschreibung» fehlt (FA-LOG-01)")
        beschreibung.druecken()
        beschreibung.typeText("Nora Probst hat angerufen. Ich muss die Pläne schicken.")
        knopf("Sichern").druecken()

        let zeile = element("logbuchzeile.Farbkonzept")
        XCTAssertTrue(sichtbar(zeile, timeout: 10), "Eintrag fehlt im Logbuch")
        zeile.druecken()
        let verlinken = element("vorschlag.annehmen.kontakt.Nora Probst")
        XCTAssertTrue(sichtbar(verlinken), "Vorschlag für den genannten Kontakt fehlt (UC-17.7a1, FA-LOG-09)")
        let anlegen = element("vorschlag.annehmen.aufgabe.Die Pläne schicken")
        XCTAssertTrue(sichtbar(anlegen), "Vorschlag für die Aufgabe fehlt (UC-17.7b1, FA-LOG-10)")
        XCTAssertFalse(element("eintrag.beteiligt.Nora Probst").exists, "Kontakt darf nicht von selbst verlinkt werden (UC-17, Minimalgarantie)")
        foto("UC17-7a-vorschlaege")

        verlinken.druecken()
        XCTAssertTrue(sichtbar(element("eintrag.beteiligt.Nora Probst")), "Angenommener Kontakt ist nicht beteiligt (UC-17.7a2)")
        XCTAssertTrue(sichtbar(anlegen))
        anlegen.druecken()
        let bezeichnung = app.textFields["eckpunkt.bezeichnung"].firstMatch
        XCTAssertTrue(bezeichnung.waitForExistence(timeout: 5), "Rückfrage vor dem Anlegen fehlt (UC-17.7b2)")
        XCTAssertEqual(bezeichnung.value as? String, "Die Pläne schicken", "Bezeichnung ist nicht vorbelegt (UC-17.7b2)")
        foto("UC17-7b-rueckfrage")
        knopf("eckpunkt.bestaetigen").druecken()
        XCTAssertTrue(sichtbar(element("eintrag.eckpunkt.Die Pläne schicken"), timeout: 10), "Aufgabe aus dem Vorschlag ist nicht verknüpft (UC-17.7b2)")
        XCTAssertFalse(element("vorschlag.annehmen.aufgabe.Die Pläne schicken").exists, "Angenommener Vorschlag erscheint weiter (A-77)")
        knopf("eintrag.fertig").druecken()
    }

    /// UC-17*a: Eintrag ändern, dabei eine Aufgabe anlegen; *b: Eintrag nach Rückfrage löschen (FA-LOG-08, A-76).
    func test_UC17_a_Aendern_und_b_Loeschen() {
        vorhabenAnlegen("Logbuch Delta")
        eintragAnlegen("Besprechung")
        element("logbuchzeile.Besprechung").druecken()
        let bearbeiten = knopf("eintrag.bearbeiten")
        XCTAssertTrue(sichtbar(bearbeiten), "«Eintrag bearbeiten» fehlt (UC-17*a)")
        bearbeiten.druecken()
        XCTAssertTrue(app.textFields["logbuch.titel"].waitForExistence(timeout: 5), "Formular zum Ändern fehlt (UC-17*a1)")
        let neueAufgabe = knopf("Neue Aufgabe")
        XCTAssertTrue(sichtbar(neueAufgabe))
        neueAufgabe.druecken()
        eingeben("eckpunkt.bezeichnung", "Protokoll schreiben")
        knopf("eckpunkt.bestaetigen").druecken()
        XCTAssertTrue(sichtbar(element("logbuch.neu.Protokoll schreiben")))
        knopf("Sichern").druecken()
        XCTAssertTrue(sichtbar(element("eintrag.eckpunkt.Protokoll schreiben"), timeout: 10), "Geänderter Eintrag zeigt die neue Aufgabe nicht (UC-17*a3)")

        let loeschen = knopf("eintrag.loeschen")
        XCTAssertTrue(sichtbar(loeschen), "«Eintrag löschen» fehlt (UC-17*b)")
        loeschen.druecken()
        let bestaetigen = knopf("Endgültig löschen")
        XCTAssertTrue(bestaetigen.waitForExistence(timeout: 5), "Keine Rückfrage vor dem Löschen (UC-17*b1)")
        foto("UC17-b-rueckfrage")
        bestaetigen.druecken()
        let zeile = element("logbuchzeile.Besprechung")
        let weg = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: zeile)
        XCTAssertEqual(XCTWaiter().wait(for: [weg], timeout: 5), .completed, "Eintrag ist noch da (UC-17*b2)")
        // Die entstandene Aufgabe bleibt (A-76).
        nachOben(zu: text("Protokoll schreiben"))
        XCTAssertTrue(text("Protokoll schreiben").waitForExistence(timeout: 5), "Aufgabe aus dem gelöschten Eintrag fehlt (UC-17*b2, A-76)")
    }

    /// UC-17.4: beteiligte Person wählen (FA-LOG-03). UC-05*i2a: Ein am Logbuch beteiligter lokaler Kontakt lässt sich erst
    /// nach ausdrücklicher Bestätigung löschen (FA-KON-16, Q-INT-01-108, A-79); UC-17*f: Im Eintrag bleibt der Name als Text.
    func test_UC05_i2a_NochVerwendet() {
        vorhabenAnlegen("Logbuch Epsilon")
        neuLokal("Otto Wegwerf")
        formularOeffnen()
        eingeben("logbuch.titel", "Abmachung" + ende)
        let person = knopf("Person hinzufügen")
        XCTAssertTrue(sichtbar(person), "«Person hinzufügen» fehlt (UC-17.4)")
        person.druecken()
        let treffer = element("person.Otto Wegwerf")
        XCTAssertTrue(treffer.waitForExistence(timeout: 10), "Kontakt des Vorhabens fehlt in der Auswahl (UC-17.4, FA-LOG-03)")
        foto("UC17-4-person")
        treffer.druecken()
        XCTAssertTrue(sichtbar(element("logbuch.beteiligt.Otto Wegwerf")), "Beteiligte Person steht nicht im Formular (UC-17.4)")
        knopf("Sichern").druecken()
        XCTAssertTrue(sichtbar(element("logbuchzeile.Abmachung"), timeout: 10), "Eintrag fehlt im Logbuch")

        let menue = element("kontaktaktionen.Otto Wegwerf")
        nachOben(zu: menue)
        XCTAssertTrue(sichtbar(menue), "Menü des Kontakts fehlt")
        menue.druecken()
        let punkt = menuePunkt("Kontakt löschen")
        XCTAssertTrue(punkt.waitForExistence(timeout: 5), "Menüeintrag «Kontakt löschen» fehlt")
        punkt.druecken()
        XCTAssertTrue(element("kontakt.nochVerwendet").waitForExistence(timeout: 5), "Hinweis «noch verwendet» fehlt (UC-05*i2a1)")
        XCTAssertFalse(knopf("Endgültig löschen").exists, "Die einfache Rückfrage genügt hier nicht (FA-KON-16)")
        let loeschen = knopf("kontakt.ueberallLoeschen")
        XCTAssertTrue(sichtbar(loeschen), "Knopf «Überall löschen» fehlt")
        XCTAssertFalse(loeschen.isEnabled, "Löschen muss ohne ausdrückliche Bestätigung gesperrt sein (UC-05*i2a2)")
        foto("UC05-i2a-nochverwendet")
        let schalter = element("kontakt.trotzdem")
        XCTAssertTrue(sichtbar(schalter), "Ausdrückliche Bestätigung fehlt (UC-05*i2a2)")
        #if os(macOS)
        schalter.druecken()
        #else
        // Auf iOS schaltet nur der Schalter selbst am rechten Rand, nicht die Beschriftung.
        schalter.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        #endif
        let frei = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isEnabled == true"), object: loeschen)
        XCTAssertEqual(XCTWaiter().wait(for: [frei], timeout: 5), .completed, "Nach der Bestätigung muss Löschen möglich sein (UC-05*i2a2)")
        loeschen.druecken()
        let kontaktzeile = element("kontaktzeile.Otto Wegwerf")
        let weg = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: kontaktzeile)
        XCTAssertEqual(XCTWaiter().wait(for: [weg], timeout: 5), .completed, "Kontakt ist noch da (UC-05*i2a3)")

        let zeile = element("logbuchzeile.Abmachung")
        XCTAssertTrue(sichtbar(zeile), "Der Eintrag muss bleiben (UC-17*f1)")
        zeile.druecken()
        XCTAssertTrue(sichtbar(element("eintrag.ehemals.Otto Wegwerf")), "Der Name des gelöschten Kontakts fehlt im Eintrag (UC-17*f1, A-79)")
        foto("UC17-f-kontaktgeloescht")
        knopf("eintrag.fertig").druecken()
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
    /// (der Abschnitt «Logbuch» steht am Ende des Vorhabens).
    private func sichtbar(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        #if os(macOS)
        // Auf dem Mac blättert ein Klick nicht von selbst, und «isHittable» meldet auch Elemente unterhalb des sichtbaren
        // Teils eines Blatts als erreichbar: Der Klick träfe dann, was dort gerade liegt (CI-Läufe f5f4758, e39c9bc).
        // Deshalb im Blatt blättern, bis das Element innerhalb des Blatts liegt (über der Leiste mit «Sichern»).
        guard element.waitForExistence(timeout: timeout) else { return false }
        let blatt = app.sheets.firstMatch
        guard blatt.exists else { return true }
        let flaeche = blatt.scrollViews.firstMatch.exists ? blatt.scrollViews.firstMatch : blatt
        var schritt: CGFloat = -200
        for _ in 0..<14 {
            let ort = element.frame, rahmen = blatt.frame
            let darunter = ort.maxY > rahmen.maxY - 70, darueber = ort.minY < rahmen.minY + 50
            if !darunter && !darueber { break }
            flaeche.scroll(byDeltaX: 0, deltaY: darunter ? schritt : -schritt)
            let neu = element.frame.minY
            // Kein Fortschritt in die gewünschte Richtung: Vorzeichen des Blätterns umkehren.
            if darunter ? neu >= ort.minY : neu <= ort.minY { schritt = -schritt }
        }
        return element.exists
        #else
        if element.waitForExistence(timeout: timeout), element.isHittable { return true }
        for _ in 0..<6 {
            app.swipeUp()
            if element.waitForExistence(timeout: 1), element.isHittable { return true }
        }
        return element.exists
        #endif
    }

    /// Zurück nach oben im Vorhaben, bis das Element antippbar ist (Aufgaben und Kontakte stehen über dem Logbuch).
    /// Nur blättern, wenn nötig: Auf dem iPad ist meist alles sichtbar, und ein Wischen am Anfang der Liste liess die App
    /// dort nicht zur Ruhe kommen (je 60 s Wartezeit, CI-Läufe e39c9bc und c7a44ef).
    private func nachOben(zu element: XCUIElement) {
        #if !os(macOS)
        for _ in 0..<3 {
            if element.waitForExistence(timeout: 1), element.isHittable { return }
            app.swipeDown()
        }
        #endif
    }

    private func formularOeffnen() {
        let hinzufuegen = knopf("Logbuch-Eintrag hinzufügen")
        XCTAssertTrue(sichtbar(hinzufuegen), "Zeile «Logbuch-Eintrag hinzufügen» fehlt (UC-17.1)")
        hinzufuegen.druecken()
        XCTAssertTrue(app.textFields["logbuch.titel"].waitForExistence(timeout: 5), "Formular öffnet sich nicht (UC-17.2)")
    }

    private func eintragAnlegen(_ titel: String) {
        formularOeffnen()
        eingeben("logbuch.titel", titel + ende)
        knopf("Sichern").druecken()
        XCTAssertTrue(sichtbar(element("logbuchzeile.\(titel)"), timeout: 10), "Eintrag «\(titel)» fehlt im Logbuch")
    }

    /// UC-05.5b über die Suche, nur in Zielgerade.
    private func neuLokal(_ name: String) {
        let hinzufuegen = knopf("Kontakt hinzufügen")
        XCTAssertTrue(sichtbar(hinzufuegen), "Zeile «Kontakt hinzufügen» fehlt")
        hinzufuegen.druecken()
        eingeben("kontakt.suche", name + ende)
        let neu = element("kontakt.neuLokal")
        XCTAssertTrue(neu.waitForExistence(timeout: 10))
        neu.druecken()
        XCTAssertTrue(app.textFields["kontakt.vorname"].waitForExistence(timeout: 5), "Formular «Neuer Kontakt» fehlt")
        knopf("Sichern").druecken()
        XCTAssertTrue(sichtbar(element("kontaktzeile.\(name)"), timeout: 10), "Neuer Kontakt «\(name)» fehlt im Vorhaben")
    }

    private func menuePunkt(_ eintrag: String) -> XCUIElement {
        #if os(macOS)
        app.menuItems[eintrag].firstMatch
        #else
        app.buttons[eintrag].firstMatch
        #endif
    }
}
