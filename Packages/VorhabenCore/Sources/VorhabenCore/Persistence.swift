import Foundation

/// Speichert und lädt alle Vorhaben. Die App verwendet `JSONFileStore`, Tests `InMemoryStore`.
public protocol ProjectStoring: AnyObject {
    func load() throws -> [Project]
    func save(_ projects: [Project]) throws
}

public enum StoreError: Error, Equatable, LocalizedError {
    case unsupportedSchemaVersion(Int)

    public var errorDescription: String? {
        switch self {
        case let .unsupportedSchemaVersion(version):
            "Die Datendatei stammt aus einer neueren Version der App (Schema \(version)). Bitte App aktualisieren."
        }
    }
}

/// Dateiformat mit Versionsnummer, damit spätere App-Versionen alte Daten migrieren können.
struct StoreFile: Codable {
    static let currentSchemaVersion = 1

    var schemaVersion: Int
    var savedAt: Date
    var projects: [Project]
}

/// Lokale JSON-Datei (eine Datei für alle Vorhaben). Schreibt atomar.
public final class JSONFileStore: ProjectStoring {
    public let url: URL

    public init(url: URL) {
        self.url = url
    }

    /// Standardablage: «Application Support/Vorhaben/vorhaben.json» im App-Container.
    public static func defaultURL(fileManager: FileManager = .default) throws -> URL {
        let base = try fileManager.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        return base.appendingPathComponent("Vorhaben", isDirectory: true).appendingPathComponent("vorhaben.json")
    }

    public func load() throws -> [Project] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let data = try Data(contentsOf: url)
        let file = try Self.decoder.decode(StoreFile.self, from: data)
        guard file.schemaVersion <= StoreFile.currentSchemaVersion else {
            throw StoreError.unsupportedSchemaVersion(file.schemaVersion)
        }
        return file.projects
    }

    public func save(_ projects: [Project]) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let file = StoreFile(schemaVersion: StoreFile.currentSchemaVersion, savedAt: Date(), projects: projects)
        let data = try Self.encoder.encode(file)
        try data.write(to: url, options: .atomic)
    }

    static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}

/// Flüchtiger Speicher für Tests, Vorschauen und den Demo-Modus.
public final class InMemoryStore: ProjectStoring {
    public private(set) var projects: [Project]
    public private(set) var saveCount = 0

    public init(projects: [Project] = []) {
        self.projects = projects
    }

    public func load() throws -> [Project] { projects }

    public func save(_ projects: [Project]) throws {
        self.projects = projects
        saveCount += 1
    }
}
