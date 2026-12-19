import SwiftUI
import ZielgeradeKern

/// UC-02 v1.0, Art «Aufgabe»: Bezeichnung (Pflicht), Fälligkeitsdatum (freiwillig).
struct AufgabeErfassen: View {
    let vorhabenID: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.dismiss) private var dismiss
    @State private var bezeichnung = ""
    @State private var mitFaelligkeit = false
    @State private var faellig = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
    @State private var fehler: Erfassungsfehler?
    @State private var speicherfehler: String?
    @State private var verwerfenFragen = false
    @FocusState private var fokus: Bool

    private var entwurf: AufgabeEntwurf {
        AufgabeEntwurf(bezeichnung: bezeichnung, faelligkeitsdatum: mitFaelligkeit ? Kalendertag(faellig) : nil)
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
                    Toggle("Fälligkeitsdatum", isOn: $mitFaelligkeit.animation())
                    if mitFaelligkeit {
                        DatePicker("Fällig am", selection: $faellig, displayedComponents: .date)
                    }
                } footer: {
                    Text("Freiwillig. Aufgaben ohne Datum stehen am Schluss.")
                }
            }
            .navigationTitle("Neue Aufgabe")
            .blattGestaltung()
            .eckpunktToolbar(abbrechen: abbrechen, sichern: sichern, verwerfen: { dismiss() }, verwerfenFragen: $verwerfenFragen, speicherfehler: $speicherfehler)
        }
        .interactiveDismissDisabled(entwurf.hatEingaben)
        .onAppear {
            fokus = true
            if Start.ansicht == "aufgabe" { bezeichnung = "Offerten vergleichen"; mitFaelligkeit = true }
        }
    }

    private func abbrechen() {
        if entwurf.hatEingaben { verwerfenFragen = true } else { dismiss() }
    }

    private func sichern() {
        do {
            try bestand.hinzufuegen(entwurf, zu: vorhabenID)
            dismiss()
        } catch let erfassungsfehler as Erfassungsfehler {
            fehler = erfassungsfehler
            fokus = true
        } catch {
            speicherfehler = String(describing: error)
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
