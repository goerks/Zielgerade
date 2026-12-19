import SwiftUI
import ZielgeradeKern

/// UC-01 «Vorhaben aufsetzen» v1.0: Das System fordert alle Angaben auf einmal an (UC-01.2, NFA-BEN-04).
struct NeuesVorhabenView: View {
    var gesichert: (Vorhaben) -> Void

    @Environment(Bestand.self) private var bestand
    @Environment(\.dismiss) private var dismiss

    @State private var entwurf = VorhabenEntwurf()
    @State private var mitStart = false
    @State private var start = Date.now
    @State private var mitEnde = false
    @State private var ende = Calendar.current.date(byAdding: .month, value: 3, to: .now) ?? .now
    @State private var leitfragen = false
    @State private var fehler: Erfassungsfehler?
    @State private var speicherfehler: String?
    @State private var verwerfenFragen = false
    @FocusState private var bezeichnungFokus: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Bezeichnung", text: $entwurf.bezeichnung, prompt: Text("z. B. Solaranlage auf dem Dach"))
                        .labelsHidden()
                        .focused($bezeichnungFokus)
                        .accessibilityIdentifier("vorhaben.bezeichnung")
                        .submitLabel(.done)
                        .onSubmit(sichern)
                        .onChange(of: entwurf.bezeichnung) { if fehler != nil { fehler = nil } }
                    if let fehler {
                        // UC-01.5a
                        Label(fehler.meldung, systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .accessibilityIdentifier("fehlermeldung")
                    }
                } header: {
                    Text("Bezeichnung (Pflicht)")
                }

                Section {
                    TextField("Ziel", text: $entwurf.ziel, prompt: Text("Was soll erreicht werden?"), axis: .vertical)
                        .labelsHidden()
                        .lineLimit(3...6)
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
                        // UC-01.2a, FA-VOR-03 (freiwillige Hilfe, Q-INT-01-46)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("• Was ist am Ende anders als heute?")
                            Text("• Für wen ist das Ergebnis wichtig, und warum?")
                            Text("• Was gehört ausdrücklich nicht dazu?")
                        }
                    }
                }

                Section {
                    Toggle("Startdatum", isOn: $mitStart.animation())
                    if mitStart {
                        DatePicker("Start", selection: $start, displayedComponents: .date)
                    } else {
                        // UC-01.3b (A-31)
                        Button("Heute starten", systemImage: "play.fill") {
                            withAnimation {
                                start = .now
                                mitStart = true
                            }
                        }
                    }
                    Toggle("Geplantes Ende", isOn: $mitEnde.animation())
                    if mitEnde {
                        DatePicker("Ende", selection: $ende, in: (mitStart ? start : .distantPast)..., displayedComponents: .date)
                    }
                } header: {
                    Text("Zeitraum")
                } footer: {
                    Text(mitStart ? "Das Vorhaben läuft ab dem Startdatum." : "Ohne Startdatum bleibt das Vorhaben geplant.")
                }

                Section {
                    ForEach(entwurf.abschlusskriterien.indices, id: \.self) { index in
                        TextField("Kriterium", text: $entwurf.abschlusskriterien[index], prompt: Text("z. B. Anlage ist am Netz"))
                            .labelsHidden()
                    }
                    Button("Kriterium hinzufügen", systemImage: "plus") {
                        entwurf.abschlusskriterien.append("")
                    }
                } header: {
                    Text("Fertig, wenn …")
                }

                Section {
                    Picker("Kritikalität", selection: $entwurf.kritikalitaet) {
                        ForEach(Kritikalitaet.allCases, id: \.self) { stufe in
                            Text(stufe.anzeige).tag(stufe)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                } header: {
                    Text("Kritikalität")
                }
            }
            .navigationTitle("Neues Vorhaben")
            .blattGestaltung()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen", action: abbrechen)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern", action: sichern)
                }
            }
            // UC-01.*a (A-10, Q-INT-01-42)
            .confirmationDialog("Eingaben verwerfen?", isPresented: $verwerfenFragen, titleVisibility: .visible) {
                Button("Verwerfen", role: .destructive) { dismiss() }
                Button("Weiter bearbeiten", role: .cancel) {}
            } message: {
                Text("Es entsteht kein Vorhaben.")
            }
            .alert("Speichern nicht möglich", isPresented: Binding(get: { speicherfehler != nil }, set: { if !$0 { speicherfehler = nil } })) {
                Button("OK") {}
            } message: {
                Text(speicherfehler ?? "")
            }
        }
        .interactiveDismissDisabled(vollstaendigerEntwurf.hatEingaben)
        .onAppear {
            bezeichnungFokus = true
            if Start.ansicht == "neu" {
                entwurf.bezeichnung = "Solaranlage auf dem Dach"
                leitfragen = true
            }
        }
    }

    private var vollstaendigerEntwurf: VorhabenEntwurf {
        var ergebnis = entwurf
        ergebnis.startdatum = mitStart ? Kalendertag(start) : nil
        ergebnis.geplantesEnde = mitEnde ? Kalendertag(ende) : nil
        return ergebnis
    }

    private func abbrechen() {
        if vollstaendigerEntwurf.hatEingaben {
            verwerfenFragen = true
        } else {
            dismiss()
        }
    }

    /// UC-01.4 und UC-01.5
    private func sichern() {
        do {
            let neu = try bestand.anlegen(vollstaendigerEntwurf)
            dismiss()
            gesichert(neu)
        } catch let erfassungsfehler as Erfassungsfehler {
            fehler = erfassungsfehler
            bezeichnungFokus = true
        } catch {
            speicherfehler = String(describing: error)
        }
    }
}
