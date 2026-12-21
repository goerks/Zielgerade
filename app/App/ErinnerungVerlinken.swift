import SwiftUI
import ZielgeradeKern

/// UC-12.1b v1.1: bestehende Erinnerungen suchen und mit dem Vorhaben verlinken (FA-AUF-11, A-34, A-35);
/// ohne Stichwort alle offenen, nach Liste gruppiert und nach Fälligkeit geordnet (A-43).
struct ErinnerungVerlinken: View {
    let vorhabenID: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.dismiss) private var dismiss
    @State private var stichwort = ""
    @State private var auchErledigte = false
    @State private var treffer: [GeleseneErinnerung] = []
    @State private var gewaehlt: Set<String> = []
    @State private var gesucht = false
    @State private var fehlermeldung: String?
    @FocusState private var fokus: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Stichwort", text: $stichwort, prompt: Text("Stichwort, z. B. Offerte"))
                        .labelsHidden()
                        .focused($fokus)
                        .accessibilityIdentifier("suche.stichwort")
                    Toggle("Auch erledigte", isOn: $auchErledigte)
                } footer: {
                    Text("Ohne Stichwort erscheinen alle Erinnerungen. Gesucht wird in Titel und Notizen aller Listen. Die Erinnerungen bleiben in ihren Listen.")
                }
                if treffer.isEmpty {
                    Section {
                        Text(gesucht ? "Keine passenden Erinnerungen." : "Erinnerungen werden gelesen …")
                            .foregroundStyle(.secondary)
                    }
                }
                ForEach(gruppen, id: \.name) { gruppe in
                  Section {
                    ForEach(gruppe.erinnerungen) { erinnerung in
                        Button {
                            if gewaehlt.contains(erinnerung.id) { gewaehlt.remove(erinnerung.id) } else { gewaehlt.insert(erinnerung.id) }
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Image(systemName: gewaehlt.contains(erinnerung.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(gewaehlt.contains(erinnerung.id) ? Color.alpenAkzent : .secondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(erinnerung.daten.titel)
                                        .foregroundStyle(.primary)
                                    HStack(spacing: 8) {
                                        Label(erinnerung.listenName, systemImage: "bell.fill")
                                        if let faellig = erinnerung.daten.faellig { Text("fällig \(faellig.anzeige)") }
                                        if erinnerung.daten.erledigt { Text("erledigt") }
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 0)
                            }
                            // Die ganze Zeile ist anklickbar, nicht nur Text und Symbol (auf dem Mac sonst kaum zu treffen).
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("treffer.\(erinnerung.daten.titel)")
                    }
                  } header: {
                    Label(gruppe.name, systemImage: "list.bullet")
                  }
                }
            }
            .navigationTitle("Erinnerung verlinken")
            .blattGestaltung()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Verlinken", action: verlinken).disabled(gewaehlt.isEmpty)
                }
            }
            .alert("Nicht möglich", isPresented: Binding(get: { fehlermeldung != nil }, set: { if !$0 { fehlermeldung = nil } })) {
                Button("OK") {}
            } message: {
                Text(fehlermeldung ?? "")
            }
        }
        .onAppear { fokus = true }
        // Kurz nach der Eingabe suchen.
        .task(id: "\(stichwort)|\(auchErledigte)") {
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await suchen()
        }
    }

    /// Nach Liste gruppiert, innerhalb nach Fälligkeit (ohne Fälligkeit zuletzt), dann Titel (A-43).
    private var gruppen: [(name: String, erinnerungen: [GeleseneErinnerung])] {
        Dictionary(grouping: treffer, by: \.listenName)
            .map { name, liste in
                (name, liste.sorted { a, b in
                    switch (a.daten.faellig, b.daten.faellig) {
                    case let (x?, y?) where x != y: return x < y
                    case (.some, .none): return true
                    case (.none, .some): return false
                    default: return a.daten.titel.localizedStandardCompare(b.daten.titel) == .orderedAscending
                    }
                })
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private func suchen() async {
        do {
            treffer = try await bestand.erinnerungenSuchen(stichwort, auchErledigte: auchErledigte)
            gewaehlt.formIntersection(treffer.map(\.id))
            gesucht = true
        } catch {
            fehlermeldung = VorhabenDetail.meldung(error)
        }
    }

    private func verlinken() {
        do {
            try bestand.verlinken(treffer.filter { gewaehlt.contains($0.id) }, zu: vorhabenID)
            dismiss()
        } catch {
            fehlermeldung = VorhabenDetail.meldung(error)
        }
    }
}
