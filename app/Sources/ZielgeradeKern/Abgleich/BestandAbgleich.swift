import Foundation

/// Ergebnis des Zusammenführens (UC-16.7–8).
public struct Zusammenfuehrung: Equatable, Sendable {
    /// Hat sich am eigenen Bestand etwas geändert?
    public var geaendert: Bool
    /// Vorhaben, deren Liste in Erinnerungen durch die eines anderen Geräts ersetzt wurde (UC-16.7d, Q-INT-01-101).
    public var listenwechsel: [(vorhaben: Vorhaben.ID, alt: String, neu: String)]

    public static func == (a: Zusammenfuehrung, b: Zusammenfuehrung) -> Bool {
        a.geaendert == b.geaendert && a.listenwechsel.map { "\($0.vorhaben)\($0.alt)\($0.neu)" } == b.listenwechsel.map { "\($0.vorhaben)\($0.alt)\($0.neu)" }
    }
}

extension Bestand {
    /// UC-16.5: das eigene Gerätebuch. Ein neues oder migriertes Stempelbuch wird vorher gespeichert,
    /// damit die Kennung des Geräts über Neustarts gleich bleibt.
    public func geraetebuch(jetzt: Date = .now) throws -> Geraetebuch {
        if ladefehler != nil { throw Speicherfehler.schreibschutz }
        if stempelUngesichert { try sichern(daten, stempel) }
        return Geraetebuch(geraet: stempel.geraet, geschriebenAm: jetzt, stand: try stempel.stand(fuer: daten))
    }

    /// UC-16.7–8: Gerätebücher anderer Geräte mit dem eigenen Stand zusammenführen und speichern, falls sich etwas ändert.
    /// Das eigene Buch und Bücher mit der eigenen Kennung werden übergangen.
    @discardableResult
    public func zusammenfuehren(mit buecher: [Geraetebuch]) throws -> Zusammenfuehrung {
        if ladefehler != nil { throw Speicherfehler.schreibschutz }
        let andere = buecher.filter { $0.geraet.kennung != stempel.geraet.kennung }
        var stand = try stempel.stand(fuer: daten)
        for buch in andere { stand = stand.zusammengefuehrt(mit: buch.stand) }
        let neu = Projektion.daten(aus: stand, bisher: daten)
        var buch = stempel
        buch.uebernehmen(stand)
        for b in andere where (buch.andereGeraete[b.geraet.kennung]?.zuletztGeschrieben ?? .distantPast) <= b.geschriebenAm {
            buch.andereGeraete[b.geraet.kennung] = BekanntesGeraet(geraet: b.geraet, zuletztGeschrieben: b.geschriebenAm)
        }
        var wechsel: [(Vorhaben.ID, String, String)] = []
        for v in neu.vorhaben {
            if let alt = vorhaben(v.id)?.erinnerungsliste, let liste = v.erinnerungsliste, alt != liste {
                wechsel.append((v.id, alt, liste))
            }
        }
        let geaendert = neu != daten
        if geaendert || buch != stempel {
            try sichern(neu, buch)
        }
        return Zusammenfuehrung(geaendert: geaendert, listenwechsel: wechsel)
    }

    /// UC-16.2: Name dieses Geräts im Abgleich ändern.
    public func geraetUmbenennen(_ name: String) throws {
        let bereinigt = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !bereinigt.isEmpty, bereinigt != stempel.geraet.name else { return }
        if ladefehler != nil { throw Speicherfehler.schreibschutz }
        var buch = stempel
        buch.geraet.name = bereinigt
        try sichern(daten, buch)
    }

    /// UC-16.4a, A-67: Vorhaben, deren Bezeichnung nach dem Abgleich mehrfach vorkommt. Beim nächsten Bearbeiten
    /// verlangt die Prüfung der Bezeichnung (FA-VOR-18) eine eindeutige.
    public var doppelteBezeichnungen: Set<Vorhaben.ID> {
        var je: [String: [Vorhaben.ID]] = [:]
        for v in vorhaben {
            je[Bezeichnungsregel.vergleichswert(v.bezeichnung), default: []].append(v.id)
        }
        return Set(je.values.filter { $0.count > 1 }.flatMap { $0 })
    }

    /// UC-16.7d2–3: Erinnerungen der ersetzten Liste in die gültige Liste verschieben und die leere Liste löschen.
    /// Gelingt es nicht (z. B. kein Zugriff oder Liste auf diesem Gerät unbekannt), bleibt alles, wie es ist.
    public func listenZusammenlegen(_ wechsel: [(vorhaben: Vorhaben.ID, alt: String, neu: String)]) async {
        guard let quelle = erinnerungen, quelle.hatZugriff else { return }
        for w in wechsel {
            try? await quelle.listeZusammenlegen(von: w.alt, nach: w.neu)
        }
        if !wechsel.isEmpty { await abgleichen() }
    }
}
