import Foundation

// MARK: - Fälligkeit

/// Wie dringend ist ein Datum aus Sicht von «jetzt»?
public enum DueState: Equatable, Hashable, Sendable {
    case overdue(days: Int)
    case today
    case tomorrow
    /// In 2 bis 6 Tagen.
    case soon(days: Int)
    case later(days: Int)

    public init(date: Date, now: Date, calendar: Calendar) {
        let days = DueState.dayDistance(from: now, to: date, calendar: calendar)
        switch days {
        case ..<0: self = .overdue(days: -days)
        case 0: self = .today
        case 1: self = .tomorrow
        case 2...6: self = .soon(days: days)
        default: self = .later(days: days)
        }
    }

    /// Anzahl Kalendertage zwischen zwei Zeitpunkten (unabhängig von der Uhrzeit).
    public static func dayDistance(from: Date, to: Date, calendar: Calendar) -> Int {
        let start = calendar.startOfDay(for: from)
        let end = calendar.startOfDay(for: to)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    public var isOverdue: Bool {
        if case .overdue = self { return true }
        return false
    }
}

// MARK: - Fristen

public struct Deadline: Hashable, Sendable {
    public enum Kind: Hashable, Sendable {
        case task(UUID)
        case milestone(UUID)
        case projectEnd
    }

    public var kind: Kind
    public var title: String
    public var date: Date
}

// MARK: - Auswertungen am Projekt

public extension Project {
    var openTasks: [ProjectTask] { tasks.filter { !$0.isDone } }
    var doneTasks: [ProjectTask] { tasks.filter(\.isDone) }

    /// Anteil erledigter Aufgaben (0…1) oder `nil`, wenn es noch keine Aufgaben gibt.
    var taskProgress: Double? {
        guard !tasks.isEmpty else { return nil }
        return Double(doneTasks.count) / Double(tasks.count)
    }

    var reachedMilestoneCount: Int { milestones.filter(\.isReached).count }

    /// Alle Abschlusskriterien erfüllt (und es gibt mindestens eines).
    var allCriteriaMet: Bool { !criteria.isEmpty && criteria.allSatisfy(\.isMet) }

    /// Das Vorhaben läuft, aber alle Kriterien sind erfüllt – es könnte abgeschlossen werden.
    var isReadyToComplete: Bool { status.isOpen && allCriteriaMet }

    /// Meilensteine chronologisch; solche ohne Datum am Schluss.
    var sortedMilestones: [Milestone] {
        milestones.sorted { a, b in
            switch (a.dueDate, b.dueDate) {
            case let (x?, y?): return x < y
            case (_?, nil): return true
            case (nil, _?): return false
            case (nil, nil): return a.title.localizedCompare(b.title) == .orderedAscending
            }
        }
    }

    /// Aufgaben sortiert: offene vor erledigten, dann nach Fälligkeit (ohne Datum zuletzt), dann nach Erfassung.
    var sortedTasks: [ProjectTask] {
        tasks.sorted(by: ProjectTask.defaultOrder)
    }

    func milestone(id: UUID?) -> Milestone? {
        guard let id else { return nil }
        return milestones.first { $0.id == id }
    }

    /// Alle offenen Fristen des Vorhabens, chronologisch.
    func openDeadlines() -> [Deadline] {
        var result: [Deadline] = []
        for task in tasks where !task.isDone {
            if let due = task.dueDate { result.append(Deadline(kind: .task(task.id), title: task.title, date: due)) }
        }
        for milestone in milestones where !milestone.isReached {
            if let due = milestone.dueDate { result.append(Deadline(kind: .milestone(milestone.id), title: milestone.title, date: due)) }
        }
        if status.isOpen, let end = targetDate {
            result.append(Deadline(kind: .projectEnd, title: "Geplantes Ende", date: end))
        }
        return result.sorted { $0.date < $1.date }
    }

    /// Die nächste (früheste) offene Frist – auch wenn sie bereits überfällig ist.
    func nextDeadline() -> Deadline? { openDeadlines().first }

    /// Anzahl überfälliger Aufgaben und Meilensteine.
    func overdueCount(now: Date, calendar: Calendar) -> Int {
        openDeadlines().filter { $0.kind != .projectEnd && DueState(date: $0.date, now: now, calendar: calendar).isOverdue }.count
    }
}

public extension ProjectTask {
    static func defaultOrder(_ a: ProjectTask, _ b: ProjectTask) -> Bool {
        if a.isDone != b.isDone { return !a.isDone }
        switch (a.dueDate, b.dueDate) {
        case let (x?, y?) where x != y: return x < y
        case (_?, nil): return true
        case (nil, _?): return false
        default: return a.createdAt < b.createdAt
        }
    }
}

// MARK: - Kalender für die App

public extension Calendar {
    /// Gregorianischer Kalender, Woche beginnt am Montag, Schweizer Gebietsschema.
    static var vorhaben: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "de_CH")
        calendar.firstWeekday = 2
        calendar.minimumDaysInFirstWeek = 4
        calendar.timeZone = .current
        return calendar
    }
}
