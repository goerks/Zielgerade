import SwiftUI
import VorhabenCore

struct RootView: View {
    @Environment(ProjectLibrary.self) private var library
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    let initialRoute: Route?
    @State private var selection: Route?
    @State private var didApplyInitialRoute = false

    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selection)
        } detail: {
            switch selection {
            case .agenda:
                AgendaView(selection: $selection)
            case let .project(id):
                ProjectDetailView(projectID: id, selection: $selection)
                    .id(id)
            case nil:
                ContentUnavailableView(
                    "Kein Vorhaben ausgewählt",
                    systemImage: "square.stack.3d.up",
                    description: Text("Links ein Vorhaben oder «Heute & Woche» wählen.")
                )
            }
        }
        .onAppear(perform: applyInitialRoute)
        .alert("Fehler", isPresented: errorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(library.lastError ?? "")
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { library.lastError != nil },
            set: { isPresented in if !isPresented { library.lastError = nil } }
        )
    }

    private func applyInitialRoute() {
        guard !didApplyInitialRoute else { return }
        didApplyInitialRoute = true
        if let initialRoute {
            selection = initialRoute
            return
        }
        #if os(iOS)
        // Auf dem iPhone mit der Übersicht starten, auf iPad/Mac direkt «Heute & Woche» zeigen.
        if horizontalSizeClass != .compact { selection = .agenda }
        #else
        selection = .agenda
        #endif
    }
}

// MARK: - Seitenleiste

struct SidebarView: View {
    @Environment(ProjectLibrary.self) private var library
    @Binding var selection: Route?

    @State private var showingNewProject = false
    @State private var confirmingDeleteAll = false

    var body: some View {
        List(selection: $selection) {
            NavigationLink(value: Route.agenda) {
                Label("Heute & Woche", systemImage: "calendar")
            }
            .badge(dueNowCount)

            if library.projects.isEmpty {
                Section {
                    Button {
                        showingNewProject = true
                    } label: {
                        Label("Erstes Vorhaben anlegen", systemImage: "plus.circle")
                    }
                    Button {
                        addSampleProjects()
                    } label: {
                        Label("Beispiel-Vorhaben laden", systemImage: "wand.and.stars")
                    }
                } footer: {
                    Text("Die Beispiele zeigen, wie ein Vorhaben aufgebaut sein kann. Sie lassen sich jederzeit wieder löschen.")
                }
            }

            projectSection("Aktiv", statuses: [.active])
            projectSection("Ideen", statuses: [.idea])
            projectSection("Pausiert", statuses: [.onHold])
            projectSection("Abgeschlossen", statuses: [.completed, .archived])
        }
        .navigationTitle("Vorhaben")
        #if os(macOS)
        .navigationSplitViewColumnWidth(min: 240, ideal: 280)
        #endif
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingNewProject = true
                } label: {
                    Label("Neues Vorhaben", systemImage: "plus")
                }
            }
            ToolbarItem(placement: .secondaryAction) {
                Menu {
                    Button {
                        addSampleProjects()
                    } label: {
                        Label("Beispiel-Vorhaben hinzufügen", systemImage: "wand.and.stars")
                    }
                    Divider()
                    Button(role: .destructive) {
                        confirmingDeleteAll = true
                    } label: {
                        Label("Alle Daten löschen …", systemImage: "trash")
                    }
                } label: {
                    Label("Mehr", systemImage: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingNewProject) {
            ProjectEditorView(project: Project(name: ""), isNew: true) { project in
                let created = library.addProject(project)
                selection = .project(created.id)
            }
        }
        .confirmationDialog("Alle Vorhaben unwiderruflich löschen?", isPresented: $confirmingDeleteAll, titleVisibility: .visible) {
            Button("Alle Daten löschen", role: .destructive) {
                library.replaceAll(with: [])
                selection = nil
            }
        }
    }

    @ViewBuilder
    private func projectSection(_ title: String, statuses: Set<ProjectStatus>) -> some View {
        let projects = library.projects(withStatus: statuses)
        if !projects.isEmpty {
            Section(title) {
                ForEach(projects) { project in
                    NavigationLink(value: Route.project(project.id)) {
                        ProjectRow(project: project)
                    }
                }
            }
        }
    }

    /// Überfällige und heute fällige Einträge.
    private var dueNowCount: Int {
        library.agenda()
            .filter { $0.bucket == .overdue || $0.bucket == .today }
            .reduce(0) { $0 + $1.items.count }
    }

    private func addSampleProjects() {
        library.replaceAll(with: library.projects + SampleData.projects(now: library.now(), calendar: library.calendar))
    }
}

struct ProjectRow: View {
    @Environment(ProjectLibrary.self) private var library
    var project: Project

    var body: some View {
        HStack(spacing: 12) {
            ProjectIcon(symbol: project.symbol, color: project.color, size: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(project.name)
                    .lineLimit(2)
                if project.status.isOpen, let next = project.nextDeadline() {
                    HStack(spacing: 4) {
                        Text(next.title).lineLimit(1)
                        Text("·")
                        DueText(date: next.date, now: library.now(), calendar: library.calendar)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                } else if let completed = project.completedAt {
                    Text("Abgeschlossen am \(Formatting.date(completed))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}
