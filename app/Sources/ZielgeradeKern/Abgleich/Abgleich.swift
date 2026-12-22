import Foundation
import Observation

/// Eine Datei im Abgleichsordner, wie die Ablage sie vorfindet.
public struct AbgelegteDatei: Sendable, Equatable {
    public var name: String
    /// `nil`, wenn die Datei (noch) nicht geladen oder nicht lesbar ist; dann steht der Grund in `problem`.
    public var daten: Data?
    public var problem: String?

    public init(name: String, daten: Data?, problem: String? = nil) {
        self.name = name
        self.daten = daten
        self.problem = problem
    }
}

/// Transport des Abgleichs (ADR-0011, Punkt 4): Gerätebücher schreiben und lesen.
/// In der App ein selbst gewählter Ordner in iCloud Drive, in Tests der Arbeitsspeicher, später CloudKit (NFA-DAT-07).
/// Die Methoden laufen ausserhalb des Main Actors und dürfen blockieren (Dateikoordination).
public protocol Abgleichsablage: Sendable {
    /// Das eigene Gerätebuch schreiben (nur dieses, UC-16.5).
    func schreiben(_ daten: Data, name: String) throws(Abgleichsfehler)
    /// Alle anderen Gerätebücher; fordert nicht geladene zum Laden an (UC-16.6).
    func lesen(ausser name: String) throws(Abgleichsfehler) -> [AbgelegteDatei]
    /// Alle Dateinamen im Ordner, die wie Konfliktkopien eines Gerätebuchs aussehen (zur Anzeige, NFA-DAT-06).
    func konfliktkopien() -> [String]
}

extension Abgleichsablage {
    public func konfliktkopien() -> [String] { [] }
}

/// Ein gemeinsamer «Ordner» im Arbeitsspeicher für Tests: Mehrere Geräte (Bestände) teilen sich eine Instanz.
public final class ArbeitsspeicherAblage: Abgleichsablage, @unchecked Sendable {
    private let sperre = NSLock()
    private var dateien: [String: Data] = [:]
    /// Dateien, die noch «nicht geladen» sind (UC-16.6a).
    public var nichtGeladen: Set<String> = []
    /// Simuliert einen nicht erreichbaren Ordner (UC-16.6b).
    public var erreichbar = true

    public init() {}

    public func schreiben(_ daten: Data, name: String) throws(Abgleichsfehler) {
        sperre.lock()
        defer { sperre.unlock() }
        guard erreichbar else { throw .ordnerNichtErreichbar("Nachbildung") }
        dateien[name] = daten
    }

    public func lesen(ausser name: String) throws(Abgleichsfehler) -> [AbgelegteDatei] {
        sperre.lock()
        defer { sperre.unlock() }
        guard erreichbar else { throw .ordnerNichtErreichbar("Nachbildung") }
        return dateien.keys.sorted().filter { $0 != name && Geraetebuch.istBuch($0) }.map { n in
            nichtGeladen.contains(n) ? AbgelegteDatei(name: n, daten: nil, problem: "noch nicht geladen") : AbgelegteDatei(name: n, daten: dateien[n])
        }
    }

    /// Direkter Zugriff für Tests (z. B. eine beschädigte Datei ablegen).
    public subscript(name: String) -> Data? {
        get { sperre.lock(); defer { sperre.unlock() }; return dateien[name] }
        set { sperre.lock(); defer { sperre.unlock() }; dateien[name] = newValue }
    }

    public var namen: [String] {
        sperre.lock()
        defer { sperre.unlock() }
        return dateien.keys.sorted()
    }
}

/// Ein Problem beim letzten Abgleich (FA-ABG-05, A-53).
public struct Abgleichsproblem: Equatable, Sendable, Identifiable {
    public var id: String { betrifft + meldung }
    /// Datei oder Gerät, das betroffen ist; leer = der Abgleich als Ganzes.
    public var betrifft: String
    public var meldung: String

    public init(betrifft: String, meldung: String) {
        self.betrifft = betrifft
        self.meldung = meldung
    }
}

/// Steuert den Abgleich eines Geräts (UC-16, Schritte 5–9): eigenes Buch schreiben, andere lesen, zusammenführen.
@MainActor
@Observable
public final class Abgleich {
    public let bestand: Bestand
    /// Transport; `nil` = Abgleich ausgeschaltet (A-55).
    public private(set) var ablage: (any Abgleichsablage)?
    public private(set) var laeuft = false
    /// Wann zuletzt erfolgreich abgeglichen wurde (FA-ABG-05).
    public private(set) var zuletzt: Date?
    public private(set) var probleme: [Abgleichsproblem] = []
    /// Verzögerung nach einer eigenen Änderung, bevor abgeglichen wird (A-52).
    @ObservationIgnored public var verzoegerung: Duration = .seconds(3)
    @ObservationIgnored private var angestossen: Task<Void, Never>?
    @ObservationIgnored private var nochmal = false

    public init(bestand: Bestand, ablage: (any Abgleichsablage)? = nil) {
        self.bestand = bestand
        self.ablage = ablage
        bestand.nachAenderung = { [weak self] in self?.anstossen() }
    }

    /// Die anderen Geräte mit ihrem letzten Abgleich (FA-ABG-05).
    public var geraete: [BekanntesGeraet] {
        bestand.stempel.andereGeraete.values.sorted { $0.geraet.name < $1.geraet.name }
    }

    public var eingeschaltet: Bool { ablage != nil }

    /// UC-16.4 und \*a: Abgleich einschalten, Ordner wechseln oder ausschalten (`nil`). Die Daten auf dem Gerät bleiben (A-55).
    public func ablageSetzen(_ neu: (any Abgleichsablage)?) {
        angestossen?.cancel()
        ablage = neu
        probleme = []
        zuletzt = nil
    }

    /// Nach einer eigenen Änderung: kurz warten, dann abgleichen (A-52). Mehrere Änderungen ergeben einen Abgleich.
    public func anstossen() {
        guard ablage != nil else { return }
        angestossen?.cancel()
        let warten = verzoegerung
        angestossen = Task { [weak self] in
            try? await Task.sleep(for: warten)
            guard !Task.isCancelled else { return }
            await self?.abgleichen()
        }
    }

    /// UC-16, Schritte 5–9 (und \*b: «Jetzt abgleichen»).
    public func abgleichen(jetzt: Date = .now) async {
        guard let ablage else { return }
        guard !laeuft else { nochmal = true; return }
        laeuft = true
        defer { laeuft = false }
        var neueProbleme: [Abgleichsproblem] = []
        do {
            // 5. Eigenes Gerätebuch schreiben, 6. die anderen finden und laden.
            let eigenes = try bestand.geraetebuch(jetzt: jetzt)
            let name = Geraetebuch.dateiname(eigenes.geraet.kennung)
            let daten = try eigenes.daten()
            let (dateien, kopien) = try await Self.imHintergrund {
                try ablage.schreiben(daten, name: name)
                return (try ablage.lesen(ausser: name), ablage.konfliktkopien())
            }
            // 7. Lesen und zusammenführen.
            var buecher: [Geraetebuch] = []
            for datei in dateien {
                guard let inhalt = datei.daten else {
                    neueProbleme.append(Abgleichsproblem(betrifft: datei.name, meldung: datei.problem ?? "noch nicht geladen"))  // 6a
                    continue
                }
                do {
                    buecher.append(try Geraetebuch.lesen(inhalt))
                } catch {
                    neueProbleme.append(Abgleichsproblem(betrifft: datei.name, meldung: error.meldung))  // 7a, 7b
                }
            }
            for kopie in kopien {
                neueProbleme.append(Abgleichsproblem(betrifft: kopie, meldung: "sieht aus wie eine Konfliktkopie und wird nicht gelesen."))
            }
            let ergebnis = try bestand.zusammenfuehren(mit: buecher)
            // 8. Hat sich etwas geändert, das eigene Buch neu schreiben.
            if ergebnis.geaendert {
                let neu = try bestand.geraetebuch(jetzt: jetzt).daten()
                try await Self.imHintergrund { try ablage.schreiben(neu, name: name) }
            }
            if !ergebnis.listenwechsel.isEmpty { await bestand.listenZusammenlegen(ergebnis.listenwechsel) }
            zuletzt = jetzt
        } catch let fehler as Abgleichsfehler {
            neueProbleme.append(Abgleichsproblem(betrifft: "", meldung: fehler.meldung))
        } catch {
            neueProbleme.append(Abgleichsproblem(betrifft: "", meldung: "Abgleich fehlgeschlagen: \(error)"))
        }
        // 9. Stand des Abgleichs nachführen.
        probleme = neueProbleme
        if nochmal {
            nochmal = false
            anstossen()
        }
    }

    /// Blockierende Dateiarbeit ausserhalb des Main Actors.
    nonisolated static func imHintergrund<T: Sendable>(_ arbeit: @escaping @Sendable () throws -> T) async throws -> T {
        try await Task.detached(priority: .utility) { try arbeit() }.value
    }
}
