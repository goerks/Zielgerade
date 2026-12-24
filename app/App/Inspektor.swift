import SwiftUI
import ZielgeradeKern

/// Inspektor (ADR-0009, Variante C): alle Angaben der gewählten Aufgabe (UC-13) oder, ohne Auswahl, des Vorhabens (UC-08).
/// Auf iPad und Mac eine Spalte rechts, auf dem iPhone ein Blatt. Änderungen wirken sofort; Texte beim Verlassen des Feldes
/// oder mit der Eingabetaste. Eine leere oder ungültige Bezeichnung wird nicht übernommen.
struct Inspektor: View {
    let vorhabenID: Vorhaben.ID
    let aufgabeID: Aufgabe.ID?
    var schliessen: () -> Void

    @Environment(Bestand.self) private var bestand
    @Environment(\.horizontalSizeClass) private var groesse

    var body: some View {
        if groesse == .compact {
            // iPhone: Blatt mit «Fertig».
            NavigationStack {
                inhalt
                    .navigationTitle(aufgabe == nil ? "Vorhaben" : "Aufgabe")
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Fertig", action: schliessen)
                                .accessibilityIdentifier("inspektor.fertig")
                        }
                    }
                    #if os(iOS)
                    .navigationBarTitleDisplayMode(.inline)
                    #endif
            }
        } else {
            inhalt
        }
    }

    private var aufgabe: Aufgabe? {
        guard let aufgabeID else { return nil }
        return bestand.vorhaben(vorhabenID)?.aufgaben.first { $0.id == aufgabeID }
    }

    @ViewBuilder private var inhalt: some View {
        if let aufgabe {
            AufgabeInspektor(aufgabe: aufgabe)
                .id(aufgabe.id)
        } else if let vorhaben = bestand.vorhaben(vorhabenID) {
            VorhabenInspektor(vorhaben: vorhaben)
                .id(vorhaben.id)
        }
    }
}

/// Fehlermeldung beim Feld.
private struct Feldhinweis: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "exclamationmark.triangle.fill")
            .font(.footnote)
            .foregroundStyle(.red)
            .accessibilityIdentifier("feldhinweis")
    }
}

// MARK: - UC-13 Aufgabe bearbeiten

struct AufgabeInspektor: View {
    let aufgabe: Aufgabe

    @Environment(Bestand.self) private var bestand
    @Environment(\.openURL) private var openURL
    @State private var angaben: AufgabeAngaben
    @State private var mitFaelligkeit: Bool
    @State private var faellig: Date
    @State private var meldung: String?
    /// UC-17*c1: Logbuch-Eintrag, den der Nutzer von der Aufgabe aus ansieht.
    @State private var eintrag: Logbucheintrag.ID?
    @FocusState private var fokus: Feld?

    enum Feld { case bezeichnung, beschreibung }

    init(aufgabe: Aufgabe) {
        self.aufgabe = aufgabe
        _angaben = State(initialValue: AufgabeAngaben(aufgabe))
        _mitFaelligkeit = State(initialValue: aufgabe.faelligkeitsdatum != nil)
        _faellig = State(initialValue: aufgabe.faelligkeitsdatum?.datum() ?? .now)
    }

    var body: some View {
        if let eintrag {
            LogbuchEintragAnsicht(eintragID: eintrag, zurueck: { self.eintrag = nil })
                .formStyle(.grouped)
        } else {
            formular
        }
    }

    private var formular: some View {
        Form {
            Section {
                TextField("Bezeichnung", text: $angaben.bezeichnung, prompt: Text("Bezeichnung"))
                    .labelsHidden()
                    .focused($fokus, equals: .bezeichnung)
                    .onSubmit(uebernehmen)
                    .accessibilityIdentifier("inspektor.aufgabe.bezeichnung")
                if angaben.bezeichnung.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Feldhinweis(text: Erfassungsfehler.bezeichnungFehlt.meldung)  // UC-13.5a
                }
            } header: {
                Text("Bezeichnung")
            }

            Section {
                TextField("Beschreibung", text: $angaben.beschreibung, prompt: Text("Notizen"), axis: .vertical)
                    .labelsHidden()
                    .lineLimit(2...8)
                    .focused($fokus, equals: .beschreibung)
                    .accessibilityIdentifier("inspektor.aufgabe.beschreibung")
            } header: {
                Text("Beschreibung")
            }

            Section {
                Toggle("Fälligkeitsdatum", isOn: $mitFaelligkeit.animation())
                    .accessibilityIdentifier("inspektor.aufgabe.mitFaelligkeit")
                if mitFaelligkeit {
                    DatePicker("Fällig am", selection: $faellig, displayedComponents: .date)
                }
                Picker("Priorität", selection: $angaben.prioritaet) {
                    ForEach(Prioritaet.allCases, id: \.self) { stufe in
                        Text(stufe.anzeige).tag(stufe)
                    }
                }
                .accessibilityIdentifier("inspektor.aufgabe.prioritaet")
            } header: {
                Text("Fälligkeit und Priorität")
            }

            // UC-17*c1: woraus die Aufgabe entstand und wo sie verknüpft ist (FA-LOG-07).
            let erwaehnungen = bestand.logbuchEintraege(mitEckpunkt: aufgabe.id)
            if !erwaehnungen.isEmpty {
                Section {
                    ForEach(erwaehnungen) { erwaehnung in
                        Button {
                            eintrag = erwaehnung.eintrag.id
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(erwaehnung.eintrag.titel)
                                    .foregroundStyle(.primary)
                                Text(erwaehnung.eintrag.kopfzeile + (erwaehnung.entstanden ? " · hier entstanden" : " · verknüpft"))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("inspektor.logbuch.\(erwaehnung.eintrag.titel)")
                    }
                } header: {
                    Text("Im Logbuch")
                }
            }

            Section {
                if let verknuepfung = aufgabe.verknuepfung {
                    Label("Erinnerung in der Liste «\(verknuepfung.listenName)»", systemImage: "bell.fill")
                        .foregroundStyle(Color.alpenViolett)
                    // UC-13.3c: Angaben, die nur Erinnerungen kennt, dort bearbeiten.
                    Button("In Erinnerungen öffnen", systemImage: "arrow.up.forward.app") { oeffnen(verknuepfung) }
                } else {
                    Label("Aufgabe nur im Vorhaben", systemImage: "square")
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Art")
            } footer: {
                Text(aufgabe.istErinnerung
                     ? "Änderungen werden sofort in Apple Erinnerungen gespeichert. Uhrzeit, Ort und Unteraufgaben bearbeiten Sie in der Erinnerungen-App."
                     : "Umwandeln in eine Erinnerung über das Menü der Aufgabe.")
            }
        }
        .formStyle(.grouped)
        .onChange(of: fokus) { alt, _ in
            if alt != nil { uebernehmen() }  // Verlassen eines Textfelds übernimmt
        }
        .onChange(of: angaben.prioritaet) { uebernehmen() }
        .onChange(of: mitFaelligkeit) { uebernehmen() }
        .onChange(of: faellig) { uebernehmen() }
        .onDisappear(perform: uebernehmen)
        .alert("Nicht möglich", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button("OK") {}
        } message: {
            Text(meldung ?? "")
        }
    }

    private func uebernehmen() {
        var neu = angaben
        neu.faelligkeitsdatum = mitFaelligkeit ? Kalendertag(faellig) : nil
        guard !neu.bezeichnung.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard let aktuell = bestand.vorhaben.flatMap(\.aufgaben).first(where: { $0.id == aufgabe.id }), AufgabeAngaben(aktuell) != neu else { return }
        do {
            try bestand.bearbeiten(aufgabe: aufgabe.id, neu)
        } catch {
            meldung = VorhabenDetail.meldung(error)
        }
    }

    private func oeffnen(_ verknuepfung: Verknuepfung) {
        guard let direkt = ErinnerungenApp.url(fuer: verknuepfung.kennung) else { return }
        let oeffnen = openURL
        oeffnen(direkt) { @Sendable angenommen in
            guard !angenommen, let allgemein = ErinnerungenApp.allgemein else { return }
            Task { @MainActor in oeffnen(allgemein) }
        }
    }
}

// MARK: - UC-08 Vorhaben bearbeiten

struct VorhabenInspektor: View {
    let vorhaben: Vorhaben

    @Environment(Bestand.self) private var bestand
    @State private var angaben: VorhabenAngaben
    @State private var mitStart: Bool
    @State private var start: Date
    @State private var mitEnde: Bool
    @State private var ende: Date
    @State private var leitfragen = false
    @State private var meldung: String?
    @FocusState private var fokus: Feld?

    enum Feld: Hashable { case bezeichnung, ziel, beschreibung, kriterium(Int) }

    init(vorhaben: Vorhaben) {
        self.vorhaben = vorhaben
        _angaben = State(initialValue: VorhabenAngaben(vorhaben))
        _mitStart = State(initialValue: vorhaben.startdatum != nil)
        _start = State(initialValue: vorhaben.startdatum?.datum() ?? .now)
        _mitEnde = State(initialValue: vorhaben.geplantesEnde != nil)
        _ende = State(initialValue: vorhaben.geplantesEnde?.datum() ?? Calendar.current.date(byAdding: .month, value: 3, to: .now) ?? .now)
    }

    /// UC-08.5: Prüfung schon während der Eingabe (FA-VOR-18).
    private var bezeichnungsfehler: Erfassungsfehler? {
        bestand.bezeichnungPruefen(angaben.bezeichnung, fuer: vorhaben.id)
    }

    var body: some View {
        Form {
            Section {
                TextField("Bezeichnung", text: $angaben.bezeichnung, prompt: Text("Bezeichnung"))
                    .labelsHidden()
                    .focused($fokus, equals: .bezeichnung)
                    .onSubmit(uebernehmen)
                    .accessibilityIdentifier("inspektor.vorhaben.bezeichnung")
                if let bezeichnungsfehler {
                    Feldhinweis(text: bezeichnungsfehler.meldung)  // UC-08.5a, 5b
                }
            } header: {
                Text("Bezeichnung")
            }

            Section {
                TextField("Ziel", text: $angaben.ziel, prompt: Text("Was soll erreicht werden?"), axis: .vertical)
                    .labelsHidden()
                    .lineLimit(2...6)
                    .focused($fokus, equals: .ziel)
                    .accessibilityIdentifier("inspektor.vorhaben.ziel")
            } header: {
                HStack {
                    Text("Ziel")
                    Spacer()
                    Button {
                        withAnimation { leitfragen.toggle() }
                    } label: {
                        Label("Leitfragen", systemImage: leitfragen ? "info.circle.fill" : "info.circle")
                            .labelStyle(.iconOnly)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Leitfragen zum Ziel")
                }
            } footer: {
                if leitfragen {
                    // UC-08.4b, FA-VOR-03
                    VStack(alignment: .leading, spacing: 4) {
                        Text("• Was ist am Ende anders als heute?")
                        Text("• Für wen ist das Ergebnis wichtig, und warum?")
                        Text("• Was gehört ausdrücklich nicht dazu?")
                    }
                }
            }

            Section {
                TextField("Beschreibung", text: $angaben.beschreibung, prompt: Text("Hintergrund, Rahmen, Notizen"), axis: .vertical)
                    .labelsHidden()
                    .lineLimit(2...8)
                    .focused($fokus, equals: .beschreibung)
                    .accessibilityIdentifier("inspektor.vorhaben.beschreibung")
            } header: {
                Text("Beschreibung")
            }

            Section {
                Toggle("Startdatum", isOn: $mitStart.animation())
                if mitStart {
                    DatePicker("Start", selection: $start, displayedComponents: .date)
                } else {
                    // UC-08.4c (FA-VOR-16, A-31)
                    Button("Heute starten", systemImage: "play.fill") {
                        withAnimation {
                            start = .now
                            mitStart = true
                        }
                    }
                }
                Toggle("Geplantes Ende", isOn: $mitEnde.animation())
                if mitEnde {
                    DatePicker("Ende", selection: $ende, displayedComponents: .date)
                }
                Picker("Kritikalität", selection: $angaben.kritikalitaet) {
                    ForEach(Kritikalitaet.allCases, id: \.self) { stufe in
                        Text(stufe.anzeige).tag(stufe)
                    }
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Zeitraum und Kritikalität")
            }

            Section {
                ForEach(angaben.abschlusskriterien.indices, id: \.self) { index in
                    HStack {
                        TextField("Kriterium", text: $angaben.abschlusskriterien[index].beschreibung, prompt: Text("z. B. Anlage ist am Netz"))
                            .labelsHidden()
                            .focused($fokus, equals: .kriterium(index))
                        Button {
                            angaben.abschlusskriterien.remove(at: index)
                            uebernehmen()
                        } label: {
                            Label("Kriterium entfernen", systemImage: "minus.circle")
                                .labelStyle(.iconOnly)
                        }
                        .buttonStyle(.borderless)
                    }
                }
                Button("Kriterium hinzufügen", systemImage: "plus") {
                    angaben.abschlusskriterien.append(Abschlusskriterium(beschreibung: ""))
                    fokus = .kriterium(angaben.abschlusskriterien.count - 1)
                }
            } header: {
                Text("Fertig, wenn …")
            }
        }
        .formStyle(.grouped)
        .onChange(of: fokus) { alt, _ in
            if alt != nil { uebernehmen() }
        }
        .onChange(of: angaben.kritikalitaet) { uebernehmen() }
        .onChange(of: mitStart) { uebernehmen() }
        .onChange(of: start) { uebernehmen() }
        .onChange(of: mitEnde) { uebernehmen() }
        .onChange(of: ende) { uebernehmen() }
        .onDisappear(perform: uebernehmen)
        .alert("Hinweis", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button("OK") {}
        } message: {
            Text(meldung ?? "")
        }
    }

    /// UC-08.6–7: übernehmen, sofern die Bezeichnung gültig ist; sonst bleibt der gespeicherte Stand (UC-08.5a, 5b).
    private func uebernehmen() {
        guard bezeichnungsfehler == nil, let aktuell = bestand.vorhaben(vorhaben.id) else { return }
        var neu = angaben
        neu.startdatum = mitStart ? Kalendertag(start) : nil
        neu.geplantesEnde = mitEnde ? Kalendertag(ende) : nil
        // Leere Kriterien, die gerade erst hinzugefügt wurden, nicht sofort wegspeichern.
        if case .kriterium? = fokus { return }
        guard VorhabenAngaben(aktuell) != neu else { return }
        do {
            if let hinweis = try bestand.bearbeiten(vorhaben.id, neu) {
                meldung = hinweis  // UC-08.7a1
            }
        } catch {
            meldung = VorhabenDetail.meldung(error)
        }
    }
}
