import SwiftUI
import VorhabenCore

// MARK: - Formatierung

enum Formatting {
    static let locale = Locale(identifier: "de_CH")

    /// Kurzes Datum, z. B. «22. Jan. 2027».
    static func date(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated).year().locale(locale))
    }

    /// Datum mit Wochentag, z. B. «Fr., 18. Dez.».
    static func dateWithWeekday(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(locale))
    }

    static func dateRange(start: Date?, end: Date?) -> String? {
        switch (start, end) {
        case let (start?, end?): "\(date(start)) – \(date(end))"
        case let (start?, nil): "ab \(date(start))"
        case let (nil, end?): "bis \(date(end))"
        case (nil, nil): nil
        }
    }

    /// Relative Fälligkeit, z. B. «Heute», «Morgen», «Mittwoch», «Seit 3 Tagen überfällig».
    static func due(_ date: Date, now: Date, calendar: Calendar) -> String {
        switch DueState(date: date, now: now, calendar: calendar) {
        case .overdue(days: 1): "Gestern"
        case let .overdue(days: days): "Seit \(days) Tagen überfällig"
        case .today: "Heute"
        case .tomorrow: "Morgen"
        case .soon: date.formatted(.dateTime.weekday(.wide).locale(locale))
        case .later: Formatting.date(date)
        }
    }

    static func dueTint(_ date: Date, now: Date, calendar: Calendar) -> Color {
        switch DueState(date: date, now: now, calendar: calendar) {
        case .overdue: .red
        case .today: .orange
        case .tomorrow, .soon: .primary
        case .later: .secondary
        }
    }
}

// MARK: - Farben & Symbole

extension ProjectColor {
    var color: Color {
        switch self {
        case .blue: .blue
        case .teal: .teal
        case .green: .green
        case .yellow: .yellow
        case .orange: .orange
        case .red: .red
        case .pink: .pink
        case .purple: .purple
        case .gray: .gray
        }
    }
}

extension ProjectStatus {
    var symbol: String {
        switch self {
        case .idea: "lightbulb"
        case .active: "play.circle"
        case .onHold: "pause.circle"
        case .completed: "checkmark.seal"
        case .archived: "archivebox"
        }
    }
}

extension TaskStatus {
    var tint: Color {
        switch self {
        case .open: .secondary
        case .inProgress: .blue
        case .waiting: .orange
        case .done: .green
        }
    }
}

/// Auswahl an Symbolen für Vorhaben.
let projectSymbols = [
    "folder", "sun.max", "house", "building.2", "graduationcap", "brain", "book", "doc.text",
    "airplane", "car", "briefcase", "hammer", "leaf", "heart", "star", "lightbulb",
    "person.2", "calendar", "flag", "gift",
]

// MARK: - Bausteine

struct ProjectIcon: View {
    var symbol: String
    var color: ProjectColor
    var size: CGFloat = 32

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.48, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color.color.gradient, in: RoundedRectangle(cornerRadius: size * 0.26, style: .continuous))
            .accessibilityHidden(true)
    }
}

struct StatusBadge: View {
    var status: ProjectStatus

    var body: some View {
        Label(status.title, systemImage: status.symbol)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(.quaternary, in: Capsule())
    }
}

/// Kleines Etikett mit Projektname und -farbe (z. B. in der Agenda).
struct ProjectTag: View {
    var name: String
    var color: ProjectColor

    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(color.color).frame(width: 8, height: 8)
            Text(name).lineLimit(1)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }
}

/// Fälligkeit als farbiger Text.
struct DueText: View {
    var date: Date
    var now: Date
    var calendar: Calendar

    var body: some View {
        Text(Formatting.due(date, now: now, calendar: calendar))
            .font(.caption)
            .foregroundStyle(Formatting.dueTint(date, now: now, calendar: calendar))
    }
}

/// Runder Abhak-Knopf.
struct CheckButton: View {
    var isOn: Bool
    var tint: Color = .accentColor
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isOn ? tint : Color.secondary)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(isOn ? "Erledigt" : "Offen")
    }
}

/// Datumswahl mit Schalter für «kein Datum».
struct OptionalDatePicker: View {
    var title: String
    @Binding var date: Date?

    var body: some View {
        Toggle(title, isOn: Binding(
            get: { date != nil },
            set: { enabled in date = enabled ? (date ?? Date()) : nil }
        ))
        if let current = date {
            DatePicker(
                "Datum",
                selection: Binding(get: { current }, set: { date = $0 }),
                displayedComponents: .date
            )
        }
    }
}

extension View {
    /// Einheitliche Listen-Optik auf iPhone/iPad und Mac.
    @ViewBuilder
    func vorhabenListStyle() -> some View {
        #if os(iOS)
        listStyle(.insetGrouped)
        #else
        listStyle(.inset)
        #endif
    }

    /// Sinnvolle Mindestgrösse für Bearbeitungsfenster auf dem Mac.
    @ViewBuilder
    func editorFrame() -> some View {
        #if os(macOS)
        frame(minWidth: 480, idealWidth: 540, minHeight: 520, idealHeight: 640)
        #else
        self
        #endif
    }
}
