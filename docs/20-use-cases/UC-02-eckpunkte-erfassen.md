---
status: Freigegeben
version: 1.2
---

# UC-02: Eckpunkte eines Vorhabens erfassen

> **Status: Freigegeben 2026-12-20, v1.2** (Freigabe durch den Auftraggeber, B-46 / Q-INT-01-67; Änderung von v1.1: Abbrechen ohne Rückfrage wie UC-01 \*a, B-44 / Q-INT-01-66) · v1.1: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-42 / Q-INT-01-63) · v1.0 freigegeben 2026-12-19, Baseline Commit `8ce6601` ([Inkrement 1](../70-umsetzung/inkrement-1.md)) · Notation nach Cockburn (Fully Dressed)
>
> **Gegenüber v1.0 (für Inkrement 2):** Die Aufgabe hat zusätzlich eine **Beschreibung** und eine **Priorität** (Q-INT-01-59); der Nutzer kann sie gleich als **Erinnerung** in Apple Erinnerungen führen (Erweiterung 5a, Q-INT-01-56); neue Erweiterung 6b (kein Zugriff auf Erinnerungen). Unverändert: Hauptszenario, Termine.
>
> Gegenüber v0.2 (v1.0): nur **Nutzer** und **System** (Q-INT-01-45); im ersten Schritt nur **Aufgaben und Termine** in **eigenen Abschnitten**, die **Frist** später (Q-INT-01-47); Spezialfälle vorerst nicht (Q-INT-01-49). Die Schritte sind neu nummeriert.

| | |
|---|---|
| **Ziel im Kontext** | Ich halte die wichtigsten **Eckpunkte** eines Vorhabens fest (zuerst **Aufgaben** und **Termine**), damit ich nichts übersehe und alles beim Vorhaben finde. |
| **Systemgrenze** | System Zielgerade (Black Box) |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Häufigkeit** | Laufend während eines Vorhabens, mehrmals pro Woche (⚠️ **Annahme A-19:** Schätzung, siehe F-05) |

## Stakeholder und Interessen

- **Nutzer beim Erfassen:** will eine Aufgabe oder einen Termin mit wenigen Angaben festhalten, sobald er davon erfährt, auch unterwegs auf dem iPhone (NFA-BEN-01).
- **Nutzer beim Nachschauen:** will die Aufgaben und Termine eines Vorhabens beim Vorhaben sehen (FA-VOR-09).
- **Nutzer als Dateneigentümer:** wie in UC-01 (NFA-DAT-01, NFA-DAT-03).

## Vorbedingungen

- Das Vorhaben ist erfasst (UC-01).

## Minimalgarantie

- Das Vorhaben und seine bereits erfassten Eckpunkte bleiben unverändert.
- Ein Eckpunkt entsteht nur mit allen Pflichtangaben (wie Q-INT-01-42 bei UC-01).

## Erfolgsgarantie

- Der Eckpunkt ist gespeichert, dem Vorhaben zugeordnet und beim Vorhaben im Abschnitt seiner Art sichtbar (Q-INT-01-47).
- Eine neue Aufgabe ist *offen*. ⚠️ **Annahme A-01:** Aufgaben haben einen Stand.
- Hat der Nutzer die Aufgabe als Erinnerung gewählt (5a), liegt sie in der Liste des Vorhabens in Apple Erinnerungen und ist im Vorhaben als Erinnerung gekennzeichnet (FA-AUF-05, FA-AUF-08).

## Auslöser

Der Nutzer erfährt von einer Aufgabe oder einem Termin, z. B. «Offerten vergleichen» oder «Versammlung am 27. Januar um 19 Uhr» (Q-INT-01-02).

## Hauptszenario

1. Der Nutzer wählt ein Vorhaben.
2. Das System zeigt das Vorhaben mit seinen Aufgaben und Terminen, je in einem eigenen Abschnitt (Q-INT-01-47).
3. Der Nutzer wählt, eine **Aufgabe** oder einen **Termin** hinzuzufügen. ⚠️ **Annahme A-14:** verschiedene Arten von Eckpunkten.
4. Das System fordert die Angaben an, die zu dieser Art gehören (siehe *Datenvariationen*).
5. Der Nutzer gibt die Angaben ein und bestätigt sie.
6. Das System prüft die Pflichtangaben, speichert den Eckpunkt und zeigt ihn im Abschnitt seiner Art an, zeitlich geordnet. ⚠️ **Annahme A-12:** nach Datum, Aufgaben ohne Datum am Schluss.

Der Nutzer wiederholt die Schritte 3–6, bis alle bekannten Eckpunkte erfasst sind.

## Erweiterungen

- **5a. Der Nutzer wählt, die Aufgabe in Apple Erinnerungen zu führen** (Q-INT-01-56):
  - 5a1. Das System legt sie beim Speichern in Schritt 6 als Erinnerung in der Liste des Vorhabens an, wie in UC-12 Schritt 2–4 beschrieben. Ohne diese Wahl bleibt die Aufgabe eine lokale Aufgabe.
- **6a. Eine Pflichtangabe fehlt** (Bezeichnung; beim Termin Datum und Zeit):
  - 6a1. Das System weist darauf hin und speichert nicht. ⚠️ **Annahme A-13:** welche Angaben Pflicht sind. Das Szenario geht bei Schritt 5 weiter.
- **6b. Das System darf nicht auf Apple Erinnerungen zugreifen** (nur bei 5a):
  - 6b1. Wie UC-12 Erweiterung 2a: Das System erklärt, wofür es den Zugriff braucht, und bittet darum. Erlaubt der Nutzer ihn nicht, bietet das System an, die Aufgabe als lokale Aufgabe zu speichern; sonst bleibt die Erfassung offen.
- **\*a. Der Nutzer bricht die Erfassung ab:**
  - \*a1. Wie UC-01 \*a: Das System verwirft die Eingaben ohne Rückfrage; es entsteht kein Eckpunkt (A-10, Q-INT-01-66). Der Use Case endet.

## Technologie- und Datenvariationen

| Art | Angaben | Quelle |
|---|---|---|
| **Aufgabe** | Bezeichnung (Pflicht, in Erinnerungen «Titel»); Beschreibung (freiwillig); Fälligkeitsdatum (freiwillig, A-22); Priorität (*keine*, *tief*, *mittel*, *hoch*; Anfangswert *keine*, ⚠️ A-32); als Erinnerung führen (ja/nein, Anfangswert nein) | FA-AUF-01, FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07 |
| **Termin** | Bezeichnung (Pflicht); Beginn mit Datum und Zeit (Pflicht) | FA-TER-01 |

Gerät: iPhone, iPad oder Mac (NFA-BEN-01 bis NFA-BEN-03).

## Umfang Inkrement 2

Neu umgesetzt werden die Angaben Beschreibung und Priorität sowie die Erweiterungen 5a und 6b. Die Aufgaben erscheinen als eine Liste, lokale Aufgaben und Erinnerungen unterscheidbar (FA-AUF-08, UC-12). Die Daten von Inkrement 1 werden übernommen (NFA-DAT-03).

## Umfang Inkrement 1 (Durchstich)

Umgesetzt wird das Hauptszenario für **Aufgaben und Termine** mit den Erweiterungen 6a und \*a (Q-INT-01-47, Q-INT-01-49).

**Später**, je nach Freigabe eines nächsten Inkrements: **Fristen** (FA-TER-03), Link zur Online-Sitzung (FA-TER-02, A-24), Ende und Ort des Termins (A-13), eine **gemeinsame zeitliche Ansicht** aller Eckpunkte (Q-INT-01-47), ganztägige Termine (F-13). Die Daten von Inkrement 1 werden dabei übernommen (NFA-DAT-03).

Nicht Teil dieses Use Case: Kontakte zuordnen (UC-05), Aufgabe erledigen (UC-04), Aufgaben umwandeln und bestehende Erinnerungen verlinken (UC-12), Einträge aus anderen Apps zusammenführen (UC-10, FA-INT-01 bis FA-INT-03).

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-02, Q-INT-01-04, Q-INT-01-45, Q-INT-01-47, Q-INT-01-49, Q-INT-01-52, Q-INT-01-56, Q-INT-01-59, Q-INT-01-63, Q-INT-01-66, Q-INT-01-67 |
| Anforderungen | FA-AUF-01, FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07, FA-AUF-08, FA-TER-01, FA-TER-02, FA-TER-03, FA-VOR-09, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-DAT-01, NFA-DAT-03 |
| Datenmodell | DM-Vorhaben, DM-Aufgabe, DM-Termin, DM-Frist |
| Annahmen | A-01, A-10, A-12, A-13, A-14, A-19, A-22, A-24, A-32 |
| Prototyp | [Prototyp, Ablauf «Eckpunkt hinzufügen»](../50-prototyp/index.md) (Stand vor v1.0) |
