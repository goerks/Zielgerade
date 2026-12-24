#if DEBUG
import Foundation
import ZielgeradeKern

/// Fiktive Beispieldaten für Bildschirmfotos aus der CI (Startargument `-demo`). Keine echten Projektdaten.
@MainActor
enum Demo {
    static func bestand() -> Bestand {
        let erinnerungen = NachgebildeteErinnerungen()
        let bestand = Bestand(speicher: ArbeitsspeicherSpeicher(), erinnerungen: erinnerungen, adressbuch: adressbuch())
        let heute = Date.now
        func tag(_ tage: Int) -> Kalendertag { Kalendertag(Calendar.current.date(byAdding: .day, value: tage, to: heute) ?? heute) }
        func zeit(_ tage: Int, _ stunde: Int) -> Date {
            let datum = Calendar.current.date(byAdding: .day, value: tage, to: heute) ?? heute
            return Calendar.current.date(bySettingHour: stunde, minute: 0, second: 0, of: datum) ?? datum
        }

        var reise = VorhabenEntwurf()
        reise.bezeichnung = "Reiseplanung Wanderwoche"
        reise.ziel = "Eine Woche wandern, ohne Arbeit."
        reise.startdatum = tag(120)
        reise.geplantesEnde = tag(127)
        reise.kritikalitaet = .tief
        _ = try? bestand.anlegen(reise)

        var weiterbildung = VorhabenEntwurf()
        weiterbildung.bezeichnung = "Abschlussarbeit Weiterbildung"
        weiterbildung.ziel = "Die Arbeit fristgerecht abgeben und bestehen."
        weiterbildung.startdatum = tag(-30)
        weiterbildung.geplantesEnde = tag(150)
        weiterbildung.abschlusskriterien = ["Arbeit ist abgegeben", "Arbeit ist bestanden"]
        weiterbildung.kritikalitaet = .mittel
        if let neu = try? bestand.anlegen(weiterbildung) {
            _ = try? bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Gliederung erstellen", faelligkeitsdatum: tag(5)), zu: neu.id)
            _ = try? bestand.hinzufuegen(TerminEntwurf(bezeichnung: "Besprechung mit der Betreuung", beginn: zeit(9, 14)), zu: neu.id)
        }

        var renovation = VorhabenEntwurf()
        renovation.bezeichnung = "Renovation Gemeinschaftsraum"
        renovation.ziel = "Raum bis Ende Mai nutzbar, Kosten im Budget."
        renovation.beschreibung = "Boden, Wände und Beleuchtung erneuern. Entscheid an der Versammlung der Eigentümergemeinschaft."
        renovation.startdatum = tag(-10)
        renovation.abschlusskriterien = ["Raum ist nutzbar", "Schlussabrechnung ist verteilt"]
        if let neu = try? bestand.anlegen(renovation) {
            _ = try? bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Offerten vergleichen", beschreibung: "Mindestens drei Handwerksbetriebe", faelligkeitsdatum: tag(3), prioritaet: .hoch), zu: neu.id)
            // UC-12: zwei Aufgaben als Erinnerungen in der Liste des Vorhabens (nachgebildet, keine echten Daten).
            let liste = erinnerungen.listeAnlegen("Renovation Gemeinschaftsraum")
            let gesuch = try? erinnerungen.neu(ErinnerungsDaten(titel: "Fördergesuch einreichen", faellig: tag(8), prioritaet: .mittel), liste: liste)
            let netz = try? erinnerungen.neu(ErinnerungsDaten(titel: "Elektriker beauftragen", notizen: "Offerte liegt bei der Verwaltung"), liste: liste)
            try? bestand.verlinken([gesuch, netz].compactMap { $0 }, zu: neu.id)
            _ = try? bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Anforderungen zusammenstellen", faelligkeitsdatum: tag(12)), zu: neu.id)
            if let referenzen = try? bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Referenzen einholen"), zu: neu.id) {
                try? bestand.erledigtUmschalten(referenzen.id)  // UC-04: erledigte am Ende
            }
            _ = try? bestand.hinzufuegen(TerminEntwurf(bezeichnung: "Versammlung der Eigentümergemeinschaft", beginn: zeit(14, 19)), zu: neu.id)
            _ = try? bestand.hinzufuegen(TerminEntwurf(bezeichnung: "Besichtigung mit Handwerker", beginn: zeit(6, 10)), zu: neu.id)
        }

        var kurs = VorhabenEntwurf()
        kurs.bezeichnung = "Kurs überarbeiten"
        _ = try? bestand.anlegen(kurs)
        return bestand
    }

    /// Nachgebildetes Adressbuch mit erfundenen, neutralen Einträgen (UC-05; Demo und UI-Tests).
    static func adressbuch() -> AdressbuchFake {
        AdressbuchFake(eintraege: [
            Adressbucheintrag(kennung: "adr-lea", vorname: "Lea", nachname: "Muster", firma: "Atelier Muster"),
            Adressbucheintrag(kennung: "adr-luca", vorname: "Luca", nachname: "Beispiel"),
            Adressbucheintrag(kennung: "adr-funke", firma: "Elektro Funke AG"),
            Adressbucheintrag(kennung: "adr-nora", vorname: "Nora", nachname: "Probst"),
        ])
    }

    /// UC-05: Kontakte im Vorhaben «Renovation Gemeinschaftsraum» wie im Mockup, ein verlinkter und zwei nur in Zielgerade.
    /// Asynchron, weil das Anlegen über das Adressbuch gehen kann; läuft beim Start (`Start.vorbereiten`).
    static func kontakte(_ bestand: Bestand) async {
        guard let renovation = bestand.vorhaben.first(where: { $0.bezeichnung == "Renovation Gemeinschaftsraum" }),
              bestand.beteiligte(in: renovation.id).isEmpty else { return }
        if let lea = await bestand.adressbuch?.suchen("Lea Muster").first,
           let kontakt = try? bestand.verlinken(lea, mit: renovation.id) {
            try? bestand.rolleAendern(kontakt: kontakt.id, in: renovation.id, rolle: "Architektin")
        }
        _ = try? await bestand.kontaktAnlegen(KontaktAngaben(firma: "Schreinerei Holzwerk", telefon: "000 000 00 00"),
                                              rolle: "Anbieter", zu: renovation.id)
        let sandra = try? await bestand.kontaktAnlegen(KontaktAngaben(vorname: "Sandra", nachname: "Vogel", email: "sandra@example.com"),
                                                       rolle: "Verwaltung", zu: renovation.id)
        // UC-17: zwei Logbuch-Einträge, einer mit Beteiligter und Verknüpfungen, einer mit Vorschlägen.
        let gestern = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
        var rueckruf = LogbuchEntwurf(zeitpunkt: Calendar.current.date(byAdding: .hour, value: -5, to: gestern) ?? gestern)
        rueckruf.art = .telefonat
        rueckruf.titel = "Rückruf Verwaltung"
        rueckruf.beschreibung = "Die Offerte des Elektrikers liegt vor. Die Schlüssel für die Besichtigung sind bereit."
        rueckruf.beteiligte = [sandra?.id].compactMap { $0 }
        if let v = bestand.vorhaben(renovation.id) {
            rueckruf.verknuepfungen = (v.aufgaben.filter { $0.bezeichnung == "Elektriker beauftragen" }.map(\.id)
                + v.termine.filter { $0.bezeichnung == "Besichtigung mit Handwerker" }.map(\.id)).map { Logbuchverknuepfung(ziel: $0) }
        }
        rueckruf.neu = [NeuerEckpunkt(bezeichnung: "Schlüssel abholen", faelligkeitsdatum: Kalendertag(Calendar.current.date(byAdding: .day, value: 5, to: .now) ?? .now))]
        _ = try? await bestand.logbuchSichern(rueckruf, in: renovation.id)
        var farben = LogbuchEntwurf(zeitpunkt: Calendar.current.date(byAdding: .hour, value: -2, to: .now) ?? .now)
        farben.art = .email
        farben.titel = "Farbkonzept erhalten"
        farben.beschreibung = "Lea Muster hat zwei Vorschläge für die Farben geschickt. Variante 2 gefällt besser. Ich muss bis Freitag Rückmeldung geben."
        _ = try? await bestand.logbuchSichern(farben, in: renovation.id)
    }
}
#endif
