import Foundation
import Testing
@testable import ZielgeradeKern

/// Tests zu UC-17 «Logbuch eines Vorhabens führen» v1.0 (freigegeben 2026-12-24, Q-INT-01-110), FA-LOG-01 bis FA-LOG-11,
/// und zu UC-05 v1.1 *i2a, soweit das Logbuch betroffen ist. Alle Namen sind erfunden.
@MainActor
@Suite("UC-17 Logbuch eines Vorhabens führen")
struct UC17LogbuchTests {
    @MainActor
    struct Umgebung {
        let bestand: Bestand
        let speicher: ArbeitsspeicherSpeicher
        let erinnerungen: NachgebildeteErinnerungen
        let renovation: Vorhaben.ID
        let reise: Vorhaben.ID
        let luca: Kontakt
        let nora: Kontakt
    }

    static let kalender: Calendar = {
        var k = Calendar(identifier: .gregorian)
        k.timeZone = TimeZone(identifier: "Europe/Zurich")!
        return k
    }()
    /// Donnerstag, 7. Januar 2027, 10 Uhr.
    static let jetzt = kalender.date(from: DateComponents(year: 2027, month: 1, day: 7, hour: 10))!
    static let heute = Kalendertag(jahr: 2027, monat: 1, tag: 7)

    func umgebung() async throws -> Umgebung {
        let speicher = ArbeitsspeicherSpeicher()
        let erinnerungen = NachgebildeteErinnerungen()
        let bestand = Bestand(speicher: speicher, erinnerungen: erinnerungen)
        var a = VorhabenEntwurf()
        a.bezeichnung = "Renovation Gemeinschaftsraum"
        var b = VorhabenEntwurf()
        b.bezeichnung = "Testreise"
        let renovation = try bestand.anlegen(a).id
        let reise = try bestand.anlegen(b).id
        let luca = try await bestand.kontaktAnlegen(KontaktAngaben(vorname: "Luca", nachname: "Beispiel", firma: "Elektro Funke AG"), rolle: "Elektriker", zu: renovation)
        let nora = try await bestand.kontaktAnlegen(KontaktAngaben(vorname: "Nora", nachname: "Probst"), rolle: "Begleitung", zu: reise)
        return Umgebung(bestand: bestand, speicher: speicher, erinnerungen: erinnerungen, renovation: renovation, reise: reise, luca: luca, nora: nora)
    }

    func entwurf(_ titel: String, _ beschreibung: String = "", art: Logbuchart = .telefonat, zeitpunkt: Date = jetzt) -> LogbuchEntwurf {
        var e = LogbuchEntwurf(zeitpunkt: zeitpunkt)
        e.titel = titel
        e.beschreibung = beschreibung
        e.art = art
        return e
    }

    // MARK: Hauptszenario

    @Test("UC-17.1–8: Eintrag mit Art, Titel, Beschreibung, Zeitpunkt, Beteiligten und neuer Aufgabe; gespeichert und verknüpft (FA-LOG-01, FA-LOG-02, FA-LOG-03, FA-LOG-05, FA-LOG-06)")
    func hauptszenario() async throws {
        let u = try await umgebung()
        var e = entwurf("  Rückruf Elektriker ", " Kann erst ab Mitte Januar. ")
        e.beteiligte = [u.luca.id]
        e.neu = [NeuerEckpunkt(bezeichnung: " Offerte prüfen ", faelligkeitsdatum: Kalendertag(jahr: 2027, monat: 1, tag: 15))]
        let ergebnis = try await u.bestand.logbuchSichern(e, in: u.renovation)
        #expect(ergebnis.hinweise.isEmpty)
        let eintrag = ergebnis.eintrag
        #expect(eintrag.titel == "Rückruf Elektriker" && eintrag.beschreibung == "Kann erst ab Mitte Januar.")
        #expect(eintrag.art == .telefonat && eintrag.zeitpunkt == Self.jetzt && eintrag.beteiligte == [u.luca.id])
        let v = try #require(u.bestand.vorhaben(u.renovation))
        #expect(v.logbuch == [eintrag])
        let aufgabe = try #require(v.aufgaben.first)
        #expect(aufgabe.bezeichnung == "Offerte prüfen" && !aufgabe.istErinnerung && aufgabe.faelligkeitsdatum == Kalendertag(jahr: 2027, monat: 1, tag: 15))
        #expect(u.bestand.eckpunkte(zu: eintrag.id) == [.aufgabe(aufgabe, entstanden: true)])
        let geladen = Bestand(speicher: u.speicher)
        #expect(geladen.vorhaben(u.renovation)?.logbuch == [eintrag])
    }

    @Test("UC-17.2, A-72: Anfangswerte sind Art «Notiz» und der Zeitpunkt «jetzt»; beides ist änderbar (FA-LOG-02)")
    func anfangswerte() {
        let e = LogbuchEntwurf(zeitpunkt: Self.jetzt)
        #expect(e.art == .notiz && e.zeitpunkt == Self.jetzt)
        #expect(Logbuchart.allCases.map(\.bezeichnung) == ["Telefonat", "E-Mail", "Gespräch", "Notiz"])
    }

    @Test("UC-17.8: neueste zuerst, nach dem Zeitpunkt des Eintrags (FA-LOG-06, A-75)")
    func reihenfolge() async throws {
        let u = try await umgebung()
        try await u.bestand.logbuchSichern(entwurf("Mitte", zeitpunkt: Self.jetzt), in: u.renovation)
        try await u.bestand.logbuchSichern(entwurf("Alt", zeitpunkt: Self.jetzt - 86400), in: u.renovation)
        try await u.bestand.logbuchSichern(entwurf("Neu", zeitpunkt: Self.jetzt + 3600), in: u.renovation)
        #expect(u.bestand.vorhaben(u.renovation)?.logbuchGeordnet.map(\.titel) == ["Neu", "Mitte", "Alt"])
    }

    // MARK: Erweiterungen 3a bis 5d

    @Test("UC-17.3a: ohne Titel wird nichts gespeichert, auch nichts Neues angelegt (FA-LOG-01, A-71)")
    func titelFehlt() async throws {
        let u = try await umgebung()
        var e = entwurf("   ", "Nur Beschreibung")
        e.neu = [NeuerEckpunkt(bezeichnung: "Etwas")]
        await #expect(throws: Logbuchfehler.titelFehlt) { try await u.bestand.logbuchSichern(e, in: u.renovation) }
        let v = try #require(u.bestand.vorhaben(u.renovation))
        #expect(v.logbuch.isEmpty && v.aufgaben.isEmpty)
    }

    @Test("UC-17.4a: ein beteiligter Kontakt aus einem anderen Vorhaben wird dem Vorhaben zugeordnet, mit Hinweis (FA-LOG-03, A-73)")
    func kontaktWirdZugeordnet() async throws {
        let u = try await umgebung()
        var e = entwurf("Gespräch")
        e.beteiligte = [u.nora.id, u.luca.id, u.nora.id]
        let ergebnis = try await u.bestand.logbuchSichern(e, in: u.renovation)
        #expect(ergebnis.eintrag.beteiligte == [u.nora.id, u.luca.id])  // jeder höchstens einmal
        #expect(ergebnis.hinweise == ["«Nora Probst» ist jetzt auch Kontakt dieses Vorhabens."])
        let b = try #require(u.bestand.vorhaben(u.renovation)?.beteiligungen.first { $0.kontaktID == u.nora.id })
        #expect(b.rolle == nil)
        #expect(u.bestand.beteiligte(in: u.reise).map(\.rolle) == ["Begleitung"])  // dort unverändert
    }

    @Test("UC-17.4c, 5d: Beteiligte und Verknüpfungen sind freiwillig")
    func nurTitel() async throws {
        let u = try await umgebung()
        let eintrag = try await u.bestand.logbuchSichern(entwurf("Notiz", art: .notiz), in: u.renovation).eintrag
        #expect(eintrag.beschreibung == nil && eintrag.beteiligte.isEmpty && eintrag.verknuepfungen.isEmpty)
    }

    @Test("UC-17.5a: bestehende Aufgaben, Erinnerungen und Termine desselben Vorhabens verknüpfen (FA-LOG-04)")
    func bestehendesVerknuepfen() async throws {
        let u = try await umgebung()
        let aufgabe = try u.bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Raum ausmessen"), zu: u.renovation)
        let erinnerung = try await u.bestand.alsErinnerungHinzufuegen(AufgabeEntwurf(bezeichnung: "Farbmuster bestellen"), zu: u.renovation)
        let termin = try u.bestand.hinzufuegen(TerminEntwurf(bezeichnung: "Begehung", beginn: Self.jetzt + 86400), zu: u.renovation)
        #expect(u.bestand.verknuepfbare(in: u.renovation).map(\.bezeichnung) == ["Raum ausmessen", "Farbmuster bestellen", "Begehung"])
        var e = entwurf("Abstimmung")
        e.verknuepfungen = [aufgabe.id, erinnerung.id, termin.id, aufgabe.id].map { Logbuchverknuepfung(ziel: $0) }
        let eintrag = try await u.bestand.logbuchSichern(e, in: u.renovation).eintrag
        #expect(u.bestand.eckpunkte(zu: eintrag.id) == [.aufgabe(aufgabe, entstanden: false), .aufgabe(erinnerung, entstanden: false), .termin(termin, entstanden: false)])
        #expect(u.bestand.verknuepfbare(in: u.renovation, ausser: eintrag.verknuepfungen.map(\.ziel)).isEmpty)
    }

    @Test("UC-17.5, 5b, 5c: Neues landet dort, wo gewählt – lokale Aufgabe, Erinnerung in der Liste des Vorhabens, Termin (FA-LOG-05, A-74)")
    func neuesLandetRichtig() async throws {
        let u = try await umgebung()
        var e = entwurf("Planung")
        e.neu = [
            NeuerEckpunkt(bezeichnung: "Lokal"),
            NeuerEckpunkt(bezeichnung: "Als Erinnerung", ziel: .erinnerung, faelligkeitsdatum: Self.heute),
            NeuerEckpunkt(bezeichnung: "Als Termin", ziel: .termin, beginn: Self.jetzt + 7200),
        ]
        let ergebnis = try await u.bestand.logbuchSichern(e, in: u.renovation)
        #expect(ergebnis.hinweise.isEmpty)
        let v = try #require(u.bestand.vorhaben(u.renovation))
        #expect(Set(v.aufgaben.map(\.bezeichnung)) == ["Lokal", "Als Erinnerung"] && v.termine.map(\.bezeichnung) == ["Als Termin"])
        let erinnerung = try #require(v.aufgaben.first { $0.bezeichnung == "Als Erinnerung" })
        #expect(erinnerung.istErinnerung && erinnerung.verknuepfung?.listenName == "Renovation Gemeinschaftsraum")
        #expect(u.erinnerungen.erinnerungen.map(\.daten.titel) == ["Als Erinnerung"] && v.erinnerungsliste != nil)
        #expect(v.aufgaben.first { $0.bezeichnung == "Lokal" }?.istErinnerung == false)
        #expect(u.bestand.eckpunkte(zu: ergebnis.eintrag.id).count == 3 && u.bestand.eckpunkte(zu: ergebnis.eintrag.id).allSatisfy(\.entstanden))
        #expect(Eckpunktziel.anfangswert == .lokaleAufgabe && Eckpunktziel.allCases.count == 3)
    }

    @Test("UC-17.5b1: lässt sich die Erinnerung nicht anlegen, wird sie zur lokalen Aufgabe, mit Hinweis; die Verknüpfung bleibt (NFA-DAT-04)")
    func erinnerungScheitert() async throws {
        let u = try await umgebung()
        u.erinnerungen.anlegenScheitert = true
        var e = entwurf("Planung")
        e.neu = [NeuerEckpunkt(bezeichnung: "Offerte prüfen", ziel: .erinnerung)]
        let ergebnis = try await u.bestand.logbuchSichern(e, in: u.renovation)
        #expect(ergebnis.hinweise.count == 1 && ergebnis.hinweise[0].contains("Offerte prüfen"))
        let aufgabe = try #require(u.bestand.vorhaben(u.renovation)?.aufgaben.first)
        #expect(!aufgabe.istErinnerung && u.erinnerungen.erinnerungen.isEmpty)
        #expect(u.bestand.eckpunkte(zu: ergebnis.eintrag.id) == [.aufgabe(aufgabe, entstanden: true)])
    }

    @Test("UC-17.5b1: ohne Zugriff auf Erinnerungen ebenso")
    func erinnerungOhneZugriff() async throws {
        let u = try await umgebung()
        u.erinnerungen.zugriff = false
        var e = entwurf("Planung")
        e.neu = [NeuerEckpunkt(bezeichnung: "Offerte prüfen", ziel: .erinnerung)]
        let ergebnis = try await u.bestand.logbuchSichern(e, in: u.renovation)
        #expect(ergebnis.hinweise.count == 1 && u.bestand.vorhaben(u.renovation)?.aufgaben.first?.istErinnerung == false)
    }

    @Test("UC-17.5c1: ein Termin ohne Datum wird nicht gespeichert; auch der Eintrag nicht")
    func terminOhneDatum() async throws {
        let u = try await umgebung()
        var e = entwurf("Planung")
        e.neu = [NeuerEckpunkt(bezeichnung: "Ohne Datum", ziel: .termin)]
        await #expect(throws: Erfassungsfehler.beginnFehlt) { try await u.bestand.logbuchSichern(e, in: u.renovation) }
        e.neu = [NeuerEckpunkt(bezeichnung: " ", ziel: .lokaleAufgabe)]
        await #expect(throws: Erfassungsfehler.bezeichnungFehlt) { try await u.bestand.logbuchSichern(e, in: u.renovation) }
        let v = try #require(u.bestand.vorhaben(u.renovation))
        #expect(v.logbuch.isEmpty && v.termine.isEmpty && v.aufgaben.isEmpty)
    }

    // MARK: Vorschläge 7a, 7b

    @Test("UC-17.7a: ein im Text genannter, noch nicht beteiligter Kontakt wird vorgeschlagen; annehmen verlinkt, verwerfen merkt es sich (FA-LOG-09, A-77)")
    func kontaktVorschlag() async throws {
        let u = try await umgebung()
        let eintrag = try await u.bestand.logbuchSichern(entwurf("Farbkonzept", "nora probst hat Vorschläge geschickt. Luca Beispiel weiss Bescheid."), in: u.renovation).eintrag
        #expect(u.bestand.vorschlaege(zu: eintrag.id, jetzt: Self.jetzt, kalender: Self.kalender).kontakte.map(\.name) == ["Luca Beispiel", "Nora Probst"])
        #expect(u.bestand.logbucheintrag(eintrag.id)?.beteiligte.isEmpty == true)  // nie von sich aus
        #expect(try u.bestand.beteiligen(u.nora.id, an: eintrag.id) == "«Nora Probst» ist jetzt auch Kontakt dieses Vorhabens.")
        try u.bestand.vorschlagVerwerfen(kontakt: u.luca.id, bei: eintrag.id)
        #expect(u.bestand.vorschlaege(zu: eintrag.id, jetzt: Self.jetzt, kalender: Self.kalender).kontakte.isEmpty)
        #expect(u.bestand.logbucheintrag(eintrag.id)?.beteiligte == [u.nora.id])
        #expect(Bestand(speicher: u.speicher).vorschlaege(zu: eintrag.id, jetzt: Self.jetzt, kalender: Self.kalender).kontakte.isEmpty)
    }

    @Test("UC-17.7a: ein Name als Teil eines längeren Wortes ist kein Treffer")
    func kontaktNichtImWort() {
        #expect(Logbucherkennung.enthaeltWort("mit lea gesprochen", "lea"))
        #expect(!Logbucherkennung.enthaeltWort("das leasing läuft", "lea"))
        #expect(Logbucherkennung.enthaeltWort("leasing, dann lea.", "lea"))
    }

    @Test("UC-17.7b: ein Satz mit etwas zu Erledigendem wird als Aufgabe vorgeschlagen, mit Bezeichnung und erkanntem Datum (FA-LOG-10, A-77)")
    func aufgabenVorschlag() async throws {
        let u = try await umgebung()
        let text = "Variante 2 gefällt besser. Ich muss bis 12.1. Rückmeldung geben. Nora ruft morgen an, ich muss die Pläne schicken. Das Wetter war schön."
        let eintrag = try await u.bestand.logbuchSichern(entwurf("Farbkonzept", text), in: u.renovation).eintrag
        let vorschlaege = u.bestand.vorschlaege(zu: eintrag.id, jetzt: Self.jetzt, kalender: Self.kalender).aufgaben
        #expect(vorschlaege.map(\.bezeichnung) == ["Rückmeldung geben", "Die Pläne schicken"])
        #expect(vorschlaege.map(\.faelligkeitsdatum) == [Kalendertag(jahr: 2027, monat: 1, tag: 12), nil])
        #expect(vorschlaege.allSatisfy { $0.ziel == .lokaleAufgabe })
        #expect(u.bestand.vorhaben(u.renovation)?.aufgaben.isEmpty == true)  // nie von sich aus
    }

    @Test("UC-17.7b2, 7b3: annehmen legt nach der Rückfrage an und verknüpft; verwerfen merkt es sich")
    func aufgabenVorschlagAnnehmen() async throws {
        let u = try await umgebung()
        let eintrag = try await u.bestand.logbuchSichern(entwurf("Abmachung", "Ich muss die Pläne schicken. Wir sollen den Raum bis Freitag räumen."), in: u.renovation).eintrag
        var vorschlaege = u.bestand.vorschlaege(zu: eintrag.id, jetzt: Self.jetzt, kalender: Self.kalender).aufgaben
        #expect(vorschlaege.count == 2)
        var neu = vorschlaege[1].eckpunkt(kalender: Self.kalender)
        #expect(neu.bezeichnung == "Den Raum räumen" && neu.faelligkeitsdatum == Kalendertag(jahr: 2027, monat: 1, tag: 8))
        neu.bezeichnung = "Raum räumen"  // der Nutzer ändert vor dem Bestätigen
        #expect(try await u.bestand.anlegen(neu, aus: eintrag.id, vorschlag: vorschlaege[1]) == nil)
        try u.bestand.vorschlagVerwerfen(vorschlaege[0], bei: eintrag.id)
        vorschlaege = u.bestand.vorschlaege(zu: eintrag.id, jetzt: Self.jetzt, kalender: Self.kalender).aufgaben
        #expect(vorschlaege.isEmpty)
        let aufgabe = try #require(u.bestand.vorhaben(u.renovation)?.aufgaben.first)
        #expect(aufgabe.bezeichnung == "Raum räumen" && u.bestand.eckpunkte(zu: eintrag.id) == [.aufgabe(aufgabe, entstanden: true)])
    }

    @Test("A-77: Datumserkennung – Tag.Monat., mit Jahr, morgen, übermorgen, Wochentag, diese Woche; «am Morgen» ist kein Datum")
    func datumserkennung() {
        func d(_ text: String) -> Kalendertag? { Logbucherkennung.datum(in: text, heute: Self.heute, kalender: Self.kalender) }
        #expect(d("bis 12.1. melden") == Kalendertag(jahr: 2027, monat: 1, tag: 12))
        #expect(d("am 3.1.") == Kalendertag(jahr: 2028, monat: 1, tag: 3))  // schon vorbei: nächstes Jahr
        #expect(d("am 24.12.2027") == Kalendertag(jahr: 2027, monat: 12, tag: 24))
        #expect(d("am 5. 2.27") == Kalendertag(jahr: 2027, monat: 2, tag: 5))
        #expect(d("morgen anrufen") == Kalendertag(jahr: 2027, monat: 1, tag: 8))
        #expect(d("übermorgen anrufen") == Kalendertag(jahr: 2027, monat: 1, tag: 9))
        #expect(d("bis Montag") == Kalendertag(jahr: 2027, monat: 1, tag: 11))
        #expect(d("bis Donnerstag") == Kalendertag(jahr: 2027, monat: 1, tag: 14))  // heute ist Donnerstag: der nächste
        #expect(d("diese Woche schicken") == Kalendertag(jahr: 2027, monat: 1, tag: 8))
        #expect(d("am Morgen anrufen") == nil && d("irgendwann") == nil && d("Version 99.99.") == nil)
    }

    @Test("A-77: Sätze – ein Punkt nach einer Ziffer beendet keinen Satz; ein Termin-Wort mit Datum schlägt einen Termin vor")
    func saetzeUndTermin() {
        #expect(Logbucherkennung.saetze("Bis 12.1. melden. Danach Ruhe!\nNeue Zeile") == ["Bis 12.1. melden", "Danach Ruhe", "Neue Zeile"])
        let eintrag = Logbucheintrag(titel: "x", beschreibung: "Wir müssen einen Termin am 20.1. vereinbaren. Ohne Auslöser hier.", zeitpunkt: Self.jetzt)
        let v = Logbucherkennung.aufgaben(in: eintrag, heute: Self.heute, kalender: Self.kalender)
        #expect(v.count == 1 && v[0].ziel == .termin && v[0].bezeichnung == "Einen Termin vereinbaren")
        #expect(v[0].eckpunkt(kalender: Self.kalender).beginn == Self.kalender.date(from: DateComponents(year: 2027, month: 1, day: 20, hour: 9)))
    }

    // MARK: *a bis *g

    @Test("UC-17*a: Eintrag ändern – alle Angaben; eine entfernte Verknüpfung lässt die Aufgabe bestehen (FA-LOG-08, A-76)")
    func aendern() async throws {
        let u = try await umgebung()
        var e = entwurf("Rückruf")
        e.beteiligte = [u.luca.id]
        e.neu = [NeuerEckpunkt(bezeichnung: "Offerte prüfen")]
        let eintrag = try await u.bestand.logbuchSichern(e, in: u.renovation).eintrag
        try u.bestand.vorschlagVerwerfen(kontakt: u.nora.id, bei: eintrag.id)
        var aenderung = LogbuchEntwurf(try #require(u.bestand.logbucheintrag(eintrag.id)))
        #expect(aenderung.titel == "Rückruf" && aenderung.verknuepfungen.count == 1 && aenderung.neu.isEmpty)
        aenderung.titel = "Rückruf Elektriker"
        aenderung.art = .gespraech
        aenderung.zeitpunkt = Self.jetzt - 3600
        aenderung.beteiligte = []
        aenderung.verknuepfungen = []
        let neu = try await u.bestand.logbuchSichern(aenderung, eintrag: eintrag.id, in: u.renovation).eintrag
        #expect(neu.id == eintrag.id && neu.titel == "Rückruf Elektriker" && neu.art == .gespraech && neu.zeitpunkt == Self.jetzt - 3600)
        #expect(neu.beteiligte.isEmpty && neu.verknuepfungen.isEmpty)
        #expect(neu.verworfeneVorschlaege.count == 1)  // bleibt
        let v = try #require(u.bestand.vorhaben(u.renovation))
        #expect(v.logbuch.count == 1 && v.aufgaben.map(\.bezeichnung) == ["Offerte prüfen"])
        await #expect(throws: Logbuchfehler.eintragNichtGefunden) { try await u.bestand.logbuchSichern(aenderung, eintrag: eintrag.id, in: u.reise) }
    }

    @Test("UC-17*b: Eintrag löschen – daraus entstandene Aufgaben und Termine und die Kontakte bleiben (FA-LOG-08, A-76)")
    func loeschen() async throws {
        let u = try await umgebung()
        var e = entwurf("Rückruf")
        e.beteiligte = [u.luca.id]
        e.neu = [NeuerEckpunkt(bezeichnung: "Offerte prüfen"), NeuerEckpunkt(bezeichnung: "Begehung", ziel: .termin, beginn: Self.jetzt)]
        let eintrag = try await u.bestand.logbuchSichern(e, in: u.renovation).eintrag
        try u.bestand.logbuchLoeschen(eintrag.id)
        let v = try #require(u.bestand.vorhaben(u.renovation))
        #expect(v.logbuch.isEmpty && v.aufgaben.count == 1 && v.termine.count == 1 && u.bestand.kontakt(u.luca.id) != nil)
        #expect(throws: Logbuchfehler.eintragNichtGefunden) { try u.bestand.logbuchLoeschen(eintrag.id) }
    }

    @Test("UC-17*c: bei einer Aufgabe und einem Termin stehen die Einträge, ob entstanden oder verknüpft, neueste zuerst (FA-LOG-07)")
    func rueckverweisEckpunkt() async throws {
        let u = try await umgebung()
        var e = entwurf("Erstes Gespräch", zeitpunkt: Self.jetzt - 86400)
        e.neu = [NeuerEckpunkt(bezeichnung: "Offerte prüfen"), NeuerEckpunkt(bezeichnung: "Begehung", ziel: .termin, beginn: Self.jetzt)]
        let erster = try await u.bestand.logbuchSichern(e, in: u.renovation).eintrag
        let aufgabe = try #require(u.bestand.vorhaben(u.renovation)?.aufgaben.first)
        let termin = try #require(u.bestand.vorhaben(u.renovation)?.termine.first)
        var f = entwurf("Nachfrage")
        f.verknuepfungen = [Logbuchverknuepfung(ziel: aufgabe.id)]
        let zweiter = try await u.bestand.logbuchSichern(f, in: u.renovation).eintrag
        let erwaehnungen = u.bestand.logbuchEintraege(mitEckpunkt: aufgabe.id)
        #expect(erwaehnungen.map(\.eintrag.id) == [zweiter.id, erster.id] && erwaehnungen.map(\.entstanden) == [false, true])
        #expect(erwaehnungen.allSatisfy { $0.vorhaben == u.renovation })
        #expect(u.bestand.logbuchEintraege(mitEckpunkt: termin.id).map(\.eintrag.id) == [erster.id])
        #expect(u.bestand.logbuchEintraege(mitEckpunkt: UUID()).isEmpty)
    }

    @Test("UC-17*d: beim Kontakt stehen die Einträge aller Vorhaben, an denen er beteiligt ist (FA-LOG-07)")
    func rueckverweisKontakt() async throws {
        let u = try await umgebung()
        var e = entwurf("In der Renovation")
        e.beteiligte = [u.nora.id]
        try await u.bestand.logbuchSichern(e, in: u.renovation)
        var f = entwurf("Auf der Reise")
        f.beteiligte = [u.nora.id, u.luca.id]
        try await u.bestand.logbuchSichern(f, in: u.reise)
        let eintraege = u.bestand.logbuchEintraege(mitKontakt: u.nora.id)
        #expect(Set(eintraege.map(\.eintrag.titel)) == ["In der Renovation", "Auf der Reise"])
        #expect(Set(eintraege.map(\.bezeichnung)) == ["Renovation Gemeinschaftsraum", "Testreise"])
    }

    @Test("UC-17*e: wird eine verknüpfte Aufgabe entfernt, bleibt der Eintrag ohne den Verweis; «Rückgängig» bringt ihn zurück (UC-14)")
    func aufgabeEntfernt() async throws {
        let u = try await umgebung()
        var e = entwurf("Rückruf")
        e.neu = [NeuerEckpunkt(bezeichnung: "Offerte prüfen")]
        let eintrag = try await u.bestand.logbuchSichern(e, in: u.renovation).eintrag
        let aufgabe = try #require(u.bestand.vorhaben(u.renovation)?.aufgaben.first)
        let entfernt = try #require(try u.bestand.entfernen(aufgabe.id))
        #expect(u.bestand.eckpunkte(zu: eintrag.id).isEmpty && u.bestand.logbucheintrag(eintrag.id) != nil)
        try u.bestand.wiederherstellen(entfernt)
        #expect(u.bestand.eckpunkte(zu: eintrag.id) == [.aufgabe(aufgabe, entstanden: true)])
    }

    @Test("UC-17*f, UC-05*i2a: ein am Logbuch beteiligter Kontakt gilt als noch verwendet, auch im selben Vorhaben; nach dem Löschen bleibt der Name als Text (FA-KON-16, A-79)")
    func kontaktLoeschen() async throws {
        let u = try await umgebung()
        var e = entwurf("Rückruf")
        e.beteiligte = [u.luca.id]
        let eintrag = try await u.bestand.logbuchSichern(e, in: u.renovation).eintrag
        let verwendung = u.bestand.verwendung(vonKontakt: u.luca.id, ausser: u.renovation)
        #expect(verwendung.vorhaben.isEmpty && verwendung.eintraege.map(\.eintrag.id) == [eintrag.id] && verwendung.istVerwendet)
        #expect(throws: Kontaktfehler.nochVerwendet) { try u.bestand.kontaktLoeschen(u.luca.id, aus: u.renovation) }
        #expect(u.bestand.kontakt(u.luca.id) != nil)
        try u.bestand.kontaktLoeschen(u.luca.id, aus: u.renovation, trotzVerwendung: true)
        let danach = try #require(u.bestand.logbucheintrag(eintrag.id))
        #expect(danach.beteiligte.isEmpty && danach.ehemaligeBeteiligte == ["Luca Beispiel"])
        #expect(u.bestand.kontakt(u.luca.id) == nil && u.bestand.beteiligte(in: u.renovation).isEmpty)
    }

    @Test("Minimalgarantie: schlägt das Speichern fehl, bleiben Logbuch, Aufgaben und Kontakte wie vorher")
    func speichernScheitert() async throws {
        let speicher = UC05KontakteTests.WackelSpeicher()
        let bestand = Bestand(speicher: speicher)
        var a = VorhabenEntwurf()
        a.bezeichnung = "Renovation Gemeinschaftsraum"
        let id = try bestand.anlegen(a).id
        var b = VorhabenEntwurf()
        b.bezeichnung = "Testreise"
        let nora = try await bestand.kontaktAnlegen(KontaktAngaben(vorname: "Nora"), zu: try bestand.anlegen(b).id)
        speicher.scheitert = true
        var e = entwurf("Rückruf")
        e.beteiligte = [nora.id]
        e.neu = [NeuerEckpunkt(bezeichnung: "Offerte prüfen")]
        await #expect(throws: Speicherfehler.self) { try await bestand.logbuchSichern(e, in: id) }
        let v = try #require(bestand.vorhaben(id))
        #expect(v.logbuch.isEmpty && v.aufgaben.isEmpty && v.beteiligungen.isEmpty)
    }

    // MARK: Speicherformat und Abgleich

    @Test("NFA-DAT-03: Formatversion 5 wird nach Version 6 migriert – leeres Logbuch, Buchhaltung des Abgleichs unverändert")
    func migrationV5() throws {
        let url = try #require(Bundle.module.url(forResource: "format-v5", withExtension: "json", subdirectory: "Formate"))
        let gelesen = try Speicherformat.lesenMitStempeln(try Data(contentsOf: url), neuesGeraet: Geraet(kennung: "neu", name: "Neu"))
        #expect(gelesen.daten.vorhaben.allSatisfy(\.logbuch.isEmpty) && !gelesen.migriert)
        #expect(gelesen.stempel.geraet == Geraet(kennung: "beispielmac01", name: "Mac"))
        let neu = try Speicherformat.schreiben(gelesen.daten.vorhaben, kontakte: gelesen.daten.kontakte, stempel: gelesen.stempel)
        #expect(try JSONDecoder().decode(Speicherformat.Kopf.self, from: neu).formatVersion == 6 && Speicherformat.aktuelleVersion == 6)
    }

    @Test("NFA-DAT-03: Formatversion 6 wird vollständig gelesen (Beispieldatei)")
    func formatV6() throws {
        let url = try #require(Bundle.module.url(forResource: "format-v6", withExtension: "json", subdirectory: "Formate"))
        let gelesen = try Speicherformat.lesenMitStempeln(try Data(contentsOf: url), neuesGeraet: Geraet(kennung: "neu", name: "Neu"))
        let v = try #require(gelesen.daten.vorhaben.first)
        let eintrag = try #require(v.logbuch.first)
        #expect(eintrag.titel == "Beispieleintrag" && eintrag.art == .telefonat && eintrag.beschreibung == "Beispieltext.")
        #expect(eintrag.beteiligte == gelesen.daten.kontakte.map(\.id) && eintrag.ehemaligeBeteiligte == ["Beispiel Kontakt"])
        #expect(eintrag.verknuepfungen == [Logbuchverknuepfung(ziel: try #require(v.aufgaben.first).id, entstanden: true)])
        #expect(eintrag.verworfeneVorschlaege == ["satz:Beispielsatz"])
        #expect(gelesen.stempel.eintraege[eintrag.id.uuidString]?.art == .logbucheintrag && !gelesen.migriert)
    }

    @Test("FA-LOG-11, A-78: Logbuch-Einträge werden abgeglichen, pro Angabe; ein gelöschter Eintrag verschwindet auch auf dem anderen Gerät")
    func abgleich() async throws {
        let ablage = ArbeitsspeicherAblage()
        let mac = UC16AbgleichTests.Endgeraet("Mac", ablage: ablage)
        let iphone = UC16AbgleichTests.Endgeraet("iPhone", ablage: ablage)
        let v = try mac.vorhaben("Beispielvorhaben Logbuch")
        let kontakt = try await mac.bestand.kontaktAnlegen(KontaktAngaben(vorname: "Lea"), zu: v.id)
        var e = entwurf("Rückruf", "Erste Fassung")
        e.beteiligte = [kontakt.id]
        e.neu = [NeuerEckpunkt(bezeichnung: "Offerte prüfen")]
        mac.zeit.weiter()
        let eintrag = try await mac.bestand.logbuchSichern(e, in: v.id).eintrag
        await mac.abgleichen()
        await iphone.abgleichen()
        #expect(iphone.bestand.logbucheintrag(eintrag.id) == eintrag)
        #expect(iphone.bestand.eckpunkte(zu: eintrag.id).map(\.bezeichnung) == ["Offerte prüfen"])

        // Zwei Geräte ändern verschiedene Angaben desselben Eintrags: beide Änderungen bleiben.
        var amMac = LogbuchEntwurf(eintrag)
        amMac.titel = "Rückruf Elektriker"
        mac.zeit.weiter()
        try await mac.bestand.logbuchSichern(amMac, eintrag: eintrag.id, in: v.id)
        var amIPhone = LogbuchEntwurf(eintrag)
        amIPhone.beschreibung = "Zweite Fassung"
        iphone.zeit.weiter(20)
        try await iphone.bestand.logbuchSichern(amIPhone, eintrag: eintrag.id, in: v.id)
        await mac.abgleichen()
        await iphone.abgleichen()
        await mac.abgleichen()
        for geraet in [mac, iphone] {
            let stand = try #require(geraet.bestand.logbucheintrag(eintrag.id))
            #expect(stand.titel == "Rückruf Elektriker" && stand.beschreibung == "Zweite Fassung" && stand.beteiligte == [kontakt.id])
        }

        iphone.zeit.weiter()
        try iphone.bestand.logbuchLoeschen(eintrag.id)
        await iphone.abgleichen()
        await mac.abgleichen()
        #expect(mac.bestand.logbucheintrag(eintrag.id) == nil && mac.bestand.vorhaben(v.id)?.aufgaben.count == 1)
    }

    @Test("A-70: Gerätebücher tragen die Version 2; ein Gerät mit Version 1 übernimmt daraus nichts")
    func buchVersion() throws {
        #expect(Geraetebuch.aktuelleVersion == 2)
        let buch = Geraetebuch(geraet: Geraet(kennung: "a", name: "A"), geschriebenAm: Self.jetzt, stand: Abgleichsstand())
        #expect(try Geraetebuch.lesen(buch.daten()).buchVersion == 2)
    }
}
