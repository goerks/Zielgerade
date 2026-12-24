// SPIKE 02 – WEGWERF-CODE (CLAUDE.md Regel 1). Nicht weiterentwickeln, nicht in die App übernehmen.
//
// Frage (ADR-0012): Lässt sich ohne bezahltes Apple-Konto über einen selbst gewählten Ordner in
// iCloud Drive abgleichen? Jedes Gerät schreibt nur seine eigene Datei («Gerätebuch») und liest
// die der anderen. Gemessen wird, ob und wie schnell die Dateien der anderen Geräte ankommen.

import SwiftUI
import UniformTypeIdentifiers
#if os(iOS)
import UIKit
#endif

@main
struct SpikeApp: App {
    @StateObject private var spike = Spike()

    var body: some Scene {
        WindowGroup {
            Inhalt().environmentObject(spike)
        }
    }
}

/// Inhalt eines Gerätebuchs (stark vereinfacht: nur Zähler und Notiz).
struct Buch: Codable {
    var geraet: String
    var name: String
    var zaehler: Int
    var geschriebenAm: Date
    var notiz: String
}

/// Ein Gerätebuch eines anderen Geräts, wie es zuletzt vorgefunden wurde.
struct FremdesBuch: Identifiable {
    var id: String { datei }
    var datei: String
    var zustand: String
    var buch: Buch?
    var fehler: String?
    var geaendertAm: Date?
}

enum SpikeFehler: LocalizedError {
    case keinOrdner
    var errorDescription: String? { "Kein Ordner gewählt" }
}

@MainActor
final class Spike: ObservableObject {
    @Published var ordner: URL?
    @Published var fremde: [FremdesBuch] = []
    @Published var alleDateien: [String] = []
    @Published var protokoll: [String] = []
    @Published var notiz = ""
    @Published var zaehler: Int
    @Published var name: String
    @Published var zuletztAbgeglichen: Date?
    let geraetKennung: String

    /// Pro fremder Datei: zuletzt gesehener Zähler (für die Messung «wie lange bis angekommen»).
    private var gesehen: [String: Int] = [:]
    private let defaults = UserDefaults.standard

    #if os(macOS)
    private let erstellOptionen: URL.BookmarkCreationOptions = [.withSecurityScope]
    private let aufloesOptionen: URL.BookmarkResolutionOptions = [.withSecurityScope]
    #else
    private let erstellOptionen: URL.BookmarkCreationOptions = []
    private let aufloesOptionen: URL.BookmarkResolutionOptions = []
    #endif

    static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()

    static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    init() {
        if let k = defaults.string(forKey: "geraet") {
            geraetKennung = k
        } else {
            let k = String(UUID().uuidString.prefix(8)).lowercased()
            defaults.set(k, forKey: "geraet")
            geraetKennung = k
        }
        zaehler = defaults.integer(forKey: "zaehler")
        name = defaults.string(forKey: "name") ?? Spike.standardName()
        log("Start. Gerät \(name) (\(geraetKennung)), Zähler \(zaehler)")
        oeffneLesezeichen()
    }

    var eigeneDatei: String { "geraet-\(geraetKennung).json" }

    static func standardName() -> String {
        #if os(macOS)
        return "Mac"
        #else
        return UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        #endif
    }

    func nameSpeichern() {
        defaults.set(name, forKey: "name")
    }

    func log(_ text: String) {
        let f = DateFormatter()
        f.dateFormat = "dd.MM. HH:mm:ss"
        protokoll.insert("\(f.string(from: Date())) \(text)", at: 0)
        if protokoll.count > 400 { protokoll.removeLast() }
    }

    // MARK: Ordner und Lesezeichen

    func ordnerGewaehlt(_ url: URL) {
        let zugriff = url.startAccessingSecurityScopedResource()
        defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
        do {
            let daten = try url.bookmarkData(options: erstellOptionen, includingResourceValuesForKeys: nil, relativeTo: nil)
            defaults.set(daten, forKey: "lesezeichen")
            ordner = url
            log("📁 Ordner gewählt: \(url.lastPathComponent) (Zugriff: \(zugriff)), Lesezeichen \(daten.count) Bytes")
        } catch {
            log("❌ Lesezeichen erstellen: \(error.localizedDescription)")
            return
        }
        abgleichen()
    }

    func oeffneLesezeichen() {
        guard let daten = defaults.data(forKey: "lesezeichen") else {
            log("Noch kein Ordner gewählt")
            return
        }
        var veraltet = false
        do {
            let url = try URL(resolvingBookmarkData: daten, options: aufloesOptionen, relativeTo: nil, bookmarkDataIsStale: &veraltet)
            ordner = url
            log("🔖 Lesezeichen aufgelöst: \(url.lastPathComponent)\(veraltet ? " – veraltet, wird erneuert" : "")")
            if veraltet {
                let zugriff = url.startAccessingSecurityScopedResource()
                defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
                if let neu = try? url.bookmarkData(options: erstellOptionen, includingResourceValuesForKeys: nil, relativeTo: nil) {
                    defaults.set(neu, forKey: "lesezeichen")
                    log("🔖 Lesezeichen erneuert")
                } else {
                    log("❌ Lesezeichen erneuern fehlgeschlagen")
                }
            }
        } catch {
            log("❌ Lesezeichen auflösen: \(error.localizedDescription)")
        }
    }

    func ordnerVergessen() {
        defaults.removeObject(forKey: "lesezeichen")
        ordner = nil
        fremde = []
        alleDateien = []
        log("Ordner vergessen")
    }

    private func mitZugriff<T>(_ arbeit: (URL) throws -> T) throws -> T {
        guard let ordner else { throw SpikeFehler.keinOrdner }
        let zugriff = ordner.startAccessingSecurityScopedResource()
        defer { if zugriff { ordner.stopAccessingSecurityScopedResource() } }
        if !zugriff { log("⚠️ Zugriff auf den Ordner nicht gestartet (startAccessingSecurityScopedResource = false)") }
        return try arbeit(ordner)
    }

    // MARK: Eigenes Gerätebuch schreiben

    func schreiben() {
        guard ordner != nil else { return }
        zaehler += 1
        defaults.set(zaehler, forKey: "zaehler")
        let buch = Buch(geraet: geraetKennung, name: name, zaehler: zaehler, geschriebenAm: Date(), notiz: notiz)
        let datei = eigeneDatei
        do {
            try mitZugriff { ordner in
                let ziel = ordner.appendingPathComponent(datei)
                let daten = try Spike.encoder.encode(buch)
                var koordFehler: NSError?
                var schreibFehler: Error?
                NSFileCoordinator().coordinate(writingItemAt: ziel, options: .forReplacing, error: &koordFehler) { url in
                    do { try daten.write(to: url, options: .atomic) } catch { schreibFehler = error }
                }
                if let koordFehler { throw koordFehler }
                if let schreibFehler { throw schreibFehler }
            }
            log("✍️ Eigenes Buch geschrieben, Zähler \(zaehler)")
        } catch {
            log("❌ Schreiben: \(error.localizedDescription)")
        }
    }

    // MARK: Gerätebücher der anderen lesen

    func abgleichen() {
        guard ordner != nil else { return }
        do {
            let ergebnis: [FremdesBuch] = try mitZugriff { ordner in
                var gefunden: [URL] = []
                var koordFehler: NSError?
                var listFehler: Error?
                NSFileCoordinator().coordinate(readingItemAt: ordner, options: [], error: &koordFehler) { url in
                    do {
                        // Versteckte Dateien mitlisten: ältere Systeme zeigen nicht geladene Dateien als «.name.icloud».
                        gefunden = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil, options: [])
                    } catch { listFehler = error }
                }
                if let koordFehler { throw koordFehler }
                if let listFehler { throw listFehler }
                alleDateien = gefunden.map(\.lastPathComponent).sorted()
                for name in alleDateien where name.hasPrefix("geraet-") && name.contains(" ") {
                    log("⚠️ Mögliche Konfliktkopie: \(name)")
                }
                return gefunden.compactMap { pruefe($0, ordner: ordner) }.sorted { $0.datei < $1.datei }
            }
            fremde = ergebnis
            zuletztAbgeglichen = Date()
        } catch {
            log("❌ Abgleichen: \(error.localizedDescription)")
        }
    }

    private func pruefe(_ fund: URL, ordner: URL) -> FremdesBuch? {
        var name = fund.lastPathComponent
        var platzhalter = false
        if name.hasPrefix("."), name.hasSuffix(".icloud") {
            name = String(name.dropFirst().dropLast(".icloud".count))
            platzhalter = true
        }
        guard name.hasPrefix("geraet-"), name.hasSuffix(".json"), !name.contains(" "), name != eigeneDatei else { return nil }
        let url = ordner.appendingPathComponent(name)
        var eintrag = FremdesBuch(datei: name, zustand: platzhalter ? "Platzhalter (.icloud)" : "unbekannt")

        // Laden ausdrücklich anfordern: Seit iOS 18.4 lädt iOS die neuste Fassung nicht mehr von selbst (ADR-0012).
        do {
            try FileManager.default.startDownloadingUbiquitousItem(at: url)
        } catch {
            eintrag.fehler = "Laden anfordern: \(error.localizedDescription)"
        }

        let schluessel: Set<URLResourceKey> = [.ubiquitousItemDownloadingStatusKey, .contentModificationDateKey, .isUbiquitousItemKey]
        if let werte = try? url.resourceValues(forKeys: schluessel) {
            if let status = werte.ubiquitousItemDownloadingStatus {
                switch status {
                case .current: eintrag.zustand = "aktuell"
                case .downloaded: eintrag.zustand = "geladen, evtl. nicht die neuste Fassung"
                case .notDownloaded: eintrag.zustand = "nicht geladen"
                default: eintrag.zustand = status.rawValue
                }
            } else if werte.isUbiquitousItem == false {
                eintrag.zustand = "keine iCloud-Datei"
            }
            eintrag.geaendertAm = werte.contentModificationDate
        }

        var koordFehler: NSError?
        var daten: Data?
        var leseFehler: Error?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &koordFehler) { u in
            do { daten = try Data(contentsOf: u) } catch { leseFehler = error }
        }
        if let koordFehler {
            eintrag.fehler = "Koordination: \(koordFehler.localizedDescription)"
        } else if let leseFehler {
            eintrag.fehler = "Lesen: \(leseFehler.localizedDescription)"
        } else if let daten {
            do {
                let buch = try Spike.decoder.decode(Buch.self, from: daten)
                eintrag.buch = buch
                if gesehen[name] != buch.zaehler {
                    let verzug = Int(Date().timeIntervalSince(buch.geschriebenAm))
                    let vorher = gesehen[name].map { "\($0)" } ?? "–"
                    gesehen[name] = buch.zaehler
                    log("📥 \(buch.name): Zähler \(vorher) → \(buch.zaehler), angekommen \(verzug) s nach dem Schreiben (Zustand: \(eintrag.zustand))")
                }
            } catch {
                eintrag.fehler = "Unlesbar: \(error.localizedDescription)"
            }
        }
        return eintrag
    }
}

struct Inhalt: View {
    @EnvironmentObject private var spike: Spike
    @Environment(\.scenePhase) private var phase
    @State private var waehlen = false
    @AppStorage("autoSchreiben") private var autoSchreiben = false

    private let takt = Timer.publish(every: 15, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            Form {
                Section("Dieses Gerät") {
                    TextField("Name", text: $spike.name)
                        .onSubmit { spike.nameSpeichern() }
                    LabeledContent("Kennung", value: spike.geraetKennung)
                    LabeledContent("Zähler", value: "\(spike.zaehler)")
                    LabeledContent("Ordner", value: spike.ordner?.lastPathComponent ?? "keiner")
                    if let zeit = spike.zuletztAbgeglichen {
                        LabeledContent("Zuletzt abgeglichen") { Text(zeit, style: .relative) }
                    }
                }

                Section {
                    Button("Ordner in iCloud Drive wählen …") { waehlen = true }
                    TextField("Notiz (wird mitgeschrieben)", text: $spike.notiz)
                    Button("Eigenes Buch schreiben (Zähler + 1)") { spike.schreiben(); spike.abgleichen() }
                        .disabled(spike.ordner == nil)
                    Button("Jetzt abgleichen (andere lesen)") { spike.abgleichen() }
                        .disabled(spike.ordner == nil)
                    Toggle("Alle 15 s schreiben (Dauertest)", isOn: $autoSchreiben)
                    if spike.ordner != nil {
                        Button("Ordner vergessen", role: .destructive) { spike.ordnerVergessen() }
                    }
                } header: {
                    Text("Bedienung")
                } footer: {
                    Text("Solange die App offen ist, liest sie die anderen Bücher alle 15 s und beim Zurückkehren in die App.")
                }

                Section("Andere Geräte") {
                    if spike.fremde.isEmpty {
                        Text("Noch keine Bücher anderer Geräte gefunden").foregroundStyle(.secondary)
                    }
                    ForEach(spike.fremde) { f in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(f.buch.map { "\($0.name) · Zähler \($0.zaehler)" } ?? f.datei).bold()
                            if let b = f.buch {
                                Text("geschrieben ") + Text(b.geschriebenAm, style: .relative) + Text(" · Notiz: \(b.notiz.isEmpty ? "–" : b.notiz)")
                            }
                            Text("Zustand: \(f.zustand)").font(.caption)
                            if let fehler = f.fehler { Text(fehler).font(.caption).foregroundStyle(.red) }
                        }
                    }
                }

                Section("Alle Dateien im Ordner") {
                    ForEach(spike.alleDateien, id: \.self) { Text($0).font(.caption.monospaced()) }
                }

                Section {
                    ForEach(Array(spike.protokoll.enumerated()), id: \.offset) { _, zeile in
                        Text(zeile).font(.caption.monospaced())
                    }
                } header: {
                    HStack {
                        Text("Protokoll")
                        Spacer()
                        ShareLink(item: spike.protokoll.joined(separator: "\n")) { Label("Teilen", systemImage: "square.and.arrow.up") }
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Spike 02 · iCloud-Ordner")
        }
        .fileImporter(isPresented: $waehlen, allowedContentTypes: [.folder]) { ergebnis in
            switch ergebnis {
            case .success(let url): spike.ordnerGewaehlt(url)
            case .failure(let fehler): spike.log("❌ Auswahl: \(fehler.localizedDescription)")
            }
        }
        .onChange(of: phase) { _, neu in
            if neu == .active {
                spike.log("App im Vordergrund")
                spike.abgleichen()
            }
        }
        .onReceive(takt) { _ in
            guard phase == .active, spike.ordner != nil else { return }
            if autoSchreiben { spike.schreiben() }
            spike.abgleichen()
        }
    }
}
