import Foundation

/// Ein beliebiger JSON-Wert. Der Abgleich führt Angaben generisch pro Attribut zusammen (UC-16, A-64):
/// Jede Entität wird in ihre Attribute zerlegt, jedes Attribut ist ein `JSONWert` mit eigenem Stempel.
/// So werden neue Attribute späterer Versionen ohne eigene Regel mit abgeglichen.
public enum JSONWert: Codable, Hashable, Sendable {
    case null
    case wahrheit(Bool)
    case ganz(Int)
    case zahl(Double)
    case text(String)
    case liste([JSONWert])
    case objekt([String: JSONWert])

    public init(from decoder: any Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() {
            self = .null
        } else if let b = try? c.decode(Bool.self) {
            self = .wahrheit(b)
        } else if let i = try? c.decode(Int.self) {
            self = .ganz(i)
        } else if let d = try? c.decode(Double.self) {
            self = .zahl(d)
        } else if let s = try? c.decode(String.self) {
            self = .text(s)
        } else if let l = try? c.decode([JSONWert].self) {
            self = .liste(l)
        } else {
            self = .objekt(try c.decode([String: JSONWert].self))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .null: try c.encodeNil()
        case let .wahrheit(b): try c.encode(b)
        case let .ganz(i): try c.encode(i)
        case let .zahl(d): try c.encode(d)
        case let .text(s): try c.encode(s)
        case let .liste(l): try c.encode(l)
        case let .objekt(o): try c.encode(o)
        }
    }

    /// Eindeutige Textform (Schlüssel sortiert); ordnet Werte, wo der Abgleich eine feste Reihenfolge braucht.
    var kanonisch: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return (try? encoder.encode(self)).map { String(decoding: $0, as: UTF8.self) } ?? ""
    }

    /// Wandelt einen kodierbaren Wert mit den Einstellungen des Speicherformats in einen `JSONWert`.
    static func aus<T: Encodable>(_ wert: T) throws -> JSONWert {
        try Speicherformat.decoder().decode(JSONWert.self, from: Speicherformat.encoder().encode(wert))
    }

    /// Wandelt den `JSONWert` mit den Einstellungen des Speicherformats in einen Wert zurück.
    func wert<T: Decodable>(_ typ: T.Type) throws -> T {
        try Speicherformat.decoder().decode(typ, from: Speicherformat.encoder().encode(self))
    }
}
