---
status: Entwurf
version: 0.1
---

# Inkrement 2: Aufgaben und Apple Erinnerungen

> **Status: Entwurf** · Version 0.1 · Plan für die Umsetzung, sobald UC-02 v1.1 und UC-12 freigegeben sind. Vorher entsteht nur der Spike (Wegwerf-Code in `spikes/`).

## Umfang

| Use Case | Umfang |
|---|---|
| [UC-02 v1.1](../20-use-cases/UC-02-eckpunkte-erfassen.md) | Aufgabe mit Beschreibung und Priorität; gleich als Erinnerung führen (5a); kein Zugriff (6b) |
| [UC-12 v0.1](../20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md) | Lokale Aufgabe zur Erinnerung machen und umgekehrt (1a); Zugriff und Fehler (2a, 2b); Änderungen und Löschungen in Erinnerungen (\*a, \*b, \*c); in der Erinnerungen-App öffnen (\*d) |
| UC-12, Erweiterung 1b | **Im Anschluss** (Q-INT-01-61): bestehende Erinnerungen suchen und verlinken |

Technische Grundlage: [ADR-0008](../40-architektur/entscheidungen/0008-verknuepfung-mit-erinnerungen.md).

## Reihenfolge

1. **Spike iOS** (vor der Freigabe erlaubt): Lässt sich auf iPhone und iPad die Erinnerungen-App direkt bei einer bestimmten Erinnerung öffnen? Geprüft in der CI im iPhone-Simulator mit Bildschirmfoto. Ergebnis fliesst in UC-12 \*d und ADR-0008.
2. **Kern:** Formatversion 2 mit Migration von Version 1 (NFA-DAT-03); Aufgabe mit Beschreibung, Priorität, Art und Verknüpfung; Schnittstelle «Erinnerungsquelle» mit Nachbildung; Umwandeln in zwei Phasen (NFA-DAT-04). Tests im Container, benannt nach den UC-Schritten.
3. **Anbindung an EventKit** (nur auf Apple-Plattformen): Liste des Vorhabens anlegen, Erinnerungen lesen, anlegen, löschen; Änderungsmeldungen; Rückverweis und URL-Schema.
4. **Oberfläche:** eine Aufgabenliste mit beiden Arten (Kästchen bzw. rundes Kästchen mit Glocke und Listenname), Umwandeln per Kontextmenü bzw. Wischen, Rückfrage, Kennzeichnung «nicht mehr gefunden», Öffnen in der Erinnerungen-App.
5. **UI-Tests** auf Mac und iOS (RB-PRO-07); im Simulator wird der Zugriff auf Erinnerungen erlaubt.
6. **Im Anschluss:** Suche und Verlinken (UC-12.1b).

## Testen ohne Mac (Q-INT-01-62)

Die Möglichkeiten stehen in [Inkrement 1](inkrement-1.md#testen-ohne-mac-q-int-01-51); zusätzlich laufen die UI-Tests der echten App bei jeder Änderung auf GitHub (RB-PRO-07). Remote im Browser ginge mit Appetize (Simulator-Version, nur Testdaten); eingerichtet wird das erst auf Wunsch.
