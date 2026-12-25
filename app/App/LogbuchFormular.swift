import SwiftUI
import ZielgeradeKern

/// UC-17.2–6 «Eintrag erfassen» und *a «Eintrag ändern» (FA-LOG-01 bis FA-LOG-05, FA-LOG-08): ein Formular mit Art, Zeitpunkt,
/// Titel (Pflicht, A-71), Beschreibung, Beteiligten und Verknüpfungen. Unterseiten (Person wählen, Bestehendes verknüpfen,
/// Neue Aufgabe) ersetzen das Formular im selben Blatt, wie bei der Kontaktsuche. Abbrechen ohne Rückfrage (*g).
struct LogbuchFormular: View {
    let vorhabenID: Vorhaben.ID
    let eintragID: Logbucheintrag.ID?
    var abbrechen: () -> Void
    var fertig: () -> Void

    @Environment(Bestand.self) private var bestand
    @State private var entwurf: LogbuchEntwurf
    @State private var unterseite: Unterseite?
    @State private var titelFehlt = false
    @State private var speichert = false
    @State private var meldung: String?
    /// Hinweise nach dem Sichern (UC-17.4a1, 5b1); nach «OK» schliesst das Formular.
    @State private var hinweise: String?
    @FocusState private var fokus: Bool

    enum Unterseite { case person, bestehendes, neu }

    init(vorhabenID: Vorhaben.ID, eintrag: Logbucheintrag?, abbrechen: @escaping () -> Void, fertig: @escaping () -> Void) {
        self.vorhabenID = vorhabenID
        self.eintragID = eintrag?.id
        self.abbrechen = abbrechen
        self.fertig = fertig
        _entwurf = State(initialValue: eintrag.map { LogbuchEntwurf($0) } ?? LogbuchEntwurf())
    }

    var body: some View {
        switch unterseite {
        case .person:
            LogbuchKontaktwahl(vorhabenID: vorhabenID, ausser: entwurf.beteiligte, zurueck: { unterseite = nil }) { id in
                if !entwurf.beteiligte.contains(id) { entwurf.beteiligte.append(id) }
                unterseite = nil
            }
        case .bestehendes:
            LogbuchVerknuepfenWahl(vorhabenID: vorhabenID, ausser: entwurf.verknuepfungen.map(\.ziel), zurueck: { unterseite = nil }) { id in
                entwurf.verknuepfungen.append(Logbuchverknuepfung(ziel: id))
                unterseite = nil
            }
        case .neu:
            NeuerEckpunktFormular(vorgabe: NeuerEckpunkt(), bestaetigen: "Hinzufügen", abbrechen: { unterseite = nil }) { neu in
                entwurf.neu.append(neu)
                unterseite = nil
            }
        case nil:
            formular
        }
    }

    private var formular: some View {
        Form {
            Section {
                TextField("Titel", text: $entwurf.titel, prompt: Text("z. B. Rückruf Elektriker"))
                    .labelsHidden()
                    .focused($fokus)
                    .accessibilityIdentifier("logbuch.titel")
                    .onChange(of: entwurf.titel) { titelFehlt = false }
                if titelFehlt {
                    // UC-17.3a1
                    Label(Logbuchfehler.titelFehlt.meldung, systemImage: "exclamationmark.circle")
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("logbuch.titelFehlt")
                }
            } header: {
                Text("Titel (Pflicht)")
            }
            Section {
                TextField("Beschreibung", text: $entwurf.beschreibung, prompt: Text("Was wurde besprochen?"), axis: .vertical)
                    .lineLimit(3...10)
                    .labelsHidden()
                    .accessibilityIdentifier("logbuch.beschreibung")
            } header: {
                Text("Beschreibung")
            }
            Section {
                Picker("Art", selection: $entwurf.art) {
                    ForEach(Logbuchart.allCases, id: \.self) { art in
                        Label(art.bezeichnung, systemImage: art.symbol).tag(art)
                    }
                }
                .accessibilityIdentifier("logbuch.art")
                DatePicker("Zeitpunkt", selection: $entwurf.zeitpunkt)
            } header: {
                Text("Art und Zeitpunkt")
            }
            Section {
                ForEach(entwurf.beteiligte, id: \.self) { id in
                    if let kontakt = bestand.kontakt(id) {
                        zeile(symbol: nil, avatar: kontakt, titel: kontakt.name, untertitel: nil, kennung: "beteiligt.\(kontakt.name)") {
                            entwurf.beteiligte.removeAll { $0 == id }
                        }
                    }
                }
                Button("Person hinzufügen", systemImage: "person.badge.plus") { unterseite = .person }
            } header: {
                Text("Beteiligte")
            }
            Section {
                let alle = bestand.verknuepfbare(in: vorhabenID)
                ForEach(entwurf.verknuepfungen, id: \.ziel) { verknuepfung in
                    if let eckpunkt = alle.first(where: { $0.id == verknuepfung.ziel }) {
                        zeile(symbol: eckpunkt.symbol, avatar: nil, titel: eckpunkt.bezeichnung,
                              untertitel: eckpunkt.untertitel + (verknuepfung.entstanden ? " · hier entstanden" : ""), kennung: "verknuepft.\(eckpunkt.bezeichnung)") {
                            // UC-17*a2: nur der Verweis entfällt.
                            entwurf.verknuepfungen.removeAll { $0.ziel == verknuepfung.ziel }
                        }
                    }
                }
                ForEach(entwurf.neu) { neu in
                    zeile(symbol: "plus.circle", avatar: nil, titel: neu.bezeichnung, untertitel: "neu · \(neu.ziel.bezeichnung)", kennung: "neu.\(neu.bezeichnung)") {
                        entwurf.neu.removeAll { $0.id == neu.id }
                    }
                }
                Button("Bestehendes verknüpfen", systemImage: "link") { unterseite = .bestehendes }
                Button("Neue Aufgabe", systemImage: "plus") { unterseite = .neu }
            } header: {
                Text("Verknüpft mit")
            } footer: {
                Text("Neues entsteht beim Sichern im Vorhaben und bleibt mit diesem Eintrag verknüpft.")
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .navigationTitle(eintragID == nil ? "Neuer Eintrag" : "Eintrag bearbeiten")
        .blattGestaltung()
        #if os(macOS)
        // Auf dem Mac so hoch, dass «Beteiligte» und «Verknüpft mit» ohne Blättern erreichbar sind.
        .frame(minHeight: 640)
        #endif
        .disabled(speichert)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Abbrechen", action: abbrechen) }
            ToolbarItem(placement: .confirmationAction) { Button("Sichern", action: sichern) }
        }
        .alert("Speichern nicht möglich", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button("OK") {}
        } message: {
            Text(meldung ?? "")
        }
        .alert("Gesichert", isPresented: Binding(get: { hinweise != nil }, set: { if !$0 { hinweise = nil } })) {
            Button("OK", action: fertig)
        } message: {
            Text(hinweise ?? "")
        }
        .onAppear {
            if eintragID == nil, entwurf.titel.isEmpty { fokus = true }
        }
    }

    /// Eine Zeile mit «Entfernen».
    private func zeile(symbol: String?, avatar: Kontakt?, titel: String, untertitel: String?, kennung: String, entfernen: @escaping () -> Void) -> some View {
        HStack(spacing: 10) {
            if let avatar {
                KontaktAvatar(name: avatar.name, verlinkt: avatar.istVerlinkt, groesse: 28)
            } else if let symbol {
                Image(systemName: symbol).foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(titel)
                if let untertitel {
                    Text(untertitel).font(.caption).foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("logbuch.\(kennung)")
            Spacer(minLength: 4)
            Button(action: entfernen) {
                Label("\(titel) entfernen", systemImage: "minus.circle")
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .accessibilityIdentifier("logbuch.entfernen.\(kennung)")
        }
    }

    private func sichern() {
        if entwurf.pruefen() != nil {
            titelFehlt = true
            fokus = true
            return
        }
        speichert = true
        Task {
            defer { speichert = false }
            do {
                let ergebnis = try await bestand.logbuchSichern(entwurf, eintrag: eintragID, in: vorhabenID)
                if ergebnis.hinweise.isEmpty {
                    fertig()
                } else {
                    hinweise = ergebnis.hinweise.joined(separator: "\n\n")
                }
            } catch {
                meldung = logbuchMeldung(error)
            }
        }
    }
}

/// UC-17.5, 5b, 5c und 7b2: Bezeichnung, Datum und wo das Neue landet (FA-LOG-05, A-74).
struct NeuerEckpunktFormular: View {
    var bestaetigen: String
    var abbrechen: () -> Void
    var fertig: (NeuerEckpunkt) -> Void

    @State private var neu: NeuerEckpunkt
    @State private var mitFaelligkeit: Bool
    @State private var faellig: Date
    @State private var beginn: Date
    @State private var fehler: Erfassungsfehler?
    @FocusState private var fokus: Bool

    init(vorgabe: NeuerEckpunkt, bestaetigen: String, abbrechen: @escaping () -> Void, fertig: @escaping (NeuerEckpunkt) -> Void) {
        self.bestaetigen = bestaetigen
        self.abbrechen = abbrechen
        self.fertig = fertig
        _neu = State(initialValue: vorgabe)
        _mitFaelligkeit = State(initialValue: vorgabe.faelligkeitsdatum != nil)
        _faellig = State(initialValue: vorgabe.faelligkeitsdatum?.datum() ?? (Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now))
        let stunde = Calendar.current.date(bySetting: .minute, value: 0, of: .now) ?? .now
        _beginn = State(initialValue: vorgabe.beginn ?? (Calendar.current.date(byAdding: .hour, value: 1, to: stunde) ?? .now))
    }

    var body: some View {
        Form {
            Section {
                TextField("Bezeichnung", text: $neu.bezeichnung, prompt: Text("Was ist zu tun?"))
                    .labelsHidden()
                    .focused($fokus)
                    .onSubmit(sichern)
                    .onChange(of: neu.bezeichnung) { fehler = nil }
                    .accessibilityIdentifier("eckpunkt.bezeichnung")
                if let fehler {
                    Label(fehler.meldung, systemImage: "exclamationmark.circle").font(.footnote).foregroundStyle(.red)
                }
            } header: {
                Text("Bezeichnung (Pflicht)")
            }
            Section {
                Picker("Landet als", selection: $neu.ziel) {
                    ForEach(Eckpunktziel.allCases, id: \.self) { ziel in
                        Text(ziel.bezeichnung).tag(ziel)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("eckpunkt.ziel")
            } header: {
                Text("Landet als")
            } footer: {
                Text(zielText)
            }
            Section {
                if neu.ziel == .termin {
                    // UC-17.5c1: Datum und Zeit sind Pflicht.
                    DatePicker("Beginn", selection: $beginn)
                } else {
                    Toggle("Fälligkeitsdatum", isOn: $mitFaelligkeit.animation())
                    if mitFaelligkeit {
                        DatePicker("Fällig am", selection: $faellig, displayedComponents: .date)
                    }
                }
            }
        }
        .navigationTitle("Neu aus dem Logbuch")
        .blattGestaltung()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Zurück", action: abbrechen) }
            ToolbarItem(placement: .confirmationAction) {
                Button(bestaetigen, action: sichern)
                    .accessibilityIdentifier("eckpunkt.bestaetigen")
            }
        }
        .onAppear { fokus = neu.bezeichnung.isEmpty }
    }

    private var zielText: String {
        switch neu.ziel {
        case .lokaleAufgabe: "Erscheint bei den Aufgaben des Vorhabens, nur in Zielgerade."
        case .erinnerung: "Erscheint bei den Aufgaben des Vorhabens und in der Liste des Vorhabens in Apple Erinnerungen."
        case .termin: "Erscheint bei den Terminen des Vorhabens."
        }
    }

    private func sichern() {
        var ergebnis = neu
        ergebnis.faelligkeitsdatum = neu.ziel != .termin && mitFaelligkeit ? Kalendertag(faellig) : nil
        ergebnis.beginn = neu.ziel == .termin ? beginn : nil
        if let fehlt = ergebnis.pruefen().first {
            fehler = fehlt
            fokus = true
            return
        }
        fertig(ergebnis)
    }
}

/// UC-17.5a: bestehende Aufgaben, Erinnerungen und Termine des Vorhabens zur Wahl (FA-LOG-04).
struct LogbuchVerknuepfenWahl: View {
    let vorhabenID: Vorhaben.ID
    let ausser: [UUID]
    var zurueck: () -> Void
    var wahl: (UUID) -> Void

    @Environment(Bestand.self) private var bestand

    var body: some View {
        let eckpunkte = bestand.verknuepfbare(in: vorhabenID, ausser: ausser)
        Form {
            Section {
                if eckpunkte.isEmpty {
                    Text("Nichts mehr zu verknüpfen.").foregroundStyle(.secondary)
                }
                ForEach(eckpunkte) { eckpunkt in
                    Button {
                        wahl(eckpunkt.id)
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Image(systemName: eckpunkt.symbol).foregroundStyle(.secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(eckpunkt.bezeichnung).foregroundStyle(.primary)
                                Text(eckpunkt.untertitel).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 4)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("verknuepfen.\(eckpunkt.bezeichnung)")
                }
            } header: {
                Text("Aufgaben und Termine dieses Vorhabens")
            }
        }
        .navigationTitle("Verknüpfen mit")
        .blattGestaltung()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Zurück", action: zurueck) }
        }
    }
}

/// UC-17.4: beteiligte Person wählen, mit derselben Suche wie beim Zuordnen (UC-05.2–5, FA-LOG-03): zuerst die Kontakte des
/// Vorhabens, dann die übrigen in Zielgerade und das Adressbuch; Neu-Anlegen wie in UC-05.5b (4b).
/// Ein Eintrag aus dem Adressbuch und ein neuer Kontakt werden dabei sofort dem Vorhaben zugeordnet (UC-05.6, 5b3).
struct LogbuchKontaktwahl: View {
    let vorhabenID: Vorhaben.ID
    let ausser: [Kontakt.ID]
    var zurueck: () -> Void
    var wahl: (Kontakt.ID) -> Void

    @Environment(Bestand.self) private var bestand
    @State private var stichwort = ""
    @State private var ergebnis: Kontaktsuche?
    @State private var neu: KontaktAngaben?
    @State private var vorher: Set<Kontakt.ID> = []
    @State private var meldung: String?

    var body: some View {
        if let neu {
            KontaktFormular(modus: .neu(vorhabenID), vorgabe: neu, abbrechen: { self.neu = nil }, fertig: {
                // Der neue Kontakt ist der, den das Vorhaben vorher nicht hatte.
                if let id = bestand.beteiligte(in: vorhabenID).map(\.id).first(where: { !vorher.contains($0) }) {
                    wahl(id)
                } else {
                    self.neu = nil
                }
            })
        } else {
            suche
        }
    }

    private var eingabe: String { stichwort.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var suche: some View {
        let imVorhaben = bestand.beteiligte(in: vorhabenID).filter { b in
            !ausser.contains(b.id) && (b.kontakt.istVerlinkt
                ? Kontaktregel.trifft(stichwort, firma: b.name)
                : Kontaktregel.trifft(stichwort, vorname: b.kontakt.vorname ?? "", nachname: b.kontakt.nachname ?? "", firma: b.kontakt.firma ?? ""))
        }
        return Form {
            Section {
                TextField("Suchen", text: $stichwort, prompt: Text("Name oder Firma"))
                    .labelsHidden()
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("logbuch.personSuche")
            }
            Section {
                if imVorhaben.isEmpty {
                    Text("Keine Treffer").foregroundStyle(.secondary)
                }
                ForEach(imVorhaben) { beteiligter in
                    treffer(name: beteiligter.name, untertitel: KontakteAbschnitt.untertitel(beteiligter), verlinkt: beteiligter.herkunft == .verlinkt) {
                        wahl(beteiligter.id)
                    }
                }
            } header: {
                Label("In diesem Vorhaben", systemImage: "person.2")
            }
            if let ergebnis {
                let andere = ergebnis.inZielgerade.filter { !ausser.contains($0.id) }
                if !andere.isEmpty {
                    Section {
                        ForEach(andere) { kontakt in
                            treffer(name: kontakt.name, untertitel: kontakt.istVerlinkt ? "Adressbuch" : "nur in Zielgerade", verlinkt: kontakt.istVerlinkt) {
                                wahl(kontakt.id)
                            }
                        }
                    } header: {
                        Label("In Zielgerade (andere Vorhaben)", systemImage: "person.2")
                    } footer: {
                        Text("Wird beim Sichern auch Kontakt dieses Vorhabens.")
                    }
                }
                if !ergebnis.adressbuch.isEmpty {
                    Section {
                        ForEach(ergebnis.adressbuch) { eintrag in
                            treffer(name: eintrag.anzeigename, untertitel: "im Adressbuch", verlinkt: true) {
                                do { wahl(try bestand.verlinken(eintrag, mit: vorhabenID).id) } catch { meldung = VorhabenDetail.meldung(error) }
                            }
                        }
                    } header: {
                        Label("Adressbuch", systemImage: "book.closed")
                    } footer: {
                        Text("Wird verlinkt und Kontakt dieses Vorhabens.")
                    }
                }
            }
            Section {
                Button {
                    vorher = Set(bestand.beteiligte(in: vorhabenID).map(\.id))
                    neu = KontaktSuche.vorgabe(eingabe)
                } label: {
                    Label(eingabe.isEmpty ? "Neuer Kontakt, nur in Zielgerade" : "«\(eingabe)» neu anlegen, nur in Zielgerade", systemImage: "person.badge.plus")
                }
                .accessibilityIdentifier("logbuch.personNeu")
            }
        }
        .navigationTitle("Person wählen")
        .blattGestaltung()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Zurück", action: zurueck) }
        }
        .alert("Nicht möglich", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button("OK") {}
        } message: {
            Text(meldung ?? "")
        }
        .task(id: stichwort) {
            if ergebnis != nil { try? await Task.sleep(for: .milliseconds(250)) }
            guard !Task.isCancelled else { return }
            ergebnis = await bestand.kontakteSuchen(stichwort, fuer: vorhabenID)
        }
    }

    private func treffer(name: String, untertitel: String, verlinkt: Bool, ausloesen: @escaping () -> Void) -> some View {
        Button(action: ausloesen) {
            HStack(spacing: 10) {
                KontaktAvatar(name: name, verlinkt: verlinkt, groesse: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).foregroundStyle(.primary)
                    Text(untertitel).font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("person.\(name)")
    }
}
