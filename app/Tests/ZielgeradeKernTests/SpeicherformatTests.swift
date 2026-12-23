import Foundation
import Testing
@testable import ZielgeradeKern

/// Tests zu NFA-DAT-03 (Daten bleiben über Versionen erhalten, Q-INT-01-48), ADR-0007 und ADR-0008 (Format 2).
@MainActor
@Suite("NFA-DAT-03 Speicherformat und Migration")
struct SpeicherformatTests {
    func beispiel(_ name: String) throws -> Data {
        let url = try #require(Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Formate"))
        return try Data(contentsOf: url)
    }

    @Test("NFA-DAT-03: Formatversion 1 wird vollständig gelesen")
    func formatV1() throws {
        let vorhaben = try Speicherformat.lesen(beispiel("format-v1"))
        #expect(vorhaben.count == 2)
        let erstes = vorhaben[0]
        #expect(erstes.bezeichnung == "Beispielvorhaben Renovation")
        #expect(erstes.startdatum == Kalendertag(jahr: 2027, monat: 1, tag: 5))
        #expect(erstes.geplantesEnde == Kalendertag(jahr: 2027, monat: 9, tag: 30))
        #expect(erstes.kritikalitaet == .hoch)
        #expect(erstes.abschlusskriterien.count == 1)
        #expect(erstes.aufgaben.map(\.stand) == [.offen, .erledigt])
        #expect(erstes.aufgaben[1].faelligkeitsdatum == nil)
        #expect(erstes.termine.first?.beginn == ISO8601DateFormatter().date(from: "2027-01-27T18:00:00Z"))
        let zweites = vorhaben[1]
        #expect(zweites.ziel == nil && zweites.startdatum == nil && zweites.kritikalitaet == .tief)
    }

    @Test("NFA-DAT-03: Formatversion 1 wird auf Version 2 migriert – Aufgaben lokal, Priorität keine (A-32)")
    func migrationV1nachV2() throws {
        let vorhaben = try Speicherformat.lesen(beispiel("format-v1"))
        let aufgaben = vorhaben.flatMap(\.aufgaben)
        #expect(aufgaben.count == 2)
        #expect(aufgaben.allSatisfy { !$0.istErinnerung && $0.prioritaet == .keine && $0.beschreibung == nil })
        #expect(vorhaben.allSatisfy { $0.erinnerungsliste == nil })
        // Nach dem Schreiben liegt die aktuelle Version vor, die dasselbe ergibt.
        let neu = try Speicherformat.schreiben(vorhaben)
        #expect(try JSONDecoder().decode(Speicherformat.Kopf.self, from: neu).formatVersion == Speicherformat.aktuelleVersion)
        #expect(try Speicherformat.lesen(neu) == vorhaben)
    }

    @Test("NFA-DAT-03: Formatversion 2 wird vollständig gelesen (ADR-0008)")
    func formatV2() throws {
        let vorhaben = try Speicherformat.lesen(beispiel("format-v2"))
        let erstes = try #require(vorhaben.first)
        #expect(erstes.erinnerungsliste == "liste-1")
        let erinnerung = erstes.aufgaben[0]
        #expect(erinnerung.beschreibung == "Drei Angebote einholen")
        #expect(erinnerung.prioritaet == .hoch)
        #expect(erinnerung.verknuepfung?.kennung == ErinnerungsKennung(lokal: "e-1", extern: "x-1"))
        #expect(erinnerung.verknuepfung?.listenName == "Beispielvorhaben")
        #expect(erstes.aufgaben[1].istErinnerung == false)
        // Migration v2 → v3: keine Beschreibung, keine gelösten Verknüpfungen.
        #expect(erstes.beschreibung == nil && erstes.geloesteErinnerungen.isEmpty)
    }

    @Test("NFA-DAT-03: Formatversion 3 wird vollständig gelesen (FA-VOR-17, A-41)")
    func formatV3() throws {
        let vorhaben = try Speicherformat.lesen(beispiel("format-v3"))
        let erstes = try #require(vorhaben.first)
        #expect(erstes.beschreibung == "Hintergrund des Beispiels")
        #expect(erstes.geloesteErinnerungen == [ErinnerungsKennung(lokal: "e-9", extern: "x-9")])
        #expect(erstes.aufgaben.first?.verknuepfung?.kennung.lokal == "e-1")
        #expect(try Speicherformat.lesen(Speicherformat.schreiben(vorhaben)) == vorhaben)
    }

    @Test("NFA-DAT-03: Formatversion 3 wird auf Version 4 migriert – keine Kontakte, keine Beteiligungen (UC-05)")
    func migrationV3nachV4() throws {
        let stand = try Speicherformat.lesenMitKontakten(beispiel("format-v3"))
        #expect(stand.kontakte.isEmpty)
        #expect(stand.vorhaben.allSatisfy { $0.beteiligungen.isEmpty })
        let neu = try Speicherformat.schreiben(stand.vorhaben, kontakte: stand.kontakte)
        #expect(try JSONDecoder().decode(Speicherformat.Kopf.self, from: neu).formatVersion == Speicherformat.aktuelleVersion)
        #expect(try Speicherformat.lesen(neu) == stand.vorhaben)
    }

    @Test("NFA-DAT-03: Formatversion 4 mit Kontakten und Beteiligungen, Rundlauf (UC-05, FA-KON-06)")
    func formatV4() throws {
        let stand = try Speicherformat.lesenMitKontakten(beispiel("format-v4"))
        #expect(stand.kontakte.map(\.herkunft) == [.lokal, .verlinkt])
        #expect(stand.kontakte.map(\.name) == ["Lea Muster", "Beispiel Bau"])
        #expect(stand.kontakte[1].adressbuchKennung == "adr-1" && stand.kontakte[1].nichtImAdressbuch)
        #expect(stand.vorhaben[0].beteiligungen.map(\.rolle) == ["Architektin", nil])
        let wieder = try Speicherformat.lesenMitKontakten(Speicherformat.schreiben(stand.vorhaben, kontakte: stand.kontakte))
        #expect(wieder.vorhaben == stand.vorhaben && wieder.kontakte == stand.kontakte)
    }

    @Test("NFA-DAT-03: Schreiben und wieder Lesen ergibt denselben Bestand")
    func rundlauf() throws {
        let original = try Speicherformat.lesen(beispiel("format-v1"))
        let daten = try Speicherformat.schreiben(original)
        #expect(try Speicherformat.lesen(daten) == original)
        let kopf = try JSONDecoder().decode(Speicherformat.Kopf.self, from: daten)
        #expect(kopf.formatVersion == Speicherformat.aktuelleVersion)
    }

    @Test("ADR-0007: eine Datei aus einer neueren App-Version wird erkannt und nicht überschrieben")
    func neueresFormatSchuetzen() throws {
        let neuer = Data(#"{"formatVersion": 99, "vorhaben": []}"#.utf8)
        #expect(throws: Speicherfehler.neueresFormat(99)) { try Speicherformat.lesen(neuer) }

        let speicher = ArbeitsspeicherSpeicher(daten: neuer)
        let bestand = Bestand(speicher: speicher)
        #expect(bestand.ladefehler == .neueresFormat(99))
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Neu"
        #expect(throws: Speicherfehler.schreibschutz) { try bestand.anlegen(entwurf) }
        #expect(try speicher.laden() == neuer, "Datei unverändert")
    }

    @Test("ADR-0007: beschädigte Datei wird nicht überschrieben")
    func beschaedigt() throws {
        let kaputt = Data("{kein json".utf8)
        let bestand = Bestand(speicher: ArbeitsspeicherSpeicher(daten: kaputt))
        guard case .unlesbar = bestand.ladefehler else {
            Issue.record("unlesbar erwartet, erhalten: \(String(describing: bestand.ladefehler))")
            return
        }
    }

    @Test("ADR-0007: Dateispeicher schreibt und liest das Dokument")
    func dateiSpeicher() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("zielgerade-test-\(UUID())")
        defer { try? FileManager.default.removeItem(at: ordner) }
        let speicher = DateiSpeicher(url: ordner.appendingPathComponent("zielgerade.json"))
        #expect(try speicher.laden() == nil)

        let bestand = Bestand(speicher: speicher)
        var entwurf = VorhabenEntwurf()
        entwurf.bezeichnung = "Auf der Platte"
        try bestand.anlegen(entwurf)

        let wiedergeladen = Bestand(speicher: speicher)
        #expect(wiedergeladen.vorhaben.map(\.bezeichnung) == ["Auf der Platte"])
    }

    @Test("Kalendertag wird als JJJJ-MM-TT gespeichert und verglichen")
    func tag() throws {
        let tag = Kalendertag(jahr: 2027, monat: 3, tag: 9)
        let daten = try JSONEncoder().encode([tag])
        #expect(String(decoding: daten, as: UTF8.self) == #"["2027-03-09"]"#)
        let gelesen: [Kalendertag] = try JSONDecoder().decode([Kalendertag].self, from: daten)
        #expect(gelesen == [tag])
        #expect(Kalendertag(jahr: 2027, monat: 1, tag: 31) < Kalendertag(jahr: 2027, monat: 2, tag: 1))
        var kalender = Calendar(identifier: .gregorian)
        kalender.timeZone = TimeZone(identifier: "Europe/Zurich")!
        #expect(Kalendertag(tag.datum(kalender: kalender), kalender: kalender) == tag)
    }
}
