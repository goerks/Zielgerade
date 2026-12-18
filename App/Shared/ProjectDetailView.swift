import SwiftUI
import VorhabenCore

/// Alles zu einem Vorhaben: Ziel, Abschlusskriterien, Meilensteine, Aufgaben, Journal.
struct ProjectDetailView: View {
    @Environment(ProjectLibrary.self) private var library
    let projectID: UUID
    @Binding var selection: Route?

    var body: some View {
        if let project = library.project(id: projectID) {
            ProjectDetailContent(project: project, selection: $selection)
        } else {
            ContentUnavailableView("Vorhaben nicht gefunden", systemImage: "questionmark.folder")
        }
    }
}

private enum EditorSheet: Identifiable {
    case project
    case newTask
    case task(ProjectTask)
    case newMilestone
    case milestone(Milestone)

    var id: String {
        switch self {
        case .project: "project"
        case .newTask: "new-task"
        case let .task(task): "task-\(task.id)"
        case .newMilestone: "new-milestone"
        case let .milestone(milestone): "milestone-\(milestone.id)"
        }
    }
}

private enum TaskFilter: String, CaseIterable, Identifiable {
    case open = "Offen"
    case done = "Erledigt"
    case all = "Alle"
    var id: String { rawValue }
}

private struct ProjectDetailContent: View {
    @Environment(ProjectLibrary.self) private var library
    let project: Project
    @Binding var selection: Route?

    @State private var sheet: EditorSheet?
    @State private var taskFilter: TaskFilter = .open
    @State private var quickTaskTitle = ""
    @State private var journalText = ""
    @State private var confirmingDelete = false

    private var now: Date { library.now() }
    private var calendar: Calendar { library.calendar }

    var body: some View {
        List {
            headerSection
            goalSection
            criteriaSection
            milestoneSection
            taskSection
            journalSection
        }
        .vorhabenListStyle()
        .navigationTitle(project.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar { toolbarContent }
        .sheet(item: $sheet) { sheet in
            sheetContent(sheet)
        }
        .confirmationDialog("«\(project.name)» löschen?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Vorhaben löschen", role: .destructive) {
                library.deleteProject(id: project.id)
                selection = nil
            }
        } message: {
            Text("Alle Aufgaben, Meilensteine und Journal-Einträge dieses Vorhabens werden gelöscht.")
        }
    }

    // MARK: Kopf

    private var headerSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 14) {
                    ProjectIcon(symbol: project.symbol, color: project.color, size: 52)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(project.name)
                            .font(.title2.weight(.semibold))
                        StatusBadge(status: project.status)
                    }
                }

                if let range = Formatting.dateRange(start: project.startDate, end: project.targetDate) {
                    Label(range, systemImage: "calendar")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let progress = project.taskProgress {
                    VStack(alignment: .leading, spacing: 4) {
                        ProgressView(value: progress)
                            .tint(project.color.color)
                        Text(progressText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if project.status.isOpen, let next = project.nextDeadline() {
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                        Text("Nächste Frist: \(next.title)")
                            .lineLimit(2)
                        Text("·")
                        DueText(date: next.date, now: now, calendar: calendar)
                    }
                    .font(.subheadline)
                }

                if project.isReadyToComplete {
                    Button {
                        library.setStatus(.completed, forProject: project.id)
                    } label: {
                        Label("Alle Kriterien erfüllt – Vorhaben abschliessen", systemImage: "checkmark.seal")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }
            }
            .padding(.vertical, 6)
        }
    }

    private var progressText: String {
        var parts = ["\(project.doneTasks.count) von \(project.tasks.count) Aufgaben erledigt"]
        if !project.milestones.isEmpty {
            parts.append("\(project.reachedMilestoneCount) von \(project.milestones.count) Meilensteinen erreicht")
        }
        return parts.joined(separator: " · ")
    }

    // MARK: Ziel & Kriterien

    private var goalSection: some View {
        Section("Ziel") {
            if project.goal.isEmpty {
                Button {
                    sheet = .project
                } label: {
                    Label("Ziel formulieren …", systemImage: "target")
                }
            } else {
                Text(project.goal)
                    .textSelection(.enabled)
            }
        }
    }

    private var criteriaSection: some View {
        Section {
            if project.criteria.isEmpty {
                Button {
                    sheet = .project
                } label: {
                    Label("Abschlusskriterien festlegen …", systemImage: "checklist")
                }
            }
            ForEach(project.criteria) { criterion in
                HStack(spacing: 12) {
                    CheckButton(isOn: criterion.isMet, tint: .green) {
                        library.toggleCriterion(criterion.id, inProject: project.id)
                    }
                    Text(criterion.text)
                        .foregroundStyle(criterion.isMet ? Color.secondary : Color.primary)
                }
            }
        } header: {
            Text("Fertig, wenn …")
        } footer: {
            if !project.criteria.isEmpty {
                Text("\(project.criteria.filter(\.isMet).count) von \(project.criteria.count) Kriterien erfüllt")
            }
        }
    }

    // MARK: Meilensteine

    private var milestoneSection: some View {
        Section("Meilensteine") {
            ForEach(project.sortedMilestones) { milestone in
                MilestoneRow(
                    milestone: milestone,
                    taskCounts: taskCounts(for: milestone),
                    color: project.color,
                    toggle: { withAnimation { library.toggleMilestone(milestone.id, inProject: project.id) } },
                    open: { sheet = .milestone(milestone) }
                )
                .swipeActions {
                    Button(role: .destructive) {
                        library.deleteMilestone(milestone.id, inProject: project.id)
                    } label: {
                        Label("Löschen", systemImage: "trash")
                    }
                }
            }
            Button {
                sheet = .newMilestone
            } label: {
                Label("Meilenstein hinzufügen", systemImage: "plus")
            }
        }
    }

    private func taskCounts(for milestone: Milestone) -> (done: Int, total: Int) {
        let tasks = project.tasks.filter { $0.milestoneID == milestone.id }
        return (tasks.filter(\.isDone).count, tasks.count)
    }

    // MARK: Aufgaben

    private var filteredTasks: [ProjectTask] {
        let sorted = project.sortedTasks
        switch taskFilter {
        case .open: return sorted.filter { !$0.isDone }
        case .done: return sorted.filter(\.isDone).sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
        case .all: return sorted
        }
    }

    private var taskSection: some View {
        Section {
            Picker("Filter", selection: $taskFilter) {
                ForEach(TaskFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            ForEach(filteredTasks) { task in
                TaskRow(
                    task: task,
                    milestone: project.milestone(id: task.milestoneID),
                    now: now,
                    calendar: calendar,
                    toggle: { withAnimation { library.toggleTask(task.id, inProject: project.id) } },
                    open: { sheet = .task(task) }
                )
                .swipeActions {
                    Button(role: .destructive) {
                        library.deleteTask(task.id, inProject: project.id)
                    } label: {
                        Label("Löschen", systemImage: "trash")
                    }
                }
            }

            if filteredTasks.isEmpty {
                Text(taskFilter == .done ? "Noch nichts erledigt." : "Keine offenen Aufgaben.")
                    .foregroundStyle(.secondary)
            }

            HStack {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(project.color.color)
                TextField("Neue Aufgabe", text: $quickTaskTitle)
                    .onSubmit(addQuickTask)
                    .submitLabel(.done)
                Button("Details …") { sheet = .newTask }
                    .buttonStyle(.borderless)
                    .font(.caption)
            }
        } header: {
            Text("Aufgaben")
        } footer: {
            Text("Mit Eingabetaste schnell erfassen, über «Details …» mit Fälligkeit und Meilenstein.")
        }
    }

    private func addQuickTask() {
        let title = quickTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        library.addTask(ProjectTask(title: title), toProject: project.id)
        quickTaskTitle = ""
        if taskFilter == .done { taskFilter = .open }
    }

    // MARK: Journal

    private var journalSection: some View {
        Section("Journal") {
            HStack(alignment: .top) {
                TextField("Notiz hinzufügen …", text: $journalText, axis: .vertical)
                    .lineLimit(1...5)
                Button("Hinzufügen") {
                    library.addJournalEntry(journalText, toProject: project.id)
                    journalText = ""
                }
                .buttonStyle(.borderless)
                .disabled(journalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            ForEach(project.journal.sorted { $0.date > $1.date }) { entry in
                VStack(alignment: .leading, spacing: 4) {
                    Text(Formatting.dateWithWeekday(entry.date))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(entry.text)
                        .textSelection(.enabled)
                }
                .padding(.vertical, 2)
                .swipeActions {
                    Button(role: .destructive) {
                        library.deleteJournalEntry(entry.id, inProject: project.id)
                    } label: {
                        Label("Löschen", systemImage: "trash")
                    }
                }
            }
        }
    }

    // MARK: Werkzeugleiste & Blätter

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button("Bearbeiten") { sheet = .project }
        }
        ToolbarItem(placement: .secondaryAction) {
            Menu {
                Picker("Status", selection: Binding(
                    get: { project.status },
                    set: { library.setStatus($0, forProject: project.id) }
                )) {
                    ForEach(ProjectStatus.allCases, id: \.self) { status in
                        Label(status.title, systemImage: status.symbol).tag(status)
                    }
                }
                Divider()
                Button(role: .destructive) {
                    confirmingDelete = true
                } label: {
                    Label("Vorhaben löschen …", systemImage: "trash")
                }
            } label: {
                Label("Mehr", systemImage: "ellipsis.circle")
            }
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: EditorSheet) -> some View {
        switch sheet {
        case .project:
            ProjectEditorView(project: project, isNew: false, onSave: { library.updateProject($0) })
        case .newTask:
            TaskEditorView(task: ProjectTask(title: quickTaskTitle), isNew: true, milestones: project.sortedMilestones, onSave: {
                library.addTask($0, toProject: project.id)
                quickTaskTitle = ""
            })
        case let .task(task):
            TaskEditorView(task: task, isNew: false, milestones: project.sortedMilestones,
                           onSave: { library.updateTask($0, inProject: project.id) },
                           onDelete: { library.deleteTask(task.id, inProject: project.id) })
        case .newMilestone:
            MilestoneEditorView(milestone: Milestone(title: ""), isNew: true, onSave: {
                library.addMilestone($0, toProject: project.id)
            })
        case let .milestone(milestone):
            MilestoneEditorView(milestone: milestone, isNew: false,
                                onSave: { library.updateMilestone($0, inProject: project.id) },
                                onDelete: { library.deleteMilestone(milestone.id, inProject: project.id) })
        }
    }
}

// MARK: - Zeilen

private struct MilestoneRow: View {
    @Environment(ProjectLibrary.self) private var library
    var milestone: Milestone
    var taskCounts: (done: Int, total: Int)
    var color: ProjectColor
    var toggle: () -> Void
    var open: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: toggle) {
                Image(systemName: milestone.isReached ? "flag.fill" : "flag")
                    .font(.title3)
                    .foregroundStyle(milestone.isReached ? color.color : Color.secondary)
                    .frame(width: 24)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(milestone.isReached ? "Erreicht" : "Offen")

            Button(action: open) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(milestone.title)
                        .foregroundStyle(milestone.isReached ? Color.secondary : Color.primary)
                    HStack(spacing: 8) {
                        if let due = milestone.dueDate {
                            if milestone.isReached {
                                Text(Formatting.date(due)).font(.caption).foregroundStyle(.secondary)
                            } else {
                                DueText(date: due, now: library.now(), calendar: library.calendar)
                            }
                        }
                        if taskCounts.total > 0 {
                            Text("\(taskCounts.done)/\(taskCounts.total) Aufgaben")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

private struct TaskRow: View {
    var task: ProjectTask
    var milestone: Milestone?
    var now: Date
    var calendar: Calendar
    var toggle: () -> Void
    var open: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            CheckButton(isOn: task.isDone, action: toggle)
            Button(action: open) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(task.title)
                        .strikethrough(task.isDone)
                        .foregroundStyle(task.isDone ? Color.secondary : Color.primary)
                    HStack(spacing: 8) {
                        if let due = task.dueDate, !task.isDone {
                            DueText(date: due, now: now, calendar: calendar)
                        }
                        if task.status == .inProgress || task.status == .waiting {
                            Text(task.status.title)
                                .font(.caption)
                                .foregroundStyle(task.status.tint)
                        }
                        if let milestone {
                            Label(milestone.title, systemImage: "flag")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
