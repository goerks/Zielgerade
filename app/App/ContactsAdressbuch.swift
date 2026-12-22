import Contacts
import Foundation
import ZielgeradeKern
#if os(iOS)
import ContactsUI
#elseif os(macOS)
import AppKit
#endif

/// Das Adressbuch (Apple Kontakte) über das Contacts-Framework (UC-05, ADR-0011). Gleich auf iPhone, iPad und Mac.
/// Zielgerade liest Einträge und legt auf Wunsch neue im Standardkonto an; es ändert und löscht keine bestehenden.
@MainActor
final class ContactsAdressbuch: Adressbuch {
    let store = CNContactStore()

    var zugriff: Adressbuchzugriff {
        Self.zugriff(CNContactStore.authorizationStatus(for: .contacts))
    }

    /// Ab iOS 18 gibt es den eingeschränkten Zugriff auf ausgewählte Kontakte (`CNAuthorizationStatus.limited`, Rohwert 4).
    /// Die App zielt auf iOS 17 und macOS 14; deshalb über den Rohwert statt über den neuen Fall (A-53, UC-05.2a3).
    nonisolated static func zugriff(_ status: CNAuthorizationStatus) -> Adressbuchzugriff {
        switch status {
        case .authorized: return .erlaubt
        case .notDetermined: return .nichtGefragt
        case .denied, .restricted: return .verweigert
        default: return status.rawValue == 4 ? .eingeschraenkt : .verweigert
        }
    }

    func zugriffErbitten() async -> Adressbuchzugriff {
        guard zugriff == .nichtGefragt else { return zugriff }
        _ = try? await store.requestAccess(for: .contacts)
        return zugriff
    }

    // MARK: Lesen

    /// Liest alle Einträge abseits des Main Actors (ein eigener `CNContactStore`, Apple erlaubt das) und filtert nach A-56.
    func suchen(_ stichwort: String) async -> [Adressbucheintrag] {
        guard zugriff.moeglich else { return [] }
        let alle = await Task.detached(priority: .userInitiated) { ContactsAdressbuch.alleLesen() }.value
        return alle.filter { Kontaktregel.trifft(stichwort, vorname: $0.vorname, nachname: $0.nachname, firma: $0.firma) }
    }

    func eintrag(kennung: String) async throws(Adressbuchfehler) -> Adressbucheintrag? {
        guard zugriff.moeglich else { throw .keinZugriff }
        do {
            return Self.eintrag(try store.unifiedContact(withIdentifier: kennung, keysToFetch: Self.schluessel))
        } catch let fehler as CNError where fehler.code == .recordDoesNotExist {
            // Gelöscht oder (bei eingeschränktem Zugriff) nicht freigegeben; der Kern unterscheidet das (A-54).
            return nil
        } catch {
            throw .adressbuch(error.localizedDescription)
        }
    }

    /// Name, Firma, Telefon und E-Mail eines verlinkten Eintrags für die Kontaktkarte (FA-KON-15, UC-05*h3).
    /// Wird nur angezeigt, nicht gespeichert (A-49).
    func angaben(kennung: String) -> KontaktAngaben? {
        guard zugriff.moeglich else { return nil }
        let schluessel = Self.schluessel + [CNContactPhoneNumbersKey as CNKeyDescriptor, CNContactEmailAddressesKey as CNKeyDescriptor]
        guard let kontakt = try? store.unifiedContact(withIdentifier: kennung, keysToFetch: schluessel) else { return nil }
        let eintrag = Self.eintrag(kontakt)
        return KontaktAngaben(vorname: eintrag.vorname, nachname: eintrag.nachname, firma: eintrag.firma,
                              telefon: kontakt.phoneNumbers.first?.value.stringValue ?? "",
                              email: kontakt.emailAddresses.first.map { $0.value as String } ?? "")
    }

    #if os(iOS)
    /// Der Eintrag mit allen Schlüsseln, welche die Kontaktansicht des Systems braucht (UC-05*b, *h1).
    func systemKontakt(kennung: String) -> CNContact? {
        guard zugriff.moeglich else { return nil }
        return try? store.unifiedContact(withIdentifier: kennung, keysToFetch: [CNContactViewController.descriptorForRequiredKeys()])
    }
    #endif

    // MARK: Anlegen

    /// UC-05.5b2c und *a3: neuer Eintrag im Standardkonto (Container `nil`), mit je einer Nummer und Adresse (A-50).
    func anlegen(_ angaben: KontaktAngaben) throws(Adressbuchfehler) -> String {
        guard zugriff.moeglich else { throw .keinZugriff }
        let neu = CNMutableContact()
        neu.givenName = angaben.vorname
        neu.familyName = angaben.nachname
        neu.organizationName = angaben.firma
        if angaben.vorname.isEmpty, angaben.nachname.isEmpty, !angaben.firma.isEmpty {
            neu.contactType = .organization  // nur Firma (Q-INT-01-93): im Adressbuch als Firma
        }
        if !angaben.telefon.isEmpty {
            neu.phoneNumbers = [CNLabeledValue(label: CNLabelWork, value: CNPhoneNumber(stringValue: angaben.telefon))]
        }
        if !angaben.email.isEmpty {
            neu.emailAddresses = [CNLabeledValue(label: CNLabelWork, value: angaben.email as NSString)]
        }
        let auftrag = CNSaveRequest()
        auftrag.add(neu, toContainerWithIdentifier: nil)
        do {
            try store.execute(auftrag)
        } catch {
            throw .adressbuch(error.localizedDescription)
        }
        return neu.identifier
    }

    // MARK: Standardkonto (FA-KON-17, A-61)

    var standardkontoIstICloud: Bool { standardkonto.iCloud }
    var standardkontoName: String { standardkonto.name }

    /// Das Contacts-Framework sagt nicht ausdrücklich, ob ein Konto iCloud ist. **Heuristik:** Das Standardkonto gilt als
    /// iCloud, wenn es ein CardDAV-Konto ist und sein Name leer ist, «iCloud» enthält oder «Card» lautet (so heisst das
    /// iCloud-Konto auf manchen Geräten). Lässt es sich nicht lesen, gilt es ebenfalls als iCloud: Für iCloud darf nie ein
    /// falscher Hinweis erscheinen (Q-INT-01-96). Lokale und Exchange-Konten sowie CardDAV-Konten mit anderem Namen
    /// (z. B. «Google») gelten als «nicht iCloud».
    private var standardkonto: (name: String, iCloud: Bool) {
        let kennung = store.defaultContainerIdentifier()
        guard let konto = try? store.containers(matching: CNContainer.predicateForContainers(withIdentifiers: [kennung])).first else {
            return ("iCloud", true)
        }
        let name = konto.name.trimmingCharacters(in: .whitespaces)
        switch konto.type {
        case .cardDAV:
            let iCloud = name.isEmpty || name.localizedCaseInsensitiveContains("icloud") || name == "Card"
            return (iCloud ? "iCloud" : name, iCloud)
        case .local:
            #if os(macOS)
            return (name.isEmpty ? "Auf meinem Mac" : name, false)
            #else
            return (name.isEmpty ? "Auf meinem Gerät" : name, false)
            #endif
        case .exchange:
            return (name.isEmpty ? "Exchange" : name, false)
        case .unassigned:
            return (name.isEmpty ? "Unbekannt" : name, false)
        @unknown default:
            return (name.isEmpty ? "Unbekannt" : name, false)
        }
    }

    // MARK: Hilfen

    /// Nur was Zielgerade für Suche und Anzeigenamen braucht (A-49).
    nonisolated static var schluessel: [CNKeyDescriptor] {
        [CNContactIdentifierKey, CNContactGivenNameKey, CNContactFamilyNameKey, CNContactOrganizationNameKey, CNContactNicknameKey]
            .map { $0 as CNKeyDescriptor }
    }

    nonisolated static func alleLesen() -> [Adressbucheintrag] {
        let store = CNContactStore()
        let anfrage = CNContactFetchRequest(keysToFetch: schluessel)
        var ergebnis: [Adressbucheintrag] = []
        try? store.enumerateContacts(with: anfrage) { kontakt, _ in
            ergebnis.append(eintrag(kontakt))
        }
        return ergebnis
    }

    /// Ohne Vorname gilt der Spitzname als Vorname (A-58).
    nonisolated static func eintrag(_ kontakt: CNContact) -> Adressbucheintrag {
        let vorname = kontakt.givenName.isEmpty && kontakt.isKeyAvailable(CNContactNicknameKey) ? kontakt.nickname : kontakt.givenName
        return Adressbucheintrag(kennung: kontakt.identifier, vorname: vorname, nachname: kontakt.familyName, firma: kontakt.organizationName)
    }
}

#if os(macOS)
/// Öffnet einen Eintrag in der App Kontakte auf dem Mac (UC-05*b, FA-KON-11) über den Link `addressbook://<Kennung>`.
/// Der Link ist nicht offiziell dokumentiert (ADR-0011, Punkt 6).
@MainActor
enum KontakteApp {
    static func url(fuer kennung: String) -> URL? {
        URL(string: "addressbook://\(kennung)")
            ?? kennung.addingPercentEncoding(withAllowedCharacters: .alphanumerics).flatMap { URL(string: "addressbook://\($0)") }
    }

    static func oeffnen(_ kennung: String) {
        if let url = url(fuer: kennung) { NSWorkspace.shared.open(url) }
    }
}
#endif
