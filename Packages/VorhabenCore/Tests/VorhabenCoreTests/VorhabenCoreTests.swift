import Foundation
import XCTest
@testable import VorhabenCore

/// Fester Referenzzeitpunkt: Freitag, 18. Dezember 2026, 10:00 Uhr (UTC).
private let calendar: Calendar = {
    var calendar = Calendar.vorhaben
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar
}()

private let now: Date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 10))!

private func day(_ offset: Int, hour: Int = 9) -> Date {
    let start = calendar.startOfDay(for: now)
    let date = calendar.date(byAdding: .day, value: offset, to: start)!
    return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date)!
}

final class DueStateTests: XCTestCase {
    func testBuckets() {
        XCTAssertEqual(DueState(date: day(-3), now: now, calendar: calendar), .overdue(days: 3))
        XCTAssertEqual(DueState(date: day(0, hour: 0), now: now, calendar: calendar), .today)
        XCTAssertEqual(DueState(date: day(0, hour: 23), now: now, calendar: calendar), .today)
        XCTAssertEqual(DueState(date: day(1), now: now, calendar: calendar), .tomorrow)
        XCTAssertEqual(DueState(date: day(6), now: now, calendar: calendar), .soon(days: 6))
        XCTAssertEqual(DueState(date: day(7), now: now, calendar: calendar), .later(days: 7))
    }

    func testEarlierTodayIsNotOverdue() {
        // 08:00 heute ist bei «jetzt = 10:00» noch nicht überfällig – Fälligkeit zählt tageweise.
        XCTAssertFalse(DueState(date: day(0, hour: 8), now: now, calendar: calendar).isOverdue)
    }
}

final class ProjectLogicTests: XCTestCase {
    func testProgressAndCriteria() {
        var project = Project(name: "Test")
        XCTAssertNil(project.taskProgress)
        XCTAssertFalse(project.allCriteriaMet, "Ohne Kriterien gilt ein Vorhaben nicht als erfüllt")

        project.tasks = [ProjectTask(title: "a", status: .done), ProjectTask(title: "b"), ProjectTask(title: "c"), ProjectTask(title: "d", status: .done)]
        XCTAssertEqual(project.taskProgress, 0.5)

        project.criteria = [CompletionCriterion(text: "x", isMet: true), CompletionCriterion(text: "y", isMet: true)]
        XCTAssertTrue(project.isReadyToComplete)
        project.status = .completed
        XCTAssertFalse(project.isReadyToComplete)
    }

    func testNextDeadlineIgnoresDoneAndReached() {
        let reached = Milestone(title: "erreicht", dueDate: day(-5), reachedAt: day(-5))
        let open = Milestone(title: "offen", dueDate: day(10))
        let project = Project(
            name: "Test",
            targetDate: day(30),
            milestones: [reached, open],
            tasks: [
                ProjectTask(title: "erledigt", dueDate: day(-10), status: .done),
                ProjectTask(title: "nächste", dueDate: day(4)),
                ProjectTask(title: "ohne Datum"),
            ]
        )
        XCTAssertEqual(project.nextDeadline()?.title, "nächste")
        XCTAssertEqual(project.openDeadlines().map(\.title), ["nächste", "offen", "Geplantes Ende"])
    }

    func testOverdueCount() {
        let project = Project(
            name: "Test",
            targetDate: day(-1),
            milestones: [Milestone(title: "m", dueDate: day(-2))],
            tasks: [ProjectTask(title: "t", dueDate: day(-1)), ProjectTask(title: "u", dueDate: day(0))]
        )
        // Geplantes Ende zählt nicht als überfällige Aufgabe.
        XCTAssertEqual(project.overdueCount(now: now, calendar: calendar), 2)
    }

    func testTaskSortOrder() {
        let created = day(-10)
        let tasks = [
            ProjectTask(title: "erledigt", dueDate: day(-5), status: .done, createdAt: created),
            ProjectTask(title: "ohne Datum", createdAt: created),
            ProjectTask(title: "später", dueDate: day(5), createdAt: created),
            ProjectTask(title: "früher", dueDate: day(1), createdAt: created),
        ]
        let project = Project(name: "Test", tasks: tasks)
        XCTAssertEqual(project.sortedTasks.map(\.title), ["früher", "später", "ohne Datum", "erledigt"])
    }

    func testMilestoneSortOrder() {
        let project = Project(name: "Test", milestones: [
            Milestone(title: "B ohne"), Milestone(title: "spät", dueDate: day(9)), Milestone(title: "A ohne"), Milestone(title: "früh", dueDate: day(1)),
        ])
        XCTAssertEqual(project.sortedMilestones.map(\.title), ["früh", "spät", "A ohne", "B ohne"])
    }
}

final class AgendaTests: XCTestCase {
    func testAgendaBucketsAndFilters() {
        let active = Project(
            name: "Aktiv",
            targetDate: day(3),
            status: .active,
            milestones: [
                Milestone(title: "M morgen", dueDate: day(1)),
                Milestone(title: "M erreicht", dueDate: day(0), reachedAt: day(-1)),
            ],
            tasks: [
                ProjectTask(title: "überfällig", dueDate: day(-2)),
                ProjectTask(title: "heute", dueDate: day(0)),
                ProjectTask(title: "erledigt heute", dueDate: day(0), status: .done),
                ProjectTask(title: "in 6 Tagen", dueDate: day(6)),
                ProjectTask(title: "in 7 Tagen", dueDate: day(7)),
                ProjectTask(title: "ohne Datum"),
            ]
        )
        let paused = Project(name: "Pausiert", status: .onHold, tasks: [ProjectTask(title: "pausiert heute", dueDate: day(0))])
        let idea = Project(name: "Idee", status: .idea, tasks: [ProjectTask(title: "idee heute", dueDate: day(0))])

        let sections = Agenda.build(projects: [active, paused, idea], now: now, calendar: calendar)
        let summary = Dictionary(uniqueKeysWithValues: sections.map { ($0.bucket, $0.items.map(\.title)) })

        XCTAssertEqual(sections.map(\.bucket), [.overdue, .today, .tomorrow, .nextDays])
        XCTAssertEqual(summary[.overdue], ["überfällig"])
        XCTAssertEqual(summary[.today], ["heute"])
        XCTAssertEqual(summary[.tomorrow], ["M morgen"])
        XCTAssertEqual(summary[.nextDays], ["Geplantes Ende: Aktiv", "in 6 Tagen"])
    }

    func testEmptyAgenda() {
        XCTAssertTrue(Agenda.build(projects: [], now: now, calendar: calendar).isEmpty)
    }

    func testItemsAreSortedByDate() {
        let p1 = Project(name: "B", tasks: [ProjectTask(title: "spät", dueDate: day(0, hour: 17))])
        let p2 = Project(name: "A", tasks: [ProjectTask(title: "früh", dueDate: day(0, hour: 8))])
        let today = Agenda.build(projects: [p1, p2], now: now, calendar: calendar).first
        XCTAssertEqual(today?.items.map(\.title), ["früh", "spät"])
        XCTAssertEqual(today?.items.first?.projectName, "A")
    }
}

final class ProjectLibraryTests: XCTestCase {
    private var store: InMemoryStore!
    private var library: ProjectLibrary!
    private var clock: Date = now

    override func setUp() {
        super.setUp()
        store = InMemoryStore()
        clock = now
        library = ProjectLibrary(store: store, now: { [unowned self] in self.clock }, calendar: calendar)
    }

    func testAddProjectPersists() {
        let project = library.addProject(Project(name: "Neu"))
        XCTAssertEqual(library.projects.count, 1)
        XCTAssertEqual(store.projects.first?.id, project.id)
        XCTAssertEqual(project.createdAt, now)
    }

    func testToggleTaskSetsAndClearsCompletion() throws {
        let project = library.addProject(Project(name: "P"))
        let task = ProjectTask(title: "T")
        library.addTask(task, toProject: project.id)

        clock = day(1)
        library.toggleTask(task.id, inProject: project.id)
        var stored = try XCTUnwrap(library.project(id: project.id)?.tasks.first)
        XCTAssertEqual(stored.status, .done)
        XCTAssertEqual(stored.completedAt, day(1))
        XCTAssertEqual(library.project(id: project.id)?.updatedAt, day(1))

        library.toggleTask(task.id, inProject: project.id)
        stored = try XCTUnwrap(library.project(id: project.id)?.tasks.first)
        XCTAssertEqual(stored.status, .open)
        XCTAssertNil(stored.completedAt)
    }

    func testUpdateTaskHandlesCompletionDate() throws {
        let project = library.addProject(Project(name: "P"))
        var task = ProjectTask(title: "T")
        library.addTask(task, toProject: project.id)

        task.status = .done
        library.updateTask(task, inProject: project.id)
        XCTAssertNotNil(try XCTUnwrap(library.project(id: project.id)?.tasks.first).completedAt)

        task.status = .waiting
        library.updateTask(task, inProject: project.id)
        XCTAssertNil(try XCTUnwrap(library.project(id: project.id)?.tasks.first).completedAt)
    }

    func testDeleteMilestoneKeepsTasks() throws {
        let project = library.addProject(Project(name: "P"))
        let milestone = Milestone(title: "M")
        library.addMilestone(milestone, toProject: project.id)
        library.addTask(ProjectTask(title: "T", milestoneID: milestone.id), toProject: project.id)

        library.deleteMilestone(milestone.id, inProject: project.id)
        let stored = try XCTUnwrap(library.project(id: project.id))
        XCTAssertTrue(stored.milestones.isEmpty)
        XCTAssertEqual(stored.tasks.count, 1)
        XCTAssertNil(stored.tasks.first?.milestoneID)
    }

    func testToggleMilestone() throws {
        let project = library.addProject(Project(name: "P"))
        let milestone = Milestone(title: "M")
        library.addMilestone(milestone, toProject: project.id)
        library.toggleMilestone(milestone.id, inProject: project.id)
        XCTAssertEqual(library.project(id: project.id)?.milestones.first?.reachedAt, now)
        library.toggleMilestone(milestone.id, inProject: project.id)
        XCTAssertNil(library.project(id: project.id)?.milestones.first?.reachedAt)
    }

    func testStatusChangesSetCompletionDate() {
        let project = library.addProject(Project(name: "P"))
        library.setStatus(.completed, forProject: project.id)
        XCTAssertEqual(library.project(id: project.id)?.completedAt, now)

        library.setStatus(.archived, forProject: project.id)
        XCTAssertEqual(library.project(id: project.id)?.completedAt, now, "Archivieren behält das Abschlussdatum")

        library.setStatus(.active, forProject: project.id)
        XCTAssertNil(library.project(id: project.id)?.completedAt)
    }

    func testUpdateProjectAppliesStatusSideEffects() throws {
        var project = library.addProject(Project(name: "P"))
        project.name = "Umbenannt"
        project.status = .completed
        library.updateProject(project)
        let stored = try XCTUnwrap(library.project(id: project.id))
        XCTAssertEqual(stored.name, "Umbenannt")
        XCTAssertEqual(stored.completedAt, now)
    }

    func testCriterionToggle() {
        let criterion = CompletionCriterion(text: "K")
        let project = library.addProject(Project(name: "P", criteria: [criterion]))
        library.toggleCriterion(criterion.id, inProject: project.id)
        XCTAssertEqual(library.project(id: project.id)?.allCriteriaMet, true)
    }

    func testJournalIgnoresBlankText() {
        let project = library.addProject(Project(name: "P"))
        library.addJournalEntry("   \n", toProject: project.id)
        library.addJournalEntry("  Notiz  ", toProject: project.id)
        XCTAssertEqual(library.project(id: project.id)?.journal.map(\.text), ["Notiz"])

        let entry = library.project(id: project.id)!.journal[0]
        library.deleteJournalEntry(entry.id, inProject: project.id)
        XCTAssertEqual(library.project(id: project.id)?.journal.count, 0)
    }

    func testDeleteProject() {
        let project = library.addProject(Project(name: "P"))
        library.deleteProject(id: project.id)
        XCTAssertTrue(library.projects.isEmpty)
        XCTAssertTrue(store.projects.isEmpty)
    }

    func testProjectsGroupedAndSortedByNextDeadline() {
        library.replaceAll(with: [
            Project(name: "Ohne Frist", status: .active),
            Project(name: "Später", targetDate: day(20), status: .active),
            Project(name: "Bald", targetDate: day(2), status: .active),
            Project(name: "Fertig", status: .completed),
        ])
        XCTAssertEqual(library.projects(withStatus: [.active]).map(\.name), ["Bald", "Später", "Ohne Frist"])
        XCTAssertEqual(library.projects(withStatus: [.completed, .archived]).map(\.name), ["Fertig"])
    }

    func testUnknownProjectIsIgnored() {
        library.toggleTask(UUID(), inProject: UUID())
        XCTAssertEqual(store.saveCount, 0)
    }
}

final class PersistenceTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("vorhaben-tests-\(UUID().uuidString)")
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    func testMissingFileLoadsEmpty() throws {
        let store = JSONFileStore(url: directory.appendingPathComponent("fehlt.json"))
        XCTAssertEqual(try store.load(), [])
    }

    func testRoundTrip() throws {
        let url = directory.appendingPathComponent("sub/vorhaben.json")
        let store = JSONFileStore(url: url)
        let projects = SampleData.projects(now: now, calendar: calendar)
        try store.save(projects)
        let loaded = try JSONFileStore(url: url).load()

        // Inhalte bleiben vollständig erhalten …
        XCTAssertEqual(loaded.map(\.id), projects.map(\.id))
        XCTAssertEqual(loaded.map(\.name), projects.map(\.name))
        XCTAssertEqual(loaded.map(\.tasks.count), projects.map(\.tasks.count))
        XCTAssertEqual(loaded.first?.milestones.map(\.dueDate), projects.first?.milestones.map(\.dueDate))
        // … und ein zweiter Durchlauf ist verlustfrei (ISO 8601 speichert auf die Sekunde genau).
        try store.save(loaded)
        XCTAssertEqual(try store.load(), loaded)
    }

    func testFutureSchemaIsRejected() throws {
        let url = directory.appendingPathComponent("zukunft.json")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(#"{"schemaVersion": 99, "savedAt": "2026-12-18T10:00:00Z", "projects": []}"#.utf8).write(to: url)
        XCTAssertThrowsError(try JSONFileStore(url: url).load()) { error in
            XCTAssertEqual(error as? StoreError, .unsupportedSchemaVersion(99))
        }
    }

    func testLibraryReportsLoadError() throws {
        let url = directory.appendingPathComponent("kaputt.json")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("kein json".utf8).write(to: url)
        let library = ProjectLibrary(store: JSONFileStore(url: url), now: { now }, calendar: calendar)
        XCTAssertNotNil(library.lastError)
        XCTAssertTrue(library.projects.isEmpty)
    }
}

final class SampleDataTests: XCTestCase {
    func testSampleDataFillsEveryAgendaBucket() {
        let projects = SampleData.projects(now: now, calendar: calendar)
        XCTAssertEqual(projects.count, 4)
        let sections = Agenda.build(projects: projects, now: now, calendar: calendar)
        XCTAssertEqual(sections.map(\.bucket), AgendaBucket.allCases)
    }

    func testSampleTasksReferenceExistingMilestones() {
        for project in SampleData.projects(now: now, calendar: calendar) {
            let ids = Set(project.milestones.map(\.id))
            for task in project.tasks {
                if let milestoneID = task.milestoneID { XCTAssertTrue(ids.contains(milestoneID), "\(project.name): \(task.title)") }
            }
        }
    }
}
