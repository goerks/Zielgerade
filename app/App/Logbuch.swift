import SwiftUI
import ZielgeradeKern

// UC-17 v1.0 «Logbuch eines Vorhabens führen» (Q-INT-01-109: Variante A, Formular mit Feldern, ergänzt um Vorschläge).
// Abschnitt «Logbuch» im Vorhaben (A-75) mit je einer Zeile pro Eintrag; Antippen öffnet den Eintrag.

/// Was im Abschnitt «Logbuch» gerade offen ist. Gehört `VorhabenDetail`; die Blätter hängen dort am ganzen Vorhaben.
struct LogbuchZustand {
    /// UC-17.1: neuer Eintrag.
    var neu = false
    /// Geöffneter Eintrag (ansehen, ändern, Vorschläge).
    var eintrag: Logbucheintrag.ID?
}

extension Logbuchart {
    var symbol: String {
        switch self {
        case .telefonat: "phone"
        case .email: "envelope"
        case .gespraech: "person.2"
        case .notiz: "note.text"
        }
    }
}

extension Logbucheintrag {
    /// z. B. «Telefonat · Do., 7. Jan. 2027, 10:00».
    var kopfzeile: String {
        "\(art.bezeichnung) · " + zeitpunkt.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year().hour().minute().locale(Locale(identifier: "de_CH")))
    }
}

extension VerknuepfterEckpunkt {
    var symbol: String {
        switch self {
        case let .aufgabe(aufgabe, _):
            // Wie in der Aufgabenliste (FA-AUF-08): eckig = nur im Vorhaben, rund = Erinnerung.
            aufgabe.istErinnerung ? (aufgabe.stand == .erledigt ? "checkmark.circle.fill" : "circle")
                : (aufgabe.stand == .erledigt ? "checkmark.square.fill" : "square")
        case .termin: "calendar"
        }
    }

    /// «Aufgabe», «Erinnerung» oder «Termin», mit Datum und Stand.
    var untertitel: String {
        switch self {
        case let .aufgabe(aufgabe, _):
            let art = aufgabe.istErinnerung ? "Erinnerung" : "Aufgabe"
            let stand = aufgabe.stand == .erledigt ? "erledigt" : aufgabe.faelligkeitsdatum.map { "fällig \($0.anzeige)" }
            return [art, stand].compactMap { $0 }.joined(separator: " · ")
        case let .termin(termin, _):
            return "Termin · " + termin.beginn.formatted(.dateTime.day().month(.abbreviated).year().hour().minute().locale(Locale(identifier: "de_CH")))
        }
    }
}

/// Meldung zu einem Fehler aus dem Logbuch oder aus dem, was dabei mitläuft.
@MainActor
func logbuchMeldung(_ fehler: any Error) -> String {
    if let logbuch = fehler as? Logbuchfehler { return logbuch.meldung }
    return VorhabenDetail.meldung(fehler)
}

/// Der Abschnitt «Logbuch» in der Liste des Vorhabens (FA-LOG-06).
struct LogbuchAbschnitt: View {
    let vorhabenID: Vorhaben.ID
    @Binding var zustand: LogbuchZustand

    @Environment(Bestand.self) private var bestand

    var body: some View {
        Section {
            ForEach(bestand.vorhaben(vorhabenID)?.logbuchGeordnet ?? []) { eintrag in
                Button {
                    zustand.eintrag = eintrag.id
                } label: {
                    zeile(eintrag)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("logbuchzeile.\(eintrag.titel)")
                .selectionDisabled()
            }
            Button("Logbuch-Eintrag hinzufügen", systemImage: "square.and.pencil") { zustand.neu = true }
                .selectionDisabled()
        } header: {
            Text("Logbuch")
        }
    }

    private func zeile(_ eintrag: Logbucheintrag) -> some View {
        let eckpunkte = bestand.eckpunkte(zu: eintrag.id)
        let personen = eintrag.beteiligte.compactMap { bestand.kontakt($0)?.name } + eintrag.ehemaligeBeteiligte
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: eintrag.art.symbol)
                .foregroundStyle(Color.alpenAkzent)
                .frame(minWidth: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(eintrag.titel)
                    .foregroundStyle(.primary)
                Text(eintrag.kopfzeile)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let beschreibung = eintrag.beschreibung {
                    Text(beschreibung)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack(spacing: 6) {
                    if !personen.isEmpty {
                        Chip(text: personen.count == 1 ? personen[0] : "\(personen.count) Beteiligte", symbol: "person")
                    }
                    if !eckpunkte.isEmpty {
                        Chip(text: eckpunkte.count == 1 ? eckpunkte[0].bezeichnung : "\(eckpunkte.count) verknüpft", symbol: "link", farbe: .alpenViolett)
                    }
                    if !bestand.vorschlaege(zu: eintrag.id).istLeer {
                        Chip(text: "Vorschläge", symbol: "lightbulb", farbe: .alpenAkzent)
                    }
                }
                .lineLimit(1)
            }
            Spacer(minLength: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .padding(.vertical, 2)
    }
}

/// Hängt «Neuer Eintrag» und den geöffneten Eintrag an die Ansicht des Vorhabens.
struct LogbuchBlaetter: ViewModifier {
    let vorhabenID: Vorhaben.ID
    @Binding var zustand: LogbuchZustand

    @Environment(Bestand.self) private var bestand

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $zustand.neu) {
                NavigationStack {
                    LogbuchFormular(vorhabenID: vorhabenID, eintrag: nil, abbrechen: { zustand.neu = false }, fertig: { zustand.neu = false })
                }
                .blattUmgebung(bestand)
            }
            .sheet(isPresented: Binding(get: { zustand.eintrag != nil }, set: { if !$0 { zustand.eintrag = nil } })) {
                if let id = zustand.eintrag {
                    LogbuchEintragBlatt(vorhabenID: vorhabenID, eintragID: id) { zustand.eintrag = nil }
                        .blattUmgebung(bestand)
                }
            }
    }
}

/// Kleine Marke bei einer Aufgabe oder einem Termin, die zum Logbuch-Eintrag führt (UC-17*c1, FA-LOG-07).
struct LogbuchMarke: View {
    let eckpunkt: UUID
    let bezeichnung: String
    @Binding var zustand: LogbuchZustand

    @Environment(Bestand.self) private var bestand

    var body: some View {
        let erwaehnungen = bestand.logbuchEintraege(mitEckpunkt: eckpunkt)
        if let erste = erwaehnungen.first {
            Button {
                zustand.eintrag = erste.eintrag.id
            } label: {
                Chip(text: erwaehnungen.count == 1 ? "Logbuch" : "Logbuch \(erwaehnungen.count)", symbol: "book.closed", farbe: .alpenAkzent)
            }
            .buttonStyle(.borderless)
            .fixedSize()
            .accessibilityLabel("Im Logbuch: \(erste.eintrag.titel)")
            .accessibilityIdentifier("logbuchmarke.\(bezeichnung)")
        }
    }
}

// MARK: - Eintrag ansehen

/// Ein geöffneter Eintrag: ansehen, ändern (UC-17*a), löschen (*b), Vorschläge annehmen oder verwerfen (7a, 7b).
struct LogbuchEintragBlatt: View {
    let vorhabenID: Vorhaben.ID
    let eintragID: Logbucheintrag.ID
    var schliessen: () -> Void

    @Environment(Bestand.self) private var bestand
    @State private var modus = Modus.ansicht
    @State private var meldung: String?

    enum Modus: Equatable {
        case ansicht, bearbeiten
        /// UC-17.7b2: Rückfrage mit Bezeichnung, Datum und Ziel.
        case anlegen(Aufgabenvorschlag?)
    }

    var body: some View {
        NavigationStack {
            switch modus {
            case .ansicht:
                LogbuchEintragAnsicht(eintragID: eintragID, bearbeitbar: true, bearbeiten: { modus = .bearbeiten },
                                      anlegen: { modus = .anlegen($0) }, schliessen: schliessen)
                    .navigationTitle("Logbuch-Eintrag")
                    .blattGestaltung()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Fertig", action: schliessen)
                                .accessibilityIdentifier("eintrag.fertig")
                        }
                    }
            case .bearbeiten:
                LogbuchFormular(vorhabenID: vorhabenID, eintrag: bestand.logbucheintrag(eintragID), abbrechen: { modus = .ansicht }, fertig: { modus = .ansicht })
            case let .anlegen(vorschlag):
                NeuerEckpunktFormular(vorgabe: vorschlag?.eckpunkt() ?? NeuerEckpunkt(), bestaetigen: "Anlegen", abbrechen: { modus = .ansicht }) { neu in
                    Task {
                        do {
                            if let hinweis = try await bestand.anlegen(neu, aus: eintragID, vorschlag: vorschlag) { meldung = hinweis }
                        } catch {
                            meldung = logbuchMeldung(error)
                        }
                        modus = .ansicht
                    }
                }
            }
        }
        .alert("Hinweis", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button("OK") {}
        } message: {
            Text(meldung ?? "")
        }
    }
}

/// Die Angaben eines Eintrags (FA-LOG-06). Mit `bearbeitbar` samt Vorschlägen, Ändern und Löschen; sonst nur zum Lesen,
/// z. B. vom Kontakt oder von der Aufgabe aus (UC-17*c1, *d1), dann mit «Zurück» in der ersten Zeile.
struct LogbuchEintragAnsicht: View {
    let eintragID: Logbucheintrag.ID
    var bearbeitbar = false
    var bearbeiten: () -> Void = {}
    var anlegen: (Aufgabenvorschlag?) -> Void = { _ in }
    var zurueck: (() -> Void)?
    var schliessen: () -> Void = {}

    @Environment(Bestand.self) private var bestand
    @State private var loeschenFragen = false
    @State private var meldung: String?

    var body: some View {
        if let eintrag = bestand.logbucheintrag(eintragID) {
            inhalt(eintrag)
        } else {
            ContentUnavailableView("Eintrag nicht gefunden", systemImage: "book.closed")
        }
    }

    private func inhalt(_ eintrag: Logbucheintrag) -> some View {
        let eckpunkte = bestand.eckpunkte(zu: eintrag.id)
        let vorschlaege = bearbeitbar ? bestand.vorschlaege(zu: eintrag.id) : Logbuchvorschlaege()
        return Form {
            if let zurueck {
                Section {
                    Button("Zurück", systemImage: "chevron.left", action: zurueck)
                        .accessibilityIdentifier("eintrag.zurueck")
                }
            }
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Label(eintrag.kopfzeile, systemImage: eintrag.art.symbol)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(eintrag.titel)
                        .font(.title3.weight(.semibold))
                        .accessibilityIdentifier("eintrag.titel")
                    if let beschreibung = eintrag.beschreibung {
                        Text(beschreibung)
                            .accessibilityIdentifier("eintrag.beschreibung")
                    }
                }
                .padding(.vertical, 4)
            }
            if !eintrag.beteiligte.isEmpty || !eintrag.ehemaligeBeteiligte.isEmpty {
                Section("Beteiligte") {
                    ForEach(eintrag.beteiligte, id: \.self) { id in
                        if let kontakt = bestand.kontakt(id) {
                            HStack(spacing: 10) {
                                KontaktAvatar(name: kontakt.name, verlinkt: kontakt.istVerlinkt, groesse: 28)
                                Text(kontakt.name)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityIdentifier("eintrag.beteiligt.\(kontakt.name)")
                        }
                    }
                    // UC-17*f1: Der Kontakt wurde gelöscht; der Name bleibt als Text.
                    ForEach(Array(eintrag.ehemaligeBeteiligte.enumerated()), id: \.offset) { paar in
                        Text("\(paar.element) (Kontakt gelöscht)")
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("eintrag.ehemals.\(paar.element)")
                    }
                }
            }
            if !eckpunkte.isEmpty {
                Section("Verknüpft mit") {
                    ForEach(eckpunkte) { eckpunkt in
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Image(systemName: eckpunkt.symbol)
                                .foregroundStyle(.secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(eckpunkt.bezeichnung)
                                Text(eckpunkt.untertitel + (eckpunkt.entstanden ? " · hier entstanden" : " · verknüpft"))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("eintrag.eckpunkt.\(eckpunkt.bezeichnung)")
                    }
                }
            }
            if !vorschlaege.istLeer {
                Section {
                    // UC-17.7a
                    ForEach(vorschlaege.kontakte) { kontakt in
                        vorschlag(text: "«\(kontakt.name)» als beteiligt verlinken", symbol: "person", annehmen: "Verlinken", kennung: "kontakt.\(kontakt.name)") {
                            ausfuehren { if let hinweis = try bestand.beteiligen(kontakt.id, an: eintrag.id) { meldung = hinweis } }
                        } verwerfen: {
                            ausfuehren { try bestand.vorschlagVerwerfen(kontakt: kontakt.id, bei: eintrag.id) }
                        }
                    }
                    // UC-17.7b
                    ForEach(vorschlaege.aufgaben) { aufgabe in
                        vorschlag(text: "\(aufgabe.ziel.bezeichnung): «\(aufgabe.bezeichnung)»" + (aufgabe.faelligkeitsdatum.map { " · \($0.anzeige)" } ?? ""),
                                  symbol: "plus.circle", annehmen: "Anlegen …", kennung: "aufgabe.\(aufgabe.bezeichnung)") {
                            anlegen(aufgabe)
                        } verwerfen: {
                            ausfuehren { try bestand.vorschlagVerwerfen(aufgabe, bei: eintrag.id) }
                        }
                    }
                } header: {
                    Label("Vorschläge", systemImage: "lightbulb")
                } footer: {
                    Text("Aus dem Text dieses Eintrags, auf diesem Gerät erkannt. Ohne Ihre Bestätigung wird nichts verlinkt oder angelegt.")
                }
            }
            if bearbeitbar {
                Section {
                    Button("Eintrag bearbeiten", systemImage: "pencil", action: bearbeiten)
                        .accessibilityIdentifier("eintrag.bearbeiten")
                    Button("Neue Aufgabe aus diesem Eintrag", systemImage: "plus") { anlegen(nil) }
                        .accessibilityIdentifier("eintrag.neueAufgabe")
                    Button("Eintrag löschen", systemImage: "trash", role: .destructive) { loeschenFragen = true }
                        .accessibilityIdentifier("eintrag.loeschen")
                }
            }
        }
        // UC-17*b1: Rückfrage (A-76).
        .confirmationDialog("«\(eintrag.titel)» löschen?", isPresented: $loeschenFragen, titleVisibility: .visible) {
            Button("Endgültig löschen", role: .destructive) {
                do {
                    try bestand.logbuchLoeschen(eintrag.id)
                    schliessen()
                } catch {
                    meldung = logbuchMeldung(error)
                }
            }
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Aufgaben und Termine, die aus diesem Eintrag entstanden sind, bleiben im Vorhaben. Das lässt sich nicht rückgängig machen.")
        }
        .alert("Hinweis", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button("OK") {}
        } message: {
            Text(meldung ?? "")
        }
    }

    private func vorschlag(text: String, symbol: String, annehmen: String, kennung: String,
                           aktion: @escaping () -> Void, verwerfen: @escaping () -> Void) -> some View {
        HStack(spacing: 8) {
            Label(text, systemImage: symbol)
            Spacer(minLength: 4)
            Button(annehmen, action: aktion)
                .buttonStyle(.borderless)
                .fontWeight(.semibold)
                .accessibilityIdentifier("vorschlag.annehmen.\(kennung)")
            Button(action: verwerfen) {
                Label("Vorschlag verwerfen", systemImage: "xmark.circle")
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .accessibilityIdentifier("vorschlag.verwerfen.\(kennung)")
        }
    }

    private func ausfuehren(_ aktion: () throws -> Void) {
        do { try aktion() } catch { meldung = logbuchMeldung(error) }
    }
}
