import Foundation
import Observation
import XCTest
@testable import DurchstichKern

final class DurchstichTests: XCTestCase {
    func testTageZaehlenKalendertage() {
        var kalender = Fristen.kalender
        kalender.timeZone = TimeZone(identifier: "Europe/Zurich")!
        let abends = kalender.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 23))!
        let morgens = kalender.date(from: DateComponents(year: 2026, month: 12, day: 19, hour: 1))!
        XCTAssertEqual(Fristen.tage(von: abends, bis: morgens, kalender: kalender), 1)
        XCTAssertEqual(kalender.firstWeekday, 2)
    }

    func testJSONRundlauf() throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let eintrag = Eintrag(titel: "Förderantrag einreichen", faellig: Date(timeIntervalSince1970: 1_800_000_000))
        XCTAssertEqual(try decoder.decode(Eintrag.self, from: encoder.encode(eintrag)), eintrag)
    }

    func testObservationMeldetAenderungen() {
        let liste = Liste()
        var geaendert = false
        withObservationTracking {
            _ = liste.eintraege
        } onChange: {
            geaendert = true
        }
        liste.hinzufuegen(Eintrag(titel: "Offerten vergleichen"))
        XCTAssertTrue(geaendert)
        XCTAssertEqual(liste.eintraege.count, 1)
    }
}
