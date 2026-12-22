import SwiftUI
import UniformTypeIdentifiers
import ZielgeradeKern

/// UC-16: Abgleich einrichten (Ordner wählen, Gerätename), Stand des Abgleichs sehen (FA-ABG-05),
/// sofort abgleichen (FA-ABG-06), Ordner wechseln oder ausschalten (FA-ABG-01).
struct AbgleichAnsicht: View {
    @Bindable var abgleich: Abgleich
    @Environment(\.dismiss) private var schliessen
    @State private var ordnerWaehlen = false
    @State private var geraetename = ""
    @State private var ordnername = Abgleichsordner.name
    @State private var fehler: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if abgleich.eingeschaltet {
                        LabeledContent("Ordner", value: ordnername ?? "–")
                        LabeledContent("Zuletzt abgeglichen") {
                            if let zuletzt = abgleich.zuletzt {
                                Text(zuletzt, style: .relative) + Text(" her")
                            } else {
                                Text(abgleich.laeuft ? "läuft …" : "noch nicht")
                            }
                        }
                        .accessibilityIdentifier("abgleich.zuletzt")
                        Button {
                            Task { await abgleich.abgleichen() }
                        } label: {
                            HStack {
                                Label("Jetzt abgleichen", systemImage: "arrow.triangle.2.circlepath")
                                if abgleich.laeuft { Spacer(); ProgressView().controlSize(.small) }
                            }
                        }
                        .disabled(abgleich.laeuft)
                        .accessibilityIdentifier("abgleich.jetzt")
                        Button("Anderen Ordner wählen …") { ordnerWaehlen = true }
                        Button("Abgleich ausschalten", role: .destructive) {
                            Abgleichsordner.vergessen()
                            abgleich.ablageSetzen(nil)
                            ordnername = nil
                        }
                    } else {
                        Text("Wählen Sie auf jedem Gerät denselben Ordner in iCloud Drive, zum Beispiel «Zielgerade». Ihre Daten bleiben in Ihrer iCloud.")
                            .foregroundStyle(.secondary)
                        Button {
                            ordnerWaehlen = true
                        } label: {
                            Label("Ordner in iCloud Drive wählen …", systemImage: "folder.badge.plus")
                        }
                        .accessibilityIdentifier("abgleich.ordnerWaehlen")
                    }
                } header: {
                    Text("Abgleich zwischen Geräten")
                } footer: {
                    Text("Zielgerade gleicht beim Öffnen, kurz nach jeder Änderung und regelmässig ab, solange die App offen ist. Auf iPhone und iPad geschieht im Hintergrund nichts.")
                }

                Section("Dieses Gerät") {
                    TextField("Name", text: $geraetename)
                        .onSubmit(umbenennen)
                        .accessibilityIdentifier("abgleich.geraetename")
                }

                if abgleich.eingeschaltet {
                    Section("Andere Geräte") {
                        if abgleich.geraete.isEmpty {
                            Text("Noch keine anderen Geräte gefunden").foregroundStyle(.secondary)
                        }
                        ForEach(abgleich.geraete) { g in
                            LabeledContent(g.geraet.name) {
                                Text(g.zuletztGeschrieben, style: .relative) + Text(" her")
                            }
                        }
                    }
                }

                if !abgleich.probleme.isEmpty || fehler != nil {
                    Section("Hinweise") {
                        if let fehler { Label(fehler, systemImage: "exclamationmark.triangle").foregroundStyle(.orange) }
                        ForEach(abgleich.probleme) { p in
                            Label(p.betrifft.isEmpty ? p.meldung : "\(beschreibung(p.betrifft)) \(p.meldung)", systemImage: "exclamationmark.triangle")
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }
            .navigationTitle("Abgleich")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") {
                        umbenennen()
                        schliessen()
                    }
                    .accessibilityIdentifier("abgleich.fertig")
                }
            }
            .blattGestaltung()
        }
        .onAppear { geraetename = abgleich.bestand.stempel.geraet.name }
        .fileImporter(isPresented: $ordnerWaehlen, allowedContentTypes: [.folder]) { ergebnis in
            switch ergebnis {
            case let .success(url):
                do {
                    abgleich.ablageSetzen(try Abgleichsordner.waehlen(url))
                    ordnername = url.lastPathComponent
                    fehler = nil
                    umbenennen()
                    Task { await abgleich.abgleichen() }  // UC-16.4: erster Abgleich
                } catch {
                    fehler = "Auf den Ordner kann nicht dauerhaft zugegriffen werden (\(error.localizedDescription))."
                }
            case let .failure(f):
                fehler = f.localizedDescription
            }
        }
    }

    private func umbenennen() {
        try? abgleich.bestand.geraetUmbenennen(geraetename)
    }

    /// «Das Gerätebuch von iPhone» statt eines Dateinamens, wo das Gerät bekannt ist.
    private func beschreibung(_ datei: String) -> String {
        if let g = abgleich.geraete.first(where: { Geraetebuch.dateiname($0.geraet.kennung) == datei }) {
            return "Die Datei von «\(g.geraet.name)»"
        }
        return "Die Datei «\(datei)»"
    }
}

/// Symbol für den Stand des Abgleichs in der Seitenleiste.
struct AbgleichSymbol: View {
    let abgleich: Abgleich

    var body: some View {
        if !abgleich.eingeschaltet {
            Label("Abgleich", systemImage: "icloud.slash")
        } else if !abgleich.probleme.isEmpty {
            Label("Abgleich mit Hinweisen", systemImage: "exclamationmark.icloud")
        } else {
            Label("Abgleich", systemImage: "arrow.triangle.2.circlepath")
        }
    }
}
