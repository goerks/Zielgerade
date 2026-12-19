import SwiftUI
import ZielgeradeKern

/// Ein Vorhaben mit Aufgaben und Terminen in eigenen Abschnitten (UC-02.2, Q-INT-01-47).
struct VorhabenDetail: View {
    let id: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @State private var neueAufgabe = false
    @State private var neuerTermin = false
    @State private var startAngewandt = false

    var body: some View {
        if let vorhaben = bestand.vorhaben(id) {
            liste(vorhaben)
                .navigationTitle(vorhaben.bezeichnung)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            Button("Aufgabe", systemImage: "checkmark.circle") { neueAufgabe = true }
                            Button("Termin", systemImage: "calendar") { neuerTermin = true }
                        } label: {
                            Label("Eckpunkt hinzufügen", systemImage: "plus")
                        }
                    }
                }
                .sheet(isPresented: $neueAufgabe) { AufgabeErfassen(vorhabenID: id).blattUmgebung(bestand) }
                .sheet(isPresented: $neuerTermin) { TerminErfassen(vorhabenID: id).blattUmgebung(bestand) }
                .onAppear {
                    guard !startAngewandt else { return }
                    startAngewandt = true
                    if Start.ansicht == "aufgabe" { neueAufgabe = true }
                    if Start.ansicht == "termin" { neuerTermin = true }
                }
        } else {
            ContentUnavailableView("Vorhaben nicht gefunden", systemImage: "questionmark.folder")
        }
    }

    private func liste(_ vorhaben: Vorhaben) -> some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Text(vorhaben.stand(heute: .heute()).anzeige.capitalized)
                        Text("·")
                        Text("Kritikalität \(vorhaben.kritikalitaet.anzeige)")
                    }
                    .font(.subheadline.weight(.semibold))
                    Text(vorhaben.zeitraum ?? "Noch kein Zeitraum festgelegt")
                        .font(.subheadline)
                        .opacity(0.9)
                }
                .foregroundStyle(.white)
                .padding(.vertical, 6)
                .listRowBackground(Alpenglühen.verlauf)
            }

            Section("Ziel") {
                if let ziel = vorhaben.ziel {
                    Text(ziel)
                } else {
                    Label("Ziel noch offen", systemImage: "questionmark.circle")
                        .foregroundStyle(.secondary)
                }
            }

            if !vorhaben.abschlusskriterien.isEmpty {
                Section("Fertig, wenn …") {
                    ForEach(vorhaben.abschlusskriterien) { kriterium in
                        Label(kriterium.beschreibung, systemImage: kriterium.erfuellt ? "checkmark.circle.fill" : "circle")
                    }
                }
            }

            Section {
                ForEach(vorhaben.aufgabenGeordnet) { aufgabe in
                    AufgabeZeile(aufgabe: aufgabe)
                }
                Button("Aufgabe hinzufügen", systemImage: "plus") { neueAufgabe = true }
            } header: {
                Text("Aufgaben")
            }

            Section {
                ForEach(vorhaben.termineGeordnet) { termin in
                    TerminZeile(termin: termin)
                }
                Button("Termin hinzufügen", systemImage: "plus") { neuerTermin = true }
            } header: {
                Text("Termine")
            }
        }
    }
}

struct AufgabeZeile: View {
    let aufgabe: Aufgabe

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: aufgabe.stand == .erledigt ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(aufgabe.stand == .erledigt ? Color.alpenAkzent : .secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(aufgabe.bezeichnung)
                    .strikethrough(aufgabe.stand == .erledigt)
                Text(aufgabe.faelligkeitsdatum.map { "fällig \($0.anzeige)" } ?? "ohne Fälligkeitsdatum")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct TerminZeile: View {
    let termin: Termin

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "calendar")
                .foregroundStyle(Color.alpenViolett)
            VStack(alignment: .leading, spacing: 2) {
                Text(termin.bezeichnung)
                Text(termin.beginn.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year().hour().minute().locale(Locale(identifier: "de_CH"))))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
