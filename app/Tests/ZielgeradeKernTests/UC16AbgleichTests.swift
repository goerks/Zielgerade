import Foundation
import Testing
@testable import ZielgeradeKern

/// Tests zu UC-16 «Datenstand zwischen Geräten abgleichen» v1.0 (Q-INT-01-102), FA-ABG-01 bis FA-ABG-06,
/// NFA-DAT-02, NFA-DAT-06, ADR-0012. Mehrere «Geräte» (Bestände) teilen sich einen Ordner im Arbeitsspeicher.
@MainActor
@Suite("UC-16 Datenstand zwischen Geräten abgleichen")
struct UC16AbgleichTests {
    /// Eine stellbare Uhr pro Gerät (Uhren verschiedener Geräte dürfen abweichen, A-63).
    final class Zeitgeber: @unchecked Sendable {
        var jetzt: Date
        init(_ jetzt: Date = Date(timeIntervalSince1970: 1_800_000_000)) { self.jetzt = jetzt }
        func weiter(_ sekunden: TimeInterval = 10) { jetzt += sekunden }
    }

    @MainActor
    final class Endgeraet {
        let bestand: Bestand
        let abgleich: Abgleich
        let speicher: ArbeitsspeicherSpeicher
        let zeit: Zeitgeber
        let erinnerungen: NachgebildeteErinnerungen

        init(_ name: String, ablage: ArbeitsspeicherAblage, zeit: Zeitgeber = Zeitgeber(), speicher: ArbeitsspeicherSpeicher = ArbeitsspeicherSpeicher(),
             erinnerungen: NachgebildeteErinnerungen = NachgebildeteErinnerungen(), adressbuch: AdressbuchFake? = nil) {
            self.zeit = zeit
            self.speicher = speicher
            self.erinnerungen = erinnerungen
            bestand = Bestand(speicher: speicher, erinnerungen: erinnerungen, adressbuch: adressbuch, geraetename: name, uhrzeit: { zeit.jetzt })
            abgleich = Abgleich(bestand: bestand, ablage: ablage)
            abgleich.verzoegerung = .seconds(3600)  // in Tests nur ausdrücklich abgleichen
        }

        func abgleichen() async {
            zeit.weiter(1)
            await abgleich.abgleichen(jetzt: zeit.jetzt)
        }

        @discardableResult
        func vorhaben(_ bezeichnung: String) throws -> Vorhaben {
            zeit.weiter()
            var e = VorhabenEntwurf()
            e.bezeichnung = bezeichnung
            return try bestand.anlegen(e, jetzt: zeit.jetzt)
        }

        func bearbeiten(_ id: Vorhaben.ID, _ aenderung: (inout VorhabenAngaben) -> Void) throws {
            zeit.weiter()
            var angaben = VorhabenAngaben(try #require(bestand.vorhaben(id)))
            aenderung(&angaben)
            _ = try bestand.bearbeiten(id, angaben)
        }

        @discardableResult
        func aufgabe(_ titel: String, zu id: Vorhaben.ID, faellig: Kalendertag? = nil) throws -> Aufgabe {
            zeit.weiter()
            return try bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: titel, faelligkeitsdatum: faellig), zu: id)
        }

        func v(_ id: Vorhaben.ID) throws -> Vorhaben { try #require(bestand.vorhaben(id)) }
    }

    func zweiGeraete() -> (ArbeitsspeicherAblage, Endgeraet, Endgeraet) {
        let ablage = ArbeitsspeicherAblage()
        return (ablage, Endgeraet("Mac", ablage: ablage), Endgeraet("iPhone", ablage: ablage))
    }

    // MARK: Stempel und Regeln (A-63, A-64, NFA-DAT-06)

    @Test("A-63: neue Stempel sind immer später, auch wenn die Uhr zurückspringt oder ein anderes Gerät voraus ist")
    func uhrMonoton() {
        var uhr = Uhr(geraet: "a")
        let s1 = uhr.naechster(jetzt: Date(timeIntervalSince1970: 1000))
        let s2 = uhr.naechster(jetzt: Date(timeIntervalSince1970: 500))  // Uhr geht nach
        #expect(s2 > s1)
        uhr.beobachten(Stempel(zeit: 9_000_000, zaehler: 4, geraet: "b"))  // anderes Gerät ist voraus
        let s3 = uhr.naechster(jetzt: Date(timeIntervalSince1970: 1000))
        #expect(s3 > Stempel(zeit: 9_000_000, zaehler: 4, geraet: "b"))
        #expect(s3.geraet == "a")
    }

    @Test("NFA-DAT-06: Zusammenführen ist kommutativ, assoziativ und idempotent")
    func regelnAlgebraisch() {
        func feld(_ w: String, _ z: Int64, _ g: String) -> Feld { Feld(wert: .text(w), stempel: Stempel(zeit: z, zaehler: 0, geraet: g)) }
        let angelegt = Stempel(zeit: 1, zaehler: 0, geraet: "a")
        let a = Abgleichsstand(eintraege: ["x": Eintrag(art: .aufgabe, angelegt: angelegt, felder: ["bezeichnung": feld("A", 5, "a"), "beschreibung": feld("a", 2, "a")]),
                                          "y": Eintrag(art: .termin, angelegt: angelegt, felder: ["bezeichnung": feld("Y", 3, "a")])])
        let b = Abgleichsstand(eintraege: ["x": Eintrag(art: .aufgabe, angelegt: angelegt, felder: ["bezeichnung": feld("B", 4, "b"), "beschreibung": feld("b", 6, "b")])],
                               loeschvermerke: ["y": Stempel(zeit: 7, zaehler: 0, geraet: "b")])
        let c = Abgleichsstand(eintraege: ["x": Eintrag(art: .aufgabe, angelegt: angelegt, felder: ["bezeichnung": feld("C", 5, "c")]),
                                          "z": Eintrag(art: .vorhaben, angelegt: angelegt, felder: ["bezeichnung": feld("Z", 1, "c")])])
        #expect(a.zusammengefuehrt(mit: b) == b.zusammengefuehrt(mit: a))
        #expect(a.zusammengefuehrt(mit: b).zusammengefuehrt(mit: c) == a.zusammengefuehrt(mit: b.zusammengefuehrt(mit: c)))
        let abc = a.zusammengefuehrt(mit: b).zusammengefuehrt(mit: c)
        #expect(abc.zusammengefuehrt(mit: abc) == abc)
        #expect(abc.zusammengefuehrt(mit: a) == abc)
        // Pro Attribut die spätere Änderung; bei gleicher Zeit entscheidet das Gerät.
        #expect(abc.eintraege["x"]?.felder["bezeichnung"]?.wert == .text("C"))
        #expect(abc.eintraege["x"]?.felder["beschreibung"]?.wert == .text("b"))
        #expect(!abc.lebt("y") && abc.eintraege["y"] == nil, "Löschvermerk ist später als jede Änderung")
    }

    // MARK: Hauptszenario

    @Test("UC-16.5–9: ein Vorhaben mit Aufgabe kommt auf dem anderen Gerät an (FA-ABG-02, NFA-DAT-02)")
    func ankommen() async throws {
        let (ablage, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Testvorhaben Umbau")
        try mac.aufgabe("Offerten einholen", zu: v.id, faellig: Kalendertag(jahr: 2027, monat: 3, tag: 1))
        await mac.abgleichen()
        await iphone.abgleichen()
        let dort = try iphone.v(v.id)
        #expect(dort == (try mac.v(v.id)))
        #expect(dort.aufgaben.first?.bezeichnung == "Offerten einholen")
        // NFA-DAT-06: jedes Gerät schreibt nur seine eigene Datei.
        #expect(ablage.namen == [Geraetebuch.dateiname(mac.bestand.stempel.geraet.kennung), Geraetebuch.dateiname(iphone.bestand.stempel.geraet.kennung)].sorted())
        #expect(iphone.abgleich.probleme.isEmpty)
        #expect(iphone.abgleich.geraete.map(\.geraet.name) == ["Mac"])
    }

    @Test("UC-16.4, A-68: beim ersten Abgleich werden die Daten beider Geräte vereinigt, nichts wird überschrieben")
    func ersterAbgleichVereinigt() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let a = try mac.vorhaben("Testvorhaben Weiterbildung")
        let b = try iphone.vorhaben("Testvorhaben Reiseplanung")
        await mac.abgleichen()
        await iphone.abgleichen()
        await mac.abgleichen()
        #expect(Set(mac.bestand.vorhaben.map(\.id)) == [a.id, b.id])
        #expect(mac.bestand.vorhaben == iphone.bestand.vorhaben)
    }

    @Test("FA-ABG-03, A-64: Änderungen an verschiedenen Angaben bleiben beide erhalten")
    func proAttribut() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Testvorhaben Garten")
        await mac.abgleichen()
        await iphone.abgleichen()
        try mac.bearbeiten(v.id) { $0.ziel = "Beete angelegt" }
        try iphone.bearbeiten(v.id) { $0.kritikalitaet = .tief }
        await mac.abgleichen()
        await iphone.abgleichen()
        await mac.abgleichen()
        for geraet in [mac, iphone] {
            let jetzt = try geraet.v(v.id)
            #expect(jetzt.ziel == "Beete angelegt")
            #expect(jetzt.kritikalitaet == .tief)
        }
    }

    @Test("FA-ABG-03: dieselbe Angabe auf zwei Geräten geändert – die spätere Änderung gilt")
    func spaetereGilt() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Testvorhaben Garten")
        await mac.abgleichen()
        await iphone.abgleichen()
        try mac.bearbeiten(v.id) { $0.ziel = "früher" }
        iphone.zeit.jetzt = mac.zeit.jetzt + 60
        try iphone.bearbeiten(v.id) { $0.ziel = "später" }
        await iphone.abgleichen()
        await mac.abgleichen()
        await iphone.abgleichen()
        #expect(try mac.v(v.id).ziel == "später")
        #expect(try iphone.v(v.id).ziel == "später")
    }

    @Test("A-63: auch mit nachgehender Uhr gewinnt eine Änderung, die nach dem Abgleich gemacht wurde")
    func nachgehendeUhr() async throws {
        let ablage = ArbeitsspeicherAblage()
        let mac = Endgeraet("Mac", ablage: ablage)
        let iphone = Endgeraet("iPhone", ablage: ablage, zeit: Zeitgeber(Date(timeIntervalSince1970: 1_800_000_000 - 3600)))  // eine Stunde nach
        let v = try mac.vorhaben("Testvorhaben Uhr")
        try mac.bearbeiten(v.id) { $0.ziel = "vom Mac" }
        await mac.abgleichen()
        await iphone.abgleichen()
        try iphone.bearbeiten(v.id) { $0.ziel = "vom iPhone, danach" }
        await iphone.abgleichen()
        await mac.abgleichen()
        #expect(try mac.v(v.id).ziel == "vom iPhone, danach")
    }

    // MARK: Entfernen (FA-ABG-04, UC-16.7c)

    @Test("FA-ABG-04: Entferntes wird überall entfernt und kommt nicht zurück")
    func entfernen() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Testvorhaben Umzug")
        let a = try mac.aufgabe("Kisten packen", zu: v.id)
        await mac.abgleichen()
        await iphone.abgleichen()
        iphone.zeit.weiter()
        try iphone.bestand.entfernen(a.id)
        await iphone.abgleichen()
        await mac.abgleichen()
        await iphone.abgleichen()
        await mac.abgleichen()
        #expect(try mac.v(v.id).aufgaben.isEmpty)
        #expect(try iphone.v(v.id).aufgaben.isEmpty)
    }

    @Test("UC-16.7c, Q-INT-01-101: entfernt und danach auf einem anderen Gerät geändert – die spätere Handlung gewinnt")
    func entferntUndSpaeterGeaendert() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Testvorhaben Umzug")
        let a = try mac.aufgabe("Kisten packen", zu: v.id)
        let b = try mac.aufgabe("Möbel verkaufen", zu: v.id)
        await mac.abgleichen()
        await iphone.abgleichen()
        // a: zuerst entfernt (Mac), danach geändert (iPhone) → bleibt mit Änderung.
        try mac.bestand.entfernen(a.id)
        iphone.zeit.jetzt = mac.zeit.jetzt + 30
        var angaben = AufgabeAngaben(try #require(iphone.v(v.id).aufgaben.first { $0.id == a.id }))
        angaben.bezeichnung = "Kisten packen und beschriften"
        try iphone.bestand.bearbeiten(aufgabe: a.id, angaben)
        // b: zuerst geändert (iPhone), danach entfernt (Mac) → entfernt.
        var angabenB = AufgabeAngaben(try #require(iphone.v(v.id).aufgaben.first { $0.id == b.id }))
        angabenB.bezeichnung = "Möbel inserieren"
        try iphone.bestand.bearbeiten(aufgabe: b.id, angabenB)
        mac.zeit.jetzt = iphone.zeit.jetzt + 30
        try mac.bestand.entfernen(b.id)
        await mac.abgleichen()
        await iphone.abgleichen()
        await mac.abgleichen()
        for geraet in [mac, iphone] {
            #expect(try geraet.v(v.id).aufgaben.map(\.bezeichnung) == ["Kisten packen und beschriften"])
        }
    }

    @Test("UC-14.2a mit Abgleich: «Rückgängig» stellt die Aufgabe am selben Platz wieder her, auch nach einem Abgleich")
    func rueckgaengig() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Testvorhaben Reihenfolge")
        let erste = try mac.aufgabe("Erste", zu: v.id)
        try mac.aufgabe("Zweite", zu: v.id)
        let entfernt = try #require(try mac.bestand.entfernen(erste.id))
        await mac.abgleichen()
        mac.zeit.weiter()
        try mac.bestand.wiederherstellen(entfernt)
        await mac.abgleichen()
        await iphone.abgleichen()
        #expect(try mac.v(v.id).aufgaben.map(\.bezeichnung) == ["Erste", "Zweite"])
        #expect(try iphone.v(v.id).aufgaben.map(\.bezeichnung) == ["Erste", "Zweite"])
    }

    // MARK: Mehrere Geräte und Reihenfolge

    @Test("NFA-DAT-02: drei Geräte mit gleichzeitigen Änderungen sehen danach denselben Stand")
    func dreiGeraete() async throws {
        let ablage = ArbeitsspeicherAblage()
        let geraete = [Endgeraet("Mac", ablage: ablage), Endgeraet("iPhone", ablage: ablage), Endgeraet("iPad", ablage: ablage)]
        let v = try geraete[0].vorhaben("Testvorhaben Lehrveranstaltung")
        for g in geraete { await g.abgleichen() }
        for g in geraete { await g.abgleichen() }
        for (i, g) in geraete.enumerated() {
            try g.aufgabe("Aufgabe von Gerät \(i)", zu: v.id)
        }
        try geraete[1].bearbeiten(v.id) { $0.beschreibung = "vom iPhone" }
        for _ in 0..<2 { for g in geraete { await g.abgleichen() } }
        let erwartet = try geraete[0].v(v.id)
        #expect(erwartet.aufgaben.count == 3)
        #expect(erwartet.beschreibung == "vom iPhone")
        for g in geraete { #expect(try g.v(v.id) == erwartet) }
    }

    @Test("A-69: Aufgaben ohne Datum behalten die Reihenfolge ihrer Erfassung")
    func reihenfolge() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Testvorhaben Reihenfolge")
        for titel in ["A", "B", "C"] { try mac.aufgabe(titel, zu: v.id) }
        await mac.abgleichen()
        await iphone.abgleichen()
        #expect(try iphone.v(v.id).aufgabenGeordnet.map(\.bezeichnung) == ["A", "B", "C"])
        #expect(try mac.v(v.id).aufgabenGeordnet.map(\.bezeichnung) == ["A", "B", "C"])
    }

    @Test("UC-16.4a, A-67: doppelte Bezeichnung nach dem Abgleich – beide bleiben und werden gekennzeichnet")
    func doppelteBezeichnung() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let a = try mac.vorhaben("Testvorhaben Fest")
        let b = try iphone.vorhaben("testvorhaben fest")
        await mac.abgleichen()
        await iphone.abgleichen()
        #expect(iphone.bestand.vorhaben.count == 2)
        #expect(iphone.bestand.doppelteBezeichnungen == [a.id, b.id])
        // Beim nächsten Bearbeiten verlangt FA-VOR-18 eine eindeutige Bezeichnung.
        #expect(throws: Erfassungsfehler.self) { try iphone.bearbeiten(b.id) { $0.ziel = "anderes Ziel" } }
        try iphone.bearbeiten(b.id) { $0.bezeichnung = "Testvorhaben Fest 2" }
        #expect(iphone.bestand.doppelteBezeichnungen.isEmpty)
    }

    // MARK: Erweiterungen 6a–7b

    @Test("UC-16.6a: ein noch nicht geladenes Gerätebuch wird genannt und beim nächsten Mal übernommen")
    func nichtGeladen() async throws {
        let (ablage, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Testvorhaben Laden")
        await mac.abgleichen()
        ablage.nichtGeladen = [Geraetebuch.dateiname(mac.bestand.stempel.geraet.kennung)]
        await iphone.abgleichen()
        #expect(iphone.bestand.vorhaben(v.id) == nil)
        #expect(iphone.abgleich.probleme.map(\.meldung) == ["noch nicht geladen"])
        ablage.nichtGeladen = []
        await iphone.abgleichen()
        #expect(iphone.bestand.vorhaben(v.id) != nil)
        #expect(iphone.abgleich.probleme.isEmpty)
    }

    @Test("UC-16.6b: Ordner nicht erreichbar – die Daten auf dem Gerät bleiben benutzbar, der Stand nennt das Problem")
    func nichtErreichbar() async throws {
        let (ablage, mac, _) = zweiGeraete()
        try mac.vorhaben("Testvorhaben Offline")
        ablage.erreichbar = false
        await mac.abgleichen()
        #expect(mac.abgleich.probleme.count == 1)
        #expect(mac.abgleich.zuletzt == nil)
        try mac.vorhaben("Testvorhaben trotzdem")
        #expect(mac.bestand.vorhaben.count == 2)
    }

    @Test("UC-16.7a, A-70: ein Gerätebuch aus einer neueren Version wird nicht übernommen, sondern gemeldet")
    func neueresFormat() async throws {
        let (ablage, mac, _) = zweiGeraete()
        try mac.vorhaben("Testvorhaben Version")
        ablage["geraet-zukunft.json"] = Data(#"{"buchVersion": 99, "geraet": {"kennung": "zukunft", "name": "Neu"}}"#.utf8)
        await mac.abgleichen()
        #expect(mac.abgleich.probleme.map(\.betrifft) == ["geraet-zukunft.json"])
        #expect(mac.bestand.vorhaben.count == 1)
    }

    @Test("UC-16.7b: ein beschädigtes Gerätebuch wird übergangen und nicht verändert")
    func beschaedigt() async throws {
        let (ablage, mac, _) = zweiGeraete()
        try mac.vorhaben("Testvorhaben Defekt")
        let kaputt = Data("{ kein json".utf8)
        ablage["geraet-kaputt.json"] = kaputt
        await mac.abgleichen()
        #expect(mac.abgleich.probleme.map(\.betrifft) == ["geraet-kaputt.json"])
        #expect(ablage["geraet-kaputt.json"] == kaputt)
    }

    @Test("NFA-DAT-06: Konfliktkopien werden nicht als Gerätebuch gelesen")
    func konfliktkopie() {
        #expect(Geraetebuch.istBuch("geraet-abc.json"))
        #expect(!Geraetebuch.istBuch("geraet-abc 2.json"))
        #expect(!Geraetebuch.istBuch("zielgerade.json"))
    }

    // MARK: UC-16.7d Liste in Erinnerungen

    @Test("UC-16.7d, Q-INT-01-101: zwei Listen für dasselbe Vorhaben – die ältere bleibt, die Erinnerungen werden verschoben")
    func doppelteListe() async throws {
        let ablage = ArbeitsspeicherAblage()
        let erinnerungen = NachgebildeteErinnerungen()  // Apple gleicht Erinnerungen selbst ab: beide Geräte sehen dieselben
        let mac = Endgeraet("Mac", ablage: ablage, erinnerungen: erinnerungen)
        let iphone = Endgeraet("iPhone", ablage: ablage, erinnerungen: erinnerungen)
        let v = try mac.vorhaben("Testvorhaben Listen")
        await mac.abgleichen()
        await iphone.abgleichen()
        let a = try mac.aufgabe("Vom Mac", zu: v.id)
        let b = try iphone.aufgabe("Vom iPhone", zu: v.id)
        try await mac.bestand.zurErinnerungMachen(a.id)          // legt Liste 1 an
        iphone.zeit.jetzt = mac.zeit.jetzt + 30
        try await iphone.bestand.zurErinnerungMachen(b.id)       // weiss nichts davon, legt Liste 2 an
        let listeMac = try #require(mac.v(v.id).erinnerungsliste)
        let listeIphone = try #require(iphone.v(v.id).erinnerungsliste)
        #expect(listeMac != listeIphone)
        await mac.abgleichen()
        await iphone.abgleichen()
        await mac.abgleichen()
        #expect(try iphone.v(v.id).erinnerungsliste == listeMac)
        #expect(try mac.v(v.id).erinnerungsliste == listeMac)
        #expect(erinnerungen.listen[listeIphone] == nil, "leere Liste gelöscht")
        #expect(erinnerungen.erinnerungen.allSatisfy { $0.listenKennung == listeMac })
        #expect(try mac.v(v.id).aufgaben.count == 2)
    }

    // MARK: Speicherformat 4 (NFA-DAT-03)

    @Test("NFA-DAT-03: Formatversion 3 wird auf 4 migriert; die Kennung des Geräts bleibt nach dem ersten Abgleich gleich")
    func migrationV3nachV4() async throws {
        let url = try #require(Bundle.module.url(forResource: "format-v3", withExtension: "json", subdirectory: "Formate"))
        let speicher = ArbeitsspeicherSpeicher(daten: try Data(contentsOf: url))
        let ablage = ArbeitsspeicherAblage()
        let erstes = Endgeraet("Mac", ablage: ablage, speicher: speicher)
        let vorher = erstes.bestand.vorhaben
        let kennung = erstes.bestand.stempel.geraet.kennung
        #expect(erstes.bestand.stempel.eintraege.count == vorher.count + vorher.reduce(0) { $0 + $1.aufgaben.count + $1.termine.count + $1.abschlusskriterien.count })
        await erstes.abgleichen()
        let wieder = Endgeraet("Mac", ablage: ablage, speicher: speicher)
        #expect(wieder.bestand.stempel.geraet.kennung == kennung)
        #expect(wieder.bestand.vorhaben == vorher)
        // Ein zweites Gerät erhält denselben Bestand.
        let iphone = Endgeraet("iPhone", ablage: ablage)
        await iphone.abgleichen()
        #expect(iphone.bestand.vorhaben == vorher)
    }

    @Test("NFA-DAT-03: Formatversion 5 wird vollständig gelesen (Beispieldatei)")
    func formatV5() throws {
        let url = try #require(Bundle.module.url(forResource: "format-v5", withExtension: "json", subdirectory: "Formate"))
        let gelesen = try Speicherformat.lesenMitStempeln(try Data(contentsOf: url), neuesGeraet: Geraet(kennung: "neu", name: "Neu"))
        #expect(!gelesen.migriert)
        #expect(gelesen.stempel.geraet == Geraet(kennung: "beispielmac01", name: "Mac"))
        #expect(gelesen.daten.vorhaben.first?.bezeichnung == "Beispielvorhaben Abgleich")
        #expect(gelesen.daten.vorhaben.first?.aufgaben.first?.bezeichnung == "Beispielaufgabe")
        #expect(gelesen.daten.kontakte.first?.vorname == "Lea")
        #expect(gelesen.daten.vorhaben.first?.beteiligungen.first?.rolle == "Anbieterin")
        #expect(gelesen.stempel.loeschvermerke.count == 1)
        #expect(try Speicherformat.lesenMitStempeln(Speicherformat.schreiben(gelesen.daten.vorhaben, kontakte: gelesen.daten.kontakte, stempel: gelesen.stempel),
                                                    neuesGeraet: Geraet(kennung: "neu", name: "Neu")).stempel == gelesen.stempel)
    }

    @Test("UC-16.2: der Name des Geräts lässt sich ändern und erscheint bei den anderen")
    func geraetUmbenennen() async throws {
        let (_, mac, iphone) = zweiGeraete()
        try mac.bestand.geraetUmbenennen("Mac im Büro")
        await mac.abgleichen()
        await iphone.abgleichen()
        #expect(iphone.abgleich.geraete.map(\.geraet.name) == ["Mac im Büro"])
    }

    @Test("A-65: nach einer eigenen Änderung stösst der Bestand den Abgleich an")
    func anstossen() async throws {
        let (ablage, mac, _) = zweiGeraete()
        mac.abgleich.verzoegerung = .milliseconds(10)
        try mac.vorhaben("Testvorhaben Anstossen")
        for _ in 0..<200 where ablage.namen.isEmpty {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(ablage.namen == [Geraetebuch.dateiname(mac.bestand.stempel.geraet.kennung)])
    }

    // MARK: Kontakte (UC-05 mit UC-16)

    @Test("UC-16.7 mit UC-05: Kontakte und Beteiligungen kommen auf das andere Gerät")
    func kontakteAbgleichen() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Beispielvorhaben Kontakte")
        mac.zeit.weiter()
        let lea = try await mac.bestand.kontaktAnlegen(KontaktAngaben(vorname: "Lea", firma: "Beispiel AG"), rolle: "Anbieterin", zu: v.id)
        await mac.abgleichen()
        await iphone.abgleichen()
        #expect(iphone.bestand.kontakte == mac.bestand.kontakte)
        #expect(iphone.bestand.beteiligte(in: v.id).map(\.kontakt.id) == [lea.id])
        #expect(try iphone.v(v.id).beteiligungen.first?.rolle == "Anbieterin")
    }

    @Test("FA-ABG-03 mit UC-05: verschiedene Angaben desselben Kontakts auf zwei Geräten werden beide übernommen")
    func kontaktProAngabe() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Beispielvorhaben Kontakte")
        let lea = try await mac.bestand.kontaktAnlegen(KontaktAngaben(vorname: "Lea"), zu: v.id)
        await mac.abgleichen()
        await iphone.abgleichen()
        mac.zeit.weiter()
        try mac.bestand.kontaktAendern(lea.id, KontaktAngaben(vorname: "Lea", telefon: "000 000 00 01"))
        iphone.zeit.weiter()
        try iphone.bestand.kontaktAendern(lea.id, KontaktAngaben(vorname: "Lea", email: "lea@example.org"))
        await mac.abgleichen()
        await iphone.abgleichen()
        await mac.abgleichen()
        let erwartet = (telefon: "000 000 00 01", email: "lea@example.org")
        for geraet in [mac, iphone] {
            let k = try #require(geraet.bestand.kontakt(lea.id))
            #expect(k.telefon == erwartet.telefon && k.email == erwartet.email)
        }
    }

    @Test("FA-ABG-04 mit UC-05: ein gelöschter Kontakt verschwindet auch auf dem anderen Gerät")
    func kontaktLoeschen() async throws {
        let (_, mac, iphone) = zweiGeraete()
        let v = try mac.vorhaben("Beispielvorhaben Kontakte")
        let lea = try await mac.bestand.kontaktAnlegen(KontaktAngaben(vorname: "Lea"), zu: v.id)
        await mac.abgleichen()
        await iphone.abgleichen()
        iphone.zeit.weiter()
        try iphone.bestand.kontaktLoeschen(lea.id, aus: v.id)
        await iphone.abgleichen()
        await mac.abgleichen()
        #expect(mac.bestand.kontakte.isEmpty)
        #expect(try mac.v(v.id).beteiligungen.isEmpty)
    }

    @Test("FA-KON-13 mit UC-16: «nicht mehr im Adressbuch» gilt nur auf dem Gerät, das es feststellt")
    func nichtImAdressbuchBleibtLokal() async throws {
        let ablage = ArbeitsspeicherAblage()
        let eintrag = Adressbucheintrag(kennung: "mac-1", vorname: "Beispiel", nachname: "Kontakt")
        let mac = Endgeraet("Mac", ablage: ablage, adressbuch: AdressbuchFake(eintraege: [eintrag]))
        // Auf dem iPhone hat derselbe Eintrag eine andere Kennung (Kennungen gelten je Gerät).
        let iphone = Endgeraet("iPhone", ablage: ablage, adressbuch: AdressbuchFake(eintraege: [Adressbucheintrag(kennung: "iphone-1", vorname: "Beispiel", nachname: "Kontakt")]))
        let v = try mac.vorhaben("Beispielvorhaben Kontakte")
        let k = try mac.bestand.verlinken(eintrag, mit: v.id)
        await mac.abgleichen()
        await iphone.abgleichen()
        await iphone.bestand.kontakteAbgleichen()
        #expect(iphone.bestand.kontakt(k.id)?.nichtImAdressbuch == true)
        await iphone.abgleichen()
        await mac.abgleichen()
        #expect(mac.bestand.kontakt(k.id)?.nichtImAdressbuch == false)
        #expect(mac.bestand.kontakt(k.id)?.anzeigename == iphone.bestand.kontakt(k.id)?.anzeigename)
    }

    @Test("NFA-DAT-03: Formatversion 4 (Kontakte) wird auf Version 5 migriert, ohne Daten zu verlieren")
    func migrationV4nachV5() throws {
        let url = try #require(Bundle.module.url(forResource: "format-v4", withExtension: "json", subdirectory: "Formate"))
        let gelesen = try Speicherformat.lesenMitStempeln(try Data(contentsOf: url), neuesGeraet: Geraet(kennung: "neu", name: "Neu"))
        #expect(gelesen.migriert)
        #expect(gelesen.daten.kontakte.count == 2)
        for k in gelesen.daten.kontakte { #expect(gelesen.stempel.eintraege[k.id.uuidString]?.art == .kontakt) }
        #expect(try Projektion.daten(aus: gelesen.stempel.stand(fuer: gelesen.daten), bisher: gelesen.daten) == gelesen.daten)
    }

}
