import SwiftUI
import VorhabenCore

@main
struct VorhabenApp: App {
    @State private var library: ProjectLibrary
    private let initialRoute: Route?

    init() {
        let options = LaunchOptions.current
        let store: ProjectStoring
        if options.demo {
            // Demo-Modus (z. B. für automatische Screenshots): Beispieldaten nur im Speicher, echte Daten bleiben unberührt.
            store = InMemoryStore(projects: SampleData.projects())
        } else if let url = try? JSONFileStore.defaultURL() {
            store = JSONFileStore(url: url)
        } else {
            store = InMemoryStore()
        }
        let library = ProjectLibrary(store: store)
        _library = State(initialValue: library)
        initialRoute = options.route(in: library)
    }

    var body: some Scene {
        WindowGroup {
            RootView(initialRoute: initialRoute)
                .environment(library)
                .environment(\.locale, Formatting.locale)
        }
        #if os(macOS)
        .defaultSize(width: 1100, height: 740)
        #endif
    }
}

/// Startparameter, mit denen die Pipeline die App für Screenshots in einen bestimmten Zustand bringt.
///
/// Beispiel: `-vorhaben-demo YES -vorhaben-route project:0`
struct LaunchOptions {
    var demo: Bool
    var route: String?

    static var current: LaunchOptions {
        let defaults = UserDefaults.standard
        return LaunchOptions(demo: defaults.bool(forKey: "vorhaben-demo"), route: defaults.string(forKey: "vorhaben-route"))
    }

    func route(in library: ProjectLibrary) -> Route? {
        guard let route else { return nil }
        if route == "agenda" { return .agenda }
        if route.hasPrefix("project:"), let index = Int(route.dropFirst("project:".count)) {
            let projects = library.projects(withStatus: [.active])
            return projects.indices.contains(index) ? .project(projects[index].id) : nil
        }
        return nil
    }
}

/// Was im Hauptbereich angezeigt wird.
enum Route: Hashable {
    case agenda
    case project(UUID)
}
