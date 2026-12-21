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
    public static let aktuelleVersion = 3

    struct Kopf: Decodable {
        let formatVersion: Int
    }

    /// Formatversion 3 (Inkrement 3): Vorhaben mit Beschreibung (FA-VOR-17) und gelösten Verknüpfungen (UC-14.1a2, A-41).
    struct DokumentV3: Codable {
        var formatVersion: Int
        var vorhaben: [Vorhaben]
    }

    /// Formatversion 2 (Inkrement 2), eingefroren: Aufgaben mit Beschreibung, Priorität und Verknüpfung zu Apple Erinnerungen;
    /// Vorhaben mit der Kennung ihrer Liste in Erinnerungen (ADR-0008). Aufgaben, Abschlusskriterien und Termine sind seither unverändert.
    struct DokumentV2: Codable {
        struct VorhabenV2: Codable {
            var id: UUID
            var bezeichnung: String
            var ziel: String?
            var startdatum: Kalendertag?
            var geplantesEnde: Kalendertag?
            var kritikalitaet: Kritikalitaet
            var abschlusskriterien: [Abschlusskriterium]
            var aufgaben: [Aufgabe]
            var termine: [Termin]
            var abgeschlossenAm: Kalendertag?
            var erstelltAm: Date
            var erinnerungsliste: String?
        }

        var formatVersion: Int
        var vorhaben: [VorhabenV2]

        /// Migration v2 → v3: keine Beschreibung, keine gelösten Verknüpfungen.
        func migriert() -> [Vorhaben] {
            vorhaben.map { v in
                Vorhaben(id: v.id, bezeichnung: v.bezeichnung, ziel: v.ziel, startdatum: v.startdatum, geplantesEnde: v.geplantesEnde,
                         kritikalitaet: v.kritikalitaet, abschlusskriterien: v.abschlusskriterien, aufgaben: v.aufgaben, termine: v.termine,
                         abgeschlossenAm: v.abgeschlossenAm, erstelltAm: v.erstelltAm, erinnerungsliste: v.erinnerungsliste)
            }
        }
    }

    /// Formatversion 1 (Inkrement 1), eingefroren. Abschlusskriterien und Termine sind seither unverändert.
    struct DokumentV1: Codable {
        struct AufgabeV1: Codable {
            var id: UUID
            var bezeichnung: String
            var faelligkeitsdatum: Kalendertag?
            var stand: Aufgabenstand
        }

        struct VorhabenV1: Codable {
            var id: UUID
            var bezeichnung: String
            var ziel: String?
            var startdatum: Kalendertag?
            var geplantesEnde: Kalendertag?
            var kritikalitaet: Kritikalitaet
            var abschlusskriterien: [Abschlusskriterium]
            var aufgaben: [AufgabeV1]
            var termine: [Termin]
            var abgeschlossenAm: Kalendertag?
            var erstelltAm: Date
        }

        var formatVersion: Int
        var vorhaben: [VorhabenV1]

        /// Migration v1 → v2: alle Aufgaben sind *lokal*, Priorität *keine* (A-32), keine Liste in Erinnerungen.
        func migriert() -> [Vorhaben] {
            vorhaben.map { v in
                Vorhaben(id: v.id, bezeichnung: v.bezeichnung, ziel: v.ziel, startdatum: v.startdatum, geplantesEnde: v.geplantesEnde,
                         kritikalitaet: v.kritikalitaet, abschlusskriterien: v.abschlusskriterien,
                         aufgaben: v.aufgaben.map { Aufgabe(id: $0.id, bezeichnung: $0.bezeichnung, faelligkeitsdatum: $0.faelligkeitsdatum, stand: $0.stand) },
                         termine: v.termine, abgeschlossenAm: v.abgeschlossenAm, erstelltAm: v.erstelltAm)
            }
        }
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
                return try decoder().decode(DokumentV1.self, from: daten).migriert()
            case 2:
                return try decoder().decode(DokumentV2.self, from: daten).migriert()
            case 3:
                return try decoder().decode(DokumentV3.self, from: daten).vorhaben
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
            return try encoder().encode(DokumentV3(formatVersion: aktuelleVersion, vorhaben: vorhaben))
        } catch {
            throw .schreiben(String(describing: error))
        }
    }
}
