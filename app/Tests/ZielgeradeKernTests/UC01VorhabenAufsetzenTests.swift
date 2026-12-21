import Foundation
import Observation
import Testing
@testable import ZielgeradeKern

/// Tests zu UC-01 «Vorhaben aufsetzen» v1.0 (freigegeben 2026-12-19), Umfang Inkrement 1.
/// Jeder Test nennt den Use-Case-Schritt bzw. die Anforderung, die er prüft.
@MainActor
@Suite("UC-01 Vorhaben aufsetzen")
struct UC01VorhabenAufsetzenTests {
    let heute = Kalendertag(jahr: 2027, monat: 1, tag: 10)

    func neuerBestand() -> (Bestand, ArbeitsspeicherSpeicher) {
        let speicher = ArbeitsspeicherSpeicher()
        return (Bestand(speicher: speicher), speicher)
    }

    @Test("UC-01.5: Vorhaben mit allen Angaben wird gespeichert (FA-VOR-01, -02, -04, -05, -13, -15)")
    func hauptszenario() throws {
        let (bestand, speicher) = neuerBestand()
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "  Solaranlage  "
        entwurf.ziel = "Anlage realisieren"
        entwurf.startdatum = Kalendertag(jahr: 2027, monat: 1, tag: 5)
        entwurf.geplantesEnde = Kalendertag(jahr: 2027, monat: 9, tag: 30)
        entwurf.abschlusskriterien = ["Anlage ist am Netz", "  ", "Beiträge verteilt"]
        entwurf.kritikalitaet = .mittel

        let vorhaben = try bestand.anlegen(entwurf)

        #expect(vorhaben.bezeichnung == "Solaranlage")
        #expect(vorhaben.ziel == "Anlage realisieren")
        #expect(vorhaben.abschlusskriterien.map(\.beschreibung) == ["Anlage ist am Netz", "Beiträge verteilt"])
        #expect(vorhaben.abschlusskriterien.allSatisfy { !$0.erfuellt }, "A-23: Kriterien beginnen als nicht erfüllt")
        #expect(vorhaben.kritikalitaet == .mittel)
        #expect(bestand.vorhaben.map(\.id) == [vorhaben.id], "FA-VOR-06: erscheint bei den Vorhaben")
        #expect(try speicher.laden() != nil, "sofort gespeichert")
    }

    @Test("UC-01.5: nur mit Bezeichnung (A-09); Ziel offen (A-08)")
    func nurBezeichnung() throws {
        let (bestand, _) = neuerBestand()
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Ferien"
        let vorhaben = try bestand.anlegen(entwurf)
        #expect(vorhaben.ziel == nil)
        #expect(vorhaben.zielOffen)
        #expect(vorhaben.startdatum == nil && vorhaben.geplantesEnde == nil)
        #expect(vorhaben.abschlusskriterien.isEmpty)
    }

    @Test("UC-01.3a: ohne Angabe ist die Kritikalität hoch (Q-INT-01-43)")
    func kritikalitaetAnfangswert() throws {
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Modul"
        #expect(try entwurf.vorhaben().kritikalitaet == .hoch)
    }

    @Test("UC-01.5a: ohne Bezeichnung entsteht kein Vorhaben (Q-INT-01-42)", arguments: ["", "   ", "\n"])
    func bezeichnungFehlt(bezeichnung: String) {
        let (bestand, speicher) = neuerBestand()
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = bezeichnung
        entwurf.ziel = "Etwas erreichen"
        #expect(entwurf.pruefen() == [.bezeichnungFehlt])
        #expect(throws: Erfassungsfehler.bezeichnungFehlt) { try bestand.anlegen(entwurf) }
        #expect(bestand.vorhaben.isEmpty)
        #expect((try? speicher.laden()) == Data?.none, "nichts gespeichert")
    }

    @Test("UC-01.*a1: das System fragt nur nach, wenn schon etwas eingegeben ist (A-10)")
    func abbrechenNurMitEingaben() {
        var entwurf = VorhabenEntwurf()
        #expect(!entwurf.hatEingaben)
        entwurf.bezeichnung = " "
        #expect(!entwurf.hatEingaben)
        entwurf.ziel = "Ziel"
        #expect(entwurf.hatEingaben)
        var nurKritikalitaet = VorhabenEntwurf()
        nurKritikalitaet.kritikalitaet = .tief
        #expect(nurKritikalitaet.hatEingaben)
    }

    @Test("FA-VOR-15: geplant vor dem Startdatum, laufend ab dem Startdatum (Q-INT-01-44)")
    func standAusStartdatum() {
        var vorhaben = Vorhaben(bezeichnung: "X")
        #expect(vorhaben.stand(heute: heute) == .geplant, "ohne Startdatum geplant")
        vorhaben.startdatum = Kalendertag(jahr: 2027, monat: 1, tag: 11)
        #expect(vorhaben.stand(heute: heute) == .geplant)
        vorhaben.startdatum = heute
        #expect(vorhaben.stand(heute: heute) == .laufend)
        vorhaben.startdatum = Kalendertag(jahr: 2026, monat: 12, tag: 1)
        #expect(vorhaben.stand(heute: heute) == .laufend)
        vorhaben.abgeschlossenAm = heute
        #expect(vorhaben.stand(heute: heute) == .abgeschlossen)
    }

    @Test("UC-01.3b: Startdatum heute heisst sofort laufend (A-31)")
    func sofortStarten() throws {
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Sofort"
        entwurf.startdatum = heute
        #expect(try entwurf.vorhaben().stand(heute: heute) == .laufend)
    }

    @Test("FA-VOR-06: neueste Vorhaben zuerst")
    func reihenfolge() throws {
        let (bestand, _) = neuerBestand()
        for name in ["Aa", "Bb", "Cc"] {
            var entwurf = VorhabenEntwurf()
            entwurf.bezeichnung = name
            try bestand.anlegen(entwurf)
        }
        #expect(bestand.vorhaben.map(\.bezeichnung) == ["Cc", "Bb", "Aa"])
    }
}
