import SwiftUI
import ZielgeradeKern

/// UC-05.2–5: **eine** Suche über «In Zielgerade (andere Vorhaben)» und «Adressbuch» (FA-KON-05, A-56); darunter
/// das Neu-Anlegen, nur in Zielgerade oder gleich im Adressbuch (FA-KON-03, FA-KON-08). Abbrechen ohne Rückfrage (*g).
struct KontaktSuche: View {
    let vorhabenID: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.dismiss) private var dismiss
    @State private var stichwort = ""
    @State private var ergebnis: Kontaktsuche?
    /// Gesetzt, sobald der Nutzer neu anlegen will: Das Blatt zeigt dann das Formular.
    @State private var neu: NeuerKontakt?
    @State private var meldung: String?
    @FocusState private var fokus: Bool

    struct NeuerKontakt {
        var vorgabe: KontaktAngaben
        var insAdressbuch: Bool
    }

    var body: some View {
        NavigationStack {
            if let neu {
                KontaktFormular(modus: .neu(vorhabenID), vorgabe: neu.vorgabe, insAdressbuch: neu.insAdressbuch,
                                abbrechen: { dismiss() }, fertig: { dismiss() })
            } else {
                suche
            }
        }
        // Kurz nach der Eingabe suchen; beim ersten Mal bittet der Kern um Zugriff (UC-05.2a1).
        .task(id: stichwort) {
            if ergebnis != nil { try? await Task.sleep(for: .milliseconds(250)) }
            guard !Task.isCancelled else { return }
            ergebnis = await bestand.kontakteSuchen(stichwort, fuer: vorhabenID)
        }
    }

    private var eingabe: String { stichwort.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var suche: some View {
        Form {
            Section {
                TextField("Suchen", text: $stichwort, prompt: Text("Name oder Firma"))
                    .labelsHidden()
                    .autocorrectionDisabled()
                    .focused($fokus)
                    .accessibilityIdentifier("kontakt.suche")
            } footer: {
                Text("Gesucht wird in Vorname, Nachname und Firma. Ohne Stichwort erscheinen alle.")
            }
            if let ergebnis {
                Section {
                    if ergebnis.inZielgerade.isEmpty {
                        Text("Keine Treffer").foregroundStyle(.secondary)
                    }
                    ForEach(ergebnis.inZielgerade) { kontakt in
                        treffer(name: kontakt.name, untertitel: kontakt.istVerlinkt ? "Adressbuch" : "nur in Zielgerade",
                                verlinkt: kontakt.istVerlinkt, aktion: "Hinzufügen", kennung: "treffer.zielgerade.\(kontakt.name)") {
                            ausfuehren { try bestand.zuordnen(kontakt: kontakt.id, zu: vorhabenID) }
                        }
                    }
                } header: {
                    Label("In Zielgerade (andere Vorhaben)", systemImage: "person.2")
                }
                Section {
                    if ergebnis.zugriff.moeglich && ergebnis.adressbuch.isEmpty {
                        Text("Keine Treffer").foregroundStyle(.secondary)
                    }
                    ForEach(ergebnis.adressbuch) { eintrag in
                        treffer(name: eintrag.anzeigename, untertitel: untertitel(eintrag), verlinkt: true, aktion: "Verlinken",
                                kennung: "treffer.adressbuch.\(eintrag.anzeigename)") {
                            ausfuehren { try bestand.verlinken(eintrag, mit: vorhabenID) }
                        }
                    }
                } header: {
                    Label("Adressbuch", systemImage: "book.closed")
                } footer: {
                    switch ergebnis.zugriff {
                    case .erlaubt: EmptyView()
                    // UC-05.2a3
                    case .eingeschraenkt: Text("Zielgerade sieht nur die Kontakte, die Sie freigegeben haben. Weitere lassen sich in den Einstellungen unter Datenschutz → Kontakte freigeben.")
                    // UC-05.2a2
                    case .verweigert, .nichtGefragt: Text(Adressbuchfehler.keinZugriff.meldung)
                    }
                }
            } else {
                Section {
                    Text("Kontakte werden gelesen …").foregroundStyle(.secondary)
                }
            }
            Section {
                Button {
                    neu = NeuerKontakt(vorgabe: Self.vorgabe(eingabe), insAdressbuch: false)
                } label: {
                    Label(eingabe.isEmpty ? "Neuer Kontakt, nur in Zielgerade" : "«\(eingabe)» neu anlegen, nur in Zielgerade",
                          systemImage: "person.badge.plus")
                }
                .accessibilityIdentifier("kontakt.neuLokal")
                Button {
                    neu = NeuerKontakt(vorgabe: Self.vorgabe(eingabe), insAdressbuch: true)
                } label: {
                    Label(eingabe.isEmpty ? "Neuer Kontakt im Adressbuch" : "«\(eingabe)» neu im Adressbuch anlegen",
                          systemImage: "book.closed")
                }
                .disabled(!(ergebnis?.zugriff.moeglich ?? false))
                .accessibilityIdentifier("kontakt.neuAdressbuch")
            }
        }
        .navigationTitle("Kontakt hinzufügen")
        .blattGestaltung()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { dismiss() } }
        }
        .alert("Nicht möglich", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button("OK") {}
        } message: {
            Text(meldung ?? "")
        }
        .onAppear { fokus = true }
    }

    /// Eine Trefferzeile; die ganze Zeile ist anklickbar.
    private func treffer(name: String, untertitel: String, verlinkt: Bool, aktion: String, kennung: String,
                         ausloesen: @escaping () -> Void) -> some View {
        Button(action: ausloesen) {
            HStack(spacing: 10) {
                KontaktAvatar(name: name, verlinkt: verlinkt, groesse: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).foregroundStyle(.primary)
                    Text(untertitel).font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 4)
                Text(aktion)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color.alpenAkzent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(kennung)
    }

    private func untertitel(_ eintrag: Adressbucheintrag) -> String {
        let person = [eintrag.vorname, eintrag.nachname].filter { !$0.isEmpty }.joined(separator: " ")
        return !eintrag.firma.isEmpty && !person.isEmpty ? eintrag.firma : "im Adressbuch"
    }

    private func ausfuehren(_ aktion: () throws -> Void) {
        do {
            try aktion()
            dismiss()
        } catch {
            meldung = VorhabenDetail.meldung(error)
        }
    }

    /// Die Eingabe der Suche vorausfüllen (UC-05.5b1): erstes Wort als Vorname, der Rest als Nachname.
    static func vorgabe(_ eingabe: String) -> KontaktAngaben {
        let woerter = eingabe.split(whereSeparator: \.isWhitespace).map(String.init)
        guard let erstes = woerter.first else { return KontaktAngaben() }
        return KontaktAngaben(vorname: erstes, nachname: woerter.dropFirst().joined(separator: " "))
    }
}
