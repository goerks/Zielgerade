import Foundation
import Testing
@testable import ZielgeradeKern

/// Tests zu Inkrement 3 (freigegeben 2026-12-20, B-50): UC-01 v1.2, UC-04, UC-08, UC-12 v1.1, UC-13, UC-14.
/// Apple Erinnerungen ist nachgebildet; die echte Anbindung prüfen die UI-Tests in der CI.
@MainActor
@Suite("Inkrement 3 Bearbeiten")
struct Inkrement3BearbeitenTests {
    @MainActor
    struct Umgebung {
        let bestand: Bestand
        let erinnerungen: NachgebildeteErinnerungen
        let vorhaben: Vorhaben.ID

        func vorhabenJetzt() throws -> Vorhaben { try #require(bestand.vorhaben(vorhaben)) }
        func aufgabe(_ id: Aufgabe.ID) throws -> Aufgabe { try #require(vorhabenJetzt().aufgaben.first { $0.id == id }) }
    }

    func umgebung(zugriff: Bool = true) throws -> Umgebung {
        let erinnerungen = NachgebildeteErinnerungen(zugriff: zugriff)
        let bestand = Bestand(speicher: ArbeitsspeicherSpeicher(), erinnerungen: erinnerungen)
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Testvorhaben Renovation"
        return Umgebung(bestand: bestand, erinnerungen: erinnerungen, vorhaben: try bestand.anlegen(entwurf).id)
    }

    func lokal(_ u: Umgebung, _ titel: String = "Offerten vergleichen") throws -> Aufgabe {
        try u.bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: titel, faelligkeitsdatum: Kalendertag(jahr: 2027, monat: 2, tag: 1)), zu: u.vorhaben)
    }

    func erinnerung(_ u: Umgebung, _ titel: String = "Gesuch einreichen") async throws -> Aufgabe {
        try await u.bestand.alsErinnerungHinzufuegen(AufgabeEntwurf(bezeichnung: titel, prioritaet: .mittel), zu: u.vorhaben)
    }

    // MARK: UC-01 v1.2 und UC-08: Regel für die Bezeichnung

    @Test("FA-VOR-18: Bezeichnung nicht leer, mindestens 2 Zeichen, eindeutig ohne Gross-/Kleinschreibung und Randleerzeichen (A-38)")
    func bezeichnungsregel() throws {
        let u = try umgebung()
        #expect(u.bestand.bezeichnungPruefen("  ", fuer: nil) == .bezeichnungFehlt)
        #expect(u.bestand.bezeichnungPruefen(" X ", fuer: nil) == .bezeichnungZuKurz)
        #expect(u.bestand.bezeichnungPruefen("Xy", fuer: nil) == nil)
        #expect(u.bestand.bezeichnungPruefen(" testvorhaben RENOVATION ", fuer: nil) == .bezeichnungVergeben("Testvorhaben Renovation"))
        #expect(u.bestand.bezeichnungPruefen("Testvorhaben Renovation", fuer: u.vorhaben) == nil, "UC-08: die eigene Bezeichnung ist erlaubt")
    }

    @Test("UC-01.5a v1.2: beim Aufsetzen entsteht kein Vorhaben mit vergebener oder zu kurzer Bezeichnung (A-39)")
    func aufsetzenMitRegel() throws {
        let u = try umgebung()
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "TESTVORHABEN renovation"
        #expect(throws: Erfassungsfehler.bezeichnungVergeben("Testvorhaben Renovation")) { try u.bestand.anlegen(entwurf) }
        entwurf.bezeichnung = "A"
        #expect(throws: Erfassungsfehler.bezeichnungZuKurz) { try u.bestand.anlegen(entwurf) }
        #expect(u.bestand.vorhaben.count == 1)
        entwurf.bezeichnung = "Reise"
        entwurf.beschreibung = "  Zwei Wochen  "
        #expect(try u.bestand.anlegen(entwurf).beschreibung == "Zwei Wochen", "FA-VOR-17: Beschreibung beim Aufsetzen")
    }

    // MARK: UC-08 Vorhaben bearbeiten

    @Test("UC-08.7: Bezeichnung, Ziel, Beschreibung und Daten ändern; Aufgaben bleiben (FA-VOR-14, FA-VOR-17)")
    func vorhabenBearbeiten() throws {
        let u = try umgebung()
        _ = try lokal(u)
        var angaben = VorhabenAngaben(try u.vorhabenJetzt())
        angaben.bezeichnung = "  Renovation  "
        angaben.ziel = "Kosten unter 20 000 Franken"
        angaben.beschreibung = "12 Quadratmeter"
        angaben.kritikalitaet = .mittel
        angaben.startdatum = Kalendertag(jahr: 2026, monat: 10, tag: 1)
        try u.bestand.bearbeiten(u.vorhaben, angaben)
        let v = try u.vorhabenJetzt()
        #expect(v.bezeichnung == "Renovation" && v.ziel == "Kosten unter 20 000 Franken" && v.beschreibung == "12 Quadratmeter")
        #expect(v.kritikalitaet == .mittel && v.aufgaben.count == 1)
        angaben = VorhabenAngaben(v)
        angaben.ziel = " "
        try u.bestand.bearbeiten(u.vorhaben, angaben)
        #expect(try u.vorhabenJetzt().zielOffen, "leeres Ziel = «Ziel noch offen» (A-08)")
    }

    @Test("UC-08.5a/5b: ungültige Bezeichnung wird nicht gespeichert")
    func vorhabenBearbeitenUngueltig() throws {
        let u = try umgebung()
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Reise in die Berge"
        try u.bestand.anlegen(entwurf)
        var angaben = VorhabenAngaben(try u.vorhabenJetzt())
        angaben.bezeichnung = "reise in die berge"
        #expect(throws: Erfassungsfehler.bezeichnungVergeben("Reise in die Berge")) { try u.bestand.bearbeiten(u.vorhaben, angaben) }
        angaben.bezeichnung = "F"
        #expect(throws: Erfassungsfehler.bezeichnungZuKurz) { try u.bestand.bearbeiten(u.vorhaben, angaben) }
        #expect(try u.vorhabenJetzt().bezeichnung == "Testvorhaben Renovation")
    }

    @Test("UC-08.4c: geplantes Vorhaben starten heisst Startdatum heute (FA-VOR-16, A-31)")
    func vorhabenStarten() throws {
        let u = try umgebung()
        let heute = Kalendertag(jahr: 2026, monat: 12, tag: 20)
        #expect(try u.vorhabenJetzt().stand(heute: heute) == .geplant)
        var angaben = VorhabenAngaben(try u.vorhabenJetzt())
        angaben.startdatum = heute
        try u.bestand.bearbeiten(u.vorhaben, angaben)
        #expect(try u.vorhabenJetzt().stand(heute: heute) == .laufend)
    }

    @Test("UC-08.7a: beim Umbenennen wird die Liste in Erinnerungen mit umbenannt (A-45)")
    func listeUmbenennen() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        var angaben = VorhabenAngaben(try u.vorhabenJetzt())
        angaben.bezeichnung = "Renovation Dach"
        #expect(try u.bestand.bearbeiten(u.vorhaben, angaben) == nil)
        let liste = try #require(try u.vorhabenJetzt().erinnerungsliste)
        #expect(u.erinnerungen.listen[liste] == "Renovation Dach")
        #expect(try u.aufgabe(aufgabe.id).verknuepfung?.listenName == "Renovation Dach")
    }

    @Test("UC-08.7a1: gelingt das Umbenennen der Liste nicht, sind die Angaben trotzdem gespeichert")
    func listeUmbenennenScheitert() async throws {
        let u = try umgebung()
        _ = try await erinnerung(u)
        u.erinnerungen.zugriff = false
        var angaben = VorhabenAngaben(try u.vorhabenJetzt())
        angaben.bezeichnung = "Renovation Dach"
        let hinweis = try u.bestand.bearbeiten(u.vorhaben, angaben)
        #expect(hinweis != nil)
        #expect(try u.vorhabenJetzt().bezeichnung == "Renovation Dach")
    }

    // MARK: UC-13 Aufgabe bearbeiten

    @Test("UC-13.5: lokale Aufgabe bearbeiten, am selben Platz (FA-AUF-12)")
    func lokalBearbeiten() throws {
        let u = try umgebung()
        let erste = try lokal(u, "Erste")
        _ = try lokal(u, "Zweite")
        var angaben = AufgabeAngaben(erste)
        angaben.bezeichnung = " Offerten vergleichen "
        angaben.beschreibung = "Drei Angebote"
        angaben.faelligkeitsdatum = Kalendertag(jahr: 2027, monat: 3, tag: 1)
        angaben.prioritaet = .hoch
        try u.bestand.bearbeiten(aufgabe: erste.id, angaben)
        let v = try u.vorhabenJetzt()
        #expect(v.aufgaben[0].id == erste.id && v.aufgaben[0].bezeichnung == "Offerten vergleichen")
        #expect(v.aufgaben[0].beschreibung == "Drei Angebote" && v.aufgaben[0].prioritaet == .hoch && !v.aufgaben[0].istErinnerung)
    }

    @Test("UC-13.5a: leere Bezeichnung wird nicht gespeichert")
    func lokalBearbeitenLeer() throws {
        let u = try umgebung()
        let aufgabe = try lokal(u)
        var angaben = AufgabeAngaben(aufgabe)
        angaben.bezeichnung = "  "
        #expect(throws: Erfassungsfehler.bezeichnungFehlt) { try u.bestand.bearbeiten(aufgabe: aufgabe.id, angaben) }
        #expect(try u.aufgabe(aufgabe.id).bezeichnung == "Offerten vergleichen")
    }

    @Test("UC-13.5b1: Änderung einer Erinnerung kommt in Apple Erinnerungen an (FA-AUF-05, A-37)")
    func erinnerungBearbeiten() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        var angaben = AufgabeAngaben(aufgabe)
        angaben.bezeichnung = "Gesuch einreichen bis Ende Monat"
        angaben.prioritaet = .hoch
        try u.bestand.bearbeiten(aufgabe: aufgabe.id, angaben)
        let daten = try #require(u.erinnerungen.erinnerungen.first?.daten)
        #expect(daten.titel == "Gesuch einreichen bis Ende Monat" && daten.prioritaet == .hoch)
        #expect(try u.aufgabe(aufgabe.id).bezeichnung == "Gesuch einreichen bis Ende Monat")
    }

    @Test("UC-13.5b2, NFA-DAT-04: scheitert das Speichern in Erinnerungen, bleibt die Aufgabe unverändert")
    func erinnerungBearbeitenScheitert() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        u.erinnerungen.speichernScheitert = true
        var angaben = AufgabeAngaben(aufgabe)
        angaben.bezeichnung = "Neu"
        #expect(throws: Erinnerungsfehler.self) { try u.bestand.bearbeiten(aufgabe: aufgabe.id, angaben) }
        #expect(try u.aufgabe(aufgabe.id).bezeichnung == "Gesuch einreichen")
        #expect(u.erinnerungen.erinnerungen.first?.daten.titel == "Gesuch einreichen")
    }

    @Test("UC-13.5b2 → UC-12*b: Erinnerung nicht mehr vorhanden wird gekennzeichnet, nicht entfernt")
    func erinnerungBearbeitenNichtGefunden() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        u.erinnerungen.entfernen(try #require(aufgabe.verknuepfung).kennung)
        var angaben = AufgabeAngaben(aufgabe)
        angaben.bezeichnung = "Neu"
        #expect(throws: Erinnerungsfehler.nichtGefunden) { try u.bestand.bearbeiten(aufgabe: aufgabe.id, angaben) }
        #expect(try u.aufgabe(aufgabe.id).verknuepfung?.nichtGefunden == true)
    }

    // MARK: UC-04 Aufgabe erledigen

    @Test("UC-04.2: abhaken; erledigte stehen nach den offenen (FA-AUF-03, A-44); 1a: wieder öffnen")
    func erledigen() throws {
        let u = try umgebung()
        let erste = try lokal(u, "Erste")
        _ = try lokal(u, "Zweite")
        try u.bestand.erledigtUmschalten(erste.id)
        var v = try u.vorhabenJetzt()
        #expect(v.aufgabenGeordnet.map(\.bezeichnung) == ["Zweite", "Erste"])
        #expect(v.aufgabenGeordnet.last?.stand == .erledigt)
        try u.bestand.erledigtUmschalten(erste.id)
        v = try u.vorhabenJetzt()
        #expect(v.aufgabenGeordnet.map(\.bezeichnung) == ["Erste", "Zweite"])
    }

    @Test("UC-04.2a1: bei einer Erinnerung wird «erledigt» zuerst in Erinnerungen gesetzt")
    func erledigenErinnerung() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        try u.bestand.erledigtUmschalten(aufgabe.id)
        #expect(u.erinnerungen.erinnerungen.first?.daten.erledigt == true)
        #expect(try u.aufgabe(aufgabe.id).stand == .erledigt)
        u.erinnerungen.speichernScheitert = true
        #expect(throws: Erinnerungsfehler.self) { try u.bestand.erledigtUmschalten(aufgabe.id) }
        #expect(try u.aufgabe(aufgabe.id).stand == .erledigt, "NFA-DAT-04: Stand bleibt")
    }

    // MARK: UC-14 Aufgabe entfernen

    @Test("UC-14.2: lokale Aufgabe ohne Rückfrage entfernen; 2a: rückgängig am selben Platz (FA-AUF-13, A-42)")
    func lokalEntfernen() throws {
        let u = try umgebung()
        _ = try lokal(u, "Erste")
        let zweite = try lokal(u, "Zweite")
        _ = try lokal(u, "Dritte")
        let entfernt = try #require(try u.bestand.entfernen(zweite.id))
        #expect(try u.vorhabenJetzt().aufgaben.map(\.bezeichnung) == ["Erste", "Dritte"])
        try u.bestand.wiederherstellen(entfernt)
        #expect(try u.vorhabenJetzt().aufgaben.map(\.bezeichnung) == ["Erste", "Zweite", "Dritte"])
        try u.bestand.wiederherstellen(entfernt)
        #expect(try u.vorhabenJetzt().aufgaben.count == 3, "nicht doppelt wiederherstellen")
    }

    @Test("UC-14.1a: eine Erinnerung entfernt sich nicht ohne Wahl")
    func erinnerungBrauchtWahl() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        #expect(throws: Erinnerungsfehler.self) { try u.bestand.entfernen(aufgabe.id) }
        #expect(try u.vorhabenJetzt().aufgaben.count == 1)
    }

    @Test("UC-14.1a2: nur Verknüpfung lösen – Erinnerung bleibt ohne Rückverweis und kommt nicht zurück (FA-AUF-14, A-41)")
    func verknuepfungLoesen() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        try u.bestand.verknuepfungLoesen(aufgabe.id)
        #expect(try u.vorhabenJetzt().aufgaben.isEmpty)
        let bleibt = try #require(u.erinnerungen.erinnerungen.first)
        #expect(bleibt.url == nil && bleibt.daten.titel == "Gesuch einreichen")
        await u.bestand.abgleichen()
        #expect(try u.vorhabenJetzt().aufgaben.isEmpty, "UC-12*c holt die gelöste Erinnerung nicht wieder herein")
        // Wieder verlinken hebt das Lösen auf (UC-12.1b).
        let treffer = try await u.bestand.erinnerungenSuchen("")
        #expect(treffer.map(\.daten.titel) == ["Gesuch einreichen"])
        try u.bestand.verlinken(treffer, zu: u.vorhaben)
        #expect(try u.vorhabenJetzt().geloesteErinnerungen.isEmpty)
        await u.bestand.abgleichen()
        #expect(try u.vorhabenJetzt().aufgaben.count == 1)
    }

    @Test("UC-14.1a3: auch die Erinnerung löschen; 1a3a: scheitert das, bleibt alles")
    func mitErinnerungLoeschen() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        u.erinnerungen.loeschenScheitert = true
        #expect(throws: Erinnerungsfehler.self) { try u.bestand.mitErinnerungLoeschen(aufgabe.id) }
        #expect(try u.vorhabenJetzt().aufgaben.count == 1 && u.erinnerungen.erinnerungen.count == 1)
        u.erinnerungen.loeschenScheitert = false
        try u.bestand.mitErinnerungLoeschen(aufgabe.id)
        #expect(try u.vorhabenJetzt().aufgaben.isEmpty && u.erinnerungen.erinnerungen.isEmpty)
    }

    @Test("UC-14.1b: in Erinnerungen nicht mehr vorhanden – ohne Rückfrage entfernen")
    func nichtMehrVorhandenEntfernen() async throws {
        let u = try umgebung()
        let aufgabe = try await erinnerung(u)
        u.erinnerungen.entfernen(try #require(aufgabe.verknuepfung).kennung)
        await u.bestand.abgleichen()
        try u.bestand.entfernen(aufgabe.id)
        #expect(try u.vorhabenJetzt().aufgaben.isEmpty)
    }

    // MARK: UC-12 v1.1

    @Test("UC-12.1b1 v1.1: ohne Suchbegriff alle offenen Erinnerungen, mit «Auch erledigte» alle (FA-AUF-11, A-43)")
    func alleOhneSuchbegriff() async throws {
        let u = try umgebung()
        let andere = u.erinnerungen.listeAnlegen("Privat")
        try u.erinnerungen.neu(ErinnerungsDaten(titel: "Velo flicken"), liste: andere)
        try u.erinnerungen.neu(ErinnerungsDaten(titel: "Steuern", erledigt: true), liste: andere)
        _ = try await erinnerung(u)
        let offen = try await u.bestand.erinnerungenSuchen("")
        #expect(offen.map(\.daten.titel) == ["Velo flicken"], "bereits verknüpfte und erledigte fehlen")
        let alle = try await u.bestand.erinnerungenSuchen("  ", auchErledigte: true)
        #expect(Set(alle.map(\.daten.titel)) == ["Velo flicken", "Steuern"])
    }
}
