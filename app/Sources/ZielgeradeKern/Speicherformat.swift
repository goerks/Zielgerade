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
    public static let aktuelleVersion = 4

    struct Kopf: Decodable {
        let formatVersion: Int
    }

    /// Formatversion 4 (Abgleich, UC-16, ADR-0011): wie Version 3, dazu die Buchhaltung des Abgleichs
    /// (Gerät, Uhr, Stempel pro Attribut, Löschvermerke). Die Vorhaben selbst sind gegenüber Version 3 unverändert.
    struct DokumentV4: Codable {
        var formatVersion: Int
        var vorhaben: [Vorhaben]
        var abgleich: Stempelbuch
    }

    /// Formatversion 3 (Inkrement 3), eingefroren: Vorhaben mit Beschreibung (FA-VOR-17) und gelösten Verknüpfungen (UC-14.1a2, A-41).
    /// Migration v3 → v4: Stempel mit Zeit 0 in der bisherigen Reihenfolge (`Stempelbuch.migriert`, A-56).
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

    /// Liest ein Dokument jeder bekannten Formatversion und migriert es auf die aktuelle (nur die Vorhaben).
    public static func lesen(_ daten: Data) throws(Speicherfehler) -> [Vorhaben] {
        try lesenMitStempeln(daten, neuesGeraet: Geraet(kennung: Geraet.neueKennung(), name: "Gerät")).vorhaben
    }

    /// Liest ein Dokument jeder bekannten Formatversion samt Buchhaltung des Abgleichs. Bei älteren Versionen
    /// entsteht das Stempelbuch für `neuesGeraet` (`migriert` = true); es sollte bald gespeichert werden.
    public static func lesenMitStempeln(_ daten: Data, neuesGeraet: Geraet) throws(Speicherfehler)
        -> (vorhaben: [Vorhaben], stempel: Stempelbuch, migriert: Bool) {
        do {
            let kopf = try decoder().decode(Kopf.self, from: daten)
            if kopf.formatVersion == 4 {
                let dokument = try decoder().decode(DokumentV4.self, from: daten)
                return (dokument.vorhaben, dokument.abgleich, false)
            }
            let vorhaben = try vorhabenAlterVersion(daten, kopf: kopf)
            return (vorhaben, Stempelbuch.migriert(vorhaben, geraet: neuesGeraet), true)
        } catch let fehler as Speicherfehler {
            throw fehler
        } catch {
            throw .unlesbar(String(describing: error))
        }
    }

    static func vorhabenAlterVersion(_ daten: Data, kopf: Kopf) throws -> [Vorhaben] {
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
            throw Speicherfehler.unlesbar(String(describing: error))
        }
    }

    /// Schreibt den Bestand in der aktuellen Formatversion. Ohne Stempelbuch entsteht eines wie bei einer Migration.
    public static func schreiben(_ vorhaben: [Vorhaben], stempel: Stempelbuch? = nil) throws(Speicherfehler) -> Data {
        do {
            let buch = stempel ?? Stempelbuch.migriert(vorhaben, geraet: Geraet(kennung: Geraet.neueKennung(), name: "Gerät"))
            return try encoder().encode(DokumentV4(formatVersion: aktuelleVersion, vorhaben: vorhaben, abgleich: buch))
        } catch {
            throw .schreiben(String(describing: error))
        }
    }
}
