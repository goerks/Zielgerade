import Foundation

/// Beispiel-Vorhaben zum Ausprobieren und für automatische Screenshots.
/// Alle Daten sind relativ zum übergebenen Zeitpunkt, damit die Agenda immer «lebendig» aussieht.
public enum SampleData {
    public static func projects(now: Date = Date(), calendar: Calendar = .vorhaben) -> [Project] {
        let today = calendar.startOfDay(for: now)
        func day(_ offset: Int, _ hour: Int = 9) -> Date {
            let date = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date) ?? date
        }

        return [renovation(day: day), weiterbildungsArbeit(day: day), aiModule(day: day), holidays(day: day)]
    }

    // MARK: Renovation

    private static func renovation(day: (Int, Int) -> Date) -> Project {
        let catalog = Milestone(title: "Anforderungskatalog freigegeben", dueDate: day(-12, 9), reachedAt: day(-12, 9))
        let offers = Milestone(title: "Offerten verglichen", dueDate: day(3, 9))
        let assembly = Milestone(title: "Beschluss an der Eigentümerversammlung", dueDate: day(27, 19))
        let subsidy = Milestone(title: "Förderantrag eingereicht", dueDate: day(41, 9))
        let live = Milestone(title: "Anlage in Betrieb", dueDate: day(160, 9))
        let payout = Milestone(title: "Förderbeitrag verteilt", dueDate: day(230, 9))

        return Project(
            name: "Renovation Eigentümergemeinschaft",
            symbol: "sun.max",
            color: .orange,
            goal: "Auf dem Dach unserer Liegenschaft eine Renovation realisieren, die den Eigenverbrauch der Wohnungen deckt. Kosten, Förderbeiträge und Erträge sind fair auf die Eigentümer verteilt.",
            criteria: [
                CompletionCriterion(text: "Anforderungskatalog von allen Eigentümern freigegeben", isMet: true),
                CompletionCriterion(text: "Anlage ist am Netz und produziert"),
                CompletionCriterion(text: "Abrechnungsmodell (ZEV) beschlossen"),
                CompletionCriterion(text: "Förderbeitrag ausbezahlt und verteilt"),
            ],
            startDate: day(-45, 9),
            targetDate: day(240, 9),
            status: .active,
            milestones: [catalog, offers, assembly, subsidy, live, payout],
            tasks: [
                ProjectTask(title: "Anforderungskatalog entwerfen", dueDate: day(-20, 17), status: .done, milestoneID: catalog.id, completedAt: day(-19, 17)),
                ProjectTask(title: "Anforderungskatalog prüfen lassen", dueDate: day(-14, 17), status: .done, milestoneID: catalog.id, completedAt: day(-13, 17)),
                ProjectTask(title: "Drei Offerten einholen", dueDate: day(-3, 17), status: .done, milestoneID: offers.id, completedAt: day(-4, 17)),
                ProjectTask(title: "Rückfragen an Renovationtech AG zu Wechselrichter", notes: "Garantie und Monitoring klären.", dueDate: day(-1, 17), status: .waiting, milestoneID: offers.id),
                ProjectTask(title: "Vergleichstabelle der Offerten erstellen", dueDate: day(0, 17), status: .inProgress, milestoneID: offers.id),
                ProjectTask(title: "Einladung Eigentümerversammlung mit Traktandum Renovation", dueDate: day(1, 12), milestoneID: assembly.id),
                ProjectTask(title: "Antrag und Kostenverteiler vorbereiten", dueDate: day(14, 17), milestoneID: assembly.id),
                ProjectTask(title: "Förderprogramm Kanton prüfen (Fristen)", dueDate: day(5, 17), milestoneID: subsidy.id),
                ProjectTask(title: "Förderantrag ausfüllen", dueDate: day(38, 17), milestoneID: subsidy.id),
                ProjectTask(title: "Netzanschlussgesuch beim EW", milestoneID: live.id),
            ],
            journal: [
                JournalEntry(date: day(-30, 20), text: "Kick-off mit der Verwaltung: Grundsätzlich alle Eigentümer interessiert."),
                JournalEntry(date: day(-4, 18), text: "Dritte Offerte eingetroffen, rund 12 % günstiger als die erste."),
            ],
            createdAt: day(-45, 9)
        )
    }

    // MARK: Abschlussarbeit

    private static func weiterbildungsArbeit(day: (Int, Int) -> Date) -> Project {
        let proposal = Milestone(title: "Disposition eingereicht", dueDate: day(-25, 12), reachedAt: day(-26, 12))
        let draft = Milestone(title: "Rohfassung fertig", dueDate: day(35, 17))
        let submission = Milestone(title: "Abgabe der Arbeit", dueDate: day(60, 12))
        let result = Milestone(title: "Bekanntgabe des Resultats", dueDate: day(95, 12))

        return Project(
            name: "Abschlussarbeit",
            symbol: "graduationcap",
            color: .purple,
            goal: "Die Abschlussarbeit fristgerecht abgeben und bestehen. Die Umsetzung ist in feste Arbeitsblöcke eingeplant, damit es keinen Schlussspurt braucht.",
            criteria: [
                CompletionCriterion(text: "Arbeit fristgerecht abgegeben"),
                CompletionCriterion(text: "Arbeit bestanden"),
            ],
            startDate: day(-40, 9),
            targetDate: day(95, 12),
            status: .active,
            milestones: [proposal, draft, submission, result],
            tasks: [
                ProjectTask(title: "Disposition schreiben", dueDate: day(-27, 17), status: .done, milestoneID: proposal.id, completedAt: day(-27, 16)),
                ProjectTask(title: "Literaturrecherche abschliessen", dueDate: day(-2, 17), status: .inProgress, milestoneID: draft.id),
                ProjectTask(title: "Arbeitsblöcke für Januar planen", dueDate: day(0, 20)),
                ProjectTask(title: "Kapitel 2 schreiben", dueDate: day(6, 17), milestoneID: draft.id),
                ProjectTask(title: "Kapitel 3 schreiben", dueDate: day(20, 17), milestoneID: draft.id),
                ProjectTask(title: "Gegenlesen lassen", dueDate: day(45, 17), milestoneID: submission.id),
            ],
            journal: [
                JournalEntry(date: day(-24, 10), text: "Disposition angenommen, kleine Anpassung an der Fragestellung."),
            ],
            createdAt: day(-40, 9)
        )
    }

    // MARK: Modul

    private static func aiModule(day: (Int, Int) -> Date) -> Project {
        let concept = Milestone(title: "Grobkonzept steht", dueDate: day(10, 17))
        let description = Milestone(title: "Modulbeschreibung hochgeladen", dueDate: day(24, 12))
        let materials = Milestone(title: "Unterlagen Woche 1–4 bereit", dueDate: day(70, 17))
        let start = Milestone(title: "Semesterstart", dueDate: day(85, 8))

        return Project(
            name: "Kurs überarbeiten",
            symbol: "brain",
            color: .teal,
            goal: "Ein neues Modul aufbauen, das zeigt, wie künstliche Intelligenz im Requirements Engineering eingesetzt werden kann – und wo ihre Grenzen liegen.",
            criteria: [
                CompletionCriterion(text: "Modulbeschreibung genehmigt"),
                CompletionCriterion(text: "Unterlagen für das ganze Semester bereit"),
                CompletionCriterion(text: "Erste Durchführung gestartet"),
            ],
            startDate: day(-7, 9),
            targetDate: day(85, 8),
            status: .active,
            milestones: [concept, description, materials, start],
            tasks: [
                ProjectTask(title: "Lernziele formulieren", dueDate: day(2, 17), milestoneID: concept.id),
                ProjectTask(title: "Austausch mit Kursleitung", dueDate: day(4, 10), milestoneID: concept.id),
                ProjectTask(title: "Modulbeschreibung schreiben", dueDate: day(20, 17), milestoneID: description.id),
                ProjectTask(title: "Fallbeispiele sammeln", milestoneID: materials.id),
            ],
            createdAt: day(-7, 9)
        )
    }

    // MARK: Reise

    private static func holidays(day: (Int, Int) -> Date) -> Project {
        Project(
            name: "Sommerreise 2027",
            symbol: "airplane",
            color: .blue,
            goal: "Zwei erholsame Wochen planen: Reiseziel wählen, Unterkünfte buchen, Dokumente bereit haben.",
            criteria: [
                CompletionCriterion(text: "Unterkünfte gebucht"),
                CompletionCriterion(text: "Reisedokumente vollständig"),
            ],
            targetDate: day(200, 9),
            status: .idea,
            tasks: [
                ProjectTask(title: "Reiseziele sammeln"),
            ],
            createdAt: day(-2, 9)
        )
    }
}
