import EventKit
import SwiftUI
import ZielgeradeKern

/// Zielgerade – Inkrement 2: UC-01 v1.0, UC-02 v1.1 und UC-12 v1.0 (Aufgaben und Apple Erinnerungen, freigegeben 2026-12-20).
@main
struct ZielgeradeApp: App {
    @State private var bestand = Start.bestand()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            VorhabenListe()
                .environment(bestand)
                .environment(\.locale, Locale(identifier: "de_CH"))
                .tint(.alpenAkzent)
                // UC-12*a–*c: Stand aus Erinnerungen beim Start, beim Wechsel in den Vordergrund und bei Änderungen (ADR-0008, Punkt 5).
                .task {
                    await Start.vorbereiten(bestand)
                    await bestand.abgleichen()
                }
                .onChange(of: phase) { _, neu in
                    if neu == .active { Task { await bestand.abgleichen() } }
                }
                .onReceive(NotificationCenter.default.publisher(for: .EKEventStoreChanged)) { _ in
                    Task { await bestand.abgleichen() }
                }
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

    /// UI-Tests (`-uitest-erinnerung`): eine unverknüpfte Erinnerung «Suchziel Gamma» in der Liste «UI-Test» anlegen,
    /// damit UC-12.1b (suchen und verlinken) mit echten Erinnerungen geprüft werden kann. Nur im Debug-Build.
    static func vorbereiten(_ bestand: Bestand) async {
        #if DEBUG
        guard argumente.contains("-uitest-erinnerung"), let quelle = bestand.erinnerungen, await quelle.zugriffErbitten(),
              let liste = try? quelle.liste(kennung: nil, name: "UI-Test"),
              let markierung = URL(string: "zielgerade-test://vorbereitet") else { return }
        _ = try? quelle.anlegen(ErinnerungsDaten(titel: "Suchziel Gamma", notizen: "Vorbereitet vom UI-Test"), liste: liste.kennung, rueckverweis: markierung)
        #endif
    }

    static func bestand() -> Bestand {
        #if DEBUG
        if argumente.contains("-demo") { return Demo.bestand() }
        // UI-Tests: echter Dateispeicher (durch die Sandbox), aber jedes Mal leer in einem eigenen temporären Ordner.
        if argumente.contains("-uitest") {
            let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("uitest-\(UUID().uuidString)")
            return Bestand(speicher: DateiSpeicher(url: ordner.appendingPathComponent("zielgerade.json")), erinnerungen: EventKitErinnerungen())
        }
        #endif
        return Bestand(speicher: DateiSpeicher.standard(), erinnerungen: EventKitErinnerungen())
    }
}
