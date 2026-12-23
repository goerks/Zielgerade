import SwiftUI
import ZielgeradeKern

/// UC-05.5b «Neuer Kontakt» (FA-KON-03, FA-KON-08, FA-KON-14) und UC-05*h2 «Angaben ändern» eines lokalen Kontakts.
/// Vorname oder Spitzname oder Firma ist Pflicht (A-58); je eine Telefonnummer und E-Mail-Adresse (A-50).
struct KontaktFormular: View {
    enum Modus {
        /// Neu anlegen und diesem Vorhaben zuordnen.
        case neu(Vorhaben.ID)
        /// Angaben eines lokalen Kontakts ändern, für alle Vorhaben gleich (A-57).
        case bearbeiten(Kontakt.ID)
    }

    let modus: Modus
    var abbrechen: () -> Void
    var fertig: () -> Void

    @Environment(Bestand.self) private var bestand
    @State private var angaben: KontaktAngaben
    @State private var rolle = ""
    @State private var insAdressbuch: Bool
    @State private var fehler: Kontaktfehler?
    @State private var namensvetter: [Namensvetter] = []
    @State private var speichert = false
    @State private var meldung: String?
    @FocusState private var fokus: Feld?

    enum Feld { case vorname, nachname, firma, rolle, telefon, email }

    init(modus: Modus, vorgabe: KontaktAngaben = KontaktAngaben(), insAdressbuch: Bool = false,
         abbrechen: @escaping () -> Void, fertig: @escaping () -> Void) {
        self.modus = modus
        self.abbrechen = abbrechen
        self.fertig = fertig
        _angaben = State(initialValue: vorgabe)
        _insAdressbuch = State(initialValue: insAdressbuch)
    }

    private var vorhabenID: Vorhaben.ID? {
        if case let .neu(id) = modus { return id }
        return nil
    }

    var body: some View {
        Form {
            Section {
                TextField("Vorname oder Spitzname", text: $angaben.vorname)
                    .focused($fokus, equals: .vorname)
                    .accessibilityIdentifier("kontakt.vorname")
                TextField("Nachname", text: $angaben.nachname)
                    .focused($fokus, equals: .nachname)
                    .accessibilityIdentifier("kontakt.nachname")
                TextField("Firma", text: $angaben.firma)
                    .focused($fokus, equals: .firma)
                    .accessibilityIdentifier("kontakt.firma")
                if let fehler {
                    // UC-05.5b2a1
                    Label(fehler.meldung, systemImage: "exclamationmark.circle")
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("kontakt.feldhinweis")
                }
                if angaben.kontaktpersonFehlt {
                    // UC-05.5b2d1: nur ein Hinweis, Sichern bleibt möglich.
                    Label("Eine Kontaktperson wäre hilfreich, z. B. wer Ihre Anfragen bearbeitet. Sie können auch nur mit der Firma sichern.",
                          systemImage: "lightbulb")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("kontakt.kontaktpersonHinweis")
                }
            } header: {
                Text("Name")
            } footer: {
                Text("Vorname (oder Spitzname) oder Firma ist Pflicht.")
            }
            if vorhabenID != nil {
                Section("Rolle in diesem Vorhaben") {
                    TextField("Rolle", text: $rolle, prompt: Text("z. B. Architektin (freiwillig)"))
                        .labelsHidden()
                        .focused($fokus, equals: .rolle)
                        .accessibilityIdentifier("kontakt.rolle")
                }
            }
            Section("Erreichbarkeit") {
                TextField("Telefon", text: $angaben.telefon)
                    .focused($fokus, equals: .telefon)
                    #if os(iOS)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    #endif
                    .accessibilityIdentifier("kontakt.telefon")
                TextField("E-Mail", text: $angaben.email)
                    .focused($fokus, equals: .email)
                    .autocorrectionDisabled()
                    #if os(iOS)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    #endif
                    .accessibilityIdentifier("kontakt.email")
            }
            if vorhabenID != nil {
                Section {
                    // FA-KON-08: Anfangswert aus; ohne Zugriff gesperrt, mit Erklärung (UC-05.2a2).
                    Toggle("Gleich ins Adressbuch", isOn: $insAdressbuch)
                        .disabled(!bestand.adressbuchZugriff.moeglich)
                        .accessibilityIdentifier("kontakt.insAdressbuch")
                } footer: {
                    Text(schalterText)
                }
            }
            if !namensvetter.isEmpty {
                namensvetterAbschnitt
            }
        }
        .navigationTitle(vorhabenID == nil ? "Kontakt bearbeiten" : "Neuer Kontakt")
        .blattGestaltung()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Abbrechen", action: abbrechen) }
            ToolbarItem(placement: .confirmationAction) { Button("Sichern", action: sichern).disabled(speichert) }
        }
        .disabled(speichert)
        .alert("Speichern nicht möglich", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button("OK") {}
        } message: {
            Text(meldung ?? "")
        }
        // Nur ein leeres Formular bekommt gleich den Fokus; ein vorausgefülltes bleibt ohne Tastatur ganz sichtbar.
        .onAppear { if angaben == KontaktAngaben() { fokus = .vorname } }
        .onChange(of: angaben) { if fehler != nil, angaben.pruefen() == nil { fehler = nil } }
        // UC-05.5b2b: gleichnamige schon während der Eingabe zeigen (FA-KON-14, A-55).
        .task(id: "\(angaben.vorname)|\(angaben.nachname)|\(angaben.firma)") {
            guard let vorhabenID else { return }
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            namensvetter = await bestand.gleichnamige(angaben, fuer: vorhabenID)
        }
    }

    private var schalterText: String {
        guard bestand.adressbuchZugriff.moeglich else {
            return "Gesperrt: " + Adressbuchfehler.keinZugriff.meldung
        }
        guard insAdressbuch else {
            return "Der Kontakt bleibt nur in Zielgerade. Ins Adressbuch übernehmen lässt er sich später."
        }
        var text = "Der Kontakt wird im Adressbuch angelegt und mit diesem Vorhaben verlinkt."
        if let hinweis = bestand.kontohinweis { text += " " + hinweis.meldung }  // UC-05*a6, A-61
        return text
    }

    /// UC-05.5b2b1–3: bestehenden verwenden oder trotzdem neu anlegen.
    private var namensvetterAbschnitt: some View {
        Section {
            ForEach(namensvetter.indices, id: \.self) { index in
                switch namensvetter[index] {
                case let .zielgerade(kontakt, bereitsZugeordnet):
                    vetterZeile(name: kontakt.name, wo: kontakt.istVerlinkt ? "in Zielgerade, verlinkt" : "in Zielgerade",
                                verlinkt: kontakt.istVerlinkt, bereitsZugeordnet: bereitsZugeordnet) {
                        verwenden { id in try bestand.zuordnen(kontakt: kontakt.id, zu: id); return kontakt.id }
                    }
                case let .adressbuch(eintrag):
                    vetterZeile(name: eintrag.anzeigename, wo: "im Adressbuch", verlinkt: true, bereitsZugeordnet: false) {
                        verwenden { id in try bestand.verlinken(eintrag, mit: id).id }
                    }
                }
            }
        } header: {
            Text("Gibt es schon")
        } footer: {
            Text("Sie können den bestehenden Kontakt verwenden oder mit «Sichern» trotzdem einen neuen anlegen.")
        }
    }

    private func vetterZeile(name: String, wo: String, verlinkt: Bool, bereitsZugeordnet: Bool,
                             verwenden: @escaping () -> Void) -> some View {
        HStack(spacing: 10) {
            KontaktAvatar(name: name, verlinkt: verlinkt, groesse: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                Text(bereitsZugeordnet ? "\(wo) · schon in diesem Vorhaben" : wo)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            if !bereitsZugeordnet {
                Button("Verwenden", action: verwenden)
                    .buttonStyle(.borderless)
                    .accessibilityIdentifier("kontakt.verwenden.\(name)")
            }
        }
        .accessibilityIdentifier("kontakt.namensvetter")
    }

    /// Bestehenden zuordnen; eine erfasste Rolle gilt dann für ihn (UC-05.5b2b2).
    private func verwenden(_ zuordnen: (Vorhaben.ID) throws -> Kontakt.ID) {
        guard let vorhabenID else { return }
        do {
            let kontaktID = try zuordnen(vorhabenID)
            if !rolle.trimmingCharacters(in: .whitespaces).isEmpty {
                try bestand.rolleAendern(kontakt: kontaktID, in: vorhabenID, rolle: rolle)
            }
            fertig()
        } catch {
            meldung = VorhabenDetail.meldung(error)
        }
    }

    private func sichern() {
        if let fehlt = angaben.pruefen() {
            fehler = fehlt
            fokus = .vorname
            return
        }
        switch modus {
        case let .bearbeiten(id):
            do {
                try bestand.kontaktAendern(id, angaben)
                fertig()
            } catch {
                meldung = VorhabenDetail.meldung(error)
            }
        case let .neu(vorhabenID):
            speichert = true
            Task {
                defer { speichert = false }
                do {
                    // UC-05.5b3 bzw. 5b2c1; scheitert das Adressbuch, bleiben die Eingaben (5b2c2).
                    try await bestand.kontaktAnlegen(angaben, rolle: rolle, zu: vorhabenID, insAdressbuch: insAdressbuch)
                    fertig()
                } catch {
                    meldung = VorhabenDetail.meldung(error)
                }
            }
        }
    }
}
