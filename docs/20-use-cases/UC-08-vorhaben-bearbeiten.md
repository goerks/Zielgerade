---
status: Entwurf
version: 1.1
---

# UC-08: Vorhaben einsehen, bearbeiten und starten

> **Status: Entwurf, v1.1** (Änderung von v1.0, nur redaktionell: Beispiel anonymisiert, Q-INT-01-89; Sammelfreigabe ausstehend) · v1.0: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77) · Notation nach Cockburn (Fully Dressed) · Grundlage: B-48 (Q-INT-01-71), Q-INT-01-34, Q-INT-01-44 · Bisher nur identifiziert und im Prototyp skizziert

| | |
|---|---|
| **Ziel im Kontext** | Ich halte die Angaben eines Vorhabens aktuell: Ich schärfe die Bezeichnung, formuliere das Ziel nach, ergänze eine Beschreibung oder verschiebe das geplante Ende, sobald ich mehr weiss (Q-INT-01-34, Q-INT-01-71). |
| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem (Liste des Vorhabens) |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Sekundärakteur** | Apple Erinnerungen (Liste des Vorhabens, A-45) |
| **Häufigkeit** | Gelegentlich, vor allem in den ersten Wochen eines Vorhabens |

## Stakeholder und Interessen

- **Nutzer beim Aufsetzen:** will beim Anlegen nicht alles wissen müssen und Fehlendes später ergänzen (Q-INT-01-34).
- **Nutzer beim Wiederfinden:** will jedes Vorhaben an seiner Bezeichnung eindeutig erkennen, in der App wie in Apple Erinnerungen (Q-INT-01-71, A-33).
- **Nutzer als Dateneigentümer:** will, dass beim Ändern nichts verloren geht (NFA-DAT-03, NFA-DAT-04).

## Vorbedingungen

- Das Vorhaben ist erfasst (UC-01).

## Minimalgarantie

- Schlägt das Speichern fehl oder bricht der Nutzer ab, bleiben alle Angaben wie vorher.
- Es gibt nie zwei Vorhaben mit derselben Bezeichnung (FA-VOR-18).

## Erfolgsgarantie

- Das Vorhaben hat die neuen Angaben; Aufgaben und Termine bleiben unverändert.
- Der Stand (*geplant* oder *laufend*) entspricht dem Startdatum (FA-VOR-15).
- Wurde die Bezeichnung geändert, trägt die Liste des Vorhabens in Apple Erinnerungen dieselbe Bezeichnung. ⚠️ **Annahme A-45** (Vorschlag zu F-21).

## Auslöser

Der Nutzer weiss mehr über sein Vorhaben, z. B. ist das Ziel der Renovation jetzt «Raum bis Ende Mai nutzbar», oder die Bezeichnung soll kürzer werden.

## Hauptszenario

1. Der Nutzer wählt ein Vorhaben. Das System zeigt alle Angaben an einem Ort (FA-VOR-09).
2. Der Nutzer wählt, die Angaben zu bearbeiten.
3. Das System zeigt die Angaben mit ihren aktuellen Werten: Bezeichnung, Ziel, Beschreibung, Startdatum, geplantes Ende, Abschlusskriterien und Kritikalität (FA-VOR-14).
4. Der Nutzer ändert eine oder mehrere Angaben.
5. Das System prüft die Bezeichnung **schon während der Eingabe**: nicht leer, mindestens 2 Zeichen, eindeutig (FA-VOR-18). ⚠️ **Annahme A-38.**
6. Der Nutzer bestätigt.
7. Das System speichert die Angaben und zeigt das Vorhaben mit den neuen Angaben und seinem Stand an.

## Erweiterungen

- **4a. Der Nutzer ändert nur rasch die Bezeichnung oder das Ziel:**
  - 4a1. Der Nutzer ändert die Angabe direkt in der Ansicht des Vorhabens (NFA-BEN-07); das Verlassen des Feldes gilt als Bestätigung. Weiter bei Schritt 5.
- **4b. Der Nutzer möchte Hilfe beim Formulieren des Ziels:**
  - 4b1. Wie UC-01 2a: Das System zeigt auf Wunsch Leitfragen (FA-VOR-03).
- **4c. Der Nutzer will ein geplantes Vorhaben jetzt starten** (FA-VOR-16):
  - 4c1. Der Nutzer setzt das Startdatum auf heute. ⚠️ **Annahme A-31.** Weiter bei Schritt 6.
- **5a. Die Bezeichnung ist leer oder kürzer als 2 Zeichen:**
  - 5a1. Das System zeigt beim Feld «Mindestens 2 Zeichen» und lässt nicht speichern. Weiter bei Schritt 4.
- **5b. Ein anderes Vorhaben hat bereits diese Bezeichnung:**
  - 5b1. Das System zeigt beim Feld, welches Vorhaben die Bezeichnung schon trägt, und lässt nicht speichern. Weiter bei Schritt 4.
- **7a. Die Bezeichnung wurde geändert und das Vorhaben hat eine Liste in Apple Erinnerungen:**
  - 7a1. Das System benennt die Liste mit um (A-45). Gelingt das nicht, speichert es die Angaben trotzdem und meldet, dass die Liste ihren alten Namen behält.
- **\*a. Der Nutzer bricht ab:**
  - \*a1. Das System verwirft die Änderungen ohne Rückfrage, wie UC-01 \*a (Q-INT-01-66).

## Technologie- und Datenvariationen

| Angabe | Pflicht | Form | Quelle |
|---|---|---|---|
| Bezeichnung | ja, eindeutig, mindestens 2 Zeichen | freier Text | FA-VOR-01, FA-VOR-18, ⚠️ A-38 |
| Ziel | nein | freier Text | FA-VOR-02 |
| Beschreibung | nein | freier Text, mehrzeilig | FA-VOR-17, ⚠️ A-40 |
| Startdatum, geplantes Ende | nein | Datum | FA-VOR-15, FA-VOR-05 |
| Abschlusskriterien | nein | beliebig viele kurze Texte | FA-VOR-04 |
| Kritikalität | ja, Anfangswert *hoch* | *hoch*, *mittel*, *tief* | FA-VOR-13 |

**Geräte** (NFA-BEN-05, NFA-BEN-06): Auf iPad und Mac steht das Vorhaben neben der Seitenleiste mit allen Vorhaben; die Bezeichnung lässt sich im Kopf der Ansicht direkt ändern. Auf dem iPhone öffnet «Bearbeiten» ein Blatt mit allen Angaben. Mac: ⌘E bearbeiten, ↩ sichern, Esc abbrechen.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-77, Q-INT-01-34, Q-INT-01-44, Q-INT-01-68, Q-INT-01-71, Q-INT-01-66 |
| Anforderungen | FA-VOR-09, FA-VOR-14, FA-VOR-16, FA-VOR-17, FA-VOR-18, FA-VOR-03, FA-INT-04, NFA-BEN-05, NFA-BEN-06, NFA-BEN-07, NFA-DAT-04 |
| Datenmodell | DM-Vorhaben, DM-Abschlusskriterium |
| Annahmen | A-31, A-33, A-38, A-40, A-45 |
