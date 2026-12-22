import Contacts
import EventKit
import SwiftUI
import ZielgeradeKern

/// Zielgerade – Inkrement 4: Kontakte (UC-05 v1.0, ADR-0011) auf Inkrement 3 (UC-01 v1.2, UC-04, UC-08, UC-12 v1.1, UC-13, UC-14; ADR-0009).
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
                    await bestand.kontakteAbgleichen()
                }
                .onChange(of: phase) { _, neu in
                    if neu == .active {
                        Task {
                            await bestand.abgleichen()
                            await bestand.kontakteAbgleichen()
                        }
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .EKEventStoreChanged)) { _ in
                    Task { await bestand.abgleichen() }
                }
                // UC-05*e, *f: Stand des Adressbuchs beim Start, im Vordergrund und bei Änderungen (ADR-0011, Punkt 5).
                .onReceive(NotificationCenter.default.publisher(for: .CNContactStoreDidChange)) { _ in
                    Task { await bestand.kontakteAbgleichen() }
                }
        }
        #if os(macOS)
        .defaultSize(width: 960, height: 720)
        #endif
    }
}

/// Startoptionen. Im Debug-Build lassen sich Beispieldaten und eine Startansicht wählen,
/// damit die CI Bildschirmfotos erzeugen kann (`-demo`, `-ansicht liste|neu|detail|aufgabe|termin`)
/// und UI-Tests mit leerem Bestand und nachgebildetem Adressbuch ausführen können (`-uitest`).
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
        if argumente.contains("-demo") { await Demo.kontakte(bestand) }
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
            // Adressbuch: Nachbildung mit erfundenen Einträgen, nie das echte Adressbuch (UC-05, keine echten Daten).
            return Bestand(speicher: DateiSpeicher(url: ordner.appendingPathComponent("zielgerade.json")), erinnerungen: EventKitErinnerungen(),
                           adressbuch: Demo.adressbuch())
        }
        #endif
        return Bestand(speicher: DateiSpeicher.standard(), erinnerungen: EventKitErinnerungen(), adressbuch: ContactsAdressbuch())
    }
}
