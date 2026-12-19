import SwiftUI
import ZielgeradeKern

/// Zielgerade – Inkrement 1: UC-01 «Vorhaben aufsetzen» und UC-02 «Eckpunkte erfassen» (beide v1.0, freigegeben 2026-12-19).
@main
struct ZielgeradeApp: App {
    @State private var bestand = Start.bestand()

    var body: some Scene {
        WindowGroup {
            VorhabenListe()
                .environment(bestand)
                .environment(\.locale, Locale(identifier: "de_CH"))
                .tint(.alpenAkzent)
        }
        #if os(macOS)
        .defaultSize(width: 960, height: 720)
        #endif
    }
}

/// Startoptionen. Im Debug-Build lassen sich Beispieldaten und eine Startansicht wählen,
/// damit die CI Bildschirmfotos erzeugen kann (`-demo`, `-ansicht liste|neu|detail|aufgabe|termin`)
/// und UI-Tests mit leerem Bestand ausführen können (`-uitest`).
@MainActor
enum Start {
    static var argumente: [String] { ProcessInfo.processInfo.arguments }

    static var ansicht: String? {
        guard let index = argumente.firstIndex(of: "-ansicht"), index + 1 < argumente.count else { return nil }
        return argumente[index + 1]
    }

    static func bestand() -> Bestand {
        #if DEBUG
        if argumente.contains("-demo") { return Demo.bestand() }
        // UI-Tests: echter Dateispeicher (durch die Sandbox), aber jedes Mal leer in einem eigenen temporären Ordner.
        if argumente.contains("-uitest") {
            let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("uitest-\(UUID().uuidString)")
            return Bestand(speicher: DateiSpeicher(url: ordner.appendingPathComponent("zielgerade.json")))
        }
        #endif
        return Bestand(speicher: DateiSpeicher.standard())
    }
}
