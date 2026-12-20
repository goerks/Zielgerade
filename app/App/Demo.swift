#if DEBUG
import Foundation
import ZielgeradeKern

/// Fiktive Beispieldaten für Bildschirmfotos aus der CI (Startargument `-demo`). Keine echten Projektdaten.
@MainActor
enum Demo {
    static func bestand() -> Bestand {
        let erinnerungen = NachgebildeteErinnerungen()
        let bestand = Bestand(speicher: ArbeitsspeicherSpeicher(), erinnerungen: erinnerungen)
        let heute = Date.now
        func tag(_ tage: Int) -> Kalendertag { Kalendertag(Calendar.current.date(byAdding: .day, value: tage, to: heute) ?? heute) }
        func zeit(_ tage: Int, _ stunde: Int) -> Date {
            let datum = Calendar.current.date(byAdding: .day, value: tage, to: heute) ?? heute
            return Calendar.current.date(bySettingHour: stunde, minute: 0, second: 0, of: datum) ?? datum
        }

        var reise = VorhabenEntwurf()
        reise.bezeichnung = "Wanderwoche in den Bergen"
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

        var Renovation = VorhabenEntwurf()
        Renovation.bezeichnung = "Renovation Liegenschaft"
        Renovation.ziel = "Eine Renovation auf dem Dach realisieren, gemeinsam beschlossen und mit Förderbeiträgen finanziert."
        Renovation.beschreibung = "Dach mit Südausrichtung, Batteriespeicher optional. Entscheid an der Versammlung."
        Renovation.startdatum = tag(-10)
        Renovation.abschlusskriterien = ["Anlage ist am Netz", "Förderbeiträge sind verteilt"]
        if let neu = try? bestand.anlegen(Renovation) {
            _ = try? bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Offerten vergleichen", beschreibung: "Mindestens drei Anbieter", faelligkeitsdatum: tag(3), prioritaet: .hoch), zu: neu.id)
            // UC-12: zwei Aufgaben als Erinnerungen in der Liste des Vorhabens (nachgebildet, keine echten Daten).
            let liste = erinnerungen.listeAnlegen("Renovation Liegenschaft")
            let gesuch = try? erinnerungen.neu(ErinnerungsDaten(titel: "Fördergesuch einreichen", faellig: tag(8), prioritaet: .mittel), liste: liste)
            let netz = try? erinnerungen.neu(ErinnerungsDaten(titel: "Netzanschluss anmelden", notizen: "Formular beim Elektrizitätswerk"), liste: liste)
            try? bestand.verlinken([gesuch, netz].compactMap { $0 }, zu: neu.id)
            _ = try? bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Anforderungen zusammenstellen", faelligkeitsdatum: tag(12)), zu: neu.id)
            if let referenzen = try? bestand.hinzufuegen(AufgabeEntwurf(bezeichnung: "Referenzen einholen"), zu: neu.id) {
                try? bestand.erledigtUmschalten(referenzen.id)  // UC-04: erledigte am Ende
            }
            _ = try? bestand.hinzufuegen(TerminEntwurf(bezeichnung: "Versammlung der Eigentümer", beginn: zeit(14, 19)), zu: neu.id)
            _ = try? bestand.hinzufuegen(TerminEntwurf(bezeichnung: "Besichtigung mit Anbieter", beginn: zeit(6, 10)), zu: neu.id)
        }

        var modul = VorhabenEntwurf()
        modul.bezeichnung = "Neues Kurs"
        _ = try? bestand.anlegen(modul)
        return bestand
    }
}
#endif
