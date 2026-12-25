import SwiftUI
import ZielgeradeKern
#if os(iOS)
import Contacts
import ContactsUI
#endif

/// UC-05*h «Kontaktkarte» (FA-KON-15, A-59). Eigene, wie eine Kontaktkarte aufgebaute Ansicht: für lokale Kontakte mit
/// «Angaben bearbeiten» (gespeichert in Zielgerade, *h2), für verlinkte mit den Angaben aus dem Adressbuch (*h3).
/// Verlinkte zeigt auf iPhone und iPad die Systemansicht (`SystemKontaktKarte`); diese Karte dort nur als Rückfall.
///
/// A-59 sieht für lokale Kontakte die Systemansicht vor, falls sie ungespeicherte Kontakte sauber bearbeiten lässt,
/// sonst eine eigene Karte (Spike). Entscheid Umsetzung Inkrement 4: ohne Spike gleich der Ausweg «eigene Karte»,
/// weil die Systemansicht Änderungen ins Adressbuch schreiben will und es auf dem Mac keine gleichwertige Ansicht gibt.
struct KontaktKarte: View {
    let kontaktID: Kontakt.ID
    let vorhabenID: Vorhaben.ID

    @Environment(Bestand.self) private var bestand
    @Environment(\.dismiss) private var dismiss
    @State private var bearbeiten = false
    /// Bei verlinkten: Angaben aus dem Adressbuch, nur zur Anzeige (A-49).
    @State private var ausAdressbuch: KontaktAngaben?
    /// UC-17*d1: Logbuch-Eintrag, den der Nutzer vom Kontakt aus ansieht.
    @State private var eintrag: Logbucheintrag.ID?

    var body: some View {
        NavigationStack {
            if let eintrag {
                LogbuchEintragAnsicht(eintragID: eintrag, zurueck: { self.eintrag = nil })
                    .navigationTitle("Logbuch-Eintrag")
                    .blattGestaltung()
            } else if let kontakt = bestand.kontakt(kontaktID) {
                if bearbeiten, !kontakt.istVerlinkt {
                    KontaktFormular(modus: .bearbeiten(kontaktID), vorgabe: KontaktAngaben(kontakt),
                                    abbrechen: { bearbeiten = false }, fertig: { bearbeiten = false })
                } else {
                    karte(kontakt)
                }
            } else {
                ContentUnavailableView("Kontakt nicht gefunden", systemImage: "person.crop.circle.badge.questionmark")
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fertig") { dismiss() } } }
            }
        }
        .task { await adressbuchLesen() }
    }

    private func karte(_ kontakt: Kontakt) -> some View {
        let angaben = kontakt.istVerlinkt ? (ausAdressbuch ?? KontaktAngaben(firma: kontakt.name)) : KontaktAngaben(kontakt)
        let rolle = bestand.beteiligte(in: vorhabenID).first { $0.id == kontaktID }?.rolle
        return Form {
            Section {
                VStack(spacing: 8) {
                    KontaktAvatar(name: kontakt.name, verlinkt: kontakt.istVerlinkt, groesse: 72)
                    Text(kontakt.name)
                        .font(.title2.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("karte.name")
                    if !angaben.firma.isEmpty, angaben.firma != kontakt.name {
                        Text(angaben.firma).foregroundStyle(.secondary)
                    }
                    Chip(text: kontakt.istVerlinkt ? "Im Adressbuch" : "Nur in Zielgerade",
                         symbol: kontakt.istVerlinkt ? "book.closed.fill" : nil,
                         farbe: kontakt.istVerlinkt ? .alpenViolett : .secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
            }
            Section("In diesem Vorhaben") {
                LabeledContent("Rolle", value: rolle ?? "keine")
            }
            Section("Erreichbarkeit") {
                if angaben.telefon.isEmpty && angaben.email.isEmpty {
                    Text(kontakt.istVerlinkt && ausAdressbuch == nil ? "Angaben aus dem Adressbuch nicht lesbar." : "Keine Telefonnummer oder E-Mail erfasst.")
                        .foregroundStyle(.secondary)
                }
                if !angaben.telefon.isEmpty {
                    LabeledContent("Telefon") {
                        if let url = URL(string: "tel:\(angaben.telefon.filter { $0.isNumber || $0 == "+" })") {
                            Link(angaben.telefon, destination: url)
                        } else {
                            Text(angaben.telefon)
                        }
                    }
                }
                if !angaben.email.isEmpty {
                    LabeledContent("E-Mail") {
                        if let url = URL(string: "mailto:\(angaben.email)") {
                            Link(angaben.email, destination: url)
                        } else {
                            Text(angaben.email)
                        }
                    }
                }
            }
            KontaktLogbuchAbschnitt(kontaktID: kontaktID) { eintrag = $0 }
            Section {
                if kontakt.istVerlinkt {
                    if kontakt.nichtImAdressbuch {
                        Label("nicht mehr im Adressbuch", systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                    } else {
                        #if os(macOS)
                        if bestand.adressbuch is ContactsAdressbuch, let kennung = kontakt.adressbuchKennung {
                            Button("In Kontakte öffnen", systemImage: "book") { KontakteApp.oeffnen(kennung) }
                                .accessibilityIdentifier("karte.inKontakte")
                        }
                        #endif
                    }
                } else {
                    // UC-05*h2
                    Button("Angaben bearbeiten", systemImage: "pencil") { bearbeiten = true }
                        .accessibilityIdentifier("karte.bearbeiten")
                }
            } footer: {
                Text(kontakt.istVerlinkt
                     ? "Die Angaben stammen aus dem Adressbuch und werden dort geändert."
                     : "Die Angaben gelten in allen Vorhaben, in denen der Kontakt vorkommt.")
            }
        }
        .navigationTitle("Kontakt")
        .blattGestaltung()
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Fertig") { dismiss() }
                    .accessibilityIdentifier("karte.fertig")
            }
        }
    }

    private func adressbuchLesen() async {
        guard let kontakt = bestand.kontakt(kontaktID), kontakt.istVerlinkt, let kennung = kontakt.adressbuchKennung,
              let adressbuch = bestand.adressbuch else { return }
        if let echt = adressbuch as? ContactsAdressbuch {
            ausAdressbuch = echt.angaben(kennung: kennung)
        } else if let eintrag = try? await adressbuch.eintrag(kennung: kennung) {
            ausAdressbuch = KontaktAngaben(vorname: eintrag.vorname, nachname: eintrag.nachname, firma: eintrag.firma)
        }
    }
}

#if os(iOS)
/// UC-05*b, *h1: Kontaktansicht des Systems (`CNContactViewController`) für verlinkte Kontakte auf iPhone und iPad.
/// Bearbeiten darin ändert den Eintrag im Adressbuch selbst (Apples Ansicht, nicht Zielgerade); Zielgerade liest den neuen
/// Stand beim nächsten Abgleich (UC-05*f).
struct SystemKontaktKarte: UIViewControllerRepresentable {
    let kontakt: CNContact
    let fertig: () -> Void

    func makeCoordinator() -> Koordinator { Koordinator(fertig: fertig) }

    func makeUIViewController(context: Context) -> UINavigationController {
        let ansicht = CNContactViewController(for: kontakt)
        ansicht.allowsEditing = true
        ansicht.allowsActions = true
        ansicht.contactStore = CNContactStore()  // zum Sichern von Änderungen im Adressbuch
        ansicht.navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: context.coordinator,
                                                                   action: #selector(Koordinator.schliessen))
        return UINavigationController(rootViewController: ansicht)
    }

    func updateUIViewController(_ controller: UINavigationController, context: Context) {}

    @MainActor
    final class Koordinator: NSObject {
        let fertig: () -> Void

        init(fertig: @escaping () -> Void) {
            self.fertig = fertig
        }

        @objc func schliessen() { fertig() }
    }
}
#endif
