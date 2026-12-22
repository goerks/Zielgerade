import Foundation
import ZielgeradeKern
#if canImport(UIKit)
import UIKit
#endif

/// Transport «Ordner» (UC-16, ADR-0011): ein vom Nutzer gewählter Ordner in iCloud Drive.
/// Zugriff über ein dauerhaftes Lesezeichen, Lesen und Schreiben über Dateikoordination; nicht geladene Dateien
/// werden ausdrücklich zum Laden angefordert (seit iOS 18.4 nötig) und blockieren den Abgleich nicht (UC-16.6a).
struct OrdnerAblage: Abgleichsablage {
    let lesezeichen: Data

    #if os(macOS)
    static let erstellOptionen: URL.BookmarkCreationOptions = [.withSecurityScope]
    static let aufloesOptionen: URL.BookmarkResolutionOptions = [.withSecurityScope]
    #else
    static let erstellOptionen: URL.BookmarkCreationOptions = []
    static let aufloesOptionen: URL.BookmarkResolutionOptions = []
    #endif

    /// Lesezeichen für einen eben gewählten Ordner (UC-16.4).
    static func lesezeichen(fuer url: URL) throws -> Data {
        let zugriff = url.startAccessingSecurityScopedResource()
        defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
        return try url.bookmarkData(options: erstellOptionen, includingResourceValuesForKeys: nil, relativeTo: nil)
    }

    static func aufloesen(_ daten: Data) throws -> (url: URL, veraltet: Bool) {
        var veraltet = false
        let url = try URL(resolvingBookmarkData: daten, options: aufloesOptionen, relativeTo: nil, bookmarkDataIsStale: &veraltet)
        return (url, veraltet)
    }

    /// Arbeit im Ordner mit gestartetem Zugriff.
    private func imOrdner<T>(_ arbeit: (URL) throws -> T) throws(Abgleichsfehler) -> T {
        let ordner: URL
        do {
            ordner = try Self.aufloesen(lesezeichen).url
        } catch {
            throw .ordnerNichtErreichbar(error.localizedDescription)
        }
        let zugriff = ordner.startAccessingSecurityScopedResource()
        defer { if zugriff { ordner.stopAccessingSecurityScopedResource() } }
        do {
            return try arbeit(ordner)
        } catch let fehler as Abgleichsfehler {
            throw fehler
        } catch {
            throw .ordnerNichtErreichbar(error.localizedDescription)
        }
    }

    func schreiben(_ daten: Data, name: String) throws(Abgleichsfehler) {
        try imOrdner { ordner in
            var koordination: NSError?
            var fehler: Error?
            NSFileCoordinator().coordinate(writingItemAt: ordner.appendingPathComponent(name), options: .forReplacing, error: &koordination) { url in
                do { try daten.write(to: url, options: .atomic) } catch { fehler = error }
            }
            if let koordination { throw Abgleichsfehler.schreiben(koordination.localizedDescription) }
            if let fehler { throw Abgleichsfehler.schreiben(fehler.localizedDescription) }
        }
    }

    func lesen(ausser name: String) throws(Abgleichsfehler) -> [AbgelegteDatei] {
        try imOrdner { ordner in
            try Self.dateinamen(in: ordner).filter { Geraetebuch.istBuch($0) && $0 != name }.map { datei in
                Self.lesen(ordner.appendingPathComponent(datei))
            }
        }
    }

    func konfliktkopien() -> [String] {
        (try? imOrdner { ordner in
            try Self.dateinamen(in: ordner).filter { $0.hasPrefix(Geraetebuch.praefix) && !Geraetebuch.istBuch($0) }
        }) ?? []
    }

    /// Dateinamen im Ordner. Nicht geladene Dateien erscheinen auf älteren Systemen als «.name.icloud».
    static func dateinamen(in ordner: URL) throws -> [String] {
        var gefunden: [URL] = []
        var koordination: NSError?
        var fehler: Error?
        NSFileCoordinator().coordinate(readingItemAt: ordner, options: [], error: &koordination) { url in
            do {
                gefunden = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil, options: [])
            } catch { fehler = error }
        }
        if let koordination { throw koordination }
        if let fehler { throw fehler }
        let namen = gefunden.map { url -> String in
            let n = url.lastPathComponent
            return n.hasPrefix(".") && n.hasSuffix(".icloud") ? String(n.dropFirst().dropLast(".icloud".count)) : n
        }
        return Array(Set(namen)).sorted()
    }

    /// Eine Datei lesen, wenn sie auf dem Gerät liegt; sonst das Laden anfordern und «noch nicht geladen» melden.
    static func lesen(_ url: URL) -> AbgelegteDatei {
        let name = url.lastPathComponent
        // Seit iOS 18.4 lädt iOS die neuste Fassung nicht mehr von selbst (ADR-0011): immer anfordern.
        try? FileManager.default.startDownloadingUbiquitousItem(at: url)
        let status = (try? url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey]))?.ubiquitousItemDownloadingStatus
        guard FileManager.default.fileExists(atPath: url.path), status != .notDownloaded else {
            return AbgelegteDatei(name: name, daten: nil, problem: "noch nicht geladen")
        }
        var daten: Data?
        var koordination: NSError?
        var fehler: Error?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &koordination) { u in
            do { daten = try Data(contentsOf: u) } catch { fehler = error }
        }
        if let daten { return AbgelegteDatei(name: name, daten: daten) }
        let grund = koordination?.localizedDescription ?? fehler?.localizedDescription ?? "unbekannt"
        return AbgelegteDatei(name: name, daten: nil, problem: "nicht lesbar (\(grund))")
    }
}

/// Der gewählte Abgleichsordner dieses Geräts; wird nicht abgeglichen (UC-16, Technologie- und Datenvariationen).
@MainActor
enum Abgleichsordner {
    static let schluessel = "abgleich.lesezeichen"

    /// Die gespeicherte Ablage; ein veraltetes Lesezeichen wird erneuert.
    static func gespeicherteAblage() -> OrdnerAblage? {
        guard let daten = UserDefaults.standard.data(forKey: schluessel) else { return nil }
        if let aufgeloest = try? OrdnerAblage.aufloesen(daten), aufgeloest.veraltet, let neu = try? OrdnerAblage.lesezeichen(fuer: aufgeloest.url) {
            UserDefaults.standard.set(neu, forKey: schluessel)
            return OrdnerAblage(lesezeichen: neu)
        }
        return OrdnerAblage(lesezeichen: daten)
    }

    /// UC-16.3–4: gewählten Ordner merken.
    static func waehlen(_ url: URL) throws -> OrdnerAblage {
        let daten = try OrdnerAblage.lesezeichen(fuer: url)
        UserDefaults.standard.set(daten, forKey: schluessel)
        return OrdnerAblage(lesezeichen: daten)
    }

    /// UC-16\*a: Abgleich ausschalten.
    static func vergessen() {
        UserDefaults.standard.removeObject(forKey: schluessel)
    }

    /// Name des gewählten Ordners zur Anzeige.
    static var name: String? {
        guard let daten = UserDefaults.standard.data(forKey: schluessel), let aufgeloest = try? OrdnerAblage.aufloesen(daten) else { return nil }
        return aufgeloest.url.lastPathComponent
    }

    /// Vorschlag für den Namen dieses Geräts (UC-16.2).
    static var geraetename: String {
        #if os(macOS)
        "Mac"
        #else
        UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        #endif
    }
}
