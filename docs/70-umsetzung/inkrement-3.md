---
status: Entwurf
version: 0.2
---

# Inkrement 3: Bearbeiten und Bedienung

> **Status: Entwurf** · Version 0.2 · Paketvorschlag zu B-48 (Q-INT-01-68 bis Q-INT-01-76), **angenommen** mit B-50 (Q-INT-01-77): Variante C, UC-04 im Paket, Termine ebenfalls (UC-15, Entwurf). In Umsetzung auf dem Branch `inkrement/3-bearbeiten-bedienung` ab **main**.

## Warum dieses Paket

Mit Inkrement 2 lassen sich Aufgaben anlegen, aber nicht mehr ändern, abhaken oder entfernen, und ein Vorhaben lässt sich nach dem Anlegen nicht mehr bearbeiten. Das macht die App im Alltag unvollständig. Gleichzeitig wirkt sie auf iPad und Mac wie eine vergrösserte iPhone-App. Bearbeiten und Gerätevarianten gehören zusammen: **Wo** bearbeitet wird (Inspektor rechts, Blatt, inline), hängt davon ab, wie viel Platz das Gerät hat. Deshalb schlage ich **ein** Inkrement in zwei Schritten vor statt zwei getrennter Pakete.

## Umfang

| Teil | Inhalt | Spezifikation |
|---|---|---|
| **3a Funktionen** | Aufgabe bearbeiten, lokal und als Erinnerung | [UC-13](../20-use-cases/UC-13-aufgabe-bearbeiten.md) v0.1 |
| | Aufgabe entfernen: lokal ohne Rückfrage, mit «Rückgängig»; Erinnerung mit Wahl «nur Verknüpfung», «auch Erinnerung» oder Abbrechen | [UC-14](../20-use-cases/UC-14-aufgabe-entfernen.md) v0.1 |
| | Aufgabe erledigen (abhaken). **Vorschlag**, nicht ausdrücklich verlangt: Bearbeiten ohne Abhaken wäre unvollständig | [UC-04](../20-use-cases/UC-04-aufgabe-erledigen.md) v0.1 |
| | Vorhaben bearbeiten: Bezeichnung, Ziel, neu Beschreibung, Daten, Kritikalität; Bezeichnung eindeutig, mindestens 2 Zeichen; Liste in Erinnerungen mit umbenennen | [UC-08](../20-use-cases/UC-08-vorhaben-bearbeiten.md) v0.1 |
| | Dieselbe Regel für die Bezeichnung beim Aufsetzen, Beschreibung auch beim Aufsetzen | [UC-01](../20-use-cases/UC-01-vorhaben-aufsetzen.md) v1.2 |
| | Erinnerung verlinken: ohne Suchbegriff alle offenen Erinnerungen, nach Liste gruppiert | [UC-12](../20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md) v1.1 |
| **3b Geräte** | iPhone: Stapel (Vorhaben → Vorhaben). iPad und Mac: **Seitenleiste** mit allen Vorhaben (laufend, geplant) neben dem Vorhaben, **Inspektor** rechts | NFA-BEN-05, ⚠️ A-46 |
| | Geräteoptimierte Bedienung: Touch (Wischen, langes Drücken, grosse Trefferflächen), Maus und Trackpad (Hover, Rechtsklick, Doppelklick), Tastatur (Kurzbefehle); iPad beides | NFA-BEN-06, ⚠️ A-47 |
| | Bearbeiten nach der Variante, die Sie im Prototyp wählen | NFA-BEN-07, F-26 |
| 3a | Termine bearbeiten und entfernen mit demselben Muster (F-25 mit Ja beantwortet) | [UC-15](../20-use-cases/UC-15-termin-bearbeiten-entfernen.md) v0.1, **Entwurf**: wird erst nach seiner Freigabe gebaut |

## Prototyp (Q-INT-01-73)

Der [Prototyp Inkrement 3](../50-prototyp/inkrement-3.html) ist ein klickbarer Wegwerf-Prototyp für **iPhone, iPad und Mac**. Er zeigt drei Varianten zum Bearbeiten von Aufgaben:

- **A Dialog:** Tippen oder Klicken öffnet ein Blatt mit allen Angaben. Vertraut und einfach, aber für jede Kleinigkeit öffnet und schliesst sich ein Fenster.
- **B Inline:** Die Zeile wird zum Eingabefeld und klappt auf. Sehr schnell, auf dem iPhone aber eng.
- **C Kombination (Vorschlag):** Schnelles inline (umbenennen, abhaken, Fälligkeit und Priorität über kleine Menüs in der Zeile), alle Angaben im **Inspektor**: auf Mac und iPad rechts neben der Liste, auf dem iPhone als Blatt. Das entspricht Apple Erinnerungen und nutzt den Platz auf grossen Geräten.

Im Prototyp festgelegt und von Ihnen zu prüfen: Im Inspektor wirken Änderungen **sofort**, ohne «Sichern» (wie in Apple Erinnerungen); eine ungültige Bezeichnung wird nicht übernommen. Nach dem Entfernen einer lokalen Aufgabe bleibt «Rückgängig» einige Sekunden sichtbar (A-42).

Dazu zeigt er die Seitenleiste mit allen Vorhaben, die Rückfrage beim Entfernen einer Erinnerung, die Prüfung der Bezeichnung und das Verlinken ohne Suchbegriff. Ein Schalter blendet die Bedienung je Gerät und die Bezüge zu den Use Cases ein.

## Reihenfolge

1. **Entscheid zur Form** (F-26: Variante C) und zur Navigation: [ADR-0009](../40-architektur/entscheidungen/0009-navigation-und-bearbeiten-je-geraet.md).
2. **Kern:** Formatversion 3 mit Migration von Version 2 (NFA-DAT-03): Beschreibung des Vorhabens, gelöste Verknüpfungen. Regel für die Bezeichnung. Bearbeiten, Erledigen und Entfernen, bei Erinnerungen in zwei Phasen (zuerst Erinnerungen, dann Vorhaben, NFA-DAT-04). Rückverweis entfernen, Liste umbenennen. Tests im Container.
3. **Anbindung an EventKit:** Erinnerung ändern, abhaken, Rückverweis entfernen; Liste umbenennen; alle Erinnerungen ohne Suchbegriff.
4. **Gerüst je Gerät:** Seitenleiste und Inspektor auf iPad und Mac, Stapel auf dem iPhone; Tastaturkurzbefehle und Menüleiste auf dem Mac.
5. **Bearbeiten, Erledigen, Entfernen** in der gewählten Form, mit Wischen, Kontextmenü, ⌫ und Rückgängig.
6. **Tests:** UI-Tests auf Mac und iPhone wie bisher, **neu auch auf dem iPad-Simulator** (Seitenleiste, Inspektor), mit echten Erinnerungen (RB-PRO-07).

## Mögliche weitere Pakete

| Paket | Inhalt | Use Cases, Fragen |
|---|---|---|
| **Überblick** | Zustand und Fortschritt je Vorhaben, Sortierung; in der Seitenleiste Sammelansichten über alle Vorhaben, z. B. «Heute fällig», «Überfällig», «Alle Aufgaben»; Suche über alle Vorhaben | UC-11, F-16, F-18 |
| **Abschliessen und Archiv** | Vorhaben abschliessen, Abschlusskriterien abhaken, Abschnitt «Abgeschlossen» in der Seitenleiste; was mit der Liste in Erinnerungen geschieht | UC-09, F-22 |
| **Termine und Kalender** | Termine bearbeiten und entfernen (falls nicht schon Option in Inkrement 3), Fristen, ganztägige Termine, Anbindung an Apple Kalender | UC-02 (später), UC-10, F-13, F-25 |
| **Abgleich zwischen Geräten** | Dieselben Vorhaben auf iPhone, iPad und Mac, über iCloud (heute liegt jede Datei nur auf ihrem Gerät, ADR-0007) | NFA-DAT-02, ⚠️ A-05 |
| **Kontakte, Dokumente, Mail** | Kontakte zuordnen, Dokumente und Mails verlinken, Projektordner | UC-05, UC-06, UC-07 |
| **Arbeitszeit** | Arbeitszeit für ein Vorhaben im Kalender einplanen | UC-03 |
| **Verteilung** | TestFlight, App Store, In-App-Käufe | F-23, RB-ORG-04 |

Meine Empfehlung für die Reihenfolge danach: **Abgleich zwischen Geräten** (sonst bleiben die Daten von iPhone und Mac getrennt), dann **Überblick**, dann **Abschliessen und Archiv**.

## Rückverfolgbarkeit

Quellen: Q-INT-01-68 bis Q-INT-01-76. Die Tests werden wie bisher nach den Use-Case-Schritten benannt.

## Tests (Stand 20.12.2026, CI grün auf Mac, iPhone und iPad)

| Test | Prüft | Mac | iPhone | iPad |
|---|---|---|---|---|
| Kern `Inkrement3BearbeitenTests`, `SpeicherformatTests` (Format 3) | Regel für die Bezeichnung (UC-01.5a, UC-08.5a), Bearbeiten (UC-08, UC-13), Erledigen (UC-04), Entfernen und Rückgängig (UC-14), Migration 2 → 3 (NFA-DAT-03) | 62 Kerntests grün (Linux und macOS) | | |
| `test_UC04_AbhakenUndWiederOeffnen` | UC-04.1–2, 1a; Fortschritt (A-44) | ✅ | ✅ | ✅ |
| `test_UC08_BezeichnungPruefen` | UC-08.2–3, 5a (mindestens 2 Zeichen, Prüfung während der Eingabe) | ✅ | ✅ | ✅ |
| `test_UC13_UmbenennenInDerZeile` | UC-13.3a, 5 | ✅ | ✅ | ✅ |
| `test_UC13_PrioritaetInDerZeile` | UC-13 (Priorität in der Zeile) | ✅ | ✅ | ✅ |
| `test_UC14_EntfernenUndRueckgaengig` | UC-14.2, 2a (lokal ohne Rückfrage, «Rückgängig», A-42) | ✅ | ✅ | ✅ |
| `test_ADR0009_Geruest` | ADR-0009 (Seitenleiste und Inspektor bzw. Stapel und Blatt), UC-13.2 | ✅ | ✅ | ✅ |
| `test_UC12_1b_UeberPlus`, `test_UC12_1b_SuchenUndVerlinken` | UC-12.1b1–1b4 mit echten Erinnerungen, Suche über das Plus (Q-INT-01-65) | ✅ | ✅ | ✅ |
| Tests aus Inkrement 1 und 2 (UC-01, UC-02, UC-12) | unverändert | ✅ | ✅ | ✅ |

Nicht als UI-Test abgedeckt: Rückfrage beim Entfernen einer verknüpften Erinnerung (UC-14.1a). Sie ist im Kern getestet; in der App fehlt noch ein UI-Test.
