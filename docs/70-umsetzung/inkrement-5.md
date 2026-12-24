---
status: Entwurf
version: 0.1
---

# Inkrement 5: Logbuch

> **Status: Entwurf** · Version 0.1 · Freigabe-Paket zu Q-INT-01-104 bis Q-INT-01-109. **Noch nicht freigegeben, noch nichts gebaut.** Produktcode und Produkttests entstehen erst nach der Freigabe durch den Auftraggeber.

## Umfang

| Use Case | Inhalt |
|---|---|
| [UC-17](../20-use-cases/UC-17-logbuch-fuehren.md) v0.1 | Logbuch je Vorhaben: Eintrag mit Art, Titel, Beschreibung, Zeitpunkt; beteiligte Kontakte; bestehende Aufgaben und Termine verknüpfen; neue Aufgabe, Erinnerung oder Termin aus dem Eintrag anlegen; Rückverweise bei Aufgabe, Termin und Kontakt; ändern und löschen; Vorschläge für Kontakte und Aufgaben |
| [UC-05](../20-use-cases/UC-05-kontakt-zuordnen.md) v1.1 (Änderung von v1.0) | Nur Erweiterung \*i: Ein noch verwendeter lokaler Kontakt wird erst nach ausdrücklicher Bestätigung gelöscht |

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

## Annahmen zum Bestätigen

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

- **UC-05** ist wegen der Änderung an \*i wieder Entwurf (v1.1). Der bestehende Code zum Löschen von Kontakten bleibt bis zur Freigabe unverändert.
- **UC-16** (freigegeben) bleibt unverändert; der Abgleich nimmt die neue Entität auf (A-78). Dafür braucht es ein neues **Speicherformat 6** mit Migration (NFA-DAT-03).
- **UC-12, UC-14, UC-15:** Abläufe unverändert; beim Entfernen einer Aufgabe oder eines Termins entfällt die Verknüpfung im Eintrag (UC-17 \*e).

## Reihenfolge (nach Freigabe)

1. **Kern:** Logbuch-Eintrag im Modell, Verknüpfungen, Regeln beim Entfernen und Löschen, Speicherformat 6 mit Migration, Abgleich; Tests dazu.
2. **Kontakt löschen** nach UC-05 v1.1 \*i im Kern und in der Kontaktkarte.
3. **Oberfläche Schritt 1:** Bereich «Logbuch» im Vorhaben, Formular, Auswahl von Kontakten und Bestehendem, «Neue Aufgabe» mit Ziel, Rückverweise bei Aufgabe, Termin und Kontakt; auf iPhone, iPad und Mac.
4. **Oberfläche Schritt 2:** Vorschläge (UC-17.7a, 7b).
5. **UI-Tests** je Gerät, CI.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-104, Q-INT-01-105, Q-INT-01-106, Q-INT-01-107, Q-INT-01-108, Q-INT-01-109 |
| Use Cases | UC-17, UC-05 |
| Anforderungen | FA-LOG-01, FA-LOG-02, FA-LOG-03, FA-LOG-04, FA-LOG-05, FA-LOG-06, FA-LOG-07, FA-LOG-08, FA-LOG-09, FA-LOG-10, FA-LOG-11, FA-KON-16 |
| Annahmen | A-71, A-72, A-73, A-74, A-75, A-76, A-77, A-78, A-79 |
