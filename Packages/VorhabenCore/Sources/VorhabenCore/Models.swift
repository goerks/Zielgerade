import Foundation

// MARK: - Projekt

/// Ein zeitlich begrenztes Vorhaben mit Ziel, Abschlusskriterien, Meilensteinen, Aufgaben und Journal.
public struct Project: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var name: String
    /// Name eines SF Symbols, z. B. "sun.max".
    public var symbol: String
    public var color: ProjectColor
    /// Freitext: Was soll mit dem Vorhaben erreicht werden?
    public var goal: String
    /// «Fertig ist es, wenn …»
    public var criteria: [CompletionCriterion]
    public var startDate: Date?
    /// Geplantes Ende des Vorhabens.
    public var targetDate: Date?
    public var status: ProjectStatus
    public var milestones: [Milestone]
    public var tasks: [ProjectTask]
    public var journal: [JournalEntry]
    public var createdAt: Date
    public var updatedAt: Date
    public var completedAt: Date?

    public init(
        id: UUID = UUID(),
        name: String,
        symbol: String = "folder",
        color: ProjectColor = .blue,
        goal: String = "",
        criteria: [CompletionCriterion] = [],
        startDate: Date? = nil,
        targetDate: Date? = nil,
        status: ProjectStatus = .active,
        milestones: [Milestone] = [],
        tasks: [ProjectTask] = [],
        journal: [JournalEntry] = [],
        createdAt: Date = Date(),
        updatedAt: Date? = nil,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.symbol = symbol
        self.color = color
        self.goal = goal
        self.criteria = criteria
        self.startDate = startDate
        self.targetDate = targetDate
        self.status = status
        self.milestones = milestones
        self.tasks = tasks
        self.journal = journal
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
        self.completedAt = completedAt
    }
}

public enum ProjectStatus: String, Codable, CaseIterable, Sendable {
    case idea
    case active
    case onHold
    case completed
    case archived

    public var title: String {
        switch self {
        case .idea: "Idee"
        case .active: "Aktiv"
        case .onHold: "Pausiert"
        case .completed: "Abgeschlossen"
        case .archived: "Archiviert"
        }
    }

    /// Das Vorhaben läuft noch (oder ist geplant).
    public var isOpen: Bool {
        switch self {
        case .idea, .active, .onHold: true
        case .completed, .archived: false
        }
    }
}

public enum ProjectColor: String, Codable, CaseIterable, Sendable {
    case blue, teal, green, yellow, orange, red, pink, purple, gray

    public var title: String {
        switch self {
        case .blue: "Blau"
        case .teal: "Türkis"
        case .green: "Grün"
        case .yellow: "Gelb"
        case .orange: "Orange"
        case .red: "Rot"
        case .pink: "Pink"
        case .purple: "Violett"
        case .gray: "Grau"
        }
    }
}

// MARK: - Bestandteile

public struct CompletionCriterion: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var text: String
    public var isMet: Bool

    public init(id: UUID = UUID(), text: String, isMet: Bool = false) {
        self.id = id
        self.text = text
        self.isMet = isMet
    }
}

public struct Milestone: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var title: String
    public var dueDate: Date?
    public var notes: String
    /// Gesetzt, sobald der Meilenstein erreicht ist.
    public var reachedAt: Date?

    public init(id: UUID = UUID(), title: String, dueDate: Date? = nil, notes: String = "", reachedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.dueDate = dueDate
        self.notes = notes
        self.reachedAt = reachedAt
    }

    public var isReached: Bool { reachedAt != nil }
}

public enum TaskStatus: String, Codable, CaseIterable, Sendable {
    case open
    case inProgress
    case waiting
    case done

    public var title: String {
        switch self {
        case .open: "Offen"
        case .inProgress: "In Arbeit"
        case .waiting: "Wartet"
        case .done: "Erledigt"
        }
    }
}

/// Eine Aufgabe innerhalb eines Vorhabens. (Bewusst nicht `Task`, um Verwechslung mit Swift Concurrency zu vermeiden.)
public struct ProjectTask: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var title: String
    public var notes: String
    public var dueDate: Date?
    public var status: TaskStatus
    public var milestoneID: UUID?
    public var createdAt: Date
    public var completedAt: Date?

    public init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        dueDate: Date? = nil,
        status: TaskStatus = .open,
        milestoneID: UUID? = nil,
        createdAt: Date = Date(),
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.status = status
        self.milestoneID = milestoneID
        self.createdAt = createdAt
        self.completedAt = completedAt
    }

    public var isDone: Bool { status == .done }
}

public struct JournalEntry: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var date: Date
    public var text: String

    public init(id: UUID = UUID(), date: Date = Date(), text: String) {
        self.id = id
        self.date = date
        self.text = text
    }
}
