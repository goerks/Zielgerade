import SwiftUI
import ZielgeradeKern

/// Ein Vorhaben mit Aufgaben und Terminen in eigenen Abschnitten (UC-02.2, Q-INT-01-47).
/// Die Aufgaben sind eine Liste, lokale Aufgaben und Erinnerungen unterscheidbar (FA-AUF-08, UC-12).
struct VorhabenDetail: View {
    let id: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.openURL) private var openURL
    @State private var neueAufgabe = false
    @State private var neuerTermin = false
    @State private var verlinken = false
    @State private var startAngewandt = false
    @State private var umwandelnFragen: Aufgabe?
    @State private var fehlermeldung: String?

    var body: some View {
        if let vorhaben = bestand.vorhaben(id) {
            liste(vorhaben)
                .navigationTitle(vorhaben.bezeichnung)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            Button("Aufgabe", systemImage: "checkmark.circle") { neueAufgabe = true }
                            Button("Termin", systemImage: "calendar") { neuerTermin = true }
                            // UC-12.1b über das Plus (Q-INT-01-65): bestehende Erinnerung suchen und einbinden.
                            Button("Bestehende Erinnerung …", systemImage: "magnifyingglass") { verlinken = true }
                        } label: {
                            Label("Eckpunkt hinzufügen", systemImage: "plus")
                        }
                        .accessibilityIdentifier("eckpunkt.plus")
                    }
                }
                .sheet(isPresented: $neueAufgabe) { AufgabeErfassen(vorhabenID: id).blattUmgebung(bestand) }
                .sheet(isPresented: $neuerTermin) { TerminErfassen(vorhabenID: id).blattUmgebung(bestand) }
                .sheet(isPresented: $verlinken) { ErinnerungVerlinken(vorhabenID: id).blattUmgebung(bestand) }
                // UC-12.1a1: Rückfrage, bevor die Erinnerung in Apple Erinnerungen gelöscht wird.
                .confirmationDialog("In eine Aufgabe nur im Vorhaben umwandeln?", isPresented: Binding(get: { umwandelnFragen != nil }, set: { if !$0 { umwandelnFragen = nil } }),
                                    titleVisibility: .visible, presenting: umwandelnFragen) { aufgabe in
                    Button("Umwandeln und Erinnerung löschen", role: .destructive) { ausfuehren { try bestand.zurLokalenAufgabeMachen(aufgabe.id) } }
                    Button("Abbrechen", role: .cancel) {}
                } message: { _ in
                    Text("Die Erinnerung wird in Apple Erinnerungen gelöscht. Angaben, die nur Erinnerungen kennt (z. B. Unteraufgaben, Ort, Anhänge), gehen verloren.")
                }
                .alert("Nicht möglich", isPresented: Binding(get: { fehlermeldung != nil }, set: { if !$0 { fehlermeldung = nil } })) {
                    Button("OK") {}
                } message: {
                    Text(fehlermeldung ?? "")
                }
                .task { await bestand.abgleichen() }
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
                    HStack {
                        AufgabeZeile(aufgabe: aufgabe)
                        Spacer(minLength: 8)
                        Menu {
                            aufgabenAktionen(aufgabe)
                        } label: {
                            Label("Aktionen für \(aufgabe.bezeichnung)", systemImage: "ellipsis.circle")
                                .labelStyle(.iconOnly)
                        }
                        .menuIndicator(.hidden)
                        .fixedSize()
                        .accessibilityIdentifier("aktionen.\(aufgabe.bezeichnung)")
                    }
                    .contextMenu { aufgabenAktionen(aufgabe) }
                }
                Button("Aufgabe hinzufügen", systemImage: "plus") { neueAufgabe = true }
                Button("Erinnerung verlinken", systemImage: "link") { verlinken = true }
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

extension VorhabenDetail {
    /// UC-12: Umwandeln, Öffnen und Umgang mit nicht mehr gefundenen Erinnerungen.
    @ViewBuilder
    func aufgabenAktionen(_ aufgabe: Aufgabe) -> some View {
        if let verknuepfung = aufgabe.verknuepfung {
            if verknuepfung.nichtGefunden {
                // UC-12*b2
                Button("Als Aufgabe im Vorhaben behalten", systemImage: "checkmark.square") { ausfuehren { try bestand.alsLokaleAufgabeBehalten(aufgabe.id) } }
                Button("Aus dem Vorhaben entfernen", systemImage: "trash", role: .destructive) { ausfuehren { try bestand.entfernen(aufgabe.id) } }
            } else {
                Button("In Erinnerungen öffnen", systemImage: "arrow.up.forward.app") { oeffnen(verknuepfung) }
                Button("Nur im Vorhaben führen", systemImage: "checkmark.square") { umwandelnFragen = aufgabe }
            }
        } else {
            Button("In Erinnerungen führen", systemImage: "bell") {
                Task { await ausfuehrenAsync { try await bestand.zurErinnerungMachen(aufgabe.id) } }
            }
        }
    }

    /// UC-12*d1: direkt bei der Erinnerung, sonst die Erinnerungen-App allgemein.
    func oeffnen(_ verknuepfung: Verknuepfung) {
        guard let direkt = ErinnerungenApp.url(fuer: verknuepfung.kennung) else { return }
        let oeffnen = openURL
        // @Sendable: Das System meldet das Ergebnis auf einem Hintergrund-Thread (auf dem Mac sonst Absturz, CI-Lauf fb5697a).
        oeffnen(direkt) { @Sendable angenommen in
            guard !angenommen, let allgemein = ErinnerungenApp.allgemein else { return }
            Task { @MainActor in oeffnen(allgemein) }
        }
    }

    func ausfuehren(_ aktion: () throws -> Void) {
        do { try aktion() } catch { fehlermeldung = Self.meldung(error) }
    }

    func ausfuehrenAsync(_ aktion: () async throws -> Void) async {
        do { try await aktion() } catch { fehlermeldung = Self.meldung(error) }
    }

    static func meldung(_ fehler: any Error) -> String {
        if let erinnerung = fehler as? Erinnerungsfehler { return erinnerung.meldung }
        return String(describing: fehler)
    }
}

struct AufgabeZeile: View {
    let aufgabe: Aufgabe

    /// FA-AUF-08: eckiges Kästchen = nur im Vorhaben; rundes Kästchen mit Glocke = Erinnerung (wie Apple Erinnerungen).
    private var symbol: String {
        let erledigt = aufgabe.stand == .erledigt
        if aufgabe.istErinnerung { return erledigt ? "checkmark.circle.fill" : "circle" }
        return erledigt ? "checkmark.square.fill" : "square"
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol)
                .foregroundStyle(aufgabe.stand == .erledigt ? Color.alpenAkzent : .secondary)
                .accessibilityIdentifier(aufgabe.istErinnerung ? "art.erinnerung" : "art.lokal")
                .accessibilityLabel(aufgabe.istErinnerung ? "Erinnerung" : "Aufgabe im Vorhaben")
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    if let zeichen = aufgabe.prioritaet.zeichen {
                        Text(zeichen)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.alpenAkzent)
                            .accessibilityLabel("Priorität \(aufgabe.prioritaet.anzeige)")
                    }
                    Text(aufgabe.bezeichnung)
                        .strikethrough(aufgabe.stand == .erledigt)
                }
                if let beschreibung = aufgabe.beschreibung {
                    Text(beschreibung)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack(spacing: 8) {
                    Text(aufgabe.faelligkeitsdatum.map { "fällig \($0.anzeige)" } ?? "ohne Fälligkeitsdatum")
                    if let verknuepfung = aufgabe.verknuepfung {
                        Label(verknuepfung.listenName, systemImage: "bell.fill")
                            .labelStyle(.titleAndIcon)
                            .foregroundStyle(Color.alpenViolett)
                            .accessibilityIdentifier("liste.\(verknuepfung.listenName)")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                if aufgabe.verknuepfung?.nichtGefunden == true {
                    // UC-12*b1
                    Label("In Erinnerungen nicht mehr gefunden", systemImage: "exclamationmark.triangle")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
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
