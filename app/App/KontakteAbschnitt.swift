import SwiftUI
import ZielgeradeKern

// UC-05 v1.1, Variante B (Q-INT-01-91, A-50): Abschnitt «Kontakte» im Vorhaben mit je einer Zeile pro Kontakt
// (Initialen, Name, «Rolle · nur hier» bzw. «Rolle · Adressbuch», Buch-Zeichen bei verlinkten) und einem «…»-Menü.

/// Was im Abschnitt «Kontakte» gerade offen ist. Gehört `VorhabenDetail`; die Blätter und Rückfragen hängen dort
/// am ganzen Vorhaben (`KontaktBlaetter`), nicht an einer Zeile der Liste.
struct KontaktZustand {
    /// UC-05.2: die eine Suche.
    var suche = false
    /// UC-05*h, *b: Kontaktkarte.
    var karte: Kontakt.ID?
    /// UC-05*c
    var rolle: Kontakt.ID?
    /// UC-05*a1: Rückfrage vor dem Übernehmen.
    var uebernehmen: Kontakt.ID?
    /// UC-05*i2: Rückfrage vor dem Löschen.
    var loeschen: Kontakt.ID?
    /// UC-05*i2a: Der Kontakt ist noch anderswo verwendet; Löschen nur mit ausdrücklicher Bestätigung (Q-INT-01-108).
    var nochVerwendet: Kontakt.ID?
    /// UC-17*d1: Logbuch-Einträge eines Kontakts.
    var logbuch: Kontakt.ID?
    /// UC-05*j1: Hinweis, verlinkte im Adressbuch zu löschen.
    var imAdressbuchLoeschen: Kontakt.ID?
    var meldung: String?
}

/// Der Abschnitt «Kontakte» in der Liste des Vorhabens (FA-KON-01, FA-KON-09).
struct KontakteAbschnitt: View {
    let vorhabenID: Vorhaben.ID
    @Binding var zustand: KontaktZustand

    @Environment(Bestand.self) private var bestand

    var body: some View {
        Section {
            ForEach(bestand.beteiligte(in: vorhabenID)) { beteiligter in
                zeile(beteiligter)
                    .contextMenu { aktionen(beteiligter) }
                    .selectionDisabled()
            }
            Button("Kontakt hinzufügen", systemImage: "person.badge.plus") { zustand.suche = true }
                .selectionDisabled()
        } header: {
            Text("Kontakte")
        }
    }

    /// Antippen öffnet die Kontaktkarte (FA-KON-15); das Menü enthält die Aktionen (A-50).
    private func zeile(_ beteiligter: Beteiligter) -> some View {
        HStack(spacing: 10) {
            Button {
                zustand.karte = beteiligter.id
            } label: {
                HStack(spacing: 10) {
                    KontaktAvatar(name: beteiligter.name, verlinkt: beteiligter.herkunft == .verlinkt)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(beteiligter.name)
                            .foregroundStyle(.primary)
                        Text(Self.untertitel(beteiligter))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if beteiligter.nichtImAdressbuch {
                            // UC-05*e1
                            Label("nicht mehr im Adressbuch", systemImage: "exclamationmark.triangle")
                                .font(.caption)
                                .foregroundStyle(.orange)
                                .accessibilityIdentifier("kontakt.nichtImAdressbuch")
                        }
                    }
                    Spacer(minLength: 4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("kontaktzeile.\(beteiligter.name)")

            if beteiligter.herkunft == .verlinkt {
                Image(systemName: "book.closed.fill")
                    .foregroundStyle(Color.alpenViolett)
                    .accessibilityLabel("Verlinkt mit dem Adressbuch")
                    .accessibilityIdentifier("herkunft.verlinkt")
            } else {
                // Ohne Zeichen = nur in Zielgerade (A-50); für Bedienungshilfen und UI-Tests dennoch benannt.
                Color.clear
                    .frame(width: 1, height: 1)
                    .accessibilityElement()
                    .accessibilityLabel("Nur in Zielgerade")
                    .accessibilityIdentifier("herkunft.lokal")
            }
            Menu {
                aktionen(beteiligter)
            } label: {
                Label("Aktionen für \(beteiligter.name)", systemImage: "ellipsis.circle")
                    .labelStyle(.iconOnly)
            }
            .menuIndicator(.hidden)
            .buttonStyle(.borderless)
            .fixedSize()
            .accessibilityIdentifier("kontaktaktionen.\(beteiligter.name)")
        }
        .padding(.vertical, 2)
    }

    /// «Architektin · Adressbuch», «nur hier» ohne Rolle.
    static func untertitel(_ beteiligter: Beteiligter) -> String {
        let herkunft = beteiligter.herkunft == .verlinkt ? "Adressbuch" : "nur hier"
        return [beteiligter.rolle, herkunft].compactMap { $0 }.joined(separator: " · ")
    }

    /// Aktionen je Kontakt (A-50, A-60): Übernehmen bzw. Öffnen, Rolle, Entfernen, Löschen bzw. Hinweis.
    @ViewBuilder
    private func aktionen(_ beteiligter: Beteiligter) -> some View {
        let id = beteiligter.id
        if beteiligter.herkunft == .lokal {
            Button("Ins Adressbuch übernehmen", systemImage: "book.closed") {
                // UC-05*a5: ohne Zugriff gesperrt, mit Erklärung.
                if bestand.adressbuchZugriff == .verweigert {
                    zustand.meldung = Adressbuchfehler.keinZugriff.meldung
                } else {
                    zustand.uebernehmen = id
                }
            }
        } else if !beteiligter.nichtImAdressbuch {
            Button("Im Adressbuch öffnen", systemImage: "book") { imAdressbuchOeffnen(beteiligter) }
        }
        Button("Rolle ändern", systemImage: "pencil") { zustand.rolle = id }
        if !bestand.logbuchEintraege(mitKontakt: id).isEmpty {
            // UC-17*d1 (auch für verlinkte, deren Karte auf iPhone und iPad die Systemansicht ist)
            Button("Logbuch-Einträge", systemImage: "book.closed") { zustand.logbuch = id }
        }
        Button("Aus Vorhaben entfernen", systemImage: "minus.circle") {
            // UC-05*d1: ohne Rückfrage (A-52).
            do { try bestand.kontaktEntfernen(id, aus: vorhabenID) } catch { zustand.meldung = VorhabenDetail.meldung(error) }
        }
        Divider()
        if beteiligter.herkunft == .lokal {
            Button("Kontakt löschen", systemImage: "trash", role: .destructive) {
                // UC-05*i2a: noch anderswo verwendet → eigene Rückfrage mit ausdrücklicher Bestätigung (FA-KON-16, A-79).
                if bestand.verwendung(vonKontakt: id, ausser: vorhabenID).istVerwendet {
                    zustand.nochVerwendet = id
                } else {
                    zustand.loeschen = id
                }
            }
        } else {
            Button("Im Adressbuch löschen", systemImage: "info.circle") { zustand.imAdressbuchLoeschen = id }
        }
    }

    /// UC-05*b: auf iPhone und iPad die Kontaktkarte (Systemansicht); auf dem Mac die App Kontakte (ADR-0011, Punkt 6).
    private func imAdressbuchOeffnen(_ beteiligter: Beteiligter) {
        #if os(macOS)
        if bestand.adressbuch is ContactsAdressbuch, let kennung = beteiligter.kontakt.adressbuchKennung {
            KontakteApp.oeffnen(kennung)
            return
        }
        #endif
        zustand.karte = beteiligter.id
    }
}

/// Runder Avatar mit Initialen; verlinkte im Farbverlauf, lokale grau.
struct KontaktAvatar: View {
    let name: String
    var verlinkt: Bool
    var groesse: CGFloat = 34

    var body: some View {
        Text(Self.initialen(name))
            .font(.system(size: groesse * 0.4, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: groesse, height: groesse)
            .background(verlinkt ? AnyShapeStyle(Alpenglühen.verlauf) : AnyShapeStyle(Color.gray), in: Circle())
            .accessibilityHidden(true)
    }

    static func initialen(_ name: String) -> String {
        let zeichen = name.split(whereSeparator: \.isWhitespace).prefix(2).compactMap(\.first).map { String($0).uppercased() }
        return zeichen.isEmpty ? "?" : zeichen.joined()
    }
}

// MARK: - Blätter und Rückfragen

/// Hängt Suche, Kontaktkarte, «Rolle ändern» und die Rückfragen an die Ansicht des Vorhabens.
struct KontaktBlaetter: ViewModifier {
    let vorhabenID: Vorhaben.ID
    @Binding var zustand: KontaktZustand

    @Environment(Bestand.self) private var bestand

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $zustand.suche) {
                KontaktSuche(vorhabenID: vorhabenID).blattUmgebung(bestand)
            }
            .sheet(isPresented: offen(\.karte)) {
                if let id = zustand.karte { karte(id).blattUmgebung(bestand) }
            }
            .sheet(isPresented: offen(\.rolle)) {
                if let id = zustand.rolle { RolleAendern(vorhabenID: vorhabenID, kontaktID: id).blattUmgebung(bestand) }
            }
            .sheet(isPresented: offen(\.nochVerwendet)) {
                if let id = zustand.nochVerwendet {
                    KontaktNochVerwendet(kontaktID: id, vorhabenID: vorhabenID) { zustand.nochVerwendet = nil }
                        .blattUmgebung(bestand)
                }
            }
            .sheet(isPresented: offen(\.logbuch)) {
                if let id = zustand.logbuch {
                    KontaktLogbuch(kontaktID: id) { zustand.logbuch = nil }
                        .blattUmgebung(bestand)
                }
            }
            // UC-05*a1, *a6: nicht umkehrbar; Konto nennen, falls nicht iCloud (A-51, A-61).
            .confirmationDialog(name(zustand.uebernehmen).map { "«\($0)» ins Adressbuch übernehmen?" } ?? "",
                                isPresented: offen(\.uebernehmen), titleVisibility: .visible, presenting: zustand.uebernehmen) { id in
                Button("Übernehmen") { uebernehmen(id) }
                Button("Abbrechen", role: .cancel) {}
            } message: { _ in
                Text(uebernehmenText)
            }
            // UC-05*i2: einfache Rückfrage, wenn der Kontakt sonst nirgends verwendet ist (A-60).
            .confirmationDialog(name(zustand.loeschen).map { "«\($0)» löschen?" } ?? "",
                                isPresented: offen(\.loeschen), titleVisibility: .visible, presenting: zustand.loeschen) { id in
                Button("Endgültig löschen", role: .destructive) {
                    do { try bestand.kontaktLoeschen(id, aus: vorhabenID) } catch { zustand.meldung = VorhabenDetail.meldung(error) }
                }
                Button("Abbrechen", role: .cancel) {}
            } message: { id in
                Text(loeschenText(id))
            }
            // UC-05*j1
            .alert("Im Adressbuch löschen", isPresented: offen(\.imAdressbuchLoeschen)) {
                Button("OK") {}
            } message: {
                Text("«\(name(zustand.imAdressbuchLoeschen) ?? "")» ist mit dem Adressbuch verlinkt und wird in der App Kontakte gelöscht. Zielgerade zeigt ihn danach als «nicht mehr im Adressbuch»; aus dem Vorhaben entfernen lässt er sich hier.")
            }
            .alert("Nicht möglich", isPresented: Binding(get: { zustand.meldung != nil }, set: { if !$0 { zustand.meldung = nil } })) {
                Button("OK") {}
            } message: {
                Text(zustand.meldung ?? "")
            }
    }

    private func offen(_ pfad: WritableKeyPath<KontaktZustand, Kontakt.ID?>) -> Binding<Bool> {
        Binding(get: { zustand[keyPath: pfad] != nil }, set: { if !$0 { zustand[keyPath: pfad] = nil } })
    }

    private func name(_ id: Kontakt.ID?) -> String? {
        id.flatMap { bestand.kontakt($0)?.name }
    }

    private var uebernehmenText: String {
        var text = "Der Kontakt wird mit seinen Angaben im Adressbuch angelegt und ist danach in allen Vorhaben verlinkt; die Rollen bleiben. Das lässt sich nicht rückgängig machen."
        if let hinweis = bestand.kontohinweis { text += "\n\n" + hinweis.meldung }
        return text
    }

    private func loeschenText(_ id: Kontakt.ID) -> String {
        // Noch anderswo verwendete Kontakte kommen nicht hierher (UC-05*i2a), also höchstens dieses Vorhaben.
        let anzahl = bestand.anzahlVorhaben(mitKontakt: id)
        let wo = anzahl == 0 ? "ist keinem Vorhaben zugeordnet" : "kommt nur in diesem Vorhaben vor und wird daraus entfernt"
        return "Der Kontakt \(wo). Das lässt sich nicht rückgängig machen."
    }

    private func uebernehmen(_ id: Kontakt.ID) {
        Task {
            do { try await bestand.insAdressbuchUebernehmen(id) } catch { zustand.meldung = VorhabenDetail.meldung(error) }
        }
    }

    /// UC-05*h: Systemansicht für verlinkte auf iPhone und iPad, sonst die eigene Karte (A-59).
    @ViewBuilder
    private func karte(_ id: Kontakt.ID) -> some View {
        #if os(iOS)
        if let kontakt = bestand.kontakt(id), kontakt.istVerlinkt, !kontakt.nichtImAdressbuch, let kennung = kontakt.adressbuchKennung,
           let system = (bestand.adressbuch as? ContactsAdressbuch)?.systemKontakt(kennung: kennung) {
            SystemKontaktKarte(kontakt: system) { zustand.karte = nil }
        } else {
            KontaktKarte(kontaktID: id, vorhabenID: vorhabenID)
        }
        #else
        KontaktKarte(kontaktID: id, vorhabenID: vorhabenID)
        #endif
    }
}

/// UC-05*c: Rolle für dieses Vorhaben ändern oder leeren (FA-KON-07).
struct RolleAendern: View {
    let vorhabenID: Vorhaben.ID
    let kontaktID: Kontakt.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.dismiss) private var dismiss
    @State private var rolle = ""
    @State private var meldung: String?
    @FocusState private var fokus: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Rolle", text: $rolle, prompt: Text("z. B. Architektin"))
                        .labelsHidden()
                        .focused($fokus)
                        .onSubmit(sichern)
                        .accessibilityIdentifier("kontakt.rolleNeu")
                } header: {
                    Text("Rolle in diesem Vorhaben")
                } footer: {
                    Text("Gilt nur für dieses Vorhaben. Leer lassen für keine Rolle.")
                }
            }
            .navigationTitle(bestand.kontakt(kontaktID)?.name ?? "Rolle ändern")
            .blattGestaltung()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Sichern", action: sichern) }
            }
            .alert("Nicht möglich", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
                Button("OK") {}
            } message: {
                Text(meldung ?? "")
            }
        }
        #if os(iOS)
        .presentationDetents([.medium, .large])
        #endif
        .onAppear {
            rolle = bestand.beteiligte(in: vorhabenID).first { $0.id == kontaktID }?.rolle ?? ""
            fokus = true
        }
    }

    private func sichern() {
        do {
            try bestand.rolleAendern(kontakt: kontaktID, in: vorhabenID, rolle: rolle)
            dismiss()
        } catch {
            meldung = VorhabenDetail.meldung(error)
        }
    }
}
