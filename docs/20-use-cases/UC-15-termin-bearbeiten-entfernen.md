---
status: Entwurf
version: 0.1
---

# UC-15: Termin bearbeiten oder entfernen

> **Status: Entwurf** · Version 0.1 · Notation nach Cockburn (Fully Dressed) · Grundlage: F-25, beantwortet mit Q-INT-01-77 («Empfehlung umsetzen»: Termine mit demselben Muster wie Aufgaben)

| | |
|---|---|
| **Ziel im Kontext** | Ich halte die Termine eines Vorhabens aktuell: Ein Termin verschiebt sich oder fällt weg, und ich passe ihn an, ohne ihn neu zu erfassen. |
| **Systemgrenze** | System Zielgerade (Black Box) |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Häufigkeit** | Gelegentlich |

## Stakeholder und Interessen

- **Nutzer im Alltag:** will Termine genauso bearbeiten und entfernen wie Aufgaben, auf jedem Gerät mit derselben Bedienung (NFA-BEN-06, NFA-BEN-07).

## Vorbedingungen

- Das Vorhaben hat mindestens einen Termin (UC-02).

## Minimalgarantie

- Schlägt das Speichern fehl oder bricht der Nutzer ab, bleibt der Termin wie vorher.

## Erfolgsgarantie

- Der Termin hat die neuen Angaben und steht an seinem zeitlichen Platz in der Liste, oder er ist entfernt.

## Auslöser

Ein Termin ändert sich, z. B. die Versammlung der Eigentümergemeinschaft wird um eine Woche verschoben.

## Hauptszenario: Termin bearbeiten

1. Der Nutzer wählt einen Termin zum Bearbeiten.
2. Das System zeigt Bezeichnung und Beginn (Datum und Zeit) mit ihren aktuellen Werten.
3. Der Nutzer ändert eine oder beide Angaben.
4. Das System prüft, dass Bezeichnung und Beginn vorhanden sind (A-13), speichert und ordnet den Termin zeitlich ein (UC-02.6).

## Erweiterungen

- **1a. Der Nutzer will den Termin entfernen:**
  - 1a1. Das System entfernt den Termin ohne Rückfrage und bietet kurz «Rückgängig» an, wie bei einer lokalen Aufgabe (UC-14, A-42).
- **4a. Bezeichnung oder Beginn fehlen:**
  - 4a1. Das System weist beim Feld darauf hin und speichert nicht. Weiter bei Schritt 3.
- **\*a. Der Nutzer bricht ab:**
  - \*a1. Das System verwirft die Änderungen ohne Rückfrage (Q-INT-01-66).

## Technologie- und Datenvariationen

**Form und Geräte** wie bei Aufgaben (UC-13, UC-14): Die Bezeichnung lässt sich in der Zeile ändern, alle Angaben im Inspektor (Variante C). Entfernen: Wischen nach links, Kontextmenü oder ⌫. Ende und Ort eines Termins folgen später (A-13).

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-77, Q-INT-01-66 |
| Anforderungen | FA-TER-06, FA-TER-01, NFA-BEN-06, NFA-BEN-07 |
| Datenmodell | DM-Termin |
| Annahmen | A-13, A-42 |
