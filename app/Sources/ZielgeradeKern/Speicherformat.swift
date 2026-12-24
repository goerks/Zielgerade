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
    public static let aktuelleVersion = 6

    struct Kopf: Decodable {
        let formatVersion: Int
    }

    /// Formatversion 6 (Inkrement 5, UC-17): Vorhaben mit Logbuch. Kontakte und Buchhaltung des Abgleichs wie Version 5.
    struct DokumentV6: Codable {
        var formatVersion: Int
        var vorhaben: [Vorhaben]
        var kontakte: [Kontakt]
        var abgleich: Stempelbuch
    }

    /// Vorhaben der Formatversionen 4 und 5, eingefroren: mit Beteiligungen, ohne Logbuch.
    struct VorhabenV4: Codable {
        var id: UUID
        var bezeichnung: String
        var ziel: String?
        var beschreibung: String?
        var startdatum: Kalendertag?
        var geplantesEnde: Kalendertag?
        var kritikalitaet: Kritikalitaet
        var abschlusskriterien: [Abschlusskriterium]
        var aufgaben: [Aufgabe]
        var termine: [Termin]
        var abgeschlossenAm: Kalendertag?
        var erstelltAm: Date
        var erinnerungsliste: String?
        var geloesteErinnerungen: [ErinnerungsKennung]
        var beteiligungen: [Beteiligung]

        /// Migration → v6: leeres Logbuch.
        var migriert: Vorhaben {
            Vorhaben(id: id, bezeichnung: bezeichnung, ziel: ziel, beschreibung: beschreibung, startdatum: startdatum,
                     geplantesEnde: geplantesEnde, kritikalitaet: kritikalitaet, abschlusskriterien: abschlusskriterien,
                     aufgaben: aufgaben, termine: termine, abgeschlossenAm: abgeschlossenAm, erstelltAm: erstelltAm,
                     erinnerungsliste: erinnerungsliste, geloesteErinnerungen: geloesteErinnerungen, beteiligungen: beteiligungen)
        }
    }

    /// Formatversion 5 (Abgleich, UC-16, ADR-0012), eingefroren: wie Version 4, dazu die Buchhaltung des Abgleichs
    /// (Gerät, Uhr, Stempel pro Attribut, Löschvermerke). Migration v5 → v6: leeres Logbuch, Buchhaltung unverändert.
    struct DokumentV5: Codable {
        var formatVersion: Int
        var vorhaben: [VorhabenV4]
        var kontakte: [Kontakt]
        var abgleich: Stempelbuch
    }

    /// Formatversion 4 (Inkrement 4), eingefroren: Kontakte als eigene Sammlung, Vorhaben mit Beteiligungen (UC-05).
    /// Migration v4 → v5: Stempel mit Zeit 0 in der bisherigen Reihenfolge (`Stempelbuch.migriert`, A-69).
    struct DokumentV4: Codable {
        var formatVersion: Int
        var vorhaben: [VorhabenV4]
        var kontakte: [Kontakt]
    }

    /// Formatversion 3 (Inkrement 3), eingefroren: Vorhaben mit Beschreibung (FA-VOR-17) und gelösten Verknüpfungen
    /// (UC-14.1a2, A-41). Aufgaben, Abschlusskriterien und Termine sind seither unverändert.
    struct DokumentV3: Codable {
        struct VorhabenV3: Codable {
            var id: UUID
            var bezeichnung: String
            var ziel: String?
            var beschreibung: String?
            var startdatum: Kalendertag?
            var geplantesEnde: Kalendertag?
            var kritikalitaet: Kritikalitaet
            var abschlusskriterien: [Abschlusskriterium]
            var aufgaben: [Aufgabe]
            var termine: [Termin]
            var abgeschlossenAm: Kalendertag?
            var erstelltAm: Date
            var erinnerungsliste: String?
            var geloesteErinnerungen: [ErinnerungsKennung]
        }

        var formatVersion: Int
        var vorhaben: [VorhabenV3]

        /// Migration v3 → v4: keine Kontakte, keine Beteiligungen.
        func migriert() -> [Vorhaben] {
            vorhaben.map { v in
                Vorhaben(id: v.id, bezeichnung: v.bezeichnung, ziel: v.ziel, beschreibung: v.beschreibung, startdatum: v.startdatum,
                         geplantesEnde: v.geplantesEnde, kritikalitaet: v.kritikalitaet, abschlusskriterien: v.abschlusskriterien,
                         aufgaben: v.aufgaben, termine: v.termine, abgeschlossenAm: v.abgeschlossenAm, erstelltAm: v.erstelltAm,
                         erinnerungsliste: v.erinnerungsliste, geloesteErinnerungen: v.geloesteErinnerungen)
            }
        }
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

    /// Die Vorhaben eines Dokuments jeder bekannten Formatversion.
    public static func lesen(_ daten: Data) throws(Speicherfehler) -> [Vorhaben] {
        try lesenMitKontakten(daten).vorhaben
    }

    /// Vorhaben und Kontakte eines Dokuments jeder bekannten Formatversion.
    public static func lesenMitKontakten(_ daten: Data) throws(Speicherfehler) -> (vorhaben: [Vorhaben], kontakte: [Kontakt]) {
        let gelesen = try lesenMitStempeln(daten, neuesGeraet: Geraet(kennung: Geraet.neueKennung(), name: "Gerät"))
        return (gelesen.daten.vorhaben, gelesen.daten.kontakte)
    }

    /// Liest ein Dokument jeder bekannten Formatversion samt Buchhaltung des Abgleichs. Bei älteren Versionen
    /// entsteht das Stempelbuch für `neuesGeraet` (`migriert` = true); es sollte bald gespeichert werden.
    public static func lesenMitStempeln(_ daten: Data, neuesGeraet: Geraet) throws(Speicherfehler)
        -> (daten: Bestandsdaten, stempel: Stempelbuch, migriert: Bool) {
        do {
            let kopf = try decoder().decode(Kopf.self, from: daten)
            if kopf.formatVersion == 6 {
                let dokument = try decoder().decode(DokumentV6.self, from: daten)
                return (Bestandsdaten(vorhaben: dokument.vorhaben, kontakte: dokument.kontakte), dokument.abgleich, false)
            }
            if kopf.formatVersion == 5 {
                let dokument = try decoder().decode(DokumentV5.self, from: daten)
                return (Bestandsdaten(vorhaben: dokument.vorhaben.map(\.migriert), kontakte: dokument.kontakte), dokument.abgleich, false)
            }
            let alt = try alteVersion(daten, kopf: kopf)
            return (alt, Stempelbuch.migriert(alt, geraet: neuesGeraet), true)
        } catch let fehler as Speicherfehler {
            throw fehler
        } catch {
            throw .unlesbar(String(describing: error))
        }
    }

    /// Dokumente bis Version 4, ohne Buchhaltung des Abgleichs.
    static func alteVersion(_ daten: Data, kopf: Kopf) throws -> Bestandsdaten {
        switch kopf.formatVersion {
        case 1:
            return Bestandsdaten(vorhaben: try decoder().decode(DokumentV1.self, from: daten).migriert())
        case 2:
            return Bestandsdaten(vorhaben: try decoder().decode(DokumentV2.self, from: daten).migriert())
        case 3:
            return Bestandsdaten(vorhaben: try decoder().decode(DokumentV3.self, from: daten).migriert())
        case 4:
            let dokument = try decoder().decode(DokumentV4.self, from: daten)
            return Bestandsdaten(vorhaben: dokument.vorhaben.map(\.migriert), kontakte: dokument.kontakte)
        case let version where version > aktuelleVersion:
            throw Speicherfehler.neueresFormat(version)
        default:
            throw Speicherfehler.unlesbar("Unbekannte Formatversion \(kopf.formatVersion)")
        }
    }

    /// Schreibt den Bestand in der aktuellen Formatversion. Ohne Stempelbuch entsteht eines wie bei einer Migration.
    public static func schreiben(_ vorhaben: [Vorhaben], kontakte: [Kontakt] = [], stempel: Stempelbuch? = nil) throws(Speicherfehler) -> Data {
        do {
            let daten = Bestandsdaten(vorhaben: vorhaben, kontakte: kontakte)
            let buch = stempel ?? Stempelbuch.migriert(daten, geraet: Geraet(kennung: Geraet.neueKennung(), name: "Gerät"))
            return try encoder().encode(DokumentV6(formatVersion: aktuelleVersion, vorhaben: vorhaben, kontakte: kontakte, abgleich: buch))
        } catch {
            throw .schreiben(String(describing: error))
        }
    }
}
