---
status: Entwurf
version: 0.1
---

# Inkrement 4: Kontakte

> **Status: Freigegeben 2026-12-22 (B-81, Q-INT-01-97), Umsetzung läuft** · Version 0.1 · Freigabe-Paket zu Q-INT-01-90 und Q-INT-01-91. **Noch nichts gebaut:** Code und Tests entstehen erst nach Freigabe (CLAUDE.md, Regel 1).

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

## Reihenfolge (nach Freigabe)

1. **Spike** (Wegwerf-Code in `spikes/`): «Im Adressbuch öffnen» auf iPhone, iPad und Mac; Zugriff auf Kontakte in der CI.
2. **Kern:** neue Formatversion mit Migration; Kontakt und Beteiligung; Schnittstelle «Kontaktquelle» mit Nachbildung; Suche, Zuordnen, Übernehmen in zwei Phasen.
3. **Anbindung** an das Contacts-Framework.
4. **Oberfläche** nach Variante B auf iPhone, iPad und Mac.
5. **UI-Tests** auf Mac, iPhone- und iPad-Simulator (RB-PRO-07).

## Geplante Tests (Plan, noch nicht geschrieben)

| Art | Prüft |
|---|---|
| Kerntests `UC05KontakteTests` | Hauptszenario, 2a, 3a, 5a, 5b, 5b2a, 5b2b, 5b2c, \*a, \*c, \*d, \*e, \*f mit nachgebildetem Adressbuch; höchstens eine Zuordnung je Vorhaben |
| Kerntests `SpeicherformatTests` | Migration vom heutigen Format auf das neue (NFA-DAT-03) |
| UI-Tests `test_UC05_…` | Suchen und verlinken, neu anlegen mit und ohne «Gleich ins Adressbuch», übernehmen mit Rückfrage, entfernen; mit erfundenen Kontakten im Adressbuch des Simulators, auf dem Mac nur, wo die CI den Zugriff erteilen kann (sonst mit Begründung übersprungen) |

## Rückverfolgbarkeit

Quellen: Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, Q-INT-01-91. Die Tests werden nach den Use-Case-Schritten benannt.
