import Foundation

/// Fehler beim Abgleich (UC-16, Erweiterungen 6a–7b). Der Bestand auf dem Gerät bleibt immer benutzbar (Minimalgarantie).
public enum Abgleichsfehler: Error, Equatable, Sendable {
    /// Kein Abgleichsordner gewählt oder der Zugriff ist verloren (UC-16.6b).
    case ordnerNichtErreichbar(String)
    /// Das Gerätebuch stammt aus einer neueren App-Version (UC-16.7a, A-70).
    case neueresFormat(Int)
    /// Das Gerätebuch ist beschädigt (UC-16.7b).
    case unlesbar(String)
    case schreiben(String)

    public var meldung: String {
        switch self {
        case let .ordnerNichtErreichbar(text): "Der Abgleichsordner ist nicht erreichbar (\(text)). Wählen Sie ihn allenfalls neu."
        case .neueresFormat: "stammt aus einer neueren Version von Zielgerade. Aktualisieren Sie die App auf diesem Gerät."
        case let .unlesbar(text): "ist nicht lesbar (\(text))."
        case let .schreiben(text): "Das eigene Gerätebuch konnte nicht geschrieben werden (\(text))."
        }
    }
}

/// Das Gerätebuch: die Datei eines Geräts im Abgleichsordner mit seinem vollständigen Stand (ADR-0012, Punkt 1).
/// Jedes Gerät schreibt nur sein eigenes Buch und liest die der anderen (NFA-DAT-06: keine Konfliktkopien).
public struct Geraetebuch: Codable, Equatable, Sendable {
    /// Version des Buchformats; ein Gerät übernimmt nichts aus Büchern mit höherer Version (A-70).
    /// Version 2 (Inkrement 5): Der Stand kann Logbuch-Einträge enthalten, die Version 1 nicht kennt (FA-LOG-11).
    public static let aktuelleVersion = 2
    public static let praefix = "geraet-"

    public var buchVersion: Int
    public var geraet: Geraet
    public var geschriebenAm: Date
    public var stand: Abgleichsstand

    public init(geraet: Geraet, geschriebenAm: Date, stand: Abgleichsstand) {
        self.buchVersion = Self.aktuelleVersion
        self.geraet = geraet
        self.geschriebenAm = geschriebenAm
        self.stand = stand
    }

    /// Dateiname des Buchs, z. B. `geraet-3f2a9c01b7de.json`.
    public static func dateiname(_ kennung: String) -> String { "\(praefix)\(kennung).json" }

    /// Ist das ein Dateiname eines Gerätebuchs (und keine Konfliktkopie wie «geraet-… 2.json»)?
    public static func istBuch(_ name: String) -> Bool {
        name.hasPrefix(praefix) && name.hasSuffix(".json") && !name.contains(" ")
    }

    struct Kopf: Decodable { var buchVersion: Int }

    public static func lesen(_ daten: Data) throws(Abgleichsfehler) -> Geraetebuch {
        let decoder = Speicherformat.decoder()
        do {
            let kopf = try decoder.decode(Kopf.self, from: daten)
            if kopf.buchVersion > aktuelleVersion { throw Abgleichsfehler.neueresFormat(kopf.buchVersion) }
            return try decoder.decode(Geraetebuch.self, from: daten)
        } catch let fehler as Abgleichsfehler {
            throw fehler
        } catch {
            throw .unlesbar(String(describing: error))
        }
    }

    public func daten() throws(Abgleichsfehler) -> Data {
        do {
            return try Speicherformat.encoder().encode(self)
        } catch {
            throw .schreiben(String(describing: error))
        }
    }
}
