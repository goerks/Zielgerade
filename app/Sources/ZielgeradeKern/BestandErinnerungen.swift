import Foundation

/// UC-12 v1.0 «Aufgaben mit Apple Erinnerungen verknüpfen» und UC-02.5a (ADR-0008).
/// Grundsatz (NFA-DAT-04): zuerst das Neue anlegen, erst danach das Alte ersetzen; schlägt ein Schritt fehl, bleibt alles wie vorher.
extension Bestand {
    /// Wo steht die Aufgabe? (Vorhaben-Index, Aufgaben-Index)
    func ort(_ aufgabe: Aufgabe.ID) -> (Int, Int)? {
        for (v, vorhaben) in vorhaben.enumerated() {
            if let a = vorhaben.aufgaben.firstIndex(where: { $0.id == aufgabe }) { return (v, a) }
        }
        return nil
    }

    /// Das Vorhaben, zu dem eine Aufgabe gehört (für den Rückverweis aus Erinnerungen).
    public func vorhaben(zuAufgabe aufgabe: Aufgabe.ID) -> Vorhaben.ID? {
        ort(aufgabe).map { vorhaben[$0.0].id }
    }

    /// Zugriff sicherstellen; fragt nötigenfalls nach (UC-12.2a1).
    private func quelleMitZugriff() async throws(Erinnerungsfehler) -> any Erinnerungsquelle {
        guard let erinnerungen, await erinnerungen.zugriffErbitten() else { throw .keinZugriff }
        return erinnerungen
    }

    /// Legt die Erinnerung für eine Aufgabe in der Liste des Vorhabens an (UC-12.2, FA-INT-04).
    private func erinnerungAnlegen(fuer aufgabe: Aufgabe, in v: Int, quelle: any Erinnerungsquelle) throws(Erinnerungsfehler)
        -> (liste: String, verknuepfung: Verknuepfung) {
        let liste = try quelle.liste(kennung: vorhaben[v].erinnerungsliste, name: vorhaben[v].bezeichnung)
        let neu = try quelle.anlegen(ErinnerungsDaten(aufgabe), liste: liste.kennung, rueckverweis: Rueckverweis.url(aufgabe: aufgabe.id))
        return (liste.kennung, Verknuepfung(kennung: neu.kennung, listenName: liste.name, zuletztGelesen: .now))
    }

    /// UC-02.5a: neue Aufgabe gleich als Erinnerung in der Liste des Vorhabens.
    @discardableResult
    public func alsErinnerungHinzufuegen(_ entwurf: AufgabeEntwurf, zu id: Vorhaben.ID) async throws -> Aufgabe {
        var aufgabe = try entwurf.aufgabe()
        let quelle = try await quelleMitZugriff()
        guard let v = vorhaben.firstIndex(where: { $0.id == id }) else { throw Erinnerungsfehler.nichtGefunden }
        let (liste, verknuepfung) = try erinnerungAnlegen(fuer: aufgabe, in: v, quelle: quelle)
        aufgabe.verknuepfung = verknuepfung
        var neu = vorhaben
        neu[v].erinnerungsliste = liste
        neu[v].aufgaben.append(aufgabe)
        do {
            try uebernehmen(neu)
        } catch {
            try? quelle.loeschen(verknuepfung.kennung)  // nichts doppelt (NFA-DAT-04)
            throw error
        }
        return aufgabe
    }

    /// UC-12 Hauptszenario: lokale Aufgabe zur Erinnerung machen, am selben Platz (FA-AUF-09).
    public func zurErinnerungMachen(_ aufgabe: Aufgabe.ID) async throws {
        guard case let (v, a)? = ort(aufgabe), !vorhaben[v].aufgaben[a].istErinnerung else { return }
        let quelle = try await quelleMitZugriff()
        guard case let (v, a)? = ort(aufgabe) else { return }
        let (liste, verknuepfung) = try erinnerungAnlegen(fuer: vorhaben[v].aufgaben[a], in: v, quelle: quelle)
        var neu = vorhaben
        neu[v].erinnerungsliste = liste
        neu[v].aufgaben[a].verknuepfung = verknuepfung
        do {
            try uebernehmen(neu)
        } catch {
            try? quelle.loeschen(verknuepfung.kennung)
            throw error
        }
    }

    /// UC-12.1a: Erinnerung wird lokale Aufgabe; erst danach wird die Erinnerung gelöscht (FA-AUF-10).
    /// Die Rückfrage (UC-12.1a1) stellt die Oberfläche vorher.
    public func zurLokalenAufgabeMachen(_ aufgabe: Aufgabe.ID) throws {
        guard case let (v, a)? = ort(aufgabe), let verknuepfung = vorhaben[v].aufgaben[a].verknuepfung else { return }
        guard let quelle = erinnerungen, quelle.hatZugriff else { throw Erinnerungsfehler.keinZugriff }
        let vorher = vorhaben
        var neu = vorhaben
        neu[v].aufgaben[a].verknuepfung = nil
        try uebernehmen(neu)
        do {
            try quelle.loeschen(verknuepfung.kennung)
        } catch .nichtGefunden {
            // schon weg: Ziel erreicht
        } catch {
            try? uebernehmen(vorher)  // zurück auf den alten Stand (NFA-DAT-04)
            throw error
        }
    }

    /// UC-12*b2: eine in Erinnerungen nicht mehr gefundene Erinnerung als lokale Aufgabe behalten.
    public func alsLokaleAufgabeBehalten(_ aufgabe: Aufgabe.ID) throws {
        guard case let (v, a)? = ort(aufgabe) else { return }
        var neu = vorhaben
        neu[v].aufgaben[a].verknuepfung = nil
        try uebernehmen(neu)
    }

    /// UC-12.1b: bestehende Erinnerungen suchen (A-35), ohne Stichwort alle (A-43). Bereits verknüpfte erscheinen nicht.
    public func erinnerungenSuchen(_ stichwort: String, auchErledigte: Bool = false) async throws(Erinnerungsfehler) -> [GeleseneErinnerung] {
        let quelle = try await quelleMitZugriff()
        let verknuepft = vorhaben.flatMap(\.aufgaben).compactMap(\.verknuepfung?.kennung)
        return await quelle.suchen(stichwort, auchErledigte: auchErledigte).filter { treffer in
            !verknuepft.contains { $0.gleicheErinnerung(wie: treffer.kennung) }
        }
    }

    /// UC-12.1b4: Erinnerungen mit dem Vorhaben verlinken; sie bleiben in ihren Listen (A-34). Eine früher gelöste Verknüpfung gilt wieder.
    public func verlinken(_ treffer: [GeleseneErinnerung], zu id: Vorhaben.ID) throws {
        guard let v = vorhaben.firstIndex(where: { $0.id == id }) else { return }
        let verknuepft = vorhaben.flatMap(\.aufgaben).compactMap(\.verknuepfung?.kennung)
        var neu = vorhaben
        for erinnerung in treffer where !verknuepft.contains(where: { $0.gleicheErinnerung(wie: erinnerung.kennung) }) {
            neu[v].aufgaben.append(Self.aufgabe(aus: erinnerung))
            neu[v].geloesteErinnerungen.removeAll { $0.gleicheErinnerung(wie: erinnerung.kennung) }
        }
        try uebernehmen(neu)
    }

    static func aufgabe(aus erinnerung: GeleseneErinnerung, id: UUID = UUID()) -> Aufgabe {
        Aufgabe(id: id, bezeichnung: erinnerung.daten.titel, beschreibung: erinnerung.daten.notizen, faelligkeitsdatum: erinnerung.daten.faellig,
                prioritaet: erinnerung.daten.prioritaet, stand: erinnerung.daten.erledigt ? .erledigt : .offen,
                verknuepfung: Verknuepfung(kennung: erinnerung.kennung, listenName: erinnerung.listenName, zuletztGelesen: .now))
    }

    /// UC-12*a, *b, *c: den Stand aus Erinnerungen übernehmen (Erinnerungen ist massgebend, FA-AUF-05).
    /// Fragt nicht nach Zugriff; ohne Zugriff bleibt die zuletzt gelesene Kopie stehen (ADR-0008, Konsequenzen).
    public func abgleichen(jetzt: Date = .now) async {
        guard let quelle = erinnerungen, quelle.hatZugriff, ladefehler == nil else { return }
        let listen = vorhaben.compactMap(\.erinnerungsliste)
        let kennungen = vorhaben.flatMap(\.aufgaben).compactMap(\.verknuepfung?.kennung)
        guard !listen.isEmpty || !kennungen.isEmpty, let gelesen = await quelle.lesen(listen: listen, kennungen: kennungen) else { return }

        var neu = vorhaben
        var vergeben = Set<String>()
        // Verknüpfte Aufgaben: über Kennung, sonst über den Rückverweis wiederfinden.
        for v in neu.indices {
            for a in neu[v].aufgaben.indices {
                guard var verknuepfung = neu[v].aufgaben[a].verknuepfung else { continue }
                let aufgabenID = neu[v].aufgaben[a].id
                let treffer = gelesen.first { $0.kennung.gleicheErinnerung(wie: verknuepfung.kennung) }
                    ?? gelesen.first { Rueckverweis.aufgabe(aus: $0.url) == aufgabenID }
                if let treffer {
                    var aktuell = Self.aufgabe(aus: treffer, id: aufgabenID)
                    // Die gerätebezogene Kennung nur nachführen, wenn die Erinnerung nicht schon über die geräteübergreifende
                    // Kennung erkannt wird; sonst überschrieben sich Geräte beim Abgleich gegenseitig (UC-16, ADR-0012).
                    if !verknuepfung.kennung.gleicheErinnerung(wie: treffer.kennung)
                        || (verknuepfung.kennung.extern == nil && treffer.kennung.extern != nil) {
                        verknuepfung.kennung = treffer.kennung
                    }
                    verknuepfung.listenName = treffer.listenName
                    verknuepfung.nichtGefunden = false
                    aktuell.verknuepfung = verknuepfung
                    if aktuell != neu[v].aufgaben[a] {  // nur bei Änderungen neu schreiben
                        aktuell.verknuepfung?.zuletztGelesen = jetzt
                        neu[v].aufgaben[a] = aktuell
                    }
                    vergeben.insert(treffer.kennung.lokal)
                } else if !verknuepfung.nichtGefunden {
                    verknuepfung.nichtGefunden = true  // UC-12*b1: nicht stillschweigend entfernen
                    neu[v].aufgaben[a].verknuepfung = verknuepfung
                }
            }
        }
        // UC-12*c: direkt in der Liste des Vorhabens erfasste Erinnerungen.
        for v in neu.indices {
            guard let liste = neu[v].erinnerungsliste else { continue }
            let geloest = neu[v].geloesteErinnerungen
            for erinnerung in gelesen where erinnerung.listenKennung == liste && !vergeben.contains(erinnerung.kennung.lokal)
                && !geloest.contains(where: { $0.gleicheErinnerung(wie: erinnerung.kennung) }) {  // UC-14.1a2, A-41
                neu[v].aufgaben.append(Self.aufgabe(aus: erinnerung))
                vergeben.insert(erinnerung.kennung.lokal)
            }
        }
        if neu != vorhaben {
            try? uebernehmen(neu)
        }
    }
}
