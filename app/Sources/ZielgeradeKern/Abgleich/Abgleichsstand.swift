import Foundation

// Abgleich zwischen Geräten (UC-16 v1.0, ADR-0012): Stempel, Einträge und die Regeln zum Zusammenführen.
// Plattformunabhängig und unter Linux getestet (NFA-DAT-06). Später mit CloudKit unverändert weiterverwendet (NFA-DAT-07).

/// Änderungsstempel (A-63): Zeit, Zähler und Gerät. Geordnet zuerst nach Zeit, dann Zähler, dann Gerät,
/// damit alle Geräte bei gleicher Zeit zum gleichen Ergebnis kommen.
public struct Stempel: Codable, Hashable, Comparable, Sendable, CustomStringConvertible {
    /// Millisekunden seit 1970 (Uhr des Geräts, nie kleiner als ein schon gesehener Stempel).
    public var zeit: Int64
    public var zaehler: Int
    public var geraet: String

    public init(zeit: Int64, zaehler: Int, geraet: String) {
        self.zeit = zeit
        self.zaehler = zaehler
        self.geraet = geraet
    }

    public static func < (a: Stempel, b: Stempel) -> Bool {
        (a.zeit, a.zaehler, a.geraet) < (b.zeit, b.zaehler, b.geraet)
    }

    public var description: String { "\(zeit).\(zaehler)@\(geraet)" }
}

/// Hybride logische Uhr eines Geräts (A-63): Ein neuer Stempel ist immer später als jeder, den das Gerät schon kennt,
/// auch wenn die Uhr des Geräts nachgeht.
public struct Uhr: Codable, Equatable, Sendable {
    public var geraet: String
    public private(set) var letzter: Stempel?

    public init(geraet: String, letzter: Stempel? = nil) {
        self.geraet = geraet
        self.letzter = letzter
    }

    public mutating func naechster(jetzt: Date) -> Stempel {
        let ms = Int64((jetzt.timeIntervalSince1970 * 1000).rounded(.down))
        let neu: Stempel
        if let letzter, letzter.zeit >= ms {
            neu = Stempel(zeit: letzter.zeit, zaehler: letzter.zaehler + 1, geraet: geraet)
        } else {
            neu = Stempel(zeit: ms, zaehler: 0, geraet: geraet)
        }
        letzter = neu
        return neu
    }

    /// Einen Stempel eines anderen Geräts zur Kenntnis nehmen.
    public mutating func beobachten(_ stempel: Stempel) {
        if let letzter, (stempel.zeit, stempel.zaehler) <= (letzter.zeit, letzter.zaehler) { return }
        letzter = Stempel(zeit: stempel.zeit, zaehler: stempel.zaehler, geraet: geraet)
    }
}

/// Art eines abgeglichenen Eintrags (heute abgeglichene Entitäten, Datenmodell «Angaben für den Abgleich»).
public enum Eintragsart: String, Codable, Sendable, CaseIterable {
    case vorhaben, abschlusskriterium, aufgabe, termin, kontakt, logbucheintrag
}

/// Ein Attribut mit seinem Wert und dem Stempel seiner letzten Änderung (A-64).
public struct Feld: Codable, Equatable, Sendable {
    public var wert: JSONWert
    public var stempel: Stempel

    public init(wert: JSONWert, stempel: Stempel) {
        self.wert = wert
        self.stempel = stempel
    }
}

/// Ein Eintrag (Vorhaben, Aufgabe, …) mit allen Attributen. Untergeordnete Einträge tragen das Attribut `vorhaben`.
public struct Eintrag: Codable, Equatable, Sendable {
    public var art: Eintragsart
    /// Wann der Eintrag angelegt wurde; ordnet Einträge ohne andere Reihenfolge (A-69).
    public var angelegt: Stempel
    public var felder: [String: Feld]

    public init(art: Eintragsart, angelegt: Stempel, felder: [String: Feld]) {
        self.art = art
        self.angelegt = angelegt
        self.felder = felder
    }

    /// Die letzte Änderung am Eintrag.
    public var juengster: Stempel {
        felder.values.map(\.stempel).reduce(angelegt) { max($0, $1) }
    }
}

/// Der abgleichbare Stand eines Geräts: alle lebenden Einträge und die Löschvermerke (FA-ABG-04).
/// Das Zusammenführen ist kommutativ, assoziativ und idempotent: Reihenfolge und Wiederholung ändern das Ergebnis nicht (NFA-DAT-02, NFA-DAT-06).
public struct Abgleichsstand: Codable, Equatable, Sendable {
    /// Schlüssel: Kennung des Eintrags.
    public var eintraege: [String: Eintrag]
    /// Schlüssel: Kennung des entfernten Eintrags; Wert: wann er entfernt wurde.
    public var loeschvermerke: [String: Stempel]

    public init(eintraege: [String: Eintrag] = [:], loeschvermerke: [String: Stempel] = [:]) {
        self.eintraege = eintraege
        self.loeschvermerke = loeschvermerke
    }

    /// Attribute mit eigener Regel (A-64, Q-INT-01-101).
    enum Regel {
        /// Mehrfachwerte werden vereinigt (gelöste Erinnerungen, A-41).
        static let vereinigen: Set<String> = ["geloesteErinnerungen"]
        /// Bei zwei verschiedenen Werten gilt der frühere (Liste in Erinnerungen, UC-16.7d1, Q-INT-01-101).
        static let frueherGilt: Set<String> = ["erinnerungsliste"]
    }

    /// Lebt der Eintrag? Ein Löschvermerk gilt nur, wenn er später ist als jede Änderung des Eintrags:
    /// Die spätere Handlung gewinnt (UC-16.7c, Q-INT-01-101).
    public func lebt(_ id: String) -> Bool {
        guard let eintrag = eintraege[id] else { return false }
        guard let entfernt = loeschvermerke[id] else { return true }
        return eintrag.juengster > entfernt
    }

    /// Der jüngste Stempel im Stand (für die Uhr).
    public var juengsterStempel: Stempel? {
        (eintraege.values.map(\.juengster) + loeschvermerke.values).max()
    }

    /// UC-16.7: diesen Stand mit dem eines anderen Geräts zusammenführen.
    public func zusammengefuehrt(mit anderer: Abgleichsstand) -> Abgleichsstand {
        var ergebnis = Abgleichsstand()
        for id in Set(eintraege.keys).union(anderer.eintraege.keys) {
            switch (eintraege[id], anderer.eintraege[id]) {
            case let (a?, b?): ergebnis.eintraege[id] = Self.zusammengefuehrt(a, b)
            case let (a?, nil): ergebnis.eintraege[id] = a
            case let (nil, b?): ergebnis.eintraege[id] = b
            case (nil, nil): break
            }
        }
        ergebnis.loeschvermerke = loeschvermerke.merging(anderer.loeschvermerke) { max($0, $1) }
        return ergebnis.bereinigt()
    }

    /// Entfernte Einträge nicht weitertragen; der Löschvermerk genügt.
    func bereinigt() -> Abgleichsstand {
        var neu = self
        for id in loeschvermerke.keys where eintraege[id] != nil && !lebt(id) {
            neu.eintraege[id] = nil
        }
        return neu
    }

    static func zusammengefuehrt(_ a: Eintrag, _ b: Eintrag) -> Eintrag {
        var felder: [String: Feld] = [:]
        for name in Set(a.felder.keys).union(b.felder.keys) {
            switch (a.felder[name], b.felder[name]) {
            case let (x?, y?): felder[name] = feld(name, x, y)
            case let (x?, nil): felder[name] = x
            case let (nil, y?): felder[name] = y
            case (nil, nil): break
            }
        }
        // Art und Anlage sind bei derselben Kennung gleich; bei Abweichung entscheidet die feste Ordnung.
        let art = a.angelegt <= b.angelegt ? a.art : b.art
        return Eintrag(art: art, angelegt: min(a.angelegt, b.angelegt), felder: felder)
    }

    static func feld(_ name: String, _ x: Feld, _ y: Feld) -> Feld {
        if x == y { return x }
        if Regel.vereinigen.contains(name) {
            return Feld(wert: vereinigt(x.wert, y.wert), stempel: max(x.stempel, y.stempel))
        }
        if Regel.frueherGilt.contains(name), x.wert != .null, y.wert != .null, x.wert != y.wert {
            return frueher(x, y)
        }
        return spaeter(x, y)
    }

    /// Die spätere Änderung gilt (FA-ABG-03); bei gleichem Stempel entscheidet der Wert (feste Ordnung).
    static func spaeter(_ x: Feld, _ y: Feld) -> Feld {
        if x.stempel != y.stempel { return x.stempel > y.stempel ? x : y }
        return x.wert.kanonisch >= y.wert.kanonisch ? x : y
    }

    static func frueher(_ x: Feld, _ y: Feld) -> Feld {
        if x.stempel != y.stempel { return x.stempel < y.stempel ? x : y }
        return x.wert.kanonisch <= y.wert.kanonisch ? x : y
    }

    static func vereinigt(_ a: JSONWert, _ b: JSONWert) -> JSONWert {
        func elemente(_ w: JSONWert) -> [JSONWert] {
            switch w {
            case let .liste(l): l
            case .null: []
            default: [w]
            }
        }
        var gesehen = Set<String>()
        var ergebnis: [JSONWert] = []
        for w in (elemente(a) + elemente(b)).sorted(by: { $0.kanonisch < $1.kanonisch }) where gesehen.insert(w.kanonisch).inserted {
            ergebnis.append(w)
        }
        return .liste(ergebnis)
    }
}
