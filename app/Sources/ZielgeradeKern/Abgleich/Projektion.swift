import Foundation

/// Alles, was abgeglichen wird: die Vorhaben und die Kontakte des Bestands (UC-16, UC-05).
public struct Bestandsdaten: Equatable, Sendable {
    public var vorhaben: [Vorhaben]
    public var kontakte: [Kontakt]

    public init(vorhaben: [Vorhaben] = [], kontakte: [Kontakt] = []) {
        self.vorhaben = vorhaben
        self.kontakte = kontakte
    }
}

/// Zerlegt den Bestand in einzelne Einträge mit ihren Attributen und setzt ihn wieder zusammen (UC-16, ADR-0012).
/// Vorhaben, Abschlusskriterien, Aufgaben, Termine, Logbuch-Einträge (FA-LOG-11, A-78) und Kontakte werden je ein Eintrag; untergeordnete tragen das Attribut `vorhaben`.
/// Die Beteiligungen eines Vorhabens sind ein Attribut des Vorhabens.
enum Projektion {
    struct Werte: Equatable {
        var art: Eintragsart
        var felder: [String: JSONWert]
    }

    static let elternFeld = "vorhaben"
    /// Angaben, die nur für das eigene Gerät gelten und nicht abgeglichen werden: ob ein verlinkter Kontakt im
    /// Adressbuch dieses Geräts fehlt. Die Kennung im Adressbuch kann je Gerät verschieden sein (FA-KON-13).
    static let lokaleKontaktfelder: Set<String> = ["nichtImAdressbuch"]
    static let kinder: [(schluessel: String, art: Eintragsart)] = [
        ("abschlusskriterien", .abschlusskriterium), ("aufgaben", .aufgabe), ("termine", .termin),
        ("logbuch", .logbucheintrag),
    ]

    /// Alle Einträge des Bestands mit ihren Werten; Schlüssel ist die Kennung.
    static func werte(aus daten: Bestandsdaten) throws -> [String: Werte] {
        var ergebnis: [String: Werte] = [:]
        for k in daten.kontakte {
            guard case var .objekt(felder) = try JSONWert.aus(k) else { continue }
            felder["id"] = nil
            for name in lokaleKontaktfelder { felder[name] = nil }
            ergebnis[k.id.uuidString] = Werte(art: .kontakt, felder: felder)
        }
        for v in daten.vorhaben {
            guard case var .objekt(felder) = try JSONWert.aus(v) else { continue }
            let id = v.id.uuidString
            felder["id"] = nil
            for (schluessel, art) in kinder {
                if case let .liste(elemente) = felder[schluessel] ?? .null {
                    for case var .objekt(kind) in elemente {
                        guard case let .text(kindID) = kind["id"] ?? .null else { continue }
                        kind["id"] = nil
                        kind[elternFeld] = .text(id)
                        ergebnis[kindID] = Werte(art: art, felder: kind)
                    }
                }
                felder[schluessel] = nil
            }
            ergebnis[id] = Werte(art: .vorhaben, felder: felder)
        }
        return ergebnis
    }

    /// Setzt die lebenden Einträge wieder zu Vorhaben zusammen: Vorhaben neueste zuerst, untergeordnete in der Reihenfolge ihrer Anlage (A-69).
    /// Einträge, die sich nicht lesen lassen, und solche ohne lebendes Vorhaben werden übergangen.
    /// Kontakte in der Reihenfolge ihrer Anlage; die nur lokalen Angaben stammen aus `bisher`.
    static func daten(aus stand: Abgleichsstand, bisher: Bestandsdaten = Bestandsdaten()) -> Bestandsdaten {
        let lokal = Dictionary(bisher.kontakte.map { ($0.id.uuidString, $0) }, uniquingKeysWith: { a, _ in a })
        let lebend = stand.eintraege.filter { stand.lebt($0.key) }
        let kontakte = lebend.filter { $0.value.art == .kontakt }.sorted { $0.value.angelegt < $1.value.angelegt }
            .compactMap { id, eintrag -> Kontakt? in
                var felder = eintrag.felder.mapValues(\.wert)
                felder["id"] = .text(id)
                felder["nichtImAdressbuch"] = .wahrheit(lokal[id]?.nichtImAdressbuch ?? false)
                return try? JSONWert.objekt(felder).wert(Kontakt.self)
            }
        return Bestandsdaten(vorhaben: vorhaben(aus: stand), kontakte: kontakte)
    }

    static func vorhaben(aus stand: Abgleichsstand) -> [Vorhaben] {
        let lebend = stand.eintraege.filter { stand.lebt($0.key) }
        var kinderJe: [String: [String: [(Stempel, JSONWert)]]] = [:]  // Vorhaben → Schlüssel → Kinder
        for (id, eintrag) in lebend where eintrag.art != .vorhaben && eintrag.art != .kontakt {
            guard case let .text(eltern) = eintrag.felder[elternFeld]?.wert ?? .null,
                  let schluessel = kinder.first(where: { $0.art == eintrag.art })?.schluessel else { continue }
            var felder = eintrag.felder.mapValues(\.wert)
            felder[elternFeld] = nil
            felder["id"] = .text(id)
            let kind = JSONWert.objekt(felder)
            guard lesbar(kind, art: eintrag.art) else { continue }  // ein unlesbarer Eintrag soll nicht das ganze Vorhaben verbergen
            kinderJe[eltern, default: [:]][schluessel, default: []].append((eintrag.angelegt, kind))
        }
        let vorhabenEintraege = lebend.filter { $0.value.art == .vorhaben }.sorted { $0.value.angelegt > $1.value.angelegt }
        return vorhabenEintraege.compactMap { id, eintrag in
            var felder = eintrag.felder.mapValues(\.wert)
            felder["id"] = .text(id)
            for (schluessel, _) in kinder {
                let liste = (kinderJe[id]?[schluessel] ?? []).sorted { $0.0 < $1.0 }.map(\.1)
                felder[schluessel] = .liste(liste)
            }
            return try? JSONWert.objekt(felder).wert(Vorhaben.self)
        }
    }

    static func lesbar(_ wert: JSONWert, art: Eintragsart) -> Bool {
        switch art {
        case .vorhaben: (try? wert.wert(Vorhaben.self)) != nil
        case .abschlusskriterium: (try? wert.wert(Abschlusskriterium.self)) != nil
        case .aufgabe: (try? wert.wert(Aufgabe.self)) != nil
        case .termin: (try? wert.wert(Termin.self)) != nil
        case .kontakt: (try? wert.wert(Kontakt.self)) != nil
        case .logbucheintrag: (try? wert.wert(Logbucheintrag.self)) != nil
        }
    }
}
