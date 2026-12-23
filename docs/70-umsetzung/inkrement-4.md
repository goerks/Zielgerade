---
status: Entwurf
version: 0.2
---

# Inkrement 4: Kontakte

> **Status: Freigegeben 2026-12-22 (B-81, Q-INT-01-97), umgesetzt 2026-12-22** · Version 0.3 (Entwurf: CI-Ergebnis nachgeführt) · Freigabe-Paket zu Q-INT-01-90 und Q-INT-01-91. Kern, Anbindung, Oberfläche und UI-Tests sind gebaut (siehe «Stand der Umsetzung»); CI auf Commit 2b37938 grün auf Mac, iPhone und iPad (Lauf 51035814632); mit dem echten Adressbuch auf den Geräten des Auftraggebers noch zu prüfen.

## Umfang

| Use Case | Inhalt |
|---|---|
| [UC-05](../20-use-cases/UC-05-kontakt-zuordnen.md) v0.1 | Abschnitt «Kontakte» im Vorhaben; eine Suche über Zielgerade und Adressbuch; verlinken, wiederverwenden, neu anlegen (mit «Gleich ins Adressbuch»); ins Adressbuch übernehmen; öffnen; Rolle ändern; entfernen; Verhalten ohne Zugriff und bei gelöschten Einträgen |

Nicht im Umfang: Kontakte an Aufgaben und Terminen (FA-AUF-04, FA-TER-04, Q-INT-01-94), Personen-Übersicht (BL-10).

## Zur Freigabe liegt vor

| Artefakt | Inhalt |
|---|---|
| [UC-05](../20-use-cases/UC-05-kontakt-zuordnen.md) | Ablauf |
| [Anforderungen](../10-anforderungen/anforderungen.md) | FA-KON-01 bis FA-KON-04 präzisiert, FA-KON-05 bis FA-KON-14 neu |
| [Datenmodell](../30-datenmodell/datenmodell.md) | DM-Kontakt, DM-Beteiligung; [CRUD-Matrix](../30-datenmodell/crud-matrix.md) |
| [ADR-0011](../40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md) | Verknüpfung mit dem Adressbuch |
| [Annahmen und Fragen](../10-anforderungen/annahmen-und-fragen.md) | A-49 bis A-58 zu bestätigen oder zu ändern |

## Offene Punkte

| Punkt | Vorschlag, falls nicht anders entschieden |
|---|---|
| F-28: «nur schreibend mit Link» | A-49: bei verlinkten Kontakten nur Kennung, Anzeigename und Rolle speichern; geändert wird im Adressbuch |
| F-33: Kontakte an Aufgaben und Terminen | beantwortet: später (Q-INT-01-94) |
| F-34: lokalen Kontakt endgültig löschen | beantwortet: Menü mit Bestätigung, verlinkte nur im Adressbuch (FA-KON-16, A-60) |
| F-35: lokale Kontakte ansehen und bearbeiten | beantwortet: Kontaktkarte, möglichst Systemansicht (FA-KON-15, A-59; Spike) |
| F-36: Firma ohne Person | beantwortet: Firma genügt, Hinweis auf Kontaktperson (FA-KON-03, A-58) |
| F-37: Adressbuchkonto ausserhalb iCloud | beantwortet: Hinweis, was geschieht (FA-KON-17, A-61) |

## Stand der Umsetzung

| Teil | Dateien | Inhalt |
|---|---|---|
| Kern | `app/Sources/ZielgeradeKern/Adressbuch.swift`, `BestandKontakte.swift`, `Modell.swift`, Speicherformat 4 | Kontakt, Beteiligung, Schnittstelle `Adressbuch` mit Nachbildung `AdressbuchFake`, Suche, Zuordnen, Anlegen (zwei Phasen), Übernehmen, Rolle, Entfernen, Ändern, Löschen, Abgleich |
| Anbindung | `app/App/ContactsAdressbuch.swift` | Contacts-Framework: Zugriff (auch eingeschränkt ab iOS 18), Suche abseits des Main Actors, Lesen, Anlegen im Standardkonto über `CNSaveRequest`, Erkennung des Standardkontos (Heuristik, ADR-0011) |
| Oberfläche | `app/App/KontakteAbschnitt.swift`, `KontaktSuche.swift`, `KontaktFormular.swift`, `KontaktKarte.swift`; Einbindung in `VorhabenDetail.swift` | Variante B: Abschnitt «Kontakte» am Ende des Vorhabens, Zeilen mit Initialen, Name, «Rolle · nur hier» bzw. «Rolle · Adressbuch», Buch-Zeichen, «…»-Menü; eine Suche mit zwei Gruppen und Neu-Anlegen; Formular «Neuer Kontakt» mit Schalter «Gleich ins Adressbuch», Hinweisen zu Namensvettern, Kontaktperson und Konto; Kontaktkarte; Rückfragen vor Übernehmen und Löschen |
| Abgleich | `ZielgeradeApp.swift`, `VorhabenDetail.swift` | `kontakteAbgleichen()` beim Start, beim Öffnen eines Vorhabens, beim Wechsel in den Vordergrund und bei `CNContactStoreDidChange` |
| Berechtigungen | `app/project.yml` | `NSContactsUsageDescription` (wie bei Erinnerungen als Build-Einstellung `INFOPLIST_KEY_…`, nicht direkt in den Info-Dateien), Sandbox-Berechtigung `ENABLE_RESOURCE_ACCESS_CONTACTS` auf dem Mac |
| Demo, UI-Test-Modus | `Demo.swift`, `ZielgeradeApp.swift` | Mit `-demo` und `-uitest` ein nachgebildetes Adressbuch mit erfundenen Einträgen («Lea Muster», «Luca Beispiel», «Elektro Funke AG», «Nora Probst»); das echte Adressbuch wird in Tests nie gelesen. Das Demo-Vorhaben «Renovation Gemeinschaftsraum» hat einen verlinkten und zwei lokale Kontakte. |

### Entscheide bei der Umsetzung (Entwurf)

- **A-59, Ausweg ohne Spike:** Die Kontaktkarte für **lokale** Kontakte ist eine eigene, wie eine Kontaktkarte aufgebaute Ansicht mit «Angaben bearbeiten» (gespeichert in Zielgerade). Die Systemansicht (`CNContactViewController`) schreibt Änderungen ins Adressbuch, was für lokale Kontakte gerade nicht gewollt ist, und auf dem Mac gibt es keine gleichwertige Ansicht. Der in A-59 vorgesehene Spike entfällt deshalb.
- **Verlinkte Kontakte:** Auf iPhone und iPad zeigt die Karte die Systemansicht `CNContactViewController` (mit «Bearbeiten» von Apple; Änderungen landen damit im Adressbuch, nicht durch Zielgerade). Auf dem Mac zeigt die eigene Karte die Angaben aus dem Adressbuch mit dem Knopf «In Kontakte öffnen» (`addressbook://<Kennung>`, nicht offiziell dokumentiert); «Im Adressbuch öffnen» im Menü öffnet dort direkt die App Kontakte. Im Demo- und UI-Test-Modus (Nachbildung) zeigt überall die eigene Karte.
- **Rolle ändern** in einem kleinen Blatt statt in einer Meldung mit Eingabefeld (lässt sich auf allen Geräten gleich bedienen und prüfen).
- **Namensvetter** (UC-05.5b2b) erscheinen schon während der Eingabe im Formular mit «Verwenden»; «Sichern» legt trotzdem neu an.
- **Ohne Zugriff** (UC-05.2a2, *a5): Die Gruppe «Adressbuch» zeigt die Erklärung, «… neu im Adressbuch anlegen» und der Schalter sind gesperrt, «Ins Adressbuch übernehmen» meldet die Erklärung statt der Rückfrage.

## Reihenfolge (nach Freigabe)

1. ~~**Spike** (Wegwerf-Code in `spikes/`): «Im Adressbuch öffnen» auf iPhone, iPad und Mac; Zugriff auf Kontakte in der CI.~~ Entfallen: Ausweg nach A-59 (siehe oben); die UI-Tests verwenden die Nachbildung.
2. **Kern:** neue Formatversion mit Migration; Kontakt und Beteiligung; Schnittstelle «Kontaktquelle» mit Nachbildung; Suche, Zuordnen, Übernehmen in zwei Phasen.
3. **Anbindung** an das Contacts-Framework.
4. **Oberfläche** nach Variante B auf iPhone, iPad und Mac.
5. **UI-Tests** auf Mac, iPhone- und iPad-Simulator (RB-PRO-07).

## Tests

| Art | Prüft |
|---|---|
| Kerntests `UC05KontakteTests` | Hauptszenario, 2a, 3a, 5a, 5b, 5b2a, 5b2b, 5b2c, \*a, \*c, \*d, \*e, \*f mit nachgebildetem Adressbuch; höchstens eine Zuordnung je Vorhaben |
| Kerntests `SpeicherformatTests` | Migration vom heutigen Format auf das neue (NFA-DAT-03) |
| UI-Tests `Inkrement4KontakteUITests` (Mac, iPhone, iPad) | mit dem nachgebildeten Adressbuch (`-uitest`), siehe unten |

| UI-Test | UC-05-Schritte | Bildschirmfotos |
|---|---|---|
| `test_UC05_Hauptszenario_AusAdressbuchVerlinken` | 1–7, \*j1 | `UC05-2-suche`, `UC05-7-verlinkt`, `UC05-j-hinweis` |
| `test_UC05_Kontaktliste` | 6, 5b, \*c; Liste je Gerät | `UC05-kontakte` |
| `test_UC05_5a_AusZielgerade_und_d_Entfernen` | 5a, \*d | `UC05-5a-suche` |
| `test_UC05_5b_NeuNurInZielgerade` | 5b1–5b3 | `UC05-5b-formular` |
| `test_UC05_5b2a_Pflicht_und_5b2d_NurFirma` | 5b2a, 5b2d | `UC05-5b2a-pflicht`, `UC05-5b2d-nur-firma` |
| `test_UC05_5b2c_GleichInsAdressbuch` | 5b2c1 | `UC05-5b2c-schalter`, `UC05-5b2c-verlinkt` |
| `test_UC05_a_InsAdressbuchUebernehmen` | \*a1–\*a3 | `UC05-a-rueckfrage`, `UC05-a-uebernommen` |
| `test_UC05_c_RolleAendern` | \*c | `UC05-c-rolle` |
| `test_UC05_h_KontaktkarteLokal` | \*h1, \*h2 | `UC05-h-karte`, `UC05-h-ergaenzt` |
| `test_UC05_i_LokalLoeschen` | \*i1–\*i3 | `UC05-i-rueckfrage` |

Nicht mit UI-Tests geprüft: das echte Contacts-Framework (Zugriff, Anlegen, Systemansicht, Kontohinweis); das deckt der Kern mit der Nachbildung ab, die Anbindung prüft der Auftraggeber auf seinen Geräten.

## Rückverfolgbarkeit

Quellen: Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, Q-INT-01-91. Die Tests werden nach den Use-Case-Schritten benannt.
