import SwiftUI
import VorhabenCore

// MARK: - Vorhaben

/// Erfassen und Bearbeiten der Stammdaten eines Vorhabens – mit Leitfragen für Ziel und Abschlusskriterien.
struct ProjectEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let isNew: Bool
    let onSave: (Project) -> Void
    @State private var draft: Project

    init(project: Project, isNew: Bool, onSave: @escaping (Project) -> Void) {
        self.isNew = isNew
        self.onSave = onSave
        _draft = State(initialValue: project)
    }

    private var trimmedName: String { draft.name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name des Vorhabens", text: $draft.name)
                    Picker("Status", selection: $draft.status) {
                        ForEach(ProjectStatus.allCases, id: \.self) { status in
                            Text(status.title).tag(status)
                        }
                    }
                }

                Section {
                    TextField("Was soll erreicht werden?", text: $draft.goal, axis: .vertical)
                        .lineLimit(3...10)
                } header: {
                    Text("Ziel")
                } footer: {
                    Text("Leitfragen: Was ist am Ende anders als heute? Für wen? Warum ist es wichtig? Was gehört ausdrücklich nicht dazu?")
                }

                Section {
                    ForEach($draft.criteria) { $criterion in
                        HStack {
                            TextField("Kriterium", text: $criterion.text, axis: .vertical)
                            Button {
                                draft.criteria.removeAll { $0.id == criterion.id }
                            } label: {
                                Image(systemName: "minus.circle.fill").foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("Kriterium entfernen")
                        }
                    }
                    Button {
                        draft.criteria.append(CompletionCriterion(text: ""))
                    } label: {
                        Label("Kriterium hinzufügen", systemImage: "plus")
                    }
                } header: {
                    Text("Fertig, wenn …")
                } footer: {
                    Text("Woran ist eindeutig erkennbar, dass das Vorhaben abgeschlossen ist? Zum Beispiel: «Anlage ist am Netz», «Förderbeitrag verteilt».")
                }

                Section("Zeitraum") {
                    OptionalDatePicker(title: "Startdatum", date: $draft.startDate)
                    OptionalDatePicker(title: "Geplantes Ende", date: $draft.targetDate)
                }

                Section("Darstellung") {
                    Picker("Farbe", selection: $draft.color) {
                        ForEach(ProjectColor.allCases, id: \.self) { color in
                            Label {
                                Text(color.title)
                            } icon: {
                                Image(systemName: "circle.fill").foregroundStyle(color.color)
                            }
                            .tag(color)
                        }
                    }
                    SymbolGrid(selection: $draft.symbol, color: draft.color)
                }
            }
            .formStyle(.grouped)
            .navigationTitle(isNew ? "Neues Vorhaben" : "Vorhaben bearbeiten")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isNew ? "Anlegen" : "Sichern") {
                        var project = draft
                        project.name = trimmedName
                        project.goal = project.goal.trimmingCharacters(in: .whitespacesAndNewlines)
                        project.criteria = project.criteria
                            .map { var c = $0; c.text = c.text.trimmingCharacters(in: .whitespacesAndNewlines); return c }
                            .filter { !$0.text.isEmpty }
                        onSave(project)
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
        .editorFrame()
    }
}

private struct SymbolGrid: View {
    @Binding var selection: String
    var color: ProjectColor

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 40), spacing: 10)], spacing: 10) {
            ForEach(projectSymbols, id: \.self) { symbol in
                Button {
                    selection = symbol
                } label: {
                    ProjectIcon(symbol: symbol, color: symbol == selection ? color : .gray, size: 38)
                        .overlay {
                            if symbol == selection {
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .strokeBorder(Color.primary, lineWidth: 2)
                                    .padding(-3)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(symbol)
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Aufgabe

struct TaskEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let isNew: Bool
    let milestones: [Milestone]
    let onSave: (ProjectTask) -> Void
    let onDelete: (() -> Void)?
    @State private var draft: ProjectTask
    @State private var confirmingDelete = false

    init(task: ProjectTask, isNew: Bool, milestones: [Milestone], onSave: @escaping (ProjectTask) -> Void, onDelete: (() -> Void)? = nil) {
        self.isNew = isNew
        self.milestones = milestones
        self.onSave = onSave
        self.onDelete = onDelete
        _draft = State(initialValue: task)
    }

    private var trimmedTitle: String { draft.title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Aufgabe", text: $draft.title, axis: .vertical)
                    Picker("Status", selection: $draft.status) {
                        ForEach(TaskStatus.allCases, id: \.self) { status in
                            Text(status.title).tag(status)
                        }
                    }
                }

                Section {
                    OptionalDatePicker(title: "Fälligkeit", date: $draft.dueDate)
                    Picker("Meilenstein", selection: $draft.milestoneID) {
                        Text("Keiner").tag(UUID?.none)
                        ForEach(milestones) { milestone in
                            Text(milestone.title).tag(UUID?.some(milestone.id))
                        }
                    }
                }

                Section("Notizen") {
                    TextField("Notizen", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...10)
                }

                if onDelete != nil {
                    Section {
                        Button("Aufgabe löschen", role: .destructive) { confirmingDelete = true }
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(isNew ? "Neue Aufgabe" : "Aufgabe")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isNew ? "Hinzufügen" : "Sichern") {
                        var task = draft
                        task.title = trimmedTitle
                        onSave(task)
                        dismiss()
                    }
                    .disabled(trimmedTitle.isEmpty)
                }
            }
            .confirmationDialog("Aufgabe löschen?", isPresented: $confirmingDelete, titleVisibility: .visible) {
                Button("Löschen", role: .destructive) {
                    onDelete?()
                    dismiss()
                }
            }
        }
        .editorFrame()
    }
}

// MARK: - Meilenstein

struct MilestoneEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let isNew: Bool
    let onSave: (Milestone) -> Void
    let onDelete: (() -> Void)?
    @State private var draft: Milestone
    @State private var confirmingDelete = false

    init(milestone: Milestone, isNew: Bool, onSave: @escaping (Milestone) -> Void, onDelete: (() -> Void)? = nil) {
        self.isNew = isNew
        self.onSave = onSave
        self.onDelete = onDelete
        _draft = State(initialValue: milestone)
    }

    private var trimmedTitle: String { draft.title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Meilenstein, z. B. «Förderantrag eingereicht»", text: $draft.title, axis: .vertical)
                    OptionalDatePicker(title: "Termin", date: $draft.dueDate)
                    Toggle("Erreicht", isOn: Binding(
                        get: { draft.reachedAt != nil },
                        set: { draft.reachedAt = $0 ? (draft.reachedAt ?? Date()) : nil }
                    ))
                }

                Section("Notizen") {
                    TextField("Notizen", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...10)
                }

                if onDelete != nil {
                    Section {
                        Button("Meilenstein löschen", role: .destructive) { confirmingDelete = true }
                    } footer: {
                        Text("Zugeordnete Aufgaben bleiben erhalten.")
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(isNew ? "Neuer Meilenstein" : "Meilenstein")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isNew ? "Hinzufügen" : "Sichern") {
                        var milestone = draft
                        milestone.title = trimmedTitle
                        onSave(milestone)
                        dismiss()
                    }
                    .disabled(trimmedTitle.isEmpty)
                }
            }
            .confirmationDialog("Meilenstein löschen?", isPresented: $confirmingDelete, titleVisibility: .visible) {
                Button("Löschen", role: .destructive) {
                    onDelete?()
                    dismiss()
                }
            }
        }
        .editorFrame()
    }
}
