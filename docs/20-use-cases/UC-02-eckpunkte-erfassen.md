---
status: Entwurf
version: 0.2
---

# UC-02: Eckpunkte eines Vorhabens erfassen

> **Status: Entwurf** · Version 0.2 (gegenüber v0.1: Erfassung in einer Maske mit eigenem Sichern-Schritt; 5c heisst jetzt 6a, Anzeige ist Schritt 7) · Notation nach Cockburn (Fully Dressed)

| | |
|---|---|
| **Ziel im Kontext** | Ich halte die wichtigsten **Eckpunkte** eines Vorhabens fest (**Aufgaben**, **Fristen** und **Termine**), damit ich nichts übersehe und alles an einem Ort finde. |
| **Systemgrenze** | App Zielgerade (Black Box) |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Häufigkeit** | Laufend während eines Vorhabens, mehrmals pro Woche (⚠️ **Annahme A-19**, siehe F-05) |

## Stakeholder und Interessen

- **Nutzer beim Erfassen:** will einen Eckpunkt mit wenigen Eingaben festhalten, sobald er davon erfährt, z. B. aus einer Mail oder an einer Sitzung, auch unterwegs auf dem iPhone (NFA-BEN-01).
- **Nutzer beim Nachschauen:** will alle Eckpunkte eines Vorhabens an einem Ort sehen (FA-VOR-09) und Links zu Online-Sitzungen direkt öffnen können (FA-TER-02).
- **Nutzer als Dateneigentümer:** wie in UC-01 (NFA-DAT-01).

## Vorbedingungen

- Das Vorhaben ist erfasst (UC-01).

## Minimalgarantie

- Das Vorhaben und seine bereits erfassten Eckpunkte bleiben unverändert.
- ⚠️ **Annahme A-10:** Bei Abbruch entsteht kein halb erfasster Eckpunkt.

## Erfolgsgarantie

- Der Eckpunkt ist gespeichert, dem Vorhaben zugeordnet und in der Ansicht des Vorhabens sichtbar (FA-VOR-09, ⚠️ **Annahme A-21:** alle Angaben an einem Ort).
- Eine neue Aufgabe hat den Status *offen*. ⚠️ **Annahme A-01:** Aufgaben haben einen Status.

## Auslöser

Der Nutzer erfährt von einer Aufgabe, einer Frist oder einem Termin, z. B. «Förderantrag bis Ende März einreichen» oder «Eigentümerversammlung am 27. Januar, Online-Link folgt» (Q-INT-01-02).

## Hauptszenario

1. Der Nutzer öffnet das Vorhaben.
2. Die App zeigt das Vorhaben mit seinen bisher erfassten Eckpunkten.
3. Der Nutzer wählt, einen Eckpunkt hinzuzufügen, und bestimmt die Art: **Aufgabe**, **Frist** oder **Termin**. ⚠️ **Annahme A-14:** drei verschiedene Arten (siehe F-09).
4. Die App zeigt **eine Maske** mit den Angaben, die zu dieser Art gehören (siehe *Datenvariationen*). ⚠️ **Annahme A-30:** auch Eckpunkte in einer Maske, ohne Schrittfolge.
5. Der Nutzer gibt die Angaben ein.
6. Der Nutzer sichert den Eckpunkt.
7. Die App speichert den Eckpunkt und zeigt ihn im Vorhaben an. ⚠️ **Annahme A-12:** chronologisch geordnet, Eckpunkte ohne Datum am Schluss.

Der Nutzer wiederholt die Schritte 3–7, bis alle bekannten Eckpunkte erfasst sind.

## Erweiterungen

- **5a. Spezialfall: Eine Aufgabe hat (noch) kein Fälligkeitsdatum:**
  - 5a1. Der Nutzer erfasst die Aufgabe ohne Datum. Das ist zulässig, das Fälligkeitsdatum ist freiwillig (FA-AUF-02, ⚠️ **Annahme A-22:** im Einzelfall freiwillig).
  - 5a2. Die App zeigt die Aufgabe bei den Eckpunkten ohne Datum (⚠️ A-12).
- **5b. Spezialfall: Ein Termin findet online statt:**
  - 5b1. Der Nutzer fügt dem Termin den Link zur Online-Sitzung hinzu (FA-TER-02).
  - 5b2. Die App zeigt den Link beim Termin so an, dass er sich direkt öffnen lässt. ⚠️ **Annahme A-24:** Link direkt öffnen.
- **6a. Beim Sichern fehlt eine Pflichtangabe** (Bezeichnung; bei Frist und Termin das Datum):
  - 6a1. Die App weist beim Feld darauf hin und speichert nicht. ⚠️ **Annahme A-13:** welche Angaben Pflicht sind (siehe F-13). Weiter bei Schritt 5.
- **\*a. Der Nutzer bricht die Erfassung ab:**
  - \*a1. Wie UC-01 \*a (⚠️ A-10).

## Technologie- und Datenvariationen

| Art des Eckpunkts | Angaben | Quelle |
|---|---|---|
| **Aufgabe** | Bezeichnung; Fälligkeitsdatum (freiwillig); Notiz (freiwillig, ⚠️ A-13) | FA-AUF-01, FA-AUF-02 |
| **Frist** | Bezeichnung; Datum | FA-TER-03 |
| **Termin** | Bezeichnung; Datum und Zeit (ganztägig? F-13); Ende und Ort (freiwillig, ⚠️ A-13); Link (freiwillig) | FA-TER-01, FA-TER-02 |

Nicht Teil dieses Use Case: Kontakte verknüpfen (UC-05), Aufgabe erledigen (UC-04), Einträge aus anderen Apps zusammenführen (UC-10, FA-INT-01 bis FA-INT-03). UC-02 umfasst nur das Erfassen in der App.

## Offene Punkte

- **F-02 / F-03:** Sollen Aufgaben, Fristen und Termine auch in Erinnerungen bzw. im Kalender erscheinen?
- **F-08:** Weitere Zustände oder Abfolgen von Aufgaben?
- **F-09:** Frist und Termin unterscheiden?
- **F-13:** Gibt es ganztägige Termine (Zeit Pflicht oder nicht)?
- **F-14:** Dürfen reale Vorhaben als Beispiele stehen?
- **F-20:** Woran erkennt die App, dass ein Eintrag aus einer anderen App zu einem Vorhaben gehört? Kann DM-Aufgabe ändern.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-02, Q-INT-01-04, Q-INT-01-34 |
| Anforderungen | FA-AUF-01, FA-AUF-02, FA-TER-01, FA-TER-02, FA-TER-03, FA-VOR-09, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-BEN-04, NFA-DAT-01 |
| Datenmodell | DM-Vorhaben, DM-Aufgabe, DM-Frist, DM-Termin |
| Annahmen | A-01, A-04, A-10, A-12, A-13, A-14, A-19, A-21, A-22, A-24, A-30 |
| Prototyp | [Prototyp, Ablauf «Eckpunkt hinzufügen»](../50-prototyp/index.md) |
