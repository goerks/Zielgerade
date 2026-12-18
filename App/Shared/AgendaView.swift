import SwiftUI
import VorhabenCore

/// Projektübergreifende Sicht: Was ist überfällig, was steht heute, morgen und in den nächsten Tagen an?
struct AgendaView: View {
    @Environment(ProjectLibrary.self) private var library
    @Binding var selection: Route?

    var body: some View {
        let sections = library.agenda()
        Group {
            if sections.isEmpty {
                ContentUnavailableView(
                    "Nichts fällig",
                    systemImage: "checkmark.circle",
                    description: Text("In den nächsten sieben Tagen stehen bei den aktiven Vorhaben keine Aufgaben oder Meilensteine an.")
                )
            } else {
                List {
                    ForEach(sections) { section in
                        Section {
                            ForEach(section.items) { item in
                                AgendaRow(item: item) {
                                    selection = .project(item.projectID)
                                }
                            }
                        } header: {
                            Text(section.bucket.title)
                                .foregroundStyle(section.bucket == .overdue ? Color.red : Color.secondary)
                        }
                    }
                }
                .vorhabenListStyle()
            }
        }
        .navigationTitle("Heute & Woche")
    }
}

private struct AgendaRow: View {
    @Environment(ProjectLibrary.self) private var library
    var item: AgendaItem
    var open: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            leadingControl
            Button(action: open) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title)
                        .foregroundStyle(.primary)
                    HStack(spacing: 8) {
                        ProjectTag(name: item.projectName, color: item.projectColor)
                        DueText(date: item.date, now: library.now(), calendar: library.calendar)
                        if case let .task(task) = item.kind, task.status == .inProgress || task.status == .waiting {
                            Text(task.status.title)
                                .font(.caption)
                                .foregroundStyle(task.status.tint)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder
    private var leadingControl: some View {
        switch item.kind {
        case let .task(task):
            CheckButton(isOn: false) {
                withAnimation { library.toggleTask(task.id, inProject: item.projectID) }
            }
        case let .milestone(milestone):
            Button {
                withAnimation { library.toggleMilestone(milestone.id, inProject: item.projectID) }
            } label: {
                Image(systemName: "flag")
                    .font(.title3)
                    .foregroundStyle(item.projectColor.color)
                    .frame(width: 24)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Meilenstein als erreicht markieren")
        case .projectEnd:
            Image(systemName: "flag.checkered")
                .font(.title3)
                .foregroundStyle(.secondary)
                .frame(width: 24)
        }
    }
}
