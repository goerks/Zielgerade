import Foundation
import Observation

/// Alle Vorhaben des Nutzers; die Oberfläche beobachtet ihn.
/// Jede Änderung wird sofort gespeichert. Schlägt das Speichern fehl, bleibt der Bestand unverändert.
@MainActor
@Observable
public final class Bestand {
    /// Neueste zuerst. Sortieren nach Kritikalität usw. folgt mit UC-11 (nicht in Inkrement 1).
    public private(set) var vorhaben: [Vorhaben] = []
    /// Gesetzt, wenn der gespeicherte Bestand nicht gelesen werden konnte. Dann wird nichts überschrieben.
    public private(set) var ladefehler: Speicherfehler?

    private let speicher: any Speicher
    /// Zugang zu Apple Erinnerungen (UC-12, ADR-0008); `nil`, wo es keine gibt (z. B. unter Linux).
    public let erinnerungen: (any Erinnerungsquelle)?

    public init(speicher: any Speicher, erinnerungen: (any Erinnerungsquelle)? = nil) {
        self.speicher = speicher
        self.erinnerungen = erinnerungen
        do {
            if let daten = try speicher.laden() {
                vorhaben = try Speicherformat.lesen(daten)
            }
        } catch {
            ladefehler = error
        }
    }

    public func vorhaben(_ id: Vorhaben.ID) -> Vorhaben? {
        vorhaben.first { $0.id == id }
    }

    /// UC-01.5: Pflichtangaben prüfen, Vorhaben speichern. Ohne Pflichtangaben oder mit vergebener Bezeichnung entsteht keines (UC-01.5a, Q-INT-01-42).
    @discardableResult
    public func anlegen(_ entwurf: VorhabenEntwurf, jetzt: Date = .now) throws -> Vorhaben {
        let neu = try entwurf.vorhaben(jetzt: jetzt, vorhandene: vorhaben)
        try uebernehmen([neu] + vorhaben)
        return neu
    }

    /// UC-02.6: Aufgabe prüfen und beim Vorhaben speichern (UC-02.6a).
    @discardableResult
    public func hinzufuegen(_ entwurf: AufgabeEntwurf, zu id: Vorhaben.ID) throws -> Aufgabe {
        let aufgabe = try entwurf.aufgabe()
        try aendern(id) { $0.aufgaben.append(aufgabe) }
        return aufgabe
    }

    /// UC-02.6: Termin prüfen und beim Vorhaben speichern (UC-02.6a).
    @discardableResult
    public func hinzufuegen(_ entwurf: TerminEntwurf, zu id: Vorhaben.ID) throws -> Termin {
        let termin = try entwurf.termin()
        try aendern(id) { $0.termine.append(termin) }
        return termin
    }

    func aendern(_ id: Vorhaben.ID, _ aenderung: (inout Vorhaben) -> Void) throws {
        guard let index = vorhaben.firstIndex(where: { $0.id == id }) else { return }
        var neu = vorhaben
        aenderung(&neu[index])
        try uebernehmen(neu)
    }

    func uebernehmen(_ neu: [Vorhaben]) throws {
        if ladefehler != nil { throw Speicherfehler.schreibschutz }
        try speicher.sichern(Speicherformat.schreiben(neu))
        vorhaben = neu
    }
}
