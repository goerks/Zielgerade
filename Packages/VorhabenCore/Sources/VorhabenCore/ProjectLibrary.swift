import Foundation
import Observation

/// Zentrale Datenhaltung der App: alle Vorhaben plus sämtliche Änderungsoperationen.
///
/// Jede Änderung wird sofort gespeichert. Die Oberfläche beobachtet die Bibliothek über `@Observable`.
@Observable
public final class ProjectLibrary {
    public private(set) var projects: [Project] = []
    /// Letzter Fehler beim Laden oder Speichern (für eine Meldung in der Oberfläche).
    public var lastError: String?

    @ObservationIgnored private let store: ProjectStoring
    @ObservationIgnored public var now: () -> Date
    @ObservationIgnored public var calendar: Calendar

    public init(store: ProjectStoring, now: @escaping () -> Date = Date.init, calendar: Calendar = .vorhaben) {
        self.store = store
        self.now = now
        self.calendar = calendar
        load()
    }

    // MARK: Laden & Speichern

    public func load() {
        do {
            projects = try store.load()
            lastError = nil
        } catch {
            lastError = "Daten konnten nicht geladen werden: \(error.localizedDescription)"
        }
    }

    private func persist() {
        do {
            try store.save(projects)
        } catch {
            lastError = "Daten konnten nicht gespeichert werden: \(error.localizedDescription)"
        }
    }

    /// Ersetzt alle Daten (z. B. Beispieldaten laden oder alles löschen).
    public func replaceAll(with projects: [Project]) {
        self.projects = projects
        persist()
    }

    // MARK: Abfragen

    public func project(id: UUID) -> Project? {
        projects.first { $0.id == id }
    }

    /// Vorhaben einer Status-Gruppe, sinnvoll sortiert (nächste Frist zuerst, dann Name).
    public func projects(withStatus statuses: Set<ProjectStatus>) -> [Project] {
        projects
            .filter { statuses.contains($0.status) }
            .sorted { a, b in
                switch (a.nextDeadline()?.date, b.nextDeadline()?.date) {
                case let (x?, y?) where x != y: return x < y
                case (_?, nil): return true
                case (nil, _?): return false
                default: return a.name.localizedCompare(b.name) == .orderedAscending
                }
            }
    }

    public func agenda(horizonDays: Int = 7) -> [AgendaSection] {
        Agenda.build(projects: projects, now: now(), calendar: calendar, horizonDays: horizonDays)
    }

    // MARK: Vorhaben

    @discardableResult
    public func addProject(_ project: Project) -> Project {
        var project = project
        let timestamp = now()
        project.createdAt = timestamp
        project.updatedAt = timestamp
        projects.append(project)
        persist()
        return project
    }

    /// Übernimmt die bearbeiteten Stammdaten eines Vorhabens.
    public func updateProject(_ project: Project) {
        mutate(project.id) { stored in
            let statusChanged = stored.status != project.status
            stored = project
            if statusChanged { Self.applyStatusSideEffects(&stored, now: now()) }
        }
    }

    public func deleteProject(id: UUID) {
        projects.removeAll { $0.id == id }
        persist()
    }

    public func setStatus(_ status: ProjectStatus, forProject id: UUID) {
        mutate(id) { project in
            project.status = status
            Self.applyStatusSideEffects(&project, now: now())
        }
    }

    private static func applyStatusSideEffects(_ project: inout Project, now: Date) {
        switch project.status {
        case .completed:
            if project.completedAt == nil { project.completedAt = now }
        case .archived:
            break
        case .idea, .active, .onHold:
            project.completedAt = nil
        }
    }

    public func toggleCriterion(_ criterionID: UUID, inProject projectID: UUID) {
        mutate(projectID) { project in
            guard let index = project.criteria.firstIndex(where: { $0.id == criterionID }) else { return }
            project.criteria[index].isMet.toggle()
        }
    }

    // MARK: Aufgaben

    public func addTask(_ task: ProjectTask, toProject projectID: UUID) {
        mutate(projectID) { project in
            var task = task
            task.createdAt = now()
            if task.status == .done, task.completedAt == nil { task.completedAt = now() }
            project.tasks.append(task)
        }
    }

    public func updateTask(_ task: ProjectTask, inProject projectID: UUID) {
        mutate(projectID) { project in
            guard let index = project.tasks.firstIndex(where: { $0.id == task.id }) else { return }
            var task = task
            if task.status == .done {
                if task.completedAt == nil { task.completedAt = now() }
            } else {
                task.completedAt = nil
            }
            project.tasks[index] = task
        }
    }

    /// Hakt eine Aufgabe ab bzw. öffnet sie wieder.
    public func toggleTask(_ taskID: UUID, inProject projectID: UUID) {
        mutate(projectID) { project in
            guard let index = project.tasks.firstIndex(where: { $0.id == taskID }) else { return }
            if project.tasks[index].isDone {
                project.tasks[index].status = .open
                project.tasks[index].completedAt = nil
            } else {
                project.tasks[index].status = .done
                project.tasks[index].completedAt = now()
            }
        }
    }

    public func deleteTask(_ taskID: UUID, inProject projectID: UUID) {
        mutate(projectID) { project in
            project.tasks.removeAll { $0.id == taskID }
        }
    }

    // MARK: Meilensteine

    public func addMilestone(_ milestone: Milestone, toProject projectID: UUID) {
        mutate(projectID) { project in
            project.milestones.append(milestone)
        }
    }

    public func updateMilestone(_ milestone: Milestone, inProject projectID: UUID) {
        mutate(projectID) { project in
            guard let index = project.milestones.firstIndex(where: { $0.id == milestone.id }) else { return }
            project.milestones[index] = milestone
        }
    }

    public func toggleMilestone(_ milestoneID: UUID, inProject projectID: UUID) {
        mutate(projectID) { project in
            guard let index = project.milestones.firstIndex(where: { $0.id == milestoneID }) else { return }
            project.milestones[index].reachedAt = project.milestones[index].isReached ? nil : now()
        }
    }

    /// Löscht einen Meilenstein. Zugeordnete Aufgaben bleiben erhalten, verlieren aber die Zuordnung.
    public func deleteMilestone(_ milestoneID: UUID, inProject projectID: UUID) {
        mutate(projectID) { project in
            project.milestones.removeAll { $0.id == milestoneID }
            for index in project.tasks.indices where project.tasks[index].milestoneID == milestoneID {
                project.tasks[index].milestoneID = nil
            }
        }
    }

    // MARK: Journal

    public func addJournalEntry(_ text: String, toProject projectID: UUID) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        mutate(projectID) { project in
            project.journal.append(JournalEntry(date: now(), text: trimmed))
        }
    }

    public func deleteJournalEntry(_ entryID: UUID, inProject projectID: UUID) {
        mutate(projectID) { project in
            project.journal.removeAll { $0.id == entryID }
        }
    }

    // MARK: Hilfsfunktion

    private func mutate(_ projectID: UUID, _ change: (inout Project) -> Void) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        var project = projects[index]
        change(&project)
        project.updatedAt = now()
        projects[index] = project
        persist()
    }
}
