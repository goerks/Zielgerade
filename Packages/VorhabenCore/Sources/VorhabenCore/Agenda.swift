import Foundation

/// Ein Eintrag in der projektübergreifenden Agenda («Heute & Woche»).
public struct AgendaItem: Identifiable, Hashable, Sendable {
    public enum Kind: Hashable, Sendable {
        case task(ProjectTask)
        case milestone(Milestone)
        case projectEnd
    }

    public var projectID: UUID
    public var projectName: String
    public var projectSymbol: String
    public var projectColor: ProjectColor
    public var kind: Kind
    public var date: Date
    public var title: String

    public var id: String {
        switch kind {
        case let .task(task): "task-\(task.id)"
        case let .milestone(milestone): "milestone-\(milestone.id)"
        case .projectEnd: "end-\(projectID)"
        }
    }
}

public enum AgendaBucket: Int, CaseIterable, Hashable, Sendable {
    case overdue
    case today
    case tomorrow
    case nextDays

    public var title: String {
        switch self {
        case .overdue: "Überfällig"
        case .today: "Heute"
        case .tomorrow: "Morgen"
        case .nextDays: "Nächste Tage"
        }
    }
}

public struct AgendaSection: Identifiable, Hashable, Sendable {
    public var bucket: AgendaBucket
    public var items: [AgendaItem]
    public var id: AgendaBucket { bucket }
}

public enum Agenda {
    /// Baut die Agenda über alle aktiven Vorhaben.
    ///
    /// - Parameter horizonDays: Wie viele Tage ab heute berücksichtigt werden (Standard: 7, also heute + 6 Tage).
    /// - Returns: Nur nicht-leere Abschnitte, in der Reihenfolge Überfällig, Heute, Morgen, Nächste Tage.
    public static func build(
        projects: [Project],
        now: Date,
        calendar: Calendar,
        horizonDays: Int = 7
    ) -> [AgendaSection] {
        var buckets: [AgendaBucket: [AgendaItem]] = [:]

        for project in projects where project.status == .active {
            func add(_ kind: AgendaItem.Kind, title: String, date: Date) {
                let days = DueState.dayDistance(from: now, to: date, calendar: calendar)
                let bucket: AgendaBucket
                switch days {
                case ..<0: bucket = .overdue
                case 0: bucket = .today
                case 1: bucket = .tomorrow
                case 2..<max(horizonDays, 2): bucket = .nextDays
                default: return
                }
                buckets[bucket, default: []].append(
                    AgendaItem(
                        projectID: project.id,
                        projectName: project.name,
                        projectSymbol: project.symbol,
                        projectColor: project.color,
                        kind: kind,
                        date: date,
                        title: title
                    )
                )
            }

            for task in project.tasks where !task.isDone {
                if let due = task.dueDate { add(.task(task), title: task.title, date: due) }
            }
            for milestone in project.milestones where !milestone.isReached {
                if let due = milestone.dueDate { add(.milestone(milestone), title: milestone.title, date: due) }
            }
            if let end = project.targetDate {
                add(.projectEnd, title: "Geplantes Ende: \(project.name)", date: end)
            }
        }

        return AgendaBucket.allCases.compactMap { bucket in
            guard let items = buckets[bucket], !items.isEmpty else { return nil }
            let sorted = items.sorted { a, b in
                if a.date != b.date { return a.date < b.date }
                if a.projectName != b.projectName { return a.projectName < b.projectName }
                return a.title < b.title
            }
            return AgendaSection(bucket: bucket, items: sorted)
        }
    }
}
