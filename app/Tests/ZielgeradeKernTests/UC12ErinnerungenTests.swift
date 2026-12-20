import Foundation
import Testing
@testable import ZielgeradeKern

/// Tests zu UC-12 «Aufgaben mit Apple Erinnerungen verknüpfen» v1.0 (freigegeben 2026-12-20) und UC-02 v1.1 (5a, 6b).
/// Apple Erinnerungen ist hier nachgebildet; die echte Anbindung prüfen die UI-Tests in der CI (Q-INT-01-63).
@MainActor
@Suite("UC-12 Aufgaben mit Erinnerungen verknüpfen")
struct UC12ErinnerungenTests {
    @MainActor
    struct Umgebung {
        let bestand: Bestand
        let erinnerungen: NachgebildeteErinnerungen
        let speicher: ArbeitsspeicherSpeicher
        let vorhaben: Vorhaben.ID

        func vorhabenJetzt() throws -> Vorhaben { try #require(bestand.vorhaben(vorhaben)) }
    }

    func umgebung(zugriff: Bool = true) throws -> Umgebung {
        let speicher = ArbeitsspeicherSpeicher()
        let erinnerungen = NachgebildeteErinnerungen(zugriff: zugriff)
        let bestand = Bestand(speicher: speicher, erinnerungen: erinnerungen)
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Testvorhaben Renovation"
        return Umgebung(bestand: bestand, erinnerungen: erinnerungen, speicher: speicher, vorhaben: try bestand.anlegen(entwurf).id)
    }

    func lokaleAufgabe(_ u: Umgebung, _ titel: String = "Offerten vergleichen") throws -> Aufgabe {
        try u.bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: titel, beschreibung: "Drei Angebote", faelligkeitsdatum: Kalendertag(jahr: 2027, monat: 2, tag: 1),
                                                 prioritaet: .hoch), zu: u.vorhaben)
    }

    // MARK: UC-02 v1.1

    @Test("UC-02 v1.1: Aufgabe mit Beschreibung und Priorität; Anfangswert keine (FA-AUF-06, FA-AUF-07, A-32)")
    func beschreibungUndPrioritaet() throws {
        let u = try umgebung()
        let mit = try lokaleAufgabe(u)
        #expect(mit.beschreibung == "Drei Angebote" && mit.prioritaet == .hoch && !mit.istErinnerung)
        let ohne = try u.bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Referenzen", beschreibung: "  "), zu: u.vorhaben)
        #expect(ohne.beschreibung == nil && ohne.prioritaet == .keine)
        #expect(AufgabeEntwurf(prioritaet: .mittel).hatEingaben, "UC-02*a: Rückfrage auch bei geänderter Priorität")
    }

    @Test("UC-02.5a: Aufgabe gleich als Erinnerung in der Liste des Vorhabens (FA-AUF-05, FA-INT-04, A-33)")
    func gleichAlsErinnerung() async throws {
        let u = try umgebung()
        let aufgabe = try await u.bestand.alsErinnerungHinzufuegen(AufgabeEntwurf(bezeichnung: "Gesuch einreichen", prioritaet: .mittel), zu: u.vorhaben)
        #expect(aufgabe.istErinnerung)
        let vorhaben = try u.vorhabenJetzt()
        let liste = try #require(vorhaben.erinnerungsliste)
        #expect(u.erinnerungen.listen[liste] == "Testvorhaben Renovation", "A-33: Liste heisst wie das Vorhaben")
        let erinnerung = try #require(u.erinnerungen.erinnerungen.first)
        #expect(erinnerung.daten.titel == "Gesuch einreichen" && erinnerung.daten.prioritaet == .mittel)
        #expect(Rueckverweis.aufgabe(aus: erinnerung.url) == aufgabe.id, "ADR-0008: Rückverweis im URL-Feld")
    }

    @Test("UC-02.6b: ohne Zugriff entsteht weder Erinnerung noch Aufgabe")
    func ohneZugriffBeimErfassen() async throws {
        let u = try umgebung(zugriff: false)
        await #expect(throws: Erinnerungsfehler.keinZugriff) {
            try await u.bestand.alsErinnerungHinzufuegen(AufgabeEntwurf(bezeichnung: "Gesuch"), zu: u.vorhaben)
        }
        #expect(try u.vorhabenJetzt().aufgaben.isEmpty)
    }

    @Test("UC-02.6a: ohne Bezeichnung wird auch keine Erinnerung angelegt")
    func ohneBezeichnungKeineErinnerung() async throws {
        let u = try umgebung()
        await #expect(throws: Erfassungsfehler.bezeichnungFehlt) {
            try await u.bestand.alsErinnerungHinzufuegen(AufgabeEntwurf(bezeichnung: " "), zu: u.vorhaben)
        }
        #expect(u.erinnerungen.erinnerungen.isEmpty)
    }

    // MARK: UC-12 Hauptszenario und 1a

    @Test("UC-12.1–4: lokale Aufgabe wird zur Erinnerung, mit allen Angaben und am selben Platz (FA-AUF-09)")
    func zurErinnerung() async throws {
        let u = try umgebung()
        let erste = try lokaleAufgabe(u, "Erste")
        let zweite = try lokaleAufgabe(u, "Zweite")
        try await u.bestand.zurErinnerungMachen(erste.id)
        let vorhaben = try u.vorhabenJetzt()
        #expect(vorhaben.aufgaben.map(\.id) == [erste.id, zweite.id], "am selben Platz")
        #expect(vorhaben.aufgaben[0].istErinnerung && !vorhaben.aufgaben[1].istErinnerung)
        let erinnerung = try #require(u.erinnerungen.erinnerungen.first)
        #expect(erinnerung.daten == ErinnerungsDaten(titel: "Erste", notizen: "Drei Angebote", faellig: Kalendertag(jahr: 2027, monat: 2, tag: 1), prioritaet: .hoch))
        #expect(vorhaben.aufgaben[0].verknuepfung?.listenName == "Testvorhaben Renovation")
    }

    @Test("UC-12, A-33: die zweite Erinnerung kommt in dieselbe Liste")
    func dieselbeListe() async throws {
        let u = try umgebung()
        try await u.bestand.zurErinnerungMachen(try lokaleAufgabe(u, "A").id)
        try await u.bestand.zurErinnerungMachen(try lokaleAufgabe(u, "B").id)
        #expect(u.erinnerungen.listen.count == 1)
        #expect(Set(u.erinnerungen.erinnerungen.map(\.listenKennung)).count == 1)
    }

    @Test("UC-12.2a: ohne Zugriff bleibt die Aufgabe lokal")
    func ohneZugriff() async throws {
        let u = try umgebung(zugriff: false)
        let aufgabe = try lokaleAufgabe(u)
        await #expect(throws: Erinnerungsfehler.keinZugriff) { try await u.bestand.zurErinnerungMachen(aufgabe.id) }
        #expect(try u.vorhabenJetzt().aufgaben == [aufgabe])
    }

    @Test("UC-12.2b: scheitert das Speichern in Erinnerungen, bleibt alles unverändert (NFA-DAT-04)")
    func anlegenScheitert() async throws {
        let u = try umgebung()
        let aufgabe = try lokaleAufgabe(u)
        u.erinnerungen.anlegenScheitert = true
        await #expect(throws: Erinnerungsfehler.self) { try await u.bestand.zurErinnerungMachen(aufgabe.id) }
        #expect(try u.vorhabenJetzt().aufgaben == [aufgabe])
        #expect(u.erinnerungen.erinnerungen.isEmpty)
    }

    final class WackelSpeicher: Speicher, @unchecked Sendable {
        var scheitern = false
        var inhalt: Data?
        func laden() throws(Speicherfehler) -> Data? { inhalt }
        func sichern(_ daten: Data) throws(Speicherfehler) {
            if scheitern { throw .schreiben("Test: Speichern scheitert") }
            inhalt = daten
        }
    }

    @Test("NFA-DAT-04: scheitert das Speichern in Zielgerade, wird die neue Erinnerung wieder entfernt (nichts doppelt)")
    func speichernScheitert() async throws {
        let speicher = WackelSpeicher()
        let erinnerungen = NachgebildeteErinnerungen()
        let bestand = Bestand(speicher: speicher, erinnerungen: erinnerungen)
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Testvorhaben"
        let vorhaben = try bestand.anlegen(entwurf)
        let aufgabe = try bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Aufgabe"), zu: vorhaben.id)
        speicher.scheitern = true
        await #expect(throws: Speicherfehler.self) { try await bestand.zurErinnerungMachen(aufgabe.id) }
        #expect(erinnerungen.erinnerungen.isEmpty)
        #expect(bestand.vorhaben(vorhaben.id)?.aufgaben == [aufgabe])
        await #expect(throws: Speicherfehler.self) { try await bestand.alsErinnerungHinzufuegen(AufgabeEntwurf(bezeichnung: "Neu"), zu: vorhaben.id) }
        #expect(erinnerungen.erinnerungen.isEmpty)
    }

    @Test("UC-12.1a: Erinnerung wird lokale Aufgabe, danach in Erinnerungen gelöscht (FA-AUF-10)")
    func zurLokalenAufgabe() async throws {
        let u = try umgebung()
        let aufgabe = try lokaleAufgabe(u)
        try await u.bestand.zurErinnerungMachen(aufgabe.id)
        try u.bestand.zurLokalenAufgabeMachen(aufgabe.id)
        let zurueck = try #require(try u.vorhabenJetzt().aufgaben.first)
        #expect(!zurueck.istErinnerung)
        #expect(zurueck.bezeichnung == aufgabe.bezeichnung && zurueck.beschreibung == aufgabe.beschreibung && zurueck.prioritaet == aufgabe.prioritaet)
        #expect(u.erinnerungen.erinnerungen.isEmpty)
    }

    @Test("UC-12.1a, NFA-DAT-04: scheitert das Löschen, bleibt die Erinnerung verknüpft")
    func loeschenScheitert() async throws {
        let u = try umgebung()
        let aufgabe = try lokaleAufgabe(u)
        try await u.bestand.zurErinnerungMachen(aufgabe.id)
        u.erinnerungen.loeschenScheitert = true
        #expect(throws: Erinnerungsfehler.self) { try u.bestand.zurLokalenAufgabeMachen(aufgabe.id) }
        #expect(try u.vorhabenJetzt().aufgaben.first?.istErinnerung == true)
        #expect(u.erinnerungen.erinnerungen.count == 1)
    }

    // MARK: Abgleich (*a, *b, *c)

    @Test("UC-12*a: Änderungen in Erinnerungen werden übernommen (FA-AUF-05)")
    func aenderungUebernehmen() async throws {
        let u = try umgebung()
        let aufgabe = try lokaleAufgabe(u)
        try await u.bestand.zurErinnerungMachen(aufgabe.id)
        let kennung = try #require(u.erinnerungen.erinnerungen.first?.kennung)
        u.erinnerungen.aendern(kennung) {
            $0.titel = "Offerten vergleichen (3)"
            $0.erledigt = true
            $0.prioritaet = .tief
        }
        await u.bestand.abgleichen()
        let aktuell = try #require(try u.vorhabenJetzt().aufgaben.first)
        #expect(aktuell.bezeichnung == "Offerten vergleichen (3)" && aktuell.stand == .erledigt && aktuell.prioritaet == .tief)
        #expect(aktuell.id == aufgabe.id)
    }

    @Test("ADR-0008: wechselt die Kennung, wird die Erinnerung über die externe Kennung oder den Rückverweis wiedergefunden")
    func kennungWechselt() async throws {
        let u = try umgebung()
        let aufgabe = try lokaleAufgabe(u)
        try await u.bestand.zurErinnerungMachen(aufgabe.id)
        let kennung = try #require(u.erinnerungen.erinnerungen.first?.kennung)
        u.erinnerungen.kennungWechseln(kennung)
        await u.bestand.abgleichen()
        #expect(try u.vorhabenJetzt().aufgaben.first?.verknuepfung?.nichtGefunden == false)

        let zweite = try #require(u.erinnerungen.erinnerungen.first?.kennung)
        u.erinnerungen.kennungWechseln(zweite, ohneExterne: true)  // nur noch der Rückverweis passt
        await u.bestand.abgleichen()
        let aktuell = try #require(try u.vorhabenJetzt().aufgaben.first)
        #expect(aktuell.verknuepfung?.nichtGefunden == false)
        #expect(aktuell.verknuepfung?.kennung == u.erinnerungen.erinnerungen.first?.kennung)
        #expect(try u.vorhabenJetzt().aufgaben.count == 1, "nicht doppelt")
    }

    @Test("UC-12*b: in Erinnerungen gelöscht – nicht stillschweigend entfernt, sondern gekennzeichnet (NFA-DAT-04)")
    func geloeschtInErinnerungen() async throws {
        let u = try umgebung()
        let a = try lokaleAufgabe(u, "Behalten")
        let b = try lokaleAufgabe(u, "Entfernen")
        try await u.bestand.zurErinnerungMachen(a.id)
        try await u.bestand.zurErinnerungMachen(b.id)
        for erinnerung in u.erinnerungen.erinnerungen { u.erinnerungen.entfernen(erinnerung.kennung) }
        await u.bestand.abgleichen()
        #expect(try u.vorhabenJetzt().aufgaben.allSatisfy { $0.verknuepfung?.nichtGefunden == true })

        try u.bestand.alsLokaleAufgabeBehalten(a.id)  // *b2
        try u.bestand.entfernen(b.id)
        let aufgaben = try u.vorhabenJetzt().aufgaben
        #expect(aufgaben.map(\.bezeichnung) == ["Behalten"] && aufgaben[0].istErinnerung == false)
    }

    @Test("UC-12*b: ohne Zugriff wird nichts als «nicht gefunden» markiert")
    func ohneZugriffKeinAbgleich() async throws {
        let u = try umgebung()
        let aufgabe = try lokaleAufgabe(u)
        try await u.bestand.zurErinnerungMachen(aufgabe.id)
        u.erinnerungen.zugriff = false
        await u.bestand.abgleichen()
        #expect(try u.vorhabenJetzt().aufgaben.first?.verknuepfung?.nichtGefunden == false)
    }

    @Test("UC-12*c: direkt in der Liste des Vorhabens erfasste Erinnerung erscheint im Vorhaben (FA-INT-04)")
    func direktInListeErfasst() async throws {
        let u = try umgebung()
        try await u.bestand.zurErinnerungMachen(try lokaleAufgabe(u).id)
        let liste = try #require(try u.vorhabenJetzt().erinnerungsliste)
        try u.erinnerungen.neu(ErinnerungsDaten(titel: "Direkt in Erinnerungen"), liste: liste)
        await u.bestand.abgleichen()
        await u.bestand.abgleichen()  // zweimal: nicht doppelt
        let titel = try u.vorhabenJetzt().aufgaben.map(\.bezeichnung)
        #expect(titel == ["Offerten vergleichen", "Direkt in Erinnerungen"])
    }

    // MARK: 1b Suchen und verlinken

    @Test("UC-12.1b: bestehende Erinnerungen suchen und verlinken; sie bleiben in ihrer Liste (FA-AUF-11, A-34, A-35)")
    func suchenUndVerlinken() async throws {
        let u = try umgebung()
        let andere = u.erinnerungen.listeAnlegen("Privat")
        try u.erinnerungen.neu(ErinnerungsDaten(titel: "Renovationzellen reinigen", notizen: nil), liste: andere)
        try u.erinnerungen.neu(ErinnerungsDaten(titel: "Velo flicken", notizen: "für die Renovation-Tour"), liste: andere)
        try u.erinnerungen.neu(ErinnerungsDaten(titel: "Renovation alt", erledigt: true), liste: andere)
        try u.erinnerungen.neu(ErinnerungsDaten(titel: "Einkaufen"), liste: andere)

        let treffer = try await u.bestand.erinnerungenSuchen("Renovation")
        #expect(treffer.map(\.daten.titel) == ["Renovationzellen reinigen", "Velo flicken"], "A-35: Titel und Notizen, nur offene")
        #expect(try await u.bestand.erinnerungenSuchen("Renovation", auchErledigte: true).count == 3)

        try u.bestand.verlinken(treffer, zu: u.vorhaben)
        let aufgaben = try u.vorhabenJetzt().aufgaben
        #expect(aufgaben.count == 2 && aufgaben.allSatisfy { $0.istErinnerung && $0.verknuepfung?.listenName == "Privat" })
        #expect(u.erinnerungen.erinnerungen.allSatisfy { $0.listenKennung == andere }, "A-34: nicht verschoben")
        #expect(try await u.bestand.erinnerungenSuchen("Renovation").isEmpty, "bereits verlinkte erscheinen nicht mehr")

        await u.bestand.abgleichen()
        #expect(try u.vorhabenJetzt().aufgaben.allSatisfy { $0.verknuepfung?.nichtGefunden == false }, "verlinkte werden mitgelesen")
    }

    @Test("ADR-0008: Rückverweis führt zur Aufgabe und ihrem Vorhaben")
    func rueckverweis() throws {
        let u = try umgebung()
        let aufgabe = try lokaleAufgabe(u)
        let url = Rueckverweis.url(aufgabe: aufgabe.id)
        #expect(url.absoluteString.hasPrefix("zielgerade://aufgabe/"))
        #expect(Rueckverweis.aufgabe(aus: url) == aufgabe.id)
        #expect(u.bestand.vorhaben(zuAufgabe: aufgabe.id) == u.vorhaben)
        #expect(Rueckverweis.aufgabe(aus: URL(string: "https://example.org/aufgabe/x")) == nil)
    }
}
