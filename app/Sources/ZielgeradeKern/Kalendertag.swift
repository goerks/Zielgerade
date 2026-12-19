import Foundation

/// Ein Kalendertag ohne Uhrzeit und Zeitzone (z. B. Startdatum, Fälligkeitsdatum).
/// Gespeichert als «JJJJ-MM-TT», damit ein Datum auf jedem Gerät derselbe Kalendertag bleibt.
public struct Kalendertag: Hashable, Comparable, Sendable, CustomStringConvertible {
    public let jahr: Int
    public let monat: Int
    public let tag: Int

    public init(jahr: Int, monat: Int, tag: Int) {
        self.jahr = jahr
        self.monat = monat
        self.tag = tag
    }

    /// Der Kalendertag, auf den `datum` im angegebenen Kalender fällt.
    public init(_ datum: Date, kalender: Calendar = .current) {
        let teile = kalender.dateComponents([.year, .month, .day], from: datum)
        self.init(jahr: teile.year ?? 1970, monat: teile.month ?? 1, tag: teile.day ?? 1)
    }

    /// Der heutige Kalendertag.
    public static func heute(_ jetzt: Date = .now, kalender: Calendar = .current) -> Kalendertag {
        Kalendertag(jetzt, kalender: kalender)
    }

    /// Mittag dieses Tages (vermeidet Sprünge bei Sommerzeit-Wechseln).
    public func datum(kalender: Calendar = .current) -> Date {
        kalender.date(from: DateComponents(year: jahr, month: monat, day: tag, hour: 12)) ?? .distantPast
    }

    public var description: String {
        String(format: "%04d-%02d-%02d", jahr, monat, tag)
    }

    public static func < (links: Kalendertag, rechts: Kalendertag) -> Bool {
        (links.jahr, links.monat, links.tag) < (rechts.jahr, rechts.monat, rechts.tag)
    }
}

extension Kalendertag: Codable {
    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        let teile = text.split(separator: "-").compactMap { Int($0) }
        guard teile.count == 3 else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Kein Kalendertag im Format JJJJ-MM-TT: \(text)"))
        }
        self.init(jahr: teile[0], monat: teile[1], tag: teile[2])
    }

    public func encode(to encoder: Encoder) throws {
        var behaelter = encoder.singleValueContainer()
        try behaelter.encode(description)
    }
}
