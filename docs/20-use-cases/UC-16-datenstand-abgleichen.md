---
status: Freigegeben
version: 1.1
---

# UC-16: Datenstand zwischen Geräten abgleichen

> **Status: Freigegeben 2026-12-24, v1.1** (B-92 / Q-INT-01-103; Änderung von v1.0: Kontakte und Beteiligungen werden mit abgeglichen, folgt aus NFA-DAT-02 nach dem Zusammenführen mit UC-05; «nicht mehr im Adressbuch» gilt je Gerät) · v1.0 freigegeben 2026-12-22 (B-90 / Q-INT-01-102; ohne Test des Spikes) · v0.2: Erweiterungen 7c und 7d nach Q-INT-01-101 · Notation nach Cockburn (Fully Dressed) · Grundlage: Q-INT-01-100 (Weg 4 gewählt), Q-INT-01-99 (ohne Abo, feingranular, stabil, später umstellbar) · Technischer Weg: [ADR-0012](../40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md)

| | |
|---|---|
| **Ziel im Kontext** | Ich arbeite abwechselnd auf iPhone, iPad und Mac und will überall denselben Stand meiner Vorhaben sehen, ohne an den Abgleich denken zu müssen. |
| **Systemgrenze** | System Zielgerade auf einem Gerät (Black Box); der Abgleichsordner in iCloud Drive und die anderen Geräte liegen ausserhalb. |
| **Ebene** | 🌊 Benutzerziel (Einrichten) mit 🐟 Teilfunktion (laufender Abgleich) |
| **Primärakteur** | Nutzer (Einrichten); danach löst das System den Abgleich selbst aus (A-65) |
| **Häufigkeit** | Einrichten einmal pro Gerät; Abgleich laufend |

## Stakeholder und Interessen

- **Nutzer im Alltag:** will unterwegs auf dem iPhone erfassen und am Mac weiterarbeiten; nichts soll verloren gehen oder doppelt erscheinen.
- **Nutzer als Dateneigentümer:** die Daten bleiben in der eigenen iCloud (NFA-DAT-01), ohne bezahltes Konto (NFA-DAT-05).
- **Nutzer, später mit Abo:** will auf den Abgleich von Apple umstellen, ohne etwas neu erfassen zu müssen (NFA-DAT-07).

## Vorbedingungen

- Auf dem Gerät ist iCloud Drive eingeschaltet und mit derselben Apple-ID angemeldet wie auf den anderen Geräten.

## Minimalgarantie

- Der Datenstand auf dem Gerät bleibt vollständig und benutzbar, auch wenn der Abgleich fehlschlägt, unterbrochen wird oder der Ordner nicht erreichbar ist (NFA-DAT-06).
- Das Gerät schreibt nur seine eigene Datei im Ordner; die Dateien der anderen Geräte verändert es nie.

## Erfolgsgarantie

- Alle Änderungen, die auf irgendeinem Gerät gemacht und in den Ordner geschrieben wurden, sind auf diesem Gerät übernommen; Änderungen an verschiedenen Angaben sind alle erhalten (FA-ABG-03), Entferntes ist entfernt (FA-ABG-04).
- Der Stand des Abgleichs ist nachgeführt (FA-ABG-05).

## Auslöser

- **Einrichten:** Der Nutzer will den Abgleich auf einem Gerät einschalten.
- **Abgleich:** Öffnen der App, Rückkehr in den Vordergrund, eine Änderung oder der regelmässige Takt, solange die App offen ist (A-65).

## Hauptszenario: Abgleich einrichten

1. Der Nutzer will den Abgleich einschalten.
2. Das System lässt ihn einen Ordner in iCloud Drive wählen (z. B. «Zielgerade») und schlägt für das Gerät einen Namen vor (z. B. «iPhone»).
3. Der Nutzer bestätigt Ordner und Namen.
4. Das System merkt sich den Zugriff auf den Ordner dauerhaft und führt den ersten Abgleich aus (Schritte 5–9). Dabei vereinigt es die Daten des Geräts mit denen im Ordner; nichts wird überschrieben (A-68).

## Hauptszenario: Abgleichen (vom System ausgelöst)

5. Das System schreibt den eigenen Datenstand samt Änderungsstempeln und Löschvermerken in die **Datei des Geräts** im Ordner (Gerätebuch).
6. Das System findet die Gerätebücher der anderen Geräte im Ordner und fordert bei iCloud an, dass sie auf das Gerät geladen werden.
7. Das System liest jedes geladene Gerätebuch und führt es mit dem eigenen Stand zusammen: pro Angabe gilt die Änderung mit dem späteren Stempel (A-63, A-64); Einträge mit Löschvermerk werden entfernt (FA-ABG-04).
8. Hat das Zusammenführen etwas am eigenen Stand geändert, speichert das System ihn auf dem Gerät und schreibt sein Gerätebuch neu (wie Schritt 5).
9. Das System zeigt den neuen Stand an und führt den Stand des Abgleichs nach: Zeitpunkt, beteiligte Geräte, allfällige Probleme (FA-ABG-05, A-66).

## Erweiterungen

- **2a. Im gewählten Ordner liegen schon Gerätebücher:**
  - 2a1. Das System zeigt, welche Geräte schon abgleichen, und fährt fort. Der vorgeschlagene Name darf keinem dieser Geräte entsprechen.
- **2b. Der Nutzer wählt keinen Ordner (bricht ab):**
  - 2b1. Das System arbeitet weiter nur mit den Daten auf dem Gerät (A-68).
- **4a. Nach dem ersten Abgleich gibt es zwei Vorhaben mit derselben Bezeichnung:**
  - 4a1. Das System behält beide, kennzeichnet sie und verlangt beim nächsten Bearbeiten eine eindeutige Bezeichnung (A-67).
- **6a. Ein Gerätebuch ist noch nicht geladen:**
  - 6a1. Das System führt mit den übrigen zusammen, merkt sich das fehlende und holt es beim nächsten Abgleich nach. Der Stand des Abgleichs nennt das Gerät (A-66).
- **6b. Der Ordner ist nicht erreichbar (iCloud aus, Zugriff verloren, Ordner gelöscht):**
  - 6b1. Das System arbeitet mit den Daten auf dem Gerät weiter, zeigt den Hinweis im Stand des Abgleichs und bietet an, den Ordner neu zu wählen.
- **7a. Ein Gerätebuch hat ein neueres Speicherformat:**
  - 7a1. Das System übernimmt daraus nichts und weist darauf hin, die App auf diesem Gerät zu aktualisieren (A-70).
- **7b. Ein Gerätebuch ist beschädigt oder unlesbar:**
  - 7b1. Das System übergeht es, verändert es nicht und zeigt den Hinweis im Stand des Abgleichs.
- **7c. Ein Eintrag wurde auf einem Gerät entfernt und auf einem anderen danach geändert:**
  - 7c1. Die spätere Handlung gewinnt (Q-INT-01-101): Ist die Änderung später als das Entfernen, bleibt der Eintrag mit allen Angaben und der Änderung erhalten; sonst wird er entfernt.
- **7d. Zwei Geräte haben im selben Vorhaben je eine eigene Liste in Apple Erinnerungen angelegt:**
  - 7d1. Das System behält die Liste mit dem früheren Stempel als Liste des Vorhabens (Q-INT-01-101).
  - 7d2. Das System verschiebt die Erinnerungen der anderen Liste in diese Liste; die Verknüpfungen der Aufgaben bleiben bestehen (NFA-DAT-04).
  - 7d3. Ist die andere Liste danach leer, löscht das System sie. Enthält sie noch Erinnerungen, die nicht zum Vorhaben gehören, lässt es sie stehen.
- **\*a. Der Nutzer will den Abgleich ausschalten oder den Ordner wechseln:**
  - \*a1. Das System gibt den Zugriff auf den bisherigen Ordner auf. Die Daten auf dem Gerät bleiben (A-68). Beim Wechsel geht es weiter mit Schritt 2.
- **\*b. Der Nutzer will sofort abgleichen:**
  - \*b1. Das System führt die Schritte 5–9 sofort aus (FA-ABG-06).
- **\*c. Der Nutzer will den Stand des Abgleichs sehen:**
  - \*c1. Das System zeigt Zeitpunkt des letzten Abgleichs, die beteiligten Geräte mit ihrem letzten Abgleich und offene Probleme (FA-ABG-05).

## Technologie- und Datenvariationen

| Thema | Variation |
|---|---|
| Ordner | Ein beliebiger Ordner in iCloud Drive, auf jedem Gerät derselbe. Zugriff über die Ordnerauswahl des Systems und ein dauerhaftes Lesezeichen (ADR-0012). |
| Gerätebuch | Eine Datei pro Gerät, z. B. `geraet-<Kennung>.json`, mit dem vollständigen Stand des Geräts, Änderungsstempeln, Löschvermerken und eigener Formatversion. |
| Was nicht abgeglichen wird | Gewählter Ordner, Name und Kennung des Geräts, gerätebezogene Kennungen von Erinnerungen (die geräteübergreifende Kennung und der Rückverweis werden abgeglichen, ADR-0008). |
| Erinnerungen | Die Erinnerungen selbst gleicht Apple ab; Zielgerade gleicht nur die Verknüpfung ab. |
| iPhone, iPad | Kein Abgleich im Hintergrund (A-65). |
| Später mit Abo | Schritte 5–6 laufen über CloudKit statt über den Ordner; Schritt 7 bleibt gleich (NFA-DAT-07). |

## Umfang je Inkrement

| Inkrement | Umfang |
|---|---|
| Abgleich (umgesetzt, [Umsetzung](../70-umsetzung/abgleich.md)) | Hauptszenarien und alle Erweiterungen. Der Spike entfällt (Q-INT-01-102); geprüft wird beim Ausprobieren auf den eigenen Geräten. |
| später | Gerät aus dem Abgleich entfernen (Q-INT-01-101); Umstellung auf CloudKit (NFA-DAT-07). |

## Offene Punkte

- Beim Ausprobieren zu prüfen (Q-INT-01-102): Lädt iOS die Gerätebücher der anderen Geräte aus einem selbst gewählten Ordner zuverlässig nach (ADR-0012)?
- 7d setzt voraus, dass sich die Kennung einer Liste in Erinnerungen geräteübergreifend vergleichen lässt (ADR-0012, Konsequenzen).

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-99, Q-INT-01-100, Q-INT-01-101, Q-INT-01-102, Q-INT-01-103 |
| Anforderungen | FA-ABG-01, FA-ABG-02, FA-ABG-03, FA-ABG-04, FA-ABG-05, FA-ABG-06, NFA-DAT-01, NFA-DAT-02, NFA-DAT-03, NFA-DAT-04, NFA-DAT-05, NFA-DAT-06, NFA-DAT-07 |
| Datenmodell | DM-Gerät, DM-Vorhaben, DM-Abschlusskriterium, DM-Aufgabe, DM-Termin, DM-Kontakt, DM-Beteiligung |
| Annahmen | A-63, A-64, A-65, A-66, A-67, A-68, A-70 |
