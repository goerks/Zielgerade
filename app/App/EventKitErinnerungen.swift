import EventKit
import Foundation
import ZielgeradeKern

/// Apple Erinnerungen über EventKit (ADR-0008). Gleich auf iPhone, iPad und Mac.
@MainActor
final class EventKitErinnerungen: Erinnerungsquelle {
    let store = EKEventStore()

    var hatZugriff: Bool {
        EKEventStore.authorizationStatus(for: .reminder) == .fullAccess
    }

    func zugriffErbitten() async -> Bool {
        switch EKEventStore.authorizationStatus(for: .reminder) {
        case .fullAccess: return true
        case .notDetermined: return (try? await store.requestFullAccessToReminders()) ?? false
        default: return false
        }
    }

    // MARK: Listen

    func liste(kennung: String?, name: String) throws(Erinnerungsfehler) -> (kennung: String, name: String) {
        guard hatZugriff else { throw .keinZugriff }
        if let kennung, let vorhanden = store.calendar(withIdentifier: kennung) {
            return (vorhanden.calendarIdentifier, vorhanden.title)
        }
        // Die Kennung einer Liste kann auf einem anderen Gerät anders lauten (Abgleich, UC-16): bekannte Liste mit gleichem
        // Namen verwenden, statt eine zweite anzulegen.
        if kennung != nil, let gleichnamig = store.calendars(for: .reminder).first(where: { $0.title == name && $0.allowsContentModifications }) {
            return (gleichnamig.calendarIdentifier, gleichnamig.title)
        }
        let neu = EKCalendar(for: .reminder, eventStore: store)
        neu.title = name
        // Dieselbe Quelle wie die Standardliste (iCloud oder «Auf meinem Gerät»), sonst die erste passende.
        guard let quelle = store.defaultCalendarForNewReminders()?.source
            ?? store.sources.first(where: { $0.sourceType == .local })
            ?? store.sources.first(where: { !$0.calendars(for: .reminder).isEmpty }) else {
            throw .erinnerungen("Keine Ablage für Erinnerungen gefunden")
        }
        neu.source = quelle
        do {
            try store.saveCalendar(neu, commit: true)
        } catch {
            throw .erinnerungen(error.localizedDescription)
        }
        return (neu.calendarIdentifier, neu.title)
    }

    // MARK: Erinnerungen

    func anlegen(_ daten: ErinnerungsDaten, liste: String, rueckverweis: URL) throws(Erinnerungsfehler) -> GeleseneErinnerung {
        guard hatZugriff else { throw .keinZugriff }
        guard let kalender = store.calendar(withIdentifier: liste) else { throw .erinnerungen("Liste nicht gefunden") }
        let erinnerung = EKReminder(eventStore: store)
        erinnerung.calendar = kalender
        Self.uebertragen(daten, auf: erinnerung)
        erinnerung.url = rueckverweis
        do {
            try store.save(erinnerung, commit: true)
        } catch {
            throw .erinnerungen(error.localizedDescription)
        }
        return Self.gelesen(erinnerung)
    }

    func loeschen(_ kennung: ErinnerungsKennung) throws(Erinnerungsfehler) {
        guard hatZugriff else { throw .keinZugriff }
        guard let erinnerung = finden(kennung) else { throw .nichtGefunden }
        do {
            try store.remove(erinnerung, commit: true)
        } catch {
            throw .erinnerungen(error.localizedDescription)
        }
    }

    /// UC-13.5b1, UC-04.2a1: nur die gemeinsamen Angaben; Uhrzeit, Ort, Unteraufgaben usw. bleiben (A-37).
    func speichern(_ kennung: ErinnerungsKennung, daten: ErinnerungsDaten) throws(Erinnerungsfehler) {
        guard hatZugriff else { throw .keinZugriff }
        guard let erinnerung = finden(kennung) else { throw .nichtGefunden }
        erinnerung.title = daten.titel
        erinnerung.notes = daten.notizen
        // Eine feinere Priorität (z. B. 3) nur ändern, wenn sich die Stufe ändert.
        if Self.prioritaet(aus: erinnerung.priority) != daten.prioritaet { erinnerung.priority = Self.prioritaet(fuer: daten.prioritaet) }
        if erinnerung.isCompleted != daten.erledigt { erinnerung.isCompleted = daten.erledigt }
        let bisher = erinnerung.dueDateComponents
        let bisherTag = bisher.flatMap { t in t.year.flatMap { j in t.month.flatMap { m in t.day.map { Kalendertag(jahr: j, monat: m, tag: $0) } } } }
        if bisherTag != daten.faellig {
            if let tag = daten.faellig {
                var neu = DateComponents(year: tag.jahr, month: tag.monat, day: tag.tag)
                neu.hour = bisher?.hour  // vorhandene Uhrzeit bleibt (UC-13, Datenvariationen)
                neu.minute = bisher?.minute
                erinnerung.dueDateComponents = neu
            } else {
                erinnerung.dueDateComponents = nil
                erinnerung.alarms?.filter { $0.absoluteDate != nil }.forEach { erinnerung.removeAlarm($0) }
            }
        }
        do {
            try store.save(erinnerung, commit: true)
        } catch {
            throw .erinnerungen(error.localizedDescription)
        }
    }

    /// UC-14.1a2 (A-41)
    func rueckverweisEntfernen(_ kennung: ErinnerungsKennung) throws(Erinnerungsfehler) {
        guard hatZugriff else { throw .keinZugriff }
        guard let erinnerung = finden(kennung) else { throw .nichtGefunden }
        guard Rueckverweis.aufgabe(aus: erinnerung.url) != nil else { return }
        erinnerung.url = nil
        do {
            try store.save(erinnerung, commit: true)
        } catch {
            throw .erinnerungen(error.localizedDescription)
        }
    }

    /// UC-08.7a (A-45)
    func listeZusammenlegen(von: String, nach: String) async throws(Erinnerungsfehler) {
        guard hatZugriff else { throw .keinZugriff }
        guard von != nach, let quelle = store.calendar(withIdentifier: von), let ziel = store.calendar(withIdentifier: nach) else { return }
        let inQuelle = await kennungen(in: quelle)
        do {
            for kennung in inQuelle {
                guard let erinnerung = store.calendarItem(withIdentifier: kennung) as? EKReminder else { continue }
                erinnerung.calendar = ziel
                try store.save(erinnerung, commit: false)
            }
            try store.commit()
            // Nur löschen, wenn wirklich nichts mehr darin liegt (UC-16.7d3).
            if await kennungen(in: quelle).isEmpty {
                try store.removeCalendar(quelle, commit: true)
            }
        } catch {
            store.reset()
            throw .erinnerungen(error.localizedDescription)
        }
    }

    /// Kennungen aller Erinnerungen einer Liste.
    private func kennungen(in liste: EKCalendar) async -> [String] {
        let praedikat = store.predicateForReminders(in: [liste])
        return await withCheckedContinuation { (fortsetzung: CheckedContinuation<[String], Never>) in
            store.fetchReminders(matching: praedikat) { @Sendable erinnerungen in
                fortsetzung.resume(returning: (erinnerungen ?? []).map(\.calendarItemIdentifier))
            }
        }
    }

    func listeUmbenennen(kennung: String, name: String) throws(Erinnerungsfehler) {
        guard hatZugriff else { throw .keinZugriff }
        guard let liste = store.calendar(withIdentifier: kennung) else { throw .nichtGefunden }
        guard liste.title != name else { return }
        liste.title = name
        do {
            try store.saveCalendar(liste, commit: true)
        } catch {
            throw .erinnerungen(error.localizedDescription)
        }
    }

    func lesen(listen: [String], kennungen: [ErinnerungsKennung]) async -> [GeleseneErinnerung]? {
        guard hatZugriff else { return nil }
        var ergebnis: [GeleseneErinnerung] = []
        let kalender = listen.compactMap { store.calendar(withIdentifier: $0) }
        if !kalender.isEmpty {
            guard let inListen = await alle(in: kalender) else { return nil }
            ergebnis = inListen
        }
        var fehlend = false
        for kennung in kennungen where !ergebnis.contains(where: { $0.kennung.gleicheErinnerung(wie: kennung) }) {
            if let erinnerung = finden(kennung) {
                ergebnis.append(Self.gelesen(erinnerung))
            } else {
                fehlend = true
            }
        }
        if fehlend, let ueberall = await alle(in: nil) {
            // ADR-0008, Punkt 3: über den Rückverweis wiederfinden.
            ergebnis += ueberall.filter { e in Rueckverweis.aufgabe(aus: e.url) != nil && !ergebnis.contains { $0.kennung == e.kennung } }
        }
        return ergebnis
    }

    func suchen(_ stichwort: String, auchErledigte: Bool) async -> [GeleseneErinnerung] {
        let wort = stichwort.trimmingCharacters(in: .whitespaces)
        guard hatZugriff, let alle = await alle(in: nil) else { return [] }
        return alle.filter { e in
            (auchErledigte || !e.daten.erledigt)
                && (wort.isEmpty || e.daten.titel.localizedCaseInsensitiveContains(wort) || (e.daten.notizen ?? "").localizedCaseInsensitiveContains(wort))
        }
    }

    // MARK: Hilfen

    private func finden(_ kennung: ErinnerungsKennung) -> EKReminder? {
        if let erinnerung = store.calendarItem(withIdentifier: kennung.lokal) as? EKReminder { return erinnerung }
        if let extern = kennung.extern {
            return store.calendarItems(withExternalIdentifier: extern).compactMap { $0 as? EKReminder }.first
        }
        return nil
    }

    /// Alle Erinnerungen der Listen (oder aller Listen bei `nil`), als wertartige Kopien.
    private func alle(in kalender: [EKCalendar]?) async -> [GeleseneErinnerung]? {
        let praedikat = store.predicateForReminders(in: kalender)
        return await withCheckedContinuation { (fortsetzung: CheckedContinuation<[GeleseneErinnerung]?, Never>) in
            // @Sendable: EventKit ruft den Abschluss auf einem eigenen Thread auf, nicht auf dem Main Actor.
            store.fetchReminders(matching: praedikat) { @Sendable erinnerungen in
                fortsetzung.resume(returning: erinnerungen?.map(Self.gelesen))
            }
        }
    }

    nonisolated static func gelesen(_ erinnerung: EKReminder) -> GeleseneErinnerung {
        let faellig = erinnerung.dueDateComponents.flatMap { teile -> Kalendertag? in
            guard let jahr = teile.year, let monat = teile.month, let tag = teile.day else { return nil }
            return Kalendertag(jahr: jahr, monat: monat, tag: tag)
        }
        let daten = ErinnerungsDaten(titel: erinnerung.title ?? "", notizen: erinnerung.notes, faellig: faellig,
                                     prioritaet: prioritaet(aus: erinnerung.priority), erledigt: erinnerung.isCompleted)
        return GeleseneErinnerung(kennung: ErinnerungsKennung(lokal: erinnerung.calendarItemIdentifier, extern: erinnerung.calendarItemExternalIdentifier),
                                  daten: daten, listenKennung: erinnerung.calendar?.calendarIdentifier ?? "",
                                  listenName: erinnerung.calendar?.title ?? "", url: erinnerung.url)
    }

    nonisolated static func uebertragen(_ daten: ErinnerungsDaten, auf erinnerung: EKReminder) {
        erinnerung.title = daten.titel
        erinnerung.notes = daten.notizen
        erinnerung.priority = prioritaet(fuer: daten.prioritaet)
        erinnerung.isCompleted = daten.erledigt
        erinnerung.dueDateComponents = daten.faellig.map { DateComponents(year: $0.jahr, month: $0.monat, day: $0.tag) }
    }

    /// A-32: keine/tief/mittel/hoch ↔ EventKit 0 / 9 / 5 / 1 (Werte von Apple Erinnerungen).
    nonisolated static func prioritaet(fuer stufe: Prioritaet) -> Int {
        switch stufe {
        case .keine: 0
        case .tief: 9
        case .mittel: 5
        case .hoch: 1
        }
    }

    nonisolated static func prioritaet(aus wert: Int) -> Prioritaet {
        switch wert {
        case 1...4: .hoch
        case 5: .mittel
        case 6...9: .tief
        default: .keine
        }
    }
}

/// Öffnet Apple Erinnerungen (UC-12*d, FA-INT-03). Direkt bei der Erinnerung über einen nicht dokumentierten Link
/// (ADR-0008, Punkt 7); ob das auf iOS wirkt, prüft der UI-Test in der CI.
enum ErinnerungenApp {
    static func url(fuer kennung: ErinnerungsKennung) -> URL? {
        URL(string: "x-apple-reminderkit://REMCDReminder/\(kennung.lokal)")
    }

    static let allgemein = URL(string: "x-apple-reminderkit://")
}
