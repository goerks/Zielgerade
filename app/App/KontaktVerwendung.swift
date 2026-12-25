import SwiftUI
import ZielgeradeKern

// UC-05 v1.1 *i2a (FA-KON-16, Q-INT-01-108, A-79) und UC-17*d1 (FA-LOG-07): wo ein Kontakt noch verwendet ist.

/// Abschnitt «Im Logbuch» mit den Einträgen aller Vorhaben, an denen der Kontakt beteiligt ist (UC-17*d1).
struct KontaktLogbuchAbschnitt: View {
    let kontaktID: Kontakt.ID
    var oeffnen: (Logbucheintrag.ID) -> Void

    @Environment(Bestand.self) private var bestand

    var body: some View {
        let eintraege = bestand.logbuchEintraege(mitKontakt: kontaktID)
        if !eintraege.isEmpty {
            Section {
                ForEach(eintraege) { erwaehnung in
                    Button {
                        oeffnen(erwaehnung.eintrag.id)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(erwaehnung.eintrag.titel)
                                .foregroundStyle(.primary)
                            Text("\(erwaehnung.eintrag.kopfzeile) · \(erwaehnung.bezeichnung)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("kontakt.logbuch.\(erwaehnung.eintrag.titel)")
                }
            } header: {
                Text("Im Logbuch")
            }
        }
    }
}

/// UC-17*d1: die Logbuch-Einträge eines Kontakts als eigenes Blatt (Menü des Kontakts).
struct KontaktLogbuch: View {
    let kontaktID: Kontakt.ID
    var schliessen: () -> Void

    @Environment(Bestand.self) private var bestand
    @State private var eintrag: Logbucheintrag.ID?

    var body: some View {
        NavigationStack {
            Group {
                if let eintrag {
                    LogbuchEintragAnsicht(eintragID: eintrag, zurueck: { self.eintrag = nil })
                } else {
                    Form {
                        KontaktLogbuchAbschnitt(kontaktID: kontaktID) { eintrag = $0 }
                    }
                }
            }
            .navigationTitle(bestand.kontakt(kontaktID)?.name ?? "Logbuch")
            .blattGestaltung()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig", action: schliessen)
                        .accessibilityIdentifier("kontaktlogbuch.fertig")
                }
            }
        }
    }
}

/// UC-05*i2a: Der lokale Kontakt ist noch in einem anderen Vorhaben oder im Logbuch verwendet. Das Blatt nennt, wo (i2a1),
/// und löscht erst nach der ausdrücklichen Bestätigung (i2a2); angeboten wird auch «Nur aus diesem Vorhaben entfernen» (*d).
struct KontaktNochVerwendet: View {
    let kontaktID: Kontakt.ID
    let vorhabenID: Vorhaben.ID
    var schliessen: () -> Void

    @Environment(Bestand.self) private var bestand
    @State private var bestaetigt = false
    @State private var meldung: String?

    var body: some View {
        let name = bestand.kontakt(kontaktID)?.name ?? "Kontakt"
        let verwendung = bestand.verwendung(vonKontakt: kontaktID, ausser: vorhabenID)
        NavigationStack {
            Form {
                Section {
                    Label("«\(name)» wird noch verwendet und lässt sich deshalb nicht einfach löschen.", systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                        .accessibilityIdentifier("kontakt.nochVerwendet")
                }
                Section {
                    ForEach(verwendung.vorhaben, id: \.vorhaben) { ort in
                        Label(ort.rolle.map { "Vorhaben «\(ort.bezeichnung)» (\($0))" } ?? "Vorhaben «\(ort.bezeichnung)»", systemImage: "flag")
                    }
                    ForEach(verwendung.eintraege) { ort in
                        Label("Logbuch «\(ort.eintrag.titel)» · \(ort.bezeichnung)", systemImage: "book.closed")
                    }
                } header: {
                    Text("Noch verwendet in")
                }
                Section {
                    Toggle("Trotzdem überall löschen", isOn: $bestaetigt)
                        .accessibilityIdentifier("kontakt.trotzdem")
                    Button("Überall löschen", systemImage: "trash", role: .destructive) {
                        do {
                            try bestand.kontaktLoeschen(kontaktID, aus: vorhabenID, trotzVerwendung: true)
                            schliessen()
                        } catch {
                            meldung = VorhabenDetail.meldung(error)
                        }
                    }
                    .disabled(!bestaetigt)
                    .accessibilityIdentifier("kontakt.ueberallLoeschen")
                } footer: {
                    Text("Der Kontakt wird aus allen Vorhaben entfernt. In den Logbuch-Einträgen bleibt nur sein Name als Text stehen. Das lässt sich nicht rückgängig machen.")
                }
                Section {
                    Button("Nur aus diesem Vorhaben entfernen", systemImage: "minus.circle") {
                        do {
                            try bestand.kontaktEntfernen(kontaktID, aus: vorhabenID)
                            schliessen()
                        } catch {
                            meldung = VorhabenDetail.meldung(error)
                        }
                    }
                    .accessibilityIdentifier("kontakt.nurEntfernen")
                } footer: {
                    Text("Der Kontakt bleibt bestehen, auch im Logbuch.")
                }
            }
            .navigationTitle("Kontakt löschen")
            .blattGestaltung()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen", action: schliessen) }
            }
            .alert("Nicht möglich", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
                Button("OK") {}
            } message: {
                Text(meldung ?? "")
            }
        }
    }
}
