import SwiftUI
import ZielgeradeKern

/// UC-02 v1.1, Art «Aufgabe»: Bezeichnung (Pflicht); Beschreibung, Fälligkeitsdatum, Priorität (freiwillig);
/// gleich als Erinnerung in Apple Erinnerungen führen (5a, 6b).
struct AufgabeErfassen: View {
    let vorhabenID: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.dismiss) private var dismiss
    @State private var bezeichnung = ""
    @State private var beschreibung = ""
    @State private var prioritaet = Prioritaet.anfangswert
    @State private var alsErinnerung = false
    @State private var ohneZugriff = false
    @State private var speichert = false
    @State private var mitFaelligkeit = false
    @State private var faellig = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
    @State private var fehler: Erfassungsfehler?
    @State private var speicherfehler: String?
    @State private var verwerfenFragen = false
    @FocusState private var fokus: Bool

    private var entwurf: AufgabeEntwurf {
        AufgabeEntwurf(bezeichnung: bezeichnung, beschreibung: beschreibung, faelligkeitsdatum: mitFaelligkeit ? Kalendertag(faellig) : nil, prioritaet: prioritaet)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Bezeichnung", text: $bezeichnung, prompt: Text("z. B. Offerten vergleichen"))
                        .labelsHidden()
                        .focused($fokus)
                        .accessibilityIdentifier("aufgabe.bezeichnung")
                        .onSubmit(sichern)
                        .onChange(of: bezeichnung) { fehler = nil }
                    if let fehler {
                        Label(fehler.meldung, systemImage: "exclamationmark.circle").font(.footnote).foregroundStyle(.red)
                    }
                } header: {
                    Text("Bezeichnung (Pflicht)")
                }
                Section {
                    TextField("Beschreibung", text: $beschreibung, prompt: Text("Beschreibung (freiwillig)"), axis: .vertical)
                        .lineLimit(2...5)
                        .labelsHidden()
                        .accessibilityIdentifier("aufgabe.beschreibung")
                    Toggle("Fälligkeitsdatum", isOn: $mitFaelligkeit.animation())
                    if mitFaelligkeit {
                        DatePicker("Fällig am", selection: $faellig, displayedComponents: .date)
                    }
                    Picker("Priorität", selection: $prioritaet) {
                        ForEach(Prioritaet.allCases, id: \.self) { stufe in
                            Text(stufe.anzeige).tag(stufe)
                        }
                    }
                    .accessibilityIdentifier("aufgabe.prioritaet")
                } footer: {
                    Text("Freiwillig. Aufgaben ohne Datum stehen am Schluss.")
                }
                Section {
                    // UC-02.5a
                    Toggle("In Apple Erinnerungen führen", isOn: $alsErinnerung)
                        .accessibilityIdentifier("aufgabe.alsErinnerung")
                } footer: {
                    Text(alsErinnerung
                         ? "Die Aufgabe kommt in die Liste des Vorhabens in Erinnerungen und wird von dort gelesen."
                         : "Die Aufgabe liegt nur im Vorhaben.")
                }
            }
            .navigationTitle("Neue Aufgabe")
            .blattGestaltung()
            .eckpunktToolbar(abbrechen: abbrechen, sichern: sichern, verwerfen: { dismiss() }, verwerfenFragen: $verwerfenFragen, speicherfehler: $speicherfehler)
        }
        .interactiveDismissDisabled(entwurf.hatEingaben)
        .disabled(speichert)
        // UC-02.6b: ohne Zugriff anbieten, die Aufgabe nur im Vorhaben zu speichern.
        .alert("Kein Zugriff auf Erinnerungen", isPresented: $ohneZugriff) {
            Button("Nur im Vorhaben speichern") {
                alsErinnerung = false
                sichern()
            }
            Button("Weiter bearbeiten", role: .cancel) {}
        } message: {
            Text(Erinnerungsfehler.keinZugriff.meldung)
        }
        .onAppear {
            fokus = true
            if Start.ansicht == "aufgabe" { bezeichnung = "Offerten vergleichen"; mitFaelligkeit = true; prioritaet = .hoch }
        }
    }

    private func abbrechen() {
        if entwurf.hatEingaben { verwerfenFragen = true } else { dismiss() }
    }

    private func sichern() {
        if let fehlt = entwurf.pruefen().first {
            fehler = fehlt
            fokus = true
            return
        }
        guard alsErinnerung else {
            do {
                try bestand.hinzufuegen(entwurf, zu: vorhabenID)
                dismiss()
            } catch {
                speicherfehler = String(describing: error)
            }
            return
        }
        speichert = true
        Task {
            defer { speichert = false }
            do {
                try await bestand.alsErinnerungHinzufuegen(entwurf, zu: vorhabenID)
                dismiss()
            } catch Erinnerungsfehler.keinZugriff {
                ohneZugriff = true
            } catch {
                speicherfehler = VorhabenDetail.meldung(error)
            }
        }
    }
}

/// UC-02 v1.0, Art «Termin»: Bezeichnung und Beginn mit Datum und Zeit (beide Pflicht, A-13).
struct TerminErfassen: View {
    let vorhabenID: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.dismiss) private var dismiss
    @State private var bezeichnung = ""
    @State private var beginn: Date?
    @State private var fehler: [Erfassungsfehler] = []
    @State private var speicherfehler: String?
    @State private var verwerfenFragen = false
    @FocusState private var fokus: Bool

    private var entwurf: TerminEntwurf { TerminEntwurf(bezeichnung: bezeichnung, beginn: beginn) }

    private static var naechsteVolleStunde: Date {
        let kalender = Calendar.current
        let jetzt = kalender.date(bySetting: .minute, value: 0, of: .now) ?? .now
        return kalender.date(byAdding: .hour, value: 1, to: jetzt) ?? .now
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Bezeichnung", text: $bezeichnung, prompt: Text("z. B. Versammlung"))
                        .labelsHidden()
                        .focused($fokus)
                        .accessibilityIdentifier("termin.bezeichnung")
                        .onChange(of: bezeichnung) { fehler.removeAll { $0 == .bezeichnungFehlt } }
                    if fehler.contains(.bezeichnungFehlt) {
                        Label(Erfassungsfehler.bezeichnungFehlt.meldung, systemImage: "exclamationmark.circle").font(.footnote).foregroundStyle(.red)
                    }
                } header: {
                    Text("Bezeichnung (Pflicht)")
                }
                Section {
                    if let gewaehlt = beginn {
                        DatePicker("Beginn", selection: Binding(get: { gewaehlt }, set: { beginn = $0 }), displayedComponents: [.date, .hourAndMinute])
                    } else {
                        Button("Datum und Zeit wählen", systemImage: "calendar.badge.plus") {
                            beginn = Self.naechsteVolleStunde
                            fehler.removeAll { $0 == .beginnFehlt }
                        }
                    }
                    if fehler.contains(.beginnFehlt) {
                        Label(Erfassungsfehler.beginnFehlt.meldung, systemImage: "exclamationmark.circle").font(.footnote).foregroundStyle(.red)
                    }
                } header: {
                    Text("Beginn (Pflicht)")
                }
            }
            .navigationTitle("Neuer Termin")
            .blattGestaltung()
            .eckpunktToolbar(abbrechen: abbrechen, sichern: sichern, verwerfen: { dismiss() }, verwerfenFragen: $verwerfenFragen, speicherfehler: $speicherfehler)
        }
        .interactiveDismissDisabled(entwurf.hatEingaben)
        .onAppear {
            fokus = true
            if Start.ansicht == "termin" { bezeichnung = "Versammlung" }
        }
    }

    private func abbrechen() {
        if entwurf.hatEingaben { verwerfenFragen = true } else { dismiss() }
    }

    private func sichern() {
        let pruefung = entwurf.pruefen()
        guard pruefung.isEmpty else {
            fehler = pruefung
            return
        }
        do {
            try bestand.hinzufuegen(entwurf, zu: vorhabenID)
            dismiss()
        } catch {
            speicherfehler = String(describing: error)
        }
    }
}

private extension View {
    /// Abbrechen mit Rückfrage (UC-02.*a, A-10) und Sichern (UC-02.5).
    func eckpunktToolbar(abbrechen: @escaping () -> Void, sichern: @escaping () -> Void, verwerfen: @escaping () -> Void,
                         verwerfenFragen: Binding<Bool>, speicherfehler: Binding<String?>) -> some View {
        self
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen", action: abbrechen) }
                ToolbarItem(placement: .confirmationAction) { Button("Sichern", action: sichern) }
            }
            .confirmationDialog("Eingaben verwerfen?", isPresented: verwerfenFragen, titleVisibility: .visible) {
                Button("Verwerfen", role: .destructive, action: verwerfen)
                Button("Weiter bearbeiten", role: .cancel) {}
            }
            .alert("Speichern nicht möglich", isPresented: Binding(get: { speicherfehler.wrappedValue != nil }, set: { if !$0 { speicherfehler.wrappedValue = nil } })) {
                Button("OK") {}
            } message: {
                Text(speicherfehler.wrappedValue ?? "")
            }
    }
}
