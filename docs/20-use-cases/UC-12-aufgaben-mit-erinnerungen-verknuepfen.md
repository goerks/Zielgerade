---
status: Freigegeben
version: 1.1
---

# UC-12: Aufgaben mit Apple Erinnerungen verknüpfen

> **Status: Freigegeben 2026-12-20, v1.1** (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77; Änderung von v1.0: ohne Suchbegriff alle Erinnerungen auflisten, B-48 / Q-INT-01-72, ⚠️ A-43; Entfernen siehe UC-14) · v1.0: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-42 / Q-INT-01-63) · Notation nach Cockburn (Fully Dressed) · Grundlage: freigegebener Vorschlag B-39 (Q-INT-01-60) und B-38, B-40

| | |
|---|---|
| **Ziel im Kontext** | Ich führe jede Aufgabe eines Vorhabens dort, wo sie hingehört: als **Erinnerung** in Apple Erinnerungen, wenn ich daran erinnert werden will, oder **nur im Vorhaben** als Eintrag zum Abhaken. Ich kann jederzeit wechseln, ohne etwas doppelt zu führen oder zu verlieren (Q-INT-01-56, Q-INT-01-57). |
| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Sekundärakteur** | Apple Erinnerungen (liefert und speichert die Erinnerungen) |
| **Häufigkeit** | Gelegentlich, wenn sich zeigt, dass eine Aufgabe eine Erinnerung braucht oder nicht mehr |

## Stakeholder und Interessen

- **Nutzer beim Planen:** will Aufgaben mit Erinnerung in der gewohnten Erinnerungen-App sehen (Benachrichtigung, Siri, alle Geräte) und trotzdem alles beim Vorhaben finden (Q-INT-01-56).
- **Nutzer beim Nachschauen:** will auf einen Blick erkennen, welche Aufgabe eine Erinnerung ist und welche nur im Vorhaben liegt (Q-INT-01-58).
- **Nutzer als Dateneigentümer:** will, dass nichts verloren geht und nichts stillschweigend verschwindet (NFA-DAT-04); die Daten bleiben bei Apple und in iCloud (NFA-DAT-01).

## Vorbedingungen

- Das Vorhaben ist erfasst (UC-01) und hat mindestens eine Aufgabe (UC-02), ausser bei Erweiterung 1b.

## Minimalgarantie

- Jede Aufgabe existiert danach genau einmal: entweder als lokale Aufgabe oder als Erinnerung. Schlägt ein Schritt fehl, bleibt alles wie vorher (NFA-DAT-04).
- Erinnerungen, die nicht zum Vorhaben gehören, bleiben unverändert.

## Erfolgsgarantie

- Die Aufgabe liegt als Erinnerung in der Liste des Vorhabens in Apple Erinnerungen und ist im Vorhaben als Erinnerung gekennzeichnet, am selben Platz wie vorher (FA-AUF-08, FA-AUF-09).
- Die Erinnerung verweist zurück auf das Vorhaben; Änderungen in Erinnerungen zeigt das System im Vorhaben an (FA-AUF-05).

## Auslöser

Der Nutzer will bei einer Aufgabe erinnert werden, z. B. «Offerten vergleichen» bis Freitag.

## Hauptszenario: lokale Aufgabe zur Erinnerung machen

1. Der Nutzer wählt bei einer lokalen Aufgabe, sie in Apple Erinnerungen zu führen.
2. Das System legt in der **Liste des Vorhabens** in Erinnerungen eine Erinnerung mit allen Angaben der Aufgabe an (siehe *Datenvariationen*) und vermerkt darin einen **Rückverweis** auf die Aufgabe. Gibt es die Liste noch nicht, legt das System sie an. ⚠️ **Annahme A-33:** Name der Liste und Zeitpunkt.
3. Erst wenn die Erinnerung gespeichert ist, ersetzt das System die lokale Aufgabe durch die Verknüpfung, am selben Platz in der Liste (NFA-DAT-04).
4. Das System zeigt die Aufgabe als Erinnerung gekennzeichnet an, mit dem Namen der Liste (FA-AUF-08).

## Erweiterungen

- **1a. Der Nutzer wählt bei einer Erinnerung, sie nur im Vorhaben zu führen** (FA-AUF-10):
  - 1a1. Das System weist darauf hin, dass die Erinnerung in Apple Erinnerungen gelöscht wird und Angaben verloren gehen, die nur Erinnerungen kennt (z. B. Unteraufgaben, Ort, Anhänge), und fragt nach.
  - 1a2. Der Nutzer bestätigt. *(Lehnt er ab, bleibt alles unverändert.)*
  - 1a3. Das System übernimmt die Angaben als lokale Aufgabe am selben Platz und löscht erst danach die Erinnerung in Erinnerungen. Das Szenario endet.
- **1b. Der Nutzer will eine bestehende Erinnerung mit dem Vorhaben verlinken** (FA-AUF-11, Q-INT-01-61):
  - 1b1. Das System zeigt **alle offenen Erinnerungen** aus allen Listen, nach Liste gruppiert, jeweils mit Fälligkeit (Q-INT-01-72). ⚠️ **Annahme A-43.**
  - 1b2. Der Nutzer gibt ein Stichwort ein; das System zeigt nur noch die passenden Erinnerungen. ⚠️ **Annahme A-35:** Suche und Anzeige. *(Ohne Stichwort weiter bei 1b3.)*
  - 1b3. Der Nutzer wählt eine oder mehrere Erinnerungen.
  - 1b4. Das System verknüpft sie mit dem Vorhaben und zeigt sie in seiner Aufgabenliste an. Die Erinnerungen bleiben in ihren bisherigen Listen. ⚠️ **Annahme A-34.** Das Szenario endet.
- **2a. Das System darf nicht auf Apple Erinnerungen zugreifen:**
  - 2a1. Das System erklärt, wofür es den Zugriff braucht, und bittet darum.
  - 2a2. Erlaubt der Nutzer den Zugriff nicht, bleibt die Aufgabe lokal; das System zeigt, wo sich der Zugriff später erlauben lässt. Das Szenario endet.
- **2b. Das Speichern in Erinnerungen schlägt fehl:**
  - 2b1. Das System meldet es; die lokale Aufgabe bleibt unverändert (NFA-DAT-04). Das Szenario endet.
- **\*a. Eine verknüpfte Erinnerung wurde in Apple Erinnerungen geändert** (z. B. abgehakt, verschoben):
  - \*a1. Das System zeigt beim nächsten Lesen den Stand aus Erinnerungen an; Erinnerungen ist massgebend (FA-AUF-05).
- **\*b. Eine verknüpfte Erinnerung wurde in Apple Erinnerungen gelöscht:**
  - \*b1. Das System entfernt sie nicht stillschweigend, sondern kennzeichnet sie als «in Erinnerungen nicht mehr gefunden» (NFA-DAT-04).
  - \*b2. Der Nutzer wählt, sie als lokale Aufgabe zu behalten oder sie zu entfernen.
- **\*c. Der Nutzer erfasst eine Erinnerung direkt in der Liste des Vorhabens in Apple Erinnerungen:**
  - \*c1. Das System zeigt sie beim nächsten Lesen in der Aufgabenliste des Vorhabens an (FA-INT-04).
- **\*d. Der Nutzer will eine Erinnerung in der Erinnerungen-App öffnen** (FA-INT-03, Q-INT-01-59):
  - \*d1. Das System öffnet die Erinnerungen-App, nach Möglichkeit direkt bei dieser Erinnerung (siehe *Technologievariationen*).

## Technologie- und Datenvariationen

| Angabe in Zielgerade | in Apple Erinnerungen | Bemerkung |
|---|---|---|
| Bezeichnung | Titel | |
| Beschreibung | Notizen | |
| Fälligkeitsdatum | Datum (ohne Uhrzeit) | |
| Priorität *keine / tief / mittel / hoch* | Priorität *keine / niedrig / mittel / hoch* | ⚠️ A-32 |
| Stand *offen / erledigt* | erledigt (ja/nein) | |
| Verknüpfung | geräteübergreifende Kennung der Erinnerung; Rückverweis im URL-Feld | ADR-0008 |

**Darstellung** (Q-INT-01-58, FA-AUF-08): Eine lokale Aufgabe hat ein **eckiges Kästchen**. Eine Erinnerung hat ein **rundes Kästchen** wie in Apple Erinnerungen, eine **Glocke** und den **Namen ihrer Liste**.

**Geräte:** iPhone, iPad und Mac (NFA-BEN-01 bis NFA-BEN-03). Lesen, Anlegen, Ändern und Löschen von Erinnerungen geht auf allen drei. Das Öffnen der Erinnerungen-App **direkt bei einer Erinnerung** (\*d1) ist auf dem Mac wahrscheinlich, auf iPhone und iPad ungeklärt; ein Spike klärt das vor der Umsetzung (ADR-0008). Geht es dort nicht, öffnet das System die Erinnerungen-App bei der Liste des Vorhabens oder allgemein.

## Umfang Inkrement 2

Umgesetzt werden das Hauptszenario und die Erweiterungen 1a, 2a, 2b, \*a, \*b, \*c und \*d. Die Erweiterung **1b** (bestehende Erinnerungen suchen und verlinken) folgt **im Anschluss** als zweiter Schritt desselben Inkrements (Q-INT-01-61).

**Später:** Angaben einer Aufgabe in Zielgerade bearbeiten (UC-13), abhaken (UC-04) und entfernen (UC-14), Liste beim Umbenennen oder Abschliessen des Vorhabens (F-21, F-22), Kalender und Mail (UC-10).

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-38, Q-INT-01-56, Q-INT-01-57, Q-INT-01-58, Q-INT-01-59, Q-INT-01-60, Q-INT-01-61, Q-INT-01-63, Q-INT-01-72, Q-INT-01-77 |
| Anforderungen | FA-AUF-05, FA-AUF-08, FA-AUF-09, FA-AUF-10, FA-AUF-11, FA-INT-01, FA-INT-03, FA-INT-04, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-DAT-01, NFA-DAT-04 |
| Datenmodell | DM-Vorhaben, DM-Aufgabe |
| Annahmen | A-32, A-33, A-34, A-35, A-43 |
| Architektur | ADR-0008 |
