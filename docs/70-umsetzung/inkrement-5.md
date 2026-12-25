---
status: Entwurf
version: 0.4
---

# Inkrement 5: Logbuch

> **Status: Freigegeben 2026-12-24 (B-98, Q-INT-01-110), umgesetzt 2026-12-25** · Version 0.4 (Entwurf: CI-Ergebnis nachgeführt) · CI auf Commit 0aca75f grün auf Mac, iPhone und iPad (Lauf 51712825907, je 32 UI-Tests); auf den Geräten des Auftraggebers noch zu prüfen · Freigabe-Paket zu Q-INT-01-104 bis Q-INT-01-109.

## Umfang

| Use Case | Inhalt |
|---|---|
| [UC-17](../20-use-cases/UC-17-logbuch-fuehren.md) v1.0 | Logbuch je Vorhaben: Eintrag mit Art, Titel, Beschreibung, Zeitpunkt; beteiligte Kontakte; bestehende Aufgaben und Termine verknüpfen; neue Aufgabe, Erinnerung oder Termin aus dem Eintrag anlegen; Rückverweise bei Aufgabe, Termin und Kontakt; ändern und löschen; Vorschläge für Kontakte und Aufgaben |
| [UC-05](../20-use-cases/UC-05-kontakt-zuordnen.md) v1.1 | Nur Erweiterung \*i: Ein noch verwendeter lokaler Kontakt wird erst nach ausdrücklicher Bestätigung gelöscht |

Gewählt ist Variante A (Formular mit Feldern), ergänzt um die Vorschläge aus Variante C (Q-INT-01-109); Mockup: [Logbuch-Varianten](../50-prototyp/index.md).

Nicht im Umfang: Ereignisse des Vorhabens im Verlauf (F-46, BL-12), Mail- und Dokumentverweise am Eintrag (F-47), Schreiben mit `@` (BL-13), Einträge ohne Vorhaben (F-42), Frist als Ziel einer neuen Aufgabe (FA-TER-03 ist noch nicht umgesetzt).

## Zur Freigabe liegt vor

| Artefakt | Inhalt |
|---|---|
| [UC-17](../20-use-cases/UC-17-logbuch-fuehren.md) | Ablauf, neu |
| [UC-05](../20-use-cases/UC-05-kontakt-zuordnen.md) | Erweiterung \*i geändert, sonst unverändert |
| [Anforderungen](../10-anforderungen/anforderungen.md) | FA-LOG-01 bis FA-LOG-11 neu; FA-KON-16 geändert |
| [Datenmodell](../30-datenmodell/datenmodell.md) | DM-Logbucheintrag; [CRUD-Matrix](../30-datenmodell/crud-matrix.md); [Glossar](../30-datenmodell/glossar.md) |
| [Annahmen und Fragen](../10-anforderungen/annahmen-und-fragen.md) | A-71 bis A-79 zu bestätigen oder zu ändern |

## Annahmen (bestätigt mit der Freigabe)

| Annahme | Kurz | Frage dazu |
|---|---|---|
| A-71 | Titel ist Pflicht, Beschreibung freiwillig | – |
| A-72 | Art (Telefonat, E-Mail, Gespräch, Notiz) und änderbarer Zeitpunkt | F-44 |
| A-73 | Eintrag gehört zu genau einem Vorhaben; ein beteiligter Kontakt wird dem Vorhaben zugeordnet | F-42, F-45 |
| A-74 | «Richtige Kategorie» = lokale Aufgabe, Erinnerung oder Termin; Frist später | F-43 |
| A-75 | Logbuch als eigener Bereich im Vorhaben, neueste zuerst | – |
| A-76 | Ändern möglich; Löschen mit Rückfrage; entstandene Aufgaben bleiben | F-49 |
| A-77 | Vorschläge nur auf dem Gerät, einfache Muster, nie automatisch | – |
| A-78 | Logbuch wird abgeglichen wie die übrigen Daten; UC-16 bleibt unverändert | – |
| A-79 | «Noch verwendet» schliesst das Logbuch desselben Vorhabens ein; nach dem Löschen bleibt der Name als Text | F-48 |

## Auswirkungen auf Bestehendes

- **UC-05** v1.1: Der Code zum Löschen von Kontakten wird nach \*i angepasst.
- **UC-16** (freigegeben) bleibt unverändert; der Abgleich nimmt die neue Entität auf (A-78). Dafür braucht es ein neues **Speicherformat 6** mit Migration (NFA-DAT-03).
- **UC-12, UC-14, UC-15:** Abläufe unverändert; beim Entfernen einer Aufgabe oder eines Termins entfällt die Verknüpfung im Eintrag (UC-17 \*e).

## Stand der Umsetzung

| Teil | Dateien | Inhalt |
|---|---|---|
| Kern | `app/Sources/ZielgeradeKern/Modell.swift`, `BestandLogbuch.swift`, `BestandKontakte.swift` | Logbuch-Eintrag mit Beteiligten und Verknüpfungen; Erfassen, Ändern, Löschen; Neues als lokale Aufgabe, Erinnerung oder Termin; Rückverweise; Vorschläge (`Logbucherkennung`); Verwendung eines Kontakts und Löschen nach UC-05 v1.1 \*i |
| Speicherformat 6 | `Speicherformat.swift`, Beispieldatei `format-v6.json` | Vorhaben mit Logbuch; Migration aus den Versionen 1 bis 5 (leeres Logbuch, Buchhaltung des Abgleichs unverändert) |
| Abgleich | `Abgleich/Projektion.swift`, `Abgleichsstand.swift`, `Stempelbuch.swift`, `Geraetebuch.swift` | Logbuch-Einträge als eigene Einträge, pro Angabe abgeglichen; Gerätebuch Version 2 |
| Oberfläche | `app/App/Logbuch.swift`, `LogbuchFormular.swift`, `KontaktVerwendung.swift`; Einbindung in `VorhabenDetail.swift`, `Inspektor.swift`, `KontaktKarte.swift`, `KontakteAbschnitt.swift` | Abschnitt «Logbuch» am Ende des Vorhabens; Formular mit Unterseiten «Person wählen», «Verknüpfen mit», «Neu aus dem Logbuch»; Eintragsansicht mit Vorschlägen, Ändern und Löschen; Marke «Logbuch» bei Aufgaben und Terminen; «Im Logbuch» im Inspektor und auf der Kontaktkarte; Blatt «Kontakt löschen» mit ausdrücklicher Bestätigung |
| Demo | `Demo.swift` | Zwei erfundene Einträge im Vorhaben «Renovation Gemeinschaftsraum» |

### Entscheide bei der Umsetzung (Entwurf)

- **Ort des Logbuchs (A-75):** ein Abschnitt am Ende der Liste des Vorhabens, wie «Kontakte», statt eines Reiters wie im Mockup. So bleibt das Vorhaben eine Liste; neue Einträge gehen auch über das Plus.
- **Vorschläge (A-77):** eigene einfache Muster im Kern (Auslösewörter, Datum als «12.1.», «morgen», Wochentag), ohne die Datenerkennung des Systems. So ist das Verhalten auf allen Geräten gleich und unter Linux prüfbar.
- **Entfernte Aufgaben und Termine (UC-17 \*e):** Die Verknüpfung bleibt gespeichert und wird nur nicht angezeigt; «Rückgängig» bringt sie damit ohne Weiteres zurück.
- **Person wählen (UC-17.4):** Ein Eintrag aus dem Adressbuch und ein neu angelegter Kontakt werden schon bei der Wahl dem Vorhaben zugeordnet (UC-05.6, 5b3), auch wenn der Logbuch-Eintrag danach abgebrochen wird. Kontakte aus anderen Vorhaben werden erst beim Sichern zugeordnet.
- **Gerätebuch Version 2:** Ein Gerät mit älterer App übernimmt aus einem Gerätebuch mit Logbuch-Einträgen nichts und weist auf die Aktualisierung hin (A-70). Alle Geräte brauchen deshalb die neue Version.
- **Höhe des Formulars auf dem Mac:** Standardhöhe der Blätter; «Verknüpft mit» erreicht man durch Blättern. Ein höheres Blatt schob «Sichern» auf kleinen Bildschirmen aus dem sichtbaren Bereich (CI-Lauf 2fc98d3).
- **Rückverweis bei verlinkten Kontakten:** Auf iPhone und iPad ist ihre Karte die Systemansicht; die Logbuch-Einträge stehen deshalb zusätzlich im Menü des Kontakts («Logbuch-Einträge»).

## Tests

| Ebene | Datei | Prüft |
|---|---|---|
| Kern (Linux und Mac) | `app/Tests/ZielgeradeKernTests/UC17LogbuchTests.swift` | Hauptszenario, 3a, 4a, 4c, 5a bis 5d, 7a, 7b, \*a bis \*f, Minimalgarantie, Speicherformat 5 → 6, Abgleich, Gerätebuch |
| Kern | `UC05KontakteTests.swift` | UC-05 \*i1–3 und \*i2a (noch verwendet, ausdrückliche Bestätigung, stattdessen entfernen) |
| Oberfläche (Mac, iPhone, iPad) | `app/UITests/Inkrement5LogbuchUITests.swift` | Hauptszenario mit 5 und 5a, 3a und \*g, 7a und 7b, \*a und \*b, \*c, UC-05 \*i2a mit UC-17.4 und \*f |

## Reihenfolge (nach Freigabe)

1. **Kern:** Logbuch-Eintrag im Modell, Verknüpfungen, Regeln beim Entfernen und Löschen, Speicherformat 6 mit Migration, Abgleich; Tests dazu.
2. **Kontakt löschen** nach UC-05 v1.1 \*i im Kern und in der Kontaktkarte.
3. **Oberfläche Schritt 1:** Bereich «Logbuch» im Vorhaben, Formular, Auswahl von Kontakten und Bestehendem, «Neue Aufgabe» mit Ziel, Rückverweise bei Aufgabe, Termin und Kontakt; auf iPhone, iPad und Mac.
4. **Oberfläche Schritt 2:** Vorschläge (UC-17.7a, 7b).
5. **UI-Tests** je Gerät, CI.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-110, Q-INT-01-104, Q-INT-01-105, Q-INT-01-106, Q-INT-01-107, Q-INT-01-108, Q-INT-01-109 |
| Use Cases | UC-17, UC-05 |
| Anforderungen | FA-LOG-01, FA-LOG-02, FA-LOG-03, FA-LOG-04, FA-LOG-05, FA-LOG-06, FA-LOG-07, FA-LOG-08, FA-LOG-09, FA-LOG-10, FA-LOG-11, FA-KON-16 |
| Annahmen | A-71, A-72, A-73, A-74, A-75, A-76, A-77, A-78, A-79 |
