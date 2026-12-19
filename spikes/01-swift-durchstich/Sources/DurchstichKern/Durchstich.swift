import Foundation
import Observation

/// Prüft drei Bausteine, die der spätere Kern braucht: Datumslogik, JSON-Speicherformat und Observation.
public enum Fristen {
    /// Kalendertage zwischen zwei Zeitpunkten, unabhängig von der Uhrzeit.
    public static func tage(von: Date, bis: Date, kalender: Calendar) -> Int {
        kalender.dateComponents([.day], from: kalender.startOfDay(for: von), to: kalender.startOfDay(for: bis)).day ?? 0
    }

    /// Schweizer Kalender: Woche beginnt am Montag.
    public static var kalender: Calendar {
        var kalender = Calendar(identifier: .gregorian)
        kalender.locale = Locale(identifier: "de_CH")
        kalender.firstWeekday = 2
        return kalender
    }
}

public struct Eintrag: Codable, Equatable, Sendable {
    public var titel: String
    public var faellig: Date?

    public init(titel: String, faellig: Date? = nil) {
        self.titel = titel
        self.faellig = faellig
    }
}

/// Beobachtbares Modell, wie es die SwiftUI-Oberfläche später verwendet.
@Observable
public final class Liste {
    public private(set) var eintraege: [Eintrag] = []

    public init() {}

    public func hinzufuegen(_ eintrag: Eintrag) {
        eintraege.append(eintrag)
    }
}
