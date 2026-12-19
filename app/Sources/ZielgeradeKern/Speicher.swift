import Foundation

/// Wo der Bestand liegt. Die App verwendet `DateiSpeicher`, Tests und Vorschauen `ArbeitsspeicherSpeicher`.
public protocol Speicher: Sendable {
    /// `nil`, wenn noch nichts gespeichert ist.
    func laden() throws(Speicherfehler) -> Data?
    func sichern(_ daten: Data) throws(Speicherfehler)
}

/// Ein JSON-Dokument im Dateisystem, atomar geschrieben (ADR-0007).
public struct DateiSpeicher: Speicher {
    public let url: URL

    public init(url: URL) {
        self.url = url
    }

    /// `zielgerade.json` im Dokumentordner der App.
    public static func standard() -> DateiSpeicher {
        let ordner = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return DateiSpeicher(url: ordner.appendingPathComponent("zielgerade.json"))
    }

    public func laden() throws(Speicherfehler) -> Data? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        do {
            return try Data(contentsOf: url)
        } catch {
            throw .unlesbar(String(describing: error))
        }
    }

    public func sichern(_ daten: Data) throws(Speicherfehler) {
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try daten.write(to: url, options: .atomic)
        } catch {
            throw .schreiben(String(describing: error))
        }
    }
}

/// Hält den Bestand nur im Arbeitsspeicher (Tests, Vorschauen, Demo).
public final class ArbeitsspeicherSpeicher: Speicher, @unchecked Sendable {
    private let sperre = NSLock()
    private var daten: Data?

    public init(daten: Data? = nil) {
        self.daten = daten
    }

    public func laden() throws(Speicherfehler) -> Data? {
        sperre.lock()
        defer { sperre.unlock() }
        return daten
    }

    public func sichern(_ daten: Data) throws(Speicherfehler) {
        sperre.lock()
        defer { sperre.unlock() }
        self.daten = daten
    }
}
