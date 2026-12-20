import SwiftUI
import ZielgeradeKern

/// Übersicht der Vorhaben (FA-VOR-06). Sortieren und Fortschritt folgen mit UC-11 (nicht in Inkrement 1).
struct VorhabenListe: View {
    @Environment(Bestand.self) private var bestand
    @State private var pfad: [Vorhaben.ID] = []
    @State private var neuesVorhaben = false
    @State private var startAngewandt = false

    var body: some View {
        NavigationStack(path: $pfad) {
            inhalt
                .navigationTitle("Vorhaben")
                .navigationDestination(for: Vorhaben.ID.self) { id in
                    VorhabenDetail(id: id)
                }
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            neuesVorhaben = true
                        } label: {
                            Label("Neues Vorhaben", systemImage: "plus")
                        }
                        .keyboardShortcut("n", modifiers: .command)
                        .accessibilityIdentifier("neuesVorhaben")
                    }
                }
                .sheet(isPresented: $neuesVorhaben) {
                    // UC-01.5: nach dem Speichern zeigt das System das Vorhaben an.
                    NeuesVorhabenView { neu in pfad = [neu.id] }
                        .blattUmgebung(bestand)
                }
        }
        .onAppear(perform: startansichtAnwenden)
        // Rückverweis aus Apple Erinnerungen (ADR-0008, Punkt 3): zum Vorhaben der Aufgabe.
        .onOpenURL { url in
            if let aufgabe = Rueckverweis.aufgabe(aus: url), let vorhaben = bestand.vorhaben(zuAufgabe: aufgabe) {
                pfad = [vorhaben]
            }
        }
    }

    @ViewBuilder private var inhalt: some View {
        if let fehler = bestand.ladefehler {
            ContentUnavailableView {
                Label("Daten nicht lesbar", systemImage: "exclamationmark.triangle")
            } description: {
                Text("Die gespeicherten Daten konnten nicht gelesen werden und bleiben unverändert. (\(String(describing: fehler)))")
            }
        } else if bestand.vorhaben.isEmpty {
            ContentUnavailableView {
                Label("Noch keine Vorhaben", systemImage: "flag.checkered")
            } description: {
                Text("Ein Vorhaben hat ein Ziel und ein Ende – zum Beispiel ein Bauprojekt, eine Weiterbildung oder Ferien.")
            } actions: {
                Button("Erstes Vorhaben anlegen") { neuesVorhaben = true }
                    .buttonStyle(.borderedProminent)
            }
        } else {
            List(bestand.vorhaben) { vorhaben in
                NavigationLink(value: vorhaben.id) {
                    VorhabenZeile(vorhaben: vorhaben)
                }
            }
        }
    }

    private func startansichtAnwenden() {
        guard !startAngewandt else { return }
        startAngewandt = true
        switch Start.ansicht {
        case "neu": neuesVorhaben = true
        case "detail", "aufgabe", "termin":
            // Für die Bildschirmfotos das Vorhaben mit den meisten Eckpunkten zeigen.
            if let beispiel = bestand.vorhaben.max(by: { $0.aufgaben.count + $0.termine.count < $1.aufgaben.count + $1.termine.count }) { pfad = [beispiel.id] }
        default: break
        }
    }
}

struct VorhabenZeile: View {
    let vorhaben: Vorhaben

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(vorhaben.bezeichnung)
                .font(.headline)
            HStack(spacing: 6) {
                vorhaben.stand(heute: .heute()).chip
                vorhaben.kritikalitaet.chip
                if vorhaben.zielOffen {
                    Chip(text: "Ziel noch offen", farbe: .alpenAkzent)
                }
            }
            if let ziel = vorhaben.ziel {
                Text(ziel)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Text(zusammenfassung)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private var zusammenfassung: String {
        var teile: [String] = []
        if let zeitraum = vorhaben.zeitraum { teile.append(zeitraum) }
        teile.append(vorhaben.aufgaben.count == 1 ? "1 Aufgabe" : "\(vorhaben.aufgaben.count) Aufgaben")
        teile.append(vorhaben.termine.count == 1 ? "1 Termin" : "\(vorhaben.termine.count) Termine")
        return teile.joined(separator: " · ")
    }
}
