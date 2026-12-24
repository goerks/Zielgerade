import SwiftUI
import ZielgeradeKern

/// Gerüst je Gerät (ADR-0009, NFA-BEN-05): Seitenleiste mit allen Vorhaben neben dem gewählten Vorhaben auf iPad und Mac;
/// auf dem iPhone ordnet SwiftUI daraus einen Stapel (Liste → Vorhaben) an (A-46).
struct VorhabenListe: View {
    @Environment(Bestand.self) private var bestand
    @Environment(Abgleich.self) private var abgleich
    @Environment(\.horizontalSizeClass) private var groesse
    @State private var abgleichZeigen = false
    @State private var auswahl: Vorhaben.ID?
    @State private var neuesVorhaben = false
    @State private var startAngewandt = false
    @State private var spalten: NavigationSplitViewVisibility = .all
    /// Gewählte Aufgabe im Vorhaben und ob der Inspektor offen ist (ADR-0009, Punkt 2).
    @State private var aufgabe: Aufgabe.ID?
    @State private var inspektor = false

    var body: some View {
        NavigationSplitView(columnVisibility: $spalten) {
            seitenleiste
                .navigationTitle("Vorhaben")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            neuesVorhaben = true
                        } label: {
                            Label("Neues Vorhaben", systemImage: "plus")
                        }
                        .keyboardShortcut("n", modifiers: [.command, .shift])  // A-47: ⇧⌘N
                        .accessibilityIdentifier("neuesVorhaben")
                    }
                    // UC-16: Abgleich einrichten und Stand sehen (FA-ABG-05).
                    ToolbarItem(placement: abgleichPlatz) {
                        Button {
                            abgleichZeigen = true
                        } label: {
                            AbgleichSymbol(abgleich: abgleich)
                        }
                        .accessibilityIdentifier("abgleich")
                    }
                }
                #if os(macOS)
                .navigationSplitViewColumnWidth(min: 220, ideal: 270, max: 360)
                #endif
        } detail: {
            if let auswahl, bestand.vorhaben(auswahl) != nil {
                NavigationStack {
                    VorhabenDetail(id: auswahl, auswahl: $aufgabe, inspektor: $inspektor)
                }
                .id(auswahl)
                .modifier(InspektorDarstellung(zeigen: $inspektor, art: groesse == .compact ? .keine : .spalte) {
                    Inspektor(vorhabenID: auswahl, aufgabeID: aufgabe) { inspektor = false }
                        .blattUmgebung(bestand)
                })
            } else {
                ContentUnavailableView("Kein Vorhaben gewählt", systemImage: "sidebar.left",
                                       description: Text(bestand.vorhaben.isEmpty ? "Legen Sie Ihr erstes Vorhaben an." : "Wählen Sie ein Vorhaben in der Seitenleiste."))
            }
        }
        .sheet(isPresented: $abgleichZeigen) {
            AbgleichAnsicht(abgleich: abgleich)
                .blattUmgebung(bestand)
        }
        .sheet(isPresented: $neuesVorhaben) {
            // UC-01.5: nach dem Speichern zeigt das System das Vorhaben an.
            NeuesVorhabenView { neu in auswahl = neu.id }
                .blattUmgebung(bestand)
        }
        .onAppear(perform: startansichtAnwenden)
        .onChange(of: auswahl) { aufgabe = nil }
        // Rückverweis aus Apple Erinnerungen (ADR-0008, Punkt 3): zum Vorhaben der Aufgabe.
        .onOpenURL { url in
            if let aufgabe = Rueckverweis.aufgabe(aus: url), let vorhaben = bestand.vorhaben(zuAufgabe: aufgabe) {
                auswahl = vorhaben
            }
        }
    }

    /// Vorhaben gruppiert nach Stand (A-46): laufend, geplant, abgeschlossen.
    private var gruppen: [(titel: String, vorhaben: [Vorhaben])] {
        let heute = Kalendertag.heute()
        return [("Laufend", Stand.laufend), ("Geplant", .geplant), ("Abgeschlossen", .abgeschlossen)].compactMap { titel, stand in
            let liste = bestand.vorhaben.filter { $0.stand(heute: heute) == stand }
            return liste.isEmpty ? nil : (titel, liste)
        }
    }

    @ViewBuilder private var seitenleiste: some View {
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
                Text("Ein Vorhaben hat ein Ziel und ein Ende – zum Beispiel ein Bauprojekt, eine Weiterbildung oder eine Reise.")
            } actions: {
                Button("Erstes Vorhaben anlegen") { neuesVorhaben = true }
                    .buttonStyle(.borderedProminent)
            }
        } else {
            List(selection: $auswahl) {
                ForEach(gruppen, id: \.titel) { gruppe in
                    Section(gruppe.titel) {
                        ForEach(gruppe.vorhaben) { vorhaben in
                            NavigationLink(value: vorhaben.id) {
                                VorhabenZeile(vorhaben: vorhaben, doppelt: doppelt.contains(vorhaben.id))
                            }
                            .accessibilityIdentifier("vorhaben.\(vorhaben.bezeichnung)")
                        }
                    }
                }
            }
            #if os(macOS)
            .listStyle(.sidebar)
            #endif
        }
    }

    /// UC-16.4a, A-67: nach dem Abgleich mehrfach vorkommende Bezeichnungen.
    private var doppelt: Set<Vorhaben.ID> { bestand.doppelteBezeichnungen }

    private var abgleichPlatz: ToolbarItemPlacement {
        #if os(iOS)
        .topBarLeading
        #else
        .automatic
        #endif
    }

    private func startansichtAnwenden() {
        guard !startAngewandt else { return }
        startAngewandt = true
        switch Start.ansicht {
        case "neu": neuesVorhaben = true
        case "detail", "aufgabe", "termin":
            // Für die Bildschirmfotos das Vorhaben mit den meisten Eckpunkten zeigen.
            if let beispiel = bestand.vorhaben.max(by: { $0.aufgaben.count + $0.termine.count < $1.aufgaben.count + $1.termine.count }) { auswahl = beispiel.id }
        default: break
        }
    }
}

struct VorhabenZeile: View {
    let vorhaben: Vorhaben
    /// Bezeichnung kommt nach dem Abgleich mehrfach vor (UC-16.4a, A-67).
    var doppelt = false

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
                if doppelt {
                    Chip(text: "Bezeichnung doppelt", symbol: "exclamationmark.triangle", farbe: .orange)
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
