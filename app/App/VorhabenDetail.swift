import SwiftUI
import ZielgeradeKern

/// Ein Vorhaben mit Aufgaben, Terminen, Kontakten und Logbuch in eigenen Abschnitten (UC-02.2, Q-INT-01-47; UC-05; UC-17).
/// Inkrement 3, Variante C (ADR-0009): Schnelles direkt in der Zeile (umbenennen, abhaken, Fälligkeit, Priorität),
/// alle Angaben im Inspektor; Entfernen mit Rückfrage bei Erinnerungen (UC-14) und «Rückgängig» (A-42).
struct VorhabenDetail: View {
    let id: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.openURL) private var openURL
    @Environment(\.undoManager) private var undoManager
    @Environment(\.horizontalSizeClass) private var groesse
    @State private var neueAufgabe = false
    @State private var neuerTermin = false
    @State private var verlinken = false
    @State private var startAngewandt = false
    @State private var umwandelnFragen: Aufgabe?
    @State private var entfernenFragen: Aufgabe?
    @State private var fehlermeldung: String?
    /// Gewählte Aufgabe; der Inspektor zeigt sie, sonst das Vorhaben.
    /// Auswahl und Inspektor gehören der Detailspalte in `VorhabenListe`, die den Inspektor ausserhalb des
    /// `NavigationStack` anhängt (sonst fehlt unter iOS die Navigationsleiste, CI-Läufe 9056793 und bbe9898).
    @Binding var auswahl: Aufgabe.ID?
    @Binding var inspektor: Bool
    /// Aufgabe, deren Bezeichnung gerade in der Zeile geändert wird (UC-13.3a).
    @State private var umbenennen: Aufgabe.ID?
    @State private var titelEntwurf = ""
    @FocusState private var titelFokus: Bool
    /// Zuletzt entfernte lokale Aufgabe, für «Rückgängig» (UC-14.2a).
    @State private var entfernt: EntfernteAufgabe?
    /// Abschnitt «Kontakte» (UC-05): offene Blätter und Rückfragen.
    @State private var kontakte = KontaktZustand()
    /// Abschnitt «Logbuch» (UC-17): neuer und geöffneter Eintrag.
    @State private var logbuch = LogbuchZustand()

    var body: some View {
        if let vorhaben = bestand.vorhaben(id) {
            liste(vorhaben)
                .navigationTitle(vorhaben.bezeichnung)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            Button("Aufgabe", systemImage: "checkmark.circle") { neueAufgabe = true }
                                .keyboardShortcut("n", modifiers: .command)  // A-47: ⌘N
                            Button("Termin", systemImage: "calendar") { neuerTermin = true }
                            // UC-12.1b über das Plus (Q-INT-01-65): bestehende Erinnerung suchen und einbinden.
                            Button("Bestehende Erinnerung …", systemImage: "magnifyingglass") { verlinken = true }
                            // UC-17.1
                            Button("Logbuch-Eintrag", systemImage: "square.and.pencil") { logbuch.neu = true }
                        } label: {
                            Label("Eckpunkt hinzufügen", systemImage: "plus")
                        }
                        .accessibilityIdentifier("eckpunkt.plus")
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            inspektor.toggle()
                        } label: {
                            Label("Informationen", systemImage: "info.circle")
                        }
                        .keyboardShortcut("i", modifiers: .command)  // A-47: ⌘I
                        .accessibilityIdentifier("inspektor")
                    }
                }
                .modifier(InspektorDarstellung(zeigen: $inspektor, art: groesse == .compact ? .blatt : .keine) {
                    Inspektor(vorhabenID: id, aufgabeID: auswahl) { inspektor = false }
                        .blattUmgebung(bestand)
                })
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
                // UC-14.1a1: nur die Verknüpfung, auch die Erinnerung, oder abbrechen (FA-AUF-14).
                .confirmationDialog(entfernenFragen.map { "«\($0.bezeichnung)» ist mit Apple Erinnerungen verknüpft" } ?? "",
                                    isPresented: Binding(get: { entfernenFragen != nil }, set: { if !$0 { entfernenFragen = nil } }),
                                    titleVisibility: .visible, presenting: entfernenFragen) { aufgabe in
                    Button("Nur Verknüpfung entfernen") { ausfuehren { try bestand.verknuepfungLoesen(aufgabe.id) } }
                    Button("Auch in Erinnerungen löschen", role: .destructive) { ausfuehren { try bestand.mitErinnerungLoeschen(aufgabe.id) } }
                    Button("Abbrechen", role: .cancel) {}
                } message: { aufgabe in
                    Text("Soll nur die Verknüpfung entfernt werden (die Erinnerung bleibt in der Liste «\(aufgabe.verknuepfung?.listenName ?? "")»), oder auch die Erinnerung in Apple Erinnerungen?")
                }
                .alert("Nicht möglich", isPresented: Binding(get: { fehlermeldung != nil }, set: { if !$0 { fehlermeldung = nil } })) {
                    Button("OK") {}
                } message: {
                    Text(fehlermeldung ?? "")
                }
                .modifier(KontaktBlaetter(vorhabenID: id, zustand: $kontakte))
                .modifier(LogbuchBlaetter(vorhabenID: id, zustand: $logbuch))
                .overlay(alignment: .bottom) { rueckgaengigHinweis }
                .task {
                    await bestand.abgleichen()
                    await bestand.kontakteAbgleichen()  // UC-05*e, *f (ADR-0011, Punkt 5)
                }
                .onAppear {
                    guard !startAngewandt else { return }
                    startAngewandt = true
                    // A-46: Der Inspektor lässt sich einblenden. Nur auf dem Mac ist er anfangs offen: Im iPad-Hochformat
                    // legt iPadOS ihn über die Vorhabenansicht und blendet diese ab (CI-Lauf 7627458); dort öffnet ihn ⓘ.
                    #if os(macOS)
                    inspektor = true
                    #endif
                    if Start.ansicht == "aufgabe" { neueAufgabe = true }
                    if Start.ansicht == "termin" { neuerTermin = true }
                }
        } else {
            ContentUnavailableView("Vorhaben nicht gefunden", systemImage: "questionmark.folder")
        }
    }

    private func liste(_ vorhaben: Vorhaben) -> some View {
        List(selection: $auswahl) {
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
                    Text(fortschritt(vorhaben))
                        .font(.caption)
                        .opacity(0.9)
                }
                .foregroundStyle(.white)
                .padding(.vertical, 6)
                .listRowBackground(Alpenglühen.verlauf)
                .selectionDisabled()
            }

            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ziel").font(.caption).foregroundStyle(.secondary)
                    if let ziel = vorhaben.ziel {
                        Text(ziel)
                    } else {
                        Label("Ziel noch offen", systemImage: "questionmark.circle")
                            .foregroundStyle(.secondary)
                    }
                }
                .selectionDisabled()
                if let beschreibung = vorhaben.beschreibung {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Beschreibung").font(.caption).foregroundStyle(.secondary)
                        Text(beschreibung)
                    }
                    .selectionDisabled()
                }
                // UC-08.2: Angaben des Vorhabens im Inspektor bearbeiten.
                Button("Vorhaben bearbeiten", systemImage: "pencil") {
                    auswahl = nil
                    inspektor = true
                }
                .keyboardShortcut("e", modifiers: .command)
                .accessibilityIdentifier("vorhaben.bearbeiten")
                .selectionDisabled()
            } header: {
                Text("Ziel und Beschreibung")
            }

            if !vorhaben.abschlusskriterien.isEmpty {
                Section("Fertig, wenn …") {
                    ForEach(vorhaben.abschlusskriterien) { kriterium in
                        Label(kriterium.beschreibung, systemImage: kriterium.erfuellt ? "checkmark.circle.fill" : "circle")
                            .selectionDisabled()
                    }
                }
            }

            Section {
                ForEach(vorhaben.aufgabenGeordnet) { aufgabe in
                    aufgabenZeile(aufgabe)
                        .tag(aufgabe.id)
                        // A-47: Wischen nach rechts = erledigt, nach links = entfernen.
                        .swipeActions(edge: .leading) {
                            Button(aufgabe.stand == .offen ? "Erledigt" : "Offen", systemImage: aufgabe.stand == .offen ? "checkmark" : "arrow.uturn.backward") {
                                ausfuehren { try bestand.erledigtUmschalten(aufgabe.id) }
                            }
                            .tint(.green)
                        }
                        .swipeActions(edge: .trailing) {
                            Button("Entfernen", systemImage: "trash", role: .destructive) { entfernenAnstossen(aufgabe) }
                        }
                        .contextMenu { aufgabenAktionen(aufgabe) }
                }
                Button("Aufgabe hinzufügen", systemImage: "plus") { neueAufgabe = true }
                    .selectionDisabled()
                Button("Erinnerung verlinken", systemImage: "link") { verlinken = true }
                    .selectionDisabled()
            } header: {
                Text("Aufgaben")
            }

            Section {
                ForEach(vorhaben.termineGeordnet) { termin in
                    HStack(spacing: 6) {
                        TerminZeile(termin: termin)
                        Spacer(minLength: 4)
                        LogbuchMarke(eckpunkt: termin.id, bezeichnung: termin.bezeichnung, zustand: $logbuch)  // UC-17*c1
                    }
                    .selectionDisabled()
                }
                Button("Termin hinzufügen", systemImage: "plus") { neuerTermin = true }
                    .selectionDisabled()
            } header: {
                Text("Termine")
            }

            // UC-05, Variante B (A-50)
            KontakteAbschnitt(vorhabenID: vorhaben.id, zustand: $kontakte)

            // UC-17, Variante A (A-75)
            LogbuchAbschnitt(vorhabenID: vorhaben.id, zustand: $logbuch)
        }
        #if os(macOS)
        // A-47: ⌫ entfernt die gewählte Aufgabe.
        .onDeleteCommand {
            if let aufgabe = gewaehlteAufgabe { entfernenAnstossen(aufgabe) }
        }
        #endif
        // A-47: Leertaste hakt ab, Eingabetaste benennt um (Mac und iPad mit Tastatur).
        .onKeyPress(.space) {
            guard umbenennen == nil, let aufgabe = gewaehlteAufgabe else { return .ignored }
            ausfuehren { try bestand.erledigtUmschalten(aufgabe.id) }
            return .handled
        }
        .onKeyPress(.return) {
            guard umbenennen == nil, let aufgabe = gewaehlteAufgabe else { return .ignored }
            umbenennenBeginnen(aufgabe)
            return .handled
        }
    }

    private var gewaehlteAufgabe: Aufgabe? {
        guard let auswahl else { return nil }
        return bestand.vorhaben(id)?.aufgaben.first { $0.id == auswahl }
    }

    private func fortschritt(_ vorhaben: Vorhaben) -> String {
        let erledigt = vorhaben.aufgaben.filter { $0.stand == .erledigt }.count
        return "\(erledigt) von \(vorhaben.aufgaben.count) Aufgaben erledigt"
    }

    /// Eine Aufgabe in der Liste, Variante C: Kästchen, Bezeichnung (in der Zeile änderbar), Menüs für Fälligkeit und Priorität.
    @ViewBuilder
    private func aufgabenZeile(_ aufgabe: Aufgabe) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            // UC-04.1: abhaken; FA-AUF-08: eckig = nur im Vorhaben, rund = Erinnerung.
            Button {
                ausfuehren { try bestand.erledigtUmschalten(aufgabe.id) }
            } label: {
                Image(systemName: AufgabeZeile.symbol(aufgabe))
                    .font(.title3)
                    .foregroundStyle(aufgabe.stand == .erledigt ? Color.alpenAkzent : .secondary)
                    .frame(minWidth: 28, minHeight: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityIdentifier(aufgabe.istErinnerung ? "art.erinnerung" : "art.lokal")
            .accessibilityLabel(aufgabe.stand == .erledigt ? "Wieder öffnen" : "Abhaken")

            VStack(alignment: .leading, spacing: 3) {
                if umbenennen == aufgabe.id {
                    TextField("Bezeichnung", text: $titelEntwurf)
                        .focused($titelFokus)
                        .onSubmit { umbenennenAbschliessen(aufgabe) }
                        .onKeyPress(.escape) {
                            umbenennen = nil
                            return .handled
                        }
                        .onChange(of: titelFokus) { _, fokus in
                            if !fokus { umbenennenAbschliessen(aufgabe) }
                        }
                        .accessibilityIdentifier("zeile.bezeichnung")
                } else {
                    HStack(spacing: 4) {
                        if let zeichen = aufgabe.prioritaet.zeichen {
                            Text(zeichen)
                                .fontWeight(.bold)
                                .foregroundStyle(Color.alpenAkzent)
                                .accessibilityLabel("Priorität \(aufgabe.prioritaet.anzeige)")
                        }
                        Text(aufgabe.bezeichnung)
                            .strikethrough(aufgabe.stand == .erledigt)
                            .foregroundStyle(aufgabe.stand == .erledigt ? .secondary : .primary)
                    }
                }
                if let beschreibung = aufgabe.beschreibung {
                    Text(beschreibung)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack(spacing: 6) {
                    faelligkeitMenue(aufgabe)
                    prioritaetMenue(aufgabe)
                    if let verknuepfung = aufgabe.verknuepfung {
                        Label(verknuepfung.listenName, systemImage: "bell.fill")
                            .labelStyle(.titleAndIcon)
                            .font(.caption)
                            .foregroundStyle(Color.alpenViolett)
                            .lineLimit(1)
                            .accessibilityIdentifier("liste.\(verknuepfung.listenName)")
                    }
                    LogbuchMarke(eckpunkt: aufgabe.id, bezeichnung: aufgabe.bezeichnung, zustand: $logbuch)  // UC-17*c1
                }
                if aufgabe.verknuepfung?.nichtGefunden == true {
                    // UC-12*b1
                    Label("In Erinnerungen nicht mehr gefunden", systemImage: "exclamationmark.triangle")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            Spacer(minLength: 4)
            Button {
                auswahl = aufgabe.id
                inspektor = true
            } label: {
                Label("Angaben zu \(aufgabe.bezeichnung)", systemImage: "info.circle")
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.borderless)
            .accessibilityIdentifier("info.\(aufgabe.bezeichnung)")
            Menu {
                aufgabenAktionen(aufgabe)
            } label: {
                Label("Aktionen für \(aufgabe.bezeichnung)", systemImage: "ellipsis.circle")
                    .labelStyle(.iconOnly)
            }
            .menuIndicator(.hidden)
            .buttonStyle(.borderless)
            .fixedSize()
            .accessibilityIdentifier("aktionen.\(aufgabe.bezeichnung)")
        }
        .padding(.vertical, 2)
    }

    /// UC-13.3a: Fälligkeit direkt in der Zeile.
    private func faelligkeitMenue(_ aufgabe: Aufgabe) -> some View {
        Menu {
            Button("Heute") { faelligkeit(aufgabe, tage: 0) }
            Button("Morgen") { faelligkeit(aufgabe, tage: 1) }
            Button("In einer Woche") { faelligkeit(aufgabe, tage: 7) }
            Button("Datum wählen …") {
                auswahl = aufgabe.id
                inspektor = true
            }
            if aufgabe.faelligkeitsdatum != nil {
                Divider()
                Button("Ohne Fälligkeitsdatum", role: .destructive) { faelligkeit(aufgabe, tage: nil) }
            }
        } label: {
            Chip(text: aufgabe.faelligkeitsdatum?.anzeige ?? "Datum", symbol: "calendar",
                 farbe: ueberfaellig(aufgabe) ? .red : .secondary)
        }
        .menuIndicator(.hidden)
        .buttonStyle(.borderless)
        .fixedSize()
        .accessibilityIdentifier("faellig.\(aufgabe.bezeichnung)")
    }

    /// UC-13.3a: Priorität direkt in der Zeile.
    private func prioritaetMenue(_ aufgabe: Aufgabe) -> some View {
        Menu {
            ForEach(Prioritaet.allCases, id: \.self) { stufe in
                Button {
                    var angaben = AufgabeAngaben(aufgabe)
                    angaben.prioritaet = stufe
                    ausfuehren { try bestand.bearbeiten(aufgabe: aufgabe.id, angaben) }
                } label: {
                    if stufe == aufgabe.prioritaet { Label(stufe.anzeige, systemImage: "checkmark") } else { Text(stufe.anzeige) }
                }
            }
        } label: {
            Chip(text: aufgabe.prioritaet == .keine ? "Priorität" : aufgabe.prioritaet.anzeige, symbol: "exclamationmark",
                 farbe: aufgabe.prioritaet == .hoch ? .alpenAkzent : .secondary)
        }
        .menuIndicator(.hidden)
        .buttonStyle(.borderless)
        .fixedSize()
        .accessibilityIdentifier("prioritaet.\(aufgabe.bezeichnung)")
    }

    private func ueberfaellig(_ aufgabe: Aufgabe) -> Bool {
        guard let faellig = aufgabe.faelligkeitsdatum, aufgabe.stand == .offen else { return false }
        return faellig < .heute()
    }

    private func faelligkeit(_ aufgabe: Aufgabe, tage: Int?) {
        var angaben = AufgabeAngaben(aufgabe)
        angaben.faelligkeitsdatum = tage.map { Kalendertag(Calendar.current.date(byAdding: .day, value: $0, to: .now) ?? .now) }
        ausfuehren { try bestand.bearbeiten(aufgabe: aufgabe.id, angaben) }
    }

    private func umbenennenBeginnen(_ aufgabe: Aufgabe) {
        titelEntwurf = aufgabe.bezeichnung
        umbenennen = aufgabe.id
        titelFokus = true
    }

    /// UC-13.3a1: Verlassen oder Eingabetaste übernimmt; eine leere Bezeichnung wird nicht übernommen (UC-13.5a).
    private func umbenennenAbschliessen(_ aufgabe: Aufgabe) {
        guard umbenennen == aufgabe.id else { return }
        umbenennen = nil
        let neu = titelEntwurf.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !neu.isEmpty, neu != aufgabe.bezeichnung else { return }
        var angaben = AufgabeAngaben(aufgabe)
        angaben.bezeichnung = neu
        ausfuehren { try bestand.bearbeiten(aufgabe: aufgabe.id, angaben) }
    }

    /// UC-14: lokale Aufgabe sofort, Erinnerung mit Rückfrage (1a1); nicht mehr gefundene ohne Rückfrage (1b).
    private func entfernenAnstossen(_ aufgabe: Aufgabe) {
        if let verknuepfung = aufgabe.verknuepfung, !verknuepfung.nichtGefunden {
            entfernenFragen = aufgabe
            return
        }
        do {
            guard let weg = try bestand.entfernen(aufgabe.id) else { return }
            if auswahl == aufgabe.id { auswahl = nil }
            entfernt = weg
            // ⌘Z auf dem Mac, Schütteln auf iPhone (A-42).
            undoManager?.registerUndo(withTarget: bestand) { ziel in
                MainActor.assumeIsolated { try? ziel.wiederherstellen(weg) }
            }
            undoManager?.setActionName("Aufgabe entfernen")
        } catch {
            fehlermeldung = Self.meldung(error)
        }
    }

    /// UC-14.2a: kurz «Rückgängig» anbieten (A-42).
    @ViewBuilder private var rueckgaengigHinweis: some View {
        if let weg = entfernt {
            HStack(spacing: 12) {
                Text("«\(weg.aufgabe.bezeichnung)» entfernt")
                    .lineLimit(1)
                Button("Rückgängig") {
                    ausfuehren { try bestand.wiederherstellen(weg) }
                    entfernt = nil
                }
                .fontWeight(.semibold)
                .accessibilityIdentifier("rueckgaengig")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: Capsule())
            .shadow(radius: 6, y: 2)
            .padding(.bottom, 16)
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .task(id: weg) {
                try? await Task.sleep(for: .seconds(6))
                if entfernt == weg { withAnimation { entfernt = nil } }
            }
        }
    }
}

extension VorhabenDetail {
    /// Aktionen einer Aufgabe (Kontextmenü, Menü in der Zeile): bearbeiten, abhaken, UC-12 umwandeln und öffnen, UC-14 entfernen.
    @ViewBuilder
    func aufgabenAktionen(_ aufgabe: Aufgabe) -> some View {
        Button("Umbenennen", systemImage: "pencil") { umbenennenBeginnen(aufgabe) }
        Button("Alle Angaben …", systemImage: "info.circle") {
            auswahl = aufgabe.id
            inspektor = true
        }
        Button(aufgabe.stand == .offen ? "Erledigt" : "Wieder öffnen", systemImage: aufgabe.stand == .offen ? "checkmark" : "arrow.uturn.backward") {
            ausfuehren { try bestand.erledigtUmschalten(aufgabe.id) }
        }
        Divider()
        if let verknuepfung = aufgabe.verknuepfung {
            if verknuepfung.nichtGefunden {
                // UC-12*b2
                Button("Als Aufgabe im Vorhaben behalten", systemImage: "checkmark.square") { ausfuehren { try bestand.alsLokaleAufgabeBehalten(aufgabe.id) } }
            } else {
                Button("In Erinnerungen öffnen", systemImage: "arrow.up.forward.app") { oeffnen(verknuepfung) }
                Button("Nur im Vorhaben führen", systemImage: "checkmark.square") { umwandelnFragen = aufgabe }
            }
        } else {
            Button("In Erinnerungen führen", systemImage: "bell") {
                Task { await ausfuehrenAsync { try await bestand.zurErinnerungMachen(aufgabe.id) } }
            }
        }
        Divider()
        Button("Entfernen", systemImage: "trash", role: .destructive) { entfernenAnstossen(aufgabe) }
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
        if let erfassung = fehler as? Erfassungsfehler { return erfassung.meldung }
        if let kontakt = fehler as? Kontaktfehler { return kontakt.meldung }
        if let adressbuch = fehler as? Adressbuchfehler { return adressbuch.meldung }
        return String(describing: fehler)
    }
}

struct AufgabeZeile: View {
    let aufgabe: Aufgabe

    /// FA-AUF-08: eckiges Kästchen = nur im Vorhaben; rundes Kästchen mit Glocke = Erinnerung (wie Apple Erinnerungen).
    static func symbol(_ aufgabe: Aufgabe) -> String {
        let erledigt = aufgabe.stand == .erledigt
        if aufgabe.istErinnerung { return erledigt ? "checkmark.circle.fill" : "circle" }
        return erledigt ? "checkmark.square.fill" : "square"
    }

    private var symbol: String { Self.symbol(aufgabe) }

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

/// ADR-0009, Punkt 2: auf iPad und Mac eine Spalte rechts (`.inspector`), auf dem iPhone ein Blatt.
/// Auf dem iPhone nicht `.inspector` verwenden: dort übernimmt er sonst die Werkzeugleiste der Vorhabenansicht (CI-Lauf 9056793).
/// Anhängen am `NavigationStack` der Detailspalte, nicht an der Ansicht darin: Innerhalb des Stapels verlor das iPad
/// Titel, Plus und ⓘ (CI-Lauf bbe9898).
/// Das Blatt hängt in `VorhabenDetail` (aussen am Stapel öffnete es sich auf dem iPhone nicht, CI-Lauf 7d0f989),
/// die Spalte in `VorhabenListe`; die jeweils andere Stelle setzt `.keine`.
struct InspektorDarstellung<Inhalt: View>: ViewModifier {
    enum Art { case spalte, blatt, keine }
    @Binding var zeigen: Bool
    let art: Art
    @ViewBuilder var inhalt: () -> Inhalt

    func body(content: Content) -> some View {
        switch art {
        case .blatt:
            content.sheet(isPresented: $zeigen) { inhalt() }
        case .spalte:
            content.inspector(isPresented: $zeigen) {
                inhalt().inspectorColumnWidth(min: 260, ideal: 320, max: 440)
            }
        case .keine:
            content
        }
    }
}
