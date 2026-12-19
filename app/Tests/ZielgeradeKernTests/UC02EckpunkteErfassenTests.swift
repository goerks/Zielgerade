import Foundation
import Testing
@testable import ZielgeradeKern

/// Tests zu UC-02 «Eckpunkte eines Vorhabens erfassen» v1.0 (freigegeben 2026-12-19), Umfang Inkrement 1:
/// Aufgaben und Termine in eigenen Abschnitten (Q-INT-01-47).
@MainActor
@Suite("UC-02 Eckpunkte erfassen")
struct UC02EckpunkteErfassenTests {
    func bestandMitVorhaben() throws -> (Bestand, Vorhaben.ID) {
        let bestand = Bestand(speicher: ArbeitsspeicherSpeicher())
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Solaranlage"
        return (bestand, try bestand.anlegen(entwurf).id)
    }

    func zeit(_ text: String) -> Date {
        ISO8601DateFormatter().date(from: text)!
    }

    @Test("UC-02.6: Aufgabe mit Fälligkeitsdatum wird beim Vorhaben gespeichert (FA-AUF-01, FA-AUF-02)")
    func aufgabeErfassen() throws {
        let (bestand, id) = try bestandMitVorhaben()
        let aufgabe = try bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: " Offerten vergleichen ", faelligkeitsdatum: Kalendertag(jahr: 2027, monat: 1, tag: 15)), zu: id)
        #expect(aufgabe.bezeichnung == "Offerten vergleichen")
        #expect(aufgabe.stand == .offen, "A-01: neue Aufgabe ist offen")
        #expect(bestand.vorhaben(id)?.aufgaben == [aufgabe])
    }

    @Test("FA-AUF-02: Fälligkeitsdatum ist freiwillig (A-22)")
    func aufgabeOhneDatum() throws {
        let (bestand, id) = try bestandMitVorhaben()
        let aufgabe = try bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Referenzen einholen"), zu: id)
        #expect(aufgabe.faelligkeitsdatum == nil)
    }

    @Test("UC-02.6: Termin mit Datum und Zeit wird beim Vorhaben gespeichert (FA-TER-01)")
    func terminErfassen() throws {
        let (bestand, id) = try bestandMitVorhaben()
        let beginn = zeit("2027-01-27T18:00:00Z")
        let termin = try bestand.hinzufuegen(TerminEntwurf(bezeichnung: "Versammlung", beginn: beginn), zu: id)
        #expect(termin.beginn == beginn)
        #expect(bestand.vorhaben(id)?.termine == [termin])
    }

    @Test("UC-02.6a: ohne Bezeichnung entsteht keine Aufgabe")
    func aufgabeOhneBezeichnung() throws {
        let (bestand, id) = try bestandMitVorhaben()
        #expect(throws: Erfassungsfehler.bezeichnungFehlt) { try bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "  "), zu: id) }
        #expect(bestand.vorhaben(id)?.aufgaben.isEmpty == true)
    }

    @Test("UC-02.6a: ein Termin braucht Bezeichnung sowie Datum und Zeit (A-13)")
    func terminPflichtangaben() throws {
        let (bestand, id) = try bestandMitVorhaben()
        #expect(TerminEntwurf().pruefen() == [.bezeichnungFehlt, .beginnFehlt])
        #expect(throws: Erfassungsfehler.beginnFehlt) { try bestand.hinzufuegen(TerminEntwurf(bezeichnung: "Sitzung"), zu: id) }
        #expect(bestand.vorhaben(id)?.termine.isEmpty == true)
    }

    @Test("UC-02.*a1: Nachfrage beim Abbrechen nur mit Eingaben (A-10)")
    func abbrechen() {
        #expect(!AufgabeEntwurf().hatEingaben)
        #expect(AufgabeEntwurf(bezeichnung: "x").hatEingaben)
        #expect(!TerminEntwurf().hatEingaben)
        #expect(TerminEntwurf(beginn: .now).hatEingaben)
    }

    @Test("UC-02.6: Aufgaben nach Fälligkeit, ohne Datum am Schluss; Termine nach Beginn (A-12)")
    func ordnung() {
        let vorhaben = Vorhaben(
            bezeichnung: "X",
            aufgaben: [
                Aufgabe(bezeichnung: "ohne 1"),
                Aufgabe(bezeichnung: "spät", faelligkeitsdatum: Kalendertag(jahr: 2027, monat: 3, tag: 1)),
                Aufgabe(bezeichnung: "ohne 2"),
                Aufgabe(bezeichnung: "früh", faelligkeitsdatum: Kalendertag(jahr: 2027, monat: 1, tag: 1)),
            ],
            termine: [
                Termin(bezeichnung: "zwei", beginn: zeit("2027-02-01T10:00:00Z")),
                Termin(bezeichnung: "eins", beginn: zeit("2027-01-01T10:00:00Z")),
            ]
        )
        #expect(vorhaben.aufgabenGeordnet.map(\.bezeichnung) == ["früh", "spät", "ohne 1", "ohne 2"])
        #expect(vorhaben.termineGeordnet.map(\.bezeichnung) == ["eins", "zwei"])
    }
}
