import Foundation

// Inkrement 3: UC-08 «Vorhaben bearbeiten», UC-13 «Aufgabe bearbeiten», UC-04 «Aufgabe erledigen», UC-14 «Aufgabe entfernen».
// Grundsatz bei Erinnerungen (NFA-DAT-04): zuerst in Apple Erinnerungen schreiben, erst danach im Vorhaben.
// Schlägt ein Schritt fehl, bleibt alles wie vorher.

/// Die bearbeitbaren Angaben eines Vorhabens (UC-08.3, FA-VOR-14).
public struct VorhabenAngaben: Equatable, Sendable {
    public var bezeichnung: String
    public var ziel: String
    public var beschreibung: String
    public var startdatum: Kalendertag?
    public var geplantesEnde: Kalendertag?
    public var kritikalitaet: Kritikalitaet
    public var abschlusskriterien: [Abschlusskriterium]

    public init(_ vorhaben: Vorhaben) {
        bezeichnung = vorhaben.bezeichnung
        ziel = vorhaben.ziel ?? ""
        beschreibung = vorhaben.beschreibung ?? ""
        startdatum = vorhaben.startdatum
        geplantesEnde = vorhaben.geplantesEnde
        kritikalitaet = vorhaben.kritikalitaet
        abschlusskriterien = vorhaben.abschlusskriterien
    }
}

/// Die bearbeitbaren Angaben einer Aufgabe (UC-13.2, A-37).
public struct AufgabeAngaben: Equatable, Sendable {
    public var bezeichnung: String
    public var beschreibung: String
    public var faelligkeitsdatum: Kalendertag?
    public var prioritaet: Prioritaet

    public init(_ aufgabe: Aufgabe) {
        bezeichnung = aufgabe.bezeichnung
        beschreibung = aufgabe.beschreibung ?? ""
        faelligkeitsdatum = aufgabe.faelligkeitsdatum
        prioritaet = aufgabe.prioritaet
    }
}

/// Eine entfernte lokale Aufgabe, damit sie sich wiederherstellen lässt (UC-14.2a, A-42).
public struct EntfernteAufgabe: Equatable, Sendable {
    public let vorhaben: Vorhaben.ID
    public let platz: Int
    public let aufgabe: Aufgabe
}

private func ohneLeeres(_ text: String) -> String? {
    let t = bereinigt(text)
    return t.isEmpty ? nil : t
}

extension Bestand {
    // MARK: UC-08 Vorhaben bearbeiten

    /// UC-08.5: Bezeichnung während der Eingabe prüfen (FA-VOR-18). `nil` = in Ordnung.
    public func bezeichnungPruefen(_ bezeichnung: String, fuer id: Vorhaben.ID?) -> Erfassungsfehler? {
        Bezeichnungsregel.pruefen(bezeichnung, in: vorhaben, ausser: id)
    }

    /// UC-08.7: Angaben eines Vorhabens speichern. Aufgaben und Termine bleiben unverändert.
    /// Wurde die Bezeichnung geändert, benennt das System die Liste in Erinnerungen mit um (UC-08.7a, A-45).
    /// - Returns: Ein Hinweis, falls das Umbenennen der Liste nicht gelang (UC-08.7a1); die Angaben sind trotzdem gespeichert.
    @discardableResult
    public func bearbeiten(_ id: Vorhaben.ID, _ angaben: VorhabenAngaben) throws -> String? {
        if let fehler = bezeichnungPruefen(angaben.bezeichnung, fuer: id) { throw fehler }
        guard let v = vorhaben.firstIndex(where: { $0.id == id }) else { return nil }
        let alteBezeichnung = vorhaben[v].bezeichnung
        var neu = vorhaben
        neu[v].bezeichnung = bereinigt(angaben.bezeichnung)
        neu[v].ziel = ohneLeeres(angaben.ziel)
        neu[v].beschreibung = ohneLeeres(angaben.beschreibung)
        neu[v].startdatum = angaben.startdatum
        neu[v].geplantesEnde = angaben.geplantesEnde
        neu[v].kritikalitaet = angaben.kritikalitaet
        neu[v].abschlusskriterien = angaben.abschlusskriterien
            .map { var k = $0; k.beschreibung = bereinigt(k.beschreibung); return k }
            .filter { !$0.beschreibung.isEmpty }
        try uebernehmen(neu)

        let neueBezeichnung = neu[v].bezeichnung
        guard neueBezeichnung != alteBezeichnung, let liste = neu[v].erinnerungsliste else { return nil }
        do {
            guard let quelle = erinnerungen, quelle.hatZugriff else { throw Erinnerungsfehler.keinZugriff }
            try quelle.listeUmbenennen(kennung: liste, name: neueBezeichnung)
            var umbenannt = vorhaben
            for a in umbenannt[v].aufgaben.indices where umbenannt[v].aufgaben[a].verknuepfung?.listenName == alteBezeichnung {
                umbenannt[v].aufgaben[a].verknuepfung?.listenName = neueBezeichnung
            }
            try? uebernehmen(umbenannt)
            return nil
        } catch {
            return "Die Angaben sind gespeichert. Die Liste in Apple Erinnerungen heisst weiterhin «\(alteBezeichnung)»."
        }
    }

    // MARK: UC-13 Aufgabe bearbeiten

    /// UC-13.5: Angaben einer Aufgabe speichern. Bei einer Erinnerung zuerst in Erinnerungen (UC-13.5b1).
    public func bearbeiten(aufgabe id: Aufgabe.ID, _ angaben: AufgabeAngaben) throws {
        guard !bereinigt(angaben.bezeichnung).isEmpty else { throw Erfassungsfehler.bezeichnungFehlt }  // UC-13.5a
        guard case let (v, a)? = ort(id) else { return }
        var geaendert = vorhaben[v].aufgaben[a]
        geaendert.bezeichnung = bereinigt(angaben.bezeichnung)
        geaendert.beschreibung = ohneLeeres(angaben.beschreibung)
        geaendert.faelligkeitsdatum = angaben.faelligkeitsdatum
        geaendert.prioritaet = angaben.prioritaet
        try speichern(geaendert, v: v, a: a)
    }

    // MARK: UC-04 Aufgabe erledigen

    /// UC-04.2 und UC-04.1a: abhaken bzw. wieder öffnen. Bei einer Erinnerung zuerst in Erinnerungen (UC-04.2a1).
    public func erledigtUmschalten(_ id: Aufgabe.ID) throws {
        guard case let (v, a)? = ort(id) else { return }
        var geaendert = vorhaben[v].aufgaben[a]
        geaendert.stand = geaendert.stand == .offen ? .erledigt : .offen
        try speichern(geaendert, v: v, a: a)
    }

    /// Schreibt eine geänderte Aufgabe; bei einer Erinnerung zuerst nach Erinnerungen (NFA-DAT-04).
    private func speichern(_ geaendert: Aufgabe, v: Int, a: Int) throws {
        if let verknuepfung = geaendert.verknuepfung {
            guard let quelle = erinnerungen, quelle.hatZugriff else { throw Erinnerungsfehler.keinZugriff }
            do {
                try quelle.speichern(verknuepfung.kennung, daten: ErinnerungsDaten(geaendert))
            } catch .nichtGefunden {
                // UC-13.5b2 → UC-12*b: als «nicht mehr gefunden» kennzeichnen, nicht stillschweigend entfernen.
                var neu = vorhaben
                neu[v].aufgaben[a].verknuepfung?.nichtGefunden = true
                try? uebernehmen(neu)
                throw Erinnerungsfehler.nichtGefunden
            }
        }
        var neu = vorhaben
        neu[v].aufgaben[a] = geaendert
        try uebernehmen(neu)
    }

    // MARK: UC-14 Aufgabe entfernen

    /// UC-14.2: lokale Aufgabe ohne Rückfrage entfernen; auch UC-14.1b und UC-12*b2 (in Erinnerungen nicht mehr vorhanden).
    /// Eine noch vorhandene Erinnerung entfernt nur `verknuepfungLoesen` oder `mitErinnerungLoeschen` (UC-14.1a).
    @discardableResult
    public func entfernen(_ id: Aufgabe.ID) throws -> EntfernteAufgabe? {
        guard case let (v, a)? = ort(id) else { return nil }
        let aufgabe = vorhaben[v].aufgaben[a]
        if let verknuepfung = aufgabe.verknuepfung, !verknuepfung.nichtGefunden { throw Erinnerungsfehler.erinnerungen("Rückfrage nötig (UC-14.1a)") }
        var neu = vorhaben
        neu[v].aufgaben.remove(at: a)
        try uebernehmen(neu)
        return EntfernteAufgabe(vorhaben: vorhaben[v].id, platz: a, aufgabe: aufgabe)
    }

    /// UC-14.2a: Entfernen rückgängig machen, am selben Platz.
    public func wiederherstellen(_ entfernt: EntfernteAufgabe) throws {
        guard let v = vorhaben.firstIndex(where: { $0.id == entfernt.vorhaben }), ort(entfernt.aufgabe.id) == nil else { return }
        var neu = vorhaben
        neu[v].aufgaben.insert(entfernt.aufgabe, at: min(entfernt.platz, neu[v].aufgaben.count))
        try uebernehmen(neu)
    }

    /// UC-14.1a2: nur die Verknüpfung lösen; die Erinnerung bleibt in ihrer Liste, ohne Rückverweis,
    /// und wird nicht wieder ins Vorhaben geholt (A-41).
    public func verknuepfungLoesen(_ id: Aufgabe.ID) throws {
        guard case let (v, a)? = ort(id), let verknuepfung = vorhaben[v].aufgaben[a].verknuepfung else { return }
        if let quelle = erinnerungen, quelle.hatZugriff {
            do {
                try quelle.rueckverweisEntfernen(verknuepfung.kennung)
            } catch .nichtGefunden {
                // schon weg: nichts zu lösen
            }
        } else {
            throw Erinnerungsfehler.keinZugriff
        }
        var neu = vorhaben
        neu[v].aufgaben.remove(at: a)
        neu[v].geloesteErinnerungen.append(verknuepfung.kennung)
        try uebernehmen(neu)
    }

    /// UC-14.1a3: auch die Erinnerung löschen; erst danach verschwindet die Aufgabe aus dem Vorhaben (UC-14.1a3a).
    public func mitErinnerungLoeschen(_ id: Aufgabe.ID) throws {
        guard case let (v, a)? = ort(id), let verknuepfung = vorhaben[v].aufgaben[a].verknuepfung else { return }
        guard let quelle = erinnerungen, quelle.hatZugriff else { throw Erinnerungsfehler.keinZugriff }
        do {
            try quelle.loeschen(verknuepfung.kennung)
        } catch .nichtGefunden {
            // schon weg: Ziel erreicht
        }
        var neu = vorhaben
        neu[v].aufgaben.remove(at: a)
        try uebernehmen(neu)
    }
}
