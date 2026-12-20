---
status: Freigegeben
version: 1.0
---

# UC-13: Aufgabe bearbeiten

> **Status: Freigegeben 2026-12-20, v1.0** (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77) · Notation nach Cockburn (Fully Dressed) · Grundlage: B-48 (Q-INT-01-69, Q-INT-01-73) · Form der Bearbeitung: Variante C (F-26, Q-INT-01-77)

| | |
|---|---|
| **Ziel im Kontext** | Ich passe eine Aufgabe an, sobald sich etwas ändert: Bezeichnung schärfen, Beschreibung ergänzen, Fälligkeit verschieben, Priorität anpassen. Dabei ist es egal, ob die Aufgabe nur im Vorhaben liegt oder als Erinnerung in Apple Erinnerungen (Q-INT-01-69). |
| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Sekundärakteur** | Apple Erinnerungen (speichert die Änderungen verknüpfter Erinnerungen) |
| **Häufigkeit** | Oft, mehrmals pro Woche während eines laufenden Vorhabens |

## Stakeholder und Interessen

- **Nutzer unterwegs auf dem iPhone:** will mit dem Daumen rasch eine Fälligkeit verschieben oder eine Bezeichnung korrigieren, ohne sich durch Masken zu klicken (NFA-BEN-06, NFA-BEN-07).
- **Nutzer am Mac oder iPad:** will mehrere Aufgaben nacheinander durchgehen und dabei alle Angaben sehen, ohne dass sich jedes Mal ein Fenster öffnet und schliesst; mit Maus und Tastatur (NFA-BEN-05, NFA-BEN-06).
- **Nutzer als Dateneigentümer:** will, dass eine Änderung an einer Erinnerung auch in Apple Erinnerungen ankommt (Benachrichtigung zur richtigen Zeit) und dass nichts verloren geht, was nur Erinnerungen kennt (FA-AUF-05, NFA-DAT-04).

## Vorbedingungen

- Das Vorhaben hat mindestens eine Aufgabe (UC-02, UC-12).

## Minimalgarantie

- Schlägt das Speichern fehl, bleiben die bisherigen Angaben der Aufgabe erhalten, im Vorhaben wie in Apple Erinnerungen (NFA-DAT-04).
- Angaben, die nur Apple Erinnerungen kennt (Unteraufgaben, Ort, Anhänge, Uhrzeit), bleiben unverändert. ⚠️ **Annahme A-37.**

## Erfolgsgarantie

- Die Aufgabe hat die neuen Angaben, am selben Platz in der Liste und mit derselben Art (lokal oder Erinnerung).
- Ist die Aufgabe eine Erinnerung, sind die Änderungen auch in Apple Erinnerungen gespeichert (FA-AUF-05).

## Auslöser

Etwas an einer Aufgabe ändert sich, z. B. «Offerten vergleichen» verschiebt sich auf nächste Woche, weil eine Offerte fehlt.

## Hauptszenario

1. Der Nutzer wählt eine Aufgabe zum Bearbeiten. ⚠️ **Annahme A-36:** gilt für beide Arten von Aufgaben.
2. Das System zeigt die bearbeitbaren Angaben der Aufgabe mit ihren aktuellen Werten: Bezeichnung, Beschreibung, Fälligkeit und Priorität (A-37), dazu die Art der Aufgabe (lokal oder Erinnerung mit Liste).
3. Der Nutzer ändert eine oder mehrere Angaben.
4. Der Nutzer bestätigt die Änderung.
5. Das System prüft, dass die Bezeichnung nicht leer ist, speichert die Änderung und zeigt die Aufgabe mit den neuen Angaben an.

## Erweiterungen

- **3a. Der Nutzer ändert nur rasch eine einzelne Angabe** (Bezeichnung, Fälligkeit, Priorität):
  - 3a1. Der Nutzer ändert die Angabe direkt dort, wo die Aufgabe in der Liste steht (NFA-BEN-07); das Verlassen der Angabe gilt als Bestätigung. Weiter bei Schritt 5.
- **3b. Der Nutzer will die Aufgabe zur Erinnerung machen oder wieder nur im Vorhaben führen:**
  - 3b1. Weiter mit UC-12 (Hauptszenario bzw. Erweiterung 1a).
- **3c. Der Nutzer will Angaben ändern, die nur Apple Erinnerungen kennt** (z. B. Uhrzeit, Ort, Unteraufgaben):
  - 3c1. Das System öffnet die Erinnerung in der Erinnerungen-App (UC-12 \*d).
- **5a. Die Bezeichnung ist leer:**
  - 5a1. Das System weist beim Feld darauf hin und speichert nicht. Weiter bei Schritt 3.
- **5b. Die Aufgabe ist eine Erinnerung:**
  - 5b1. Das System speichert die Änderung zuerst in Apple Erinnerungen und übernimmt sie erst danach im Vorhaben (NFA-DAT-04).
  - 5b2. Schlägt das Speichern in Erinnerungen fehl (kein Zugriff, Erinnerung nicht mehr vorhanden), meldet das System es; die Aufgabe bleibt unverändert. Ist die Erinnerung nicht mehr vorhanden, weiter mit UC-12 \*b.
- **\*a. Der Nutzer bricht ab:**
  - \*a1. Das System verwirft die Änderungen ohne Rückfrage, wie UC-01 \*a (Q-INT-01-66).
- **\*b. Die Erinnerung wird gleichzeitig in Apple Erinnerungen geändert:**
  - \*b1. Erinnerungen ist massgebend: Das System zeigt nach dem Speichern den Stand aus Erinnerungen an (FA-AUF-05).

## Technologie- und Datenvariationen

| Angabe | lokale Aufgabe | Erinnerung (in Apple Erinnerungen) |
|---|---|---|
| Bezeichnung (Pflicht) | im Vorhaben | Titel |
| Beschreibung | im Vorhaben | Notizen |
| Fälligkeit | Datum | Datum, eine vorhandene Uhrzeit bleibt erhalten |
| Priorität | *keine / tief / mittel / hoch* | gemäss A-32 |

**Form der Bearbeitung** (Q-INT-01-73, F-26): Der [Prototyp Inkrement 3](../50-prototyp/inkrement-3.html) zeigt drei Varianten: **A** Dialog (Blatt mit allen Angaben), **B** inline (in der Zeile, die Zeile klappt auf) und **C** Kombination (inline für Schnelles nach 3a, ein **Inspektor** mit allen Angaben: auf Mac und iPad rechts neben der Liste, auf dem iPhone als Blatt). Vorschlag: C.

**Geräte** (NFA-BEN-06, ⚠️ A-47): iPhone und iPad mit Touch (Tippen öffnet, Wischen und langes Drücken für weitere Aktionen); Mac mit Maus und Tastatur (Doppelklick oder ↩ zum Umbenennen, ⌘I für den Inspektor, Esc bricht ab); iPad mit angeschlossener Tastatur oder Maus wie der Mac.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-77, Q-INT-01-68, Q-INT-01-69, Q-INT-01-73, Q-INT-01-66 |
| Anforderungen | FA-AUF-12, FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07, NFA-BEN-05, NFA-BEN-06, NFA-BEN-07, NFA-DAT-04 |
| Datenmodell | DM-Aufgabe |
| Annahmen | A-32, A-36, A-37, A-47 |
