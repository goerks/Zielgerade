import Foundation

/// DM-Gerät: ein Gerät, das am Abgleich teilnimmt (UC-16).
public struct Geraet: Codable, Equatable, Hashable, Sendable {
    /// Eindeutige Kennung der Installation; Teil jedes Stempels und des Dateinamens des Gerätebuchs.
    public var kennung: String
    /// Name im Stand des Abgleichs, z. B. «iPhone» (FA-ABG-05).
    public var name: String

    public init(kennung: String, name: String) {
        self.kennung = kennung
        self.name = name
    }

    /// Kurze, zufällige Kennung für eine neue Installation.
    public static func neueKennung() -> String {
        String(UUID().uuidString.replacingOccurrences(of: "-", with: "").prefix(12)).lowercased()
    }
}

/// Ein anderes Gerät, wie es zuletzt im Abgleichsordner gesehen wurde (DM-Gerät.zuletztAbgeglichen).
public struct BekanntesGeraet: Codable, Equatable, Sendable, Identifiable {
    public var geraet: Geraet
    /// Wann es sein Gerätebuch zuletzt geschrieben hat.
    public var zuletztGeschrieben: Date

    public var id: String { geraet.kennung }

    public init(geraet: Geraet, zuletztGeschrieben: Date) {
        self.geraet = geraet
        self.zuletztGeschrieben = zuletztGeschrieben
    }
}

/// Die Stempel eines Eintrags im eigenen Bestand.
public struct Eintragsstempel: Codable, Equatable, Sendable {
    public var art: Eintragsart
    public var angelegt: Stempel
    public var felder: [String: Stempel]

    public init(art: Eintragsart, angelegt: Stempel, felder: [String: Stempel]) {
        self.art = art
        self.angelegt = angelegt
        self.felder = felder
    }
}

/// Die Buchhaltung des Abgleichs im eigenen Bestand (Speicherformat 4): Gerät, Uhr, Stempel pro Attribut und Löschvermerke.
/// Die Werte selbst stehen in den Vorhaben; zusammen ergeben sie den `Abgleichsstand` (Datenmodell «Angaben für den Abgleich»).
public struct Stempelbuch: Codable, Equatable, Sendable {
    public var geraet: Geraet
    public var uhr: Uhr
    public var eintraege: [String: Eintragsstempel]
    public var loeschvermerke: [String: Stempel]
    /// Die anderen Geräte, deren Gerätebücher zuletzt gelesen wurden (FA-ABG-05).
    public var andereGeraete: [String: BekanntesGeraet]

    public init(geraet: Geraet, uhr: Uhr? = nil, eintraege: [String: Eintragsstempel] = [:], loeschvermerke: [String: Stempel] = [:],
                andereGeraete: [String: BekanntesGeraet] = [:]) {
        self.geraet = geraet
        self.uhr = uhr ?? Uhr(geraet: geraet.kennung)
        self.eintraege = eintraege
        self.loeschvermerke = loeschvermerke
        self.andereGeraete = andereGeraete
    }

    /// Stempel für einen Bestand ohne Abgleich (Migration auf Version 5, NFA-DAT-03): Zeit 0, damit jede echte Änderung später ist;
    /// der Zähler hält die bisherige Reihenfolge fest (Vorhaben neueste zuerst, untergeordnete wie gespeichert, A-69).
    public static func migriert(_ daten: Bestandsdaten, geraet: Geraet) -> Stempelbuch {
        var buch = Stempelbuch(geraet: geraet)
        var zaehler = 0
        func stempel() -> Stempel {
            zaehler += 1
            return Stempel(zeit: 0, zaehler: zaehler, geraet: geraet.kennung)
        }
        let werte = (try? Projektion.werte(aus: daten)) ?? [:]
        func eintragen(_ id: UUID) {
            guard let w = werte[id.uuidString] else { return }
            let s = stempel()
            buch.eintraege[id.uuidString] = Eintragsstempel(art: w.art, angelegt: s, felder: w.felder.mapValues { _ in s })
        }
        daten.kontakte.forEach { eintragen($0.id) }
        for v in daten.vorhaben.reversed() {
            eintragen(v.id)
            v.abschlusskriterien.forEach { eintragen($0.id) }
            v.aufgaben.forEach { eintragen($0.id) }
            v.termine.forEach { eintragen($0.id) }
            v.logbuch.forEach { eintragen($0.id) }
        }
        return buch
    }

    /// Eine Änderung am eigenen Bestand stempeln: geänderte Attribute erhalten einen neuen Stempel,
    /// entfernte Einträge einen Löschvermerk (FA-ABG-03, FA-ABG-04).
    public mutating func erfassen(alt: Bestandsdaten, neu: Bestandsdaten, jetzt: Date) throws {
        let vorher = try Projektion.werte(aus: alt)
        let nachher = try Projektion.werte(aus: neu)
        guard vorher != nachher else { return }
        let s = uhr.naechster(jetzt: jetzt)
        for (id, w) in nachher {
            if let a = vorher[id], var meta = eintraege[id] {
                for name in Set(a.felder.keys).union(w.felder.keys) where (a.felder[name] ?? .null) != (w.felder[name] ?? .null) {
                    meta.felder[name] = s
                }
                eintraege[id] = meta
            } else {
                // Neu oder wiederhergestellt («Rückgängig»): alle Attribute sind jetzt gesetzt; die spätere Handlung gewinnt.
                let angelegt = eintraege[id]?.angelegt ?? s
                eintraege[id] = Eintragsstempel(art: w.art, angelegt: angelegt, felder: w.felder.mapValues { _ in s })
                loeschvermerke[id] = nil
            }
        }
        // Die Stempel entfernter Einträge bleiben, damit «Rückgängig» den Eintrag an seinem Platz wiederherstellt (A-69).
        for id in vorher.keys where nachher[id] == nil {
            loeschvermerke[id] = s
        }
    }

    /// Der abgleichbare Stand aus Werten und Stempeln. Fehlt ein Stempel, gilt der früheste mögliche.
    public func stand(fuer daten: Bestandsdaten) throws -> Abgleichsstand {
        let ersatz = Stempel(zeit: 0, zaehler: 0, geraet: geraet.kennung)
        var stand = Abgleichsstand(loeschvermerke: loeschvermerke)
        for (id, w) in try Projektion.werte(aus: daten) {
            let meta = eintraege[id]
            var felder: [String: Feld] = [:]
            for name in Set(w.felder.keys).union(meta.map { Array($0.felder.keys) } ?? []) {
                felder[name] = Feld(wert: w.felder[name] ?? .null, stempel: meta?.felder[name] ?? ersatz)
            }
            stand.eintraege[id] = Eintrag(art: w.art, angelegt: meta?.angelegt ?? ersatz, felder: felder)
        }
        return stand
    }

    /// Die Stempel eines zusammengeführten Stands übernehmen.
    public mutating func uebernehmen(_ stand: Abgleichsstand) {
        eintraege = eintraege.filter { stand.loeschvermerke[$0.key] != nil && !stand.lebt($0.key) }
        for (id, eintrag) in stand.eintraege where stand.lebt(id) {
            eintraege[id] = Eintragsstempel(art: eintrag.art, angelegt: eintrag.angelegt, felder: eintrag.felder.mapValues(\.stempel))
        }
        loeschvermerke = stand.loeschvermerke
        if let juengster = stand.juengsterStempel { uhr.beobachten(juengster) }
    }
}
