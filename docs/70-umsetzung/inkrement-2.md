---
status: Entwurf
version: 0.3
---

# Inkrement 2: Aufgaben und Apple Erinnerungen

> **Status: Entwurf** · Version 0.3 · Umsetzung der am 20.12.2026 freigegebenen UC-02 v1.1 und UC-12 v1.0 (B-42, Q-INT-01-63).

## Umfang

| Use Case | Umfang |
|---|---|
| [UC-02 v1.1](../20-use-cases/UC-02-eckpunkte-erfassen.md) | Aufgabe mit Beschreibung und Priorität; gleich als Erinnerung führen (5a); kein Zugriff (6b) |
| [UC-12 v1.0](../20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md) | Lokale Aufgabe zur Erinnerung machen und umgekehrt (1a); Zugriff und Fehler (2a, 2b); Änderungen und Löschungen in Erinnerungen (\*a, \*b, \*c); in der Erinnerungen-App öffnen (\*d) |
| UC-12, Erweiterung 1b | **Im Anschluss** (Q-INT-01-61): bestehende Erinnerungen suchen und verlinken |

Technische Grundlage: [ADR-0008](../40-architektur/entscheidungen/0008-verknuepfung-mit-erinnerungen.md).

## Reihenfolge

1. **Öffnen auf iOS prüfen:** Lässt sich auf iPhone und iPad die Erinnerungen-App direkt bei einer bestimmten Erinnerung öffnen? Geprüft im UI-Test im iPhone-Simulator mit Bildschirmfoto der Erinnerungen-App. Ergebnis fliesst in UC-12 \*d und ADR-0008. **Ergebnis iOS und Mac:** Der Link öffnet die Liste mit der Erinnerung (ADR-0008, Punkt 7).
2. **Kern:** Formatversion 2 mit Migration von Version 1 (NFA-DAT-03); Aufgabe mit Beschreibung, Priorität, Art und Verknüpfung; Schnittstelle «Erinnerungsquelle» mit Nachbildung; Umwandeln in zwei Phasen (NFA-DAT-04). Tests im Container, benannt nach den UC-Schritten.
3. **Anbindung an EventKit** (nur auf Apple-Plattformen): Liste des Vorhabens anlegen, Erinnerungen lesen, anlegen, löschen; Änderungsmeldungen; Rückverweis und URL-Schema.
4. **Oberfläche:** eine Aufgabenliste mit beiden Arten (Kästchen bzw. rundes Kästchen mit Glocke und Listenname), Umwandeln per Kontextmenü bzw. Wischen, Rückfrage, Kennzeichnung «nicht mehr gefunden», Öffnen in der Erinnerungen-App.
5. **Integration prüfen** (Q-INT-01-63): UI-Tests auf Mac und iOS (RB-PRO-07) mit **echten** Erinnerungen. Im iPhone-Simulator erlaubt die CI der App den Zugriff auf Erinnerungen; auf dem Mac versucht sie es über die Datenschutz-Datenbank des Rechners. Wo das nicht geht, überspringen die Tests diesen Teil mit Begründung, statt still grün zu sein.
6. **Im Anschluss:** Suche und Verlinken (UC-12.1b).

## Rückmeldung nach dem Test auf dem Mac (B-44)

- Der Auftraggeber hat Inkrement 2 auf dem eigenen Mac getestet; die Verknüpfung mit Erinnerungen funktioniert (Q-INT-01-64).
- **Suchen und Verlinken auch über das Plus** (Q-INT-01-65): Das Plus-Menü der Vorhabenansicht bietet neben «Aufgabe» und «Termin» neu «Bestehende Erinnerung …» an. Es öffnet dieselbe Suche wie «Erinnerung verlinken» (UC-12.1b). Die Spezifikation ändert sich dadurch nicht.
- **Abbrechen ohne Rückfrage** (Q-INT-01-66) ändert UC-01 \*a und UC-02 \*a. Nach der Freigabe von UC-01 v1.1 und UC-02 v1.2 (Q-INT-01-67) umgesetzt: «Abbrechen» schliesst die Erfassung sofort, auch das Wegwischen des Blatts auf iPhone und iPad. Geprüft im UI-Test `test_UC01_Abbruch_OhneRueckfrage`.
- Danach wird der Stand in den Hauptzweig main übernommen; Korrekturen aus der Prüfung des Auftraggebers folgen in einem neuen Branch (Q-INT-01-67).

## Testen ohne Mac (Q-INT-01-62)

Die Möglichkeiten stehen in [Inkrement 1](inkrement-1.md#testen-ohne-mac-q-int-01-51); zusätzlich laufen die UI-Tests der echten App bei jeder Änderung auf GitHub (RB-PRO-07). Remote im Browser ginge mit Appetize (Simulator-Version, nur Testdaten); eingerichtet wird das erst auf Wunsch.

## Tests und Rückverfolgbarkeit

Jeder Test nennt im Namen den Use-Case-Schritt oder die Anforderung, die er prüft.

| Prüft | Testdatei |
|---|---|
| UC-02 v1.1 (Beschreibung, Priorität, 5a, 6a, 6b); UC-12 Hauptszenario, 1a, 1b, 2a, 2b, \*a, \*b, \*c; NFA-DAT-04; ADR-0008 (Rückverweis, Kennungswechsel) – mit nachgebildeten Erinnerungen | `app/Tests/ZielgeradeKernTests/UC12ErinnerungenTests.swift` |
| NFA-DAT-03: Format 1 → 2, Format 2 | `app/Tests/ZielgeradeKernTests/SpeicherformatTests.swift` |
| **Integration mit echten Apple Erinnerungen** (Q-INT-01-63): UC-12 Hauptszenario, \*d (Öffnen, mit Befund «direkt bei der Erinnerung?»), 1a, 1b (auch über das Plus, Q-INT-01-65); UC-02.5a – auf dem Mac und im iPhone-Simulator | `app/UITests/ErinnerungenUITests.swift` |

Die Integrationstests laufen nur, wenn die CI der App den Zugriff auf Erinnerungen erteilen konnte (`tools/ci-erinnerungen-zugriff.sh`); sonst werden sie **mit Begründung übersprungen** und das Protokoll zeigt es. Im iPhone-Simulator geht das offiziell; auf dem Mac nur versuchsweise über die Datenschutz-Datenbank des Rechners.
