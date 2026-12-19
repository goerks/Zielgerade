import Foundation

/// Fehler beim Lesen oder Schreiben des Datenbestands (ADR-0007).
public enum Speicherfehler: Error, Equatable, Sendable {
    /// Die Datei stammt aus einer neueren Version der App. Sie wird nicht überschrieben.
    case neueresFormat(Int)
    /// Die Datei ist beschädigt oder unbekannt. Sie wird nicht überschrieben.
    case unlesbar(String)
    /// Schreiben verweigert, weil der Bestand nicht gelesen werden konnte (Schutz vor Datenverlust).
    case schreibschutz
    case schreiben(String)
}

/// Das Speicherformat mit Formatversion und Migration (ADR-0007, NFA-DAT-03, Q-INT-01-48).
///
/// Neue Version einführen:
/// 1. `aktuelleVersion` erhöhen und das neue Dokument beschreiben.
/// 2. Die bisherige Struktur als `DokumentVn` einfrieren und eine Migration `vn → vn+1` ergänzen.
/// 3. Eine Beispieldatei `Tests/ZielgeradeKernTests/Formate/format-vn.json` behalten und testen.
public enum Speicherformat {
    public static let aktuelleVersion = 1

    struct Kopf: Decodable {
        let formatVersion: Int
    }

    /// Formatversion 1 (Inkrement 1): Vorhaben mit Abschlusskriterien, Aufgaben und Terminen.
    struct DokumentV1: Codable {
        var formatVersion: Int
        var vorhaben: [Vorhaben]
    }

    static func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    static func encoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }

    /// Liest ein Dokument jeder bekannten Formatversion und migriert es auf die aktuelle.
    public static func lesen(_ daten: Data) throws(Speicherfehler) -> [Vorhaben] {
        do {
            let kopf = try decoder().decode(Kopf.self, from: daten)
            switch kopf.formatVersion {
            case 1:
                return try decoder().decode(DokumentV1.self, from: daten).vorhaben
            case let version where version > aktuelleVersion:
                throw Speicherfehler.neueresFormat(version)
            default:
                throw Speicherfehler.unlesbar("Unbekannte Formatversion \(kopf.formatVersion)")
            }
        } catch let fehler as Speicherfehler {
            throw fehler
        } catch {
            throw .unlesbar(String(describing: error))
        }
    }

    /// Schreibt den Bestand in der aktuellen Formatversion.
    public static func schreiben(_ vorhaben: [Vorhaben]) throws(Speicherfehler) -> Data {
        do {
            return try encoder().encode(DokumentV1(formatVersion: aktuelleVersion, vorhaben: vorhaben))
        } catch {
            throw .schreiben(String(describing: error))
        }
    }
}
