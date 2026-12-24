import Foundation
import Observation

/// Alle Vorhaben des Nutzers; die Oberfläche beobachtet ihn.
/// Jede Änderung wird sofort gespeichert. Schlägt das Speichern fehl, bleibt der Bestand unverändert.
@MainActor
@Observable
public final class Bestand {
    /// Neueste zuerst. Sortieren nach Kritikalität usw. folgt mit UC-11 (nicht in Inkrement 1).
    public private(set) var vorhaben: [Vorhaben] = []
    /// Alle Kontakte, unabhängig von den Vorhaben (FA-KON-06); nur in Zielgerade geführte und verlinkte.
    public private(set) var kontakte: [Kontakt] = []
    /// Gesetzt, wenn der gespeicherte Bestand nicht gelesen werden konnte. Dann wird nichts überschrieben.
    public private(set) var ladefehler: Speicherfehler?

    /// Buchhaltung des Abgleichs: Gerät, Stempel, Löschvermerke (UC-16, Speicherformat 5).
    public private(set) var stempel: Stempelbuch
    /// Das Stempelbuch ist neu (erster Start oder Migration) und noch nicht gespeichert.
    var stempelUngesichert = false

    private let speicher: any Speicher
    /// Zugang zu Apple Erinnerungen (UC-12, ADR-0008); `nil`, wo es keine gibt (z. B. unter Linux).
    public let erinnerungen: (any Erinnerungsquelle)?
    /// Liefert die Zeit für Stempel; in Tests fest.
    private let uhrzeit: @Sendable () -> Date
    /// Wird nach jeder eigenen Änderung aufgerufen, z. B. um den Abgleich anzustossen (A-65). Nicht nach dem Zusammenführen.
    @ObservationIgnored public var nachAenderung: (@MainActor () -> Void)?

    /// Zugang zum Adressbuch (UC-05, ADR-0011); `nil`, wo es keines gibt.
    public let adressbuch: (any Adressbuch)?

    /// - Parameter geraetename: Name dieses Geräts, falls es zum ersten Mal am Abgleich teilnimmt (z. B. «iPhone»).
    public init(speicher: any Speicher, erinnerungen: (any Erinnerungsquelle)? = nil, adressbuch: (any Adressbuch)? = nil,
                geraetename: String = "Gerät", uhrzeit: @escaping @Sendable () -> Date = { Date() }) {
        self.speicher = speicher
        self.erinnerungen = erinnerungen
        self.adressbuch = adressbuch
        self.uhrzeit = uhrzeit
        let neuesGeraet = Geraet(kennung: Geraet.neueKennung(), name: geraetename)
        stempel = Stempelbuch(geraet: neuesGeraet)
        do {
            if let daten = try speicher.laden() {
                let gelesen = try Speicherformat.lesenMitStempeln(daten, neuesGeraet: neuesGeraet)
                vorhaben = gelesen.daten.vorhaben
                kontakte = gelesen.daten.kontakte
                stempel = gelesen.stempel
                stempelUngesichert = gelesen.migriert
            } else {
                stempelUngesichert = true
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

    /// Vorhaben und Kontakte liegen in einem Dokument und werden in einem Schritt gesichert.
    func uebernehmen(_ neu: [Vorhaben], kontakte neueKontakte: [Kontakt]? = nil) throws {
        if ladefehler != nil { throw Speicherfehler.schreibschutz }
        let alleKontakte = neueKontakte ?? kontakte
        let neueDaten = Bestandsdaten(vorhaben: neu, kontakte: alleKontakte)
        var buch = stempel
        do {
            try buch.erfassen(alt: daten, neu: neueDaten, jetzt: uhrzeit())  // UC-16: geänderte Attribute stempeln
        } catch {
            throw Speicherfehler.schreiben(String(describing: error))
        }
        try sichern(neueDaten, buch)
        nachAenderung?()
    }

    /// Vorhaben und Kontakte zusammen, wie sie abgeglichen werden (UC-16).
    var daten: Bestandsdaten { Bestandsdaten(vorhaben: vorhaben, kontakte: kontakte) }

    func sichern(_ neu: Bestandsdaten, _ buch: Stempelbuch) throws(Speicherfehler) {
        try speicher.sichern(Speicherformat.schreiben(neu.vorhaben, kontakte: neu.kontakte, stempel: buch))
        vorhaben = neu.vorhaben
        kontakte = neu.kontakte
        stempel = buch
        stempelUngesichert = false
    }
}
