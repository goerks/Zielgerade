---
status: Freigegeben
version: 1.0
---

# UC-17: Logbuch eines Vorhabens führen

> **Status: Freigegeben 2026-12-24, v1.0** (B-98 / Q-INT-01-110; inhaltlich gleich v0.1) · Notation nach Cockburn (Fully Dressed) · Grundlage: gewählte Variante A (Formular mit Feldern), ergänzt um die Vorschläge aus Variante C (Q-INT-01-109), sowie Q-INT-01-104 bis Q-INT-01-108 · Mockup: [Logbuch-Varianten](../50-prototyp/index.md)

| | |
|---|---|
| **Ziel im Kontext** | Ich halte fest, **was in einem Vorhaben geschehen ist**, z. B. nach einem Telefonat oder dem Erhalt einer E-Mail: wer beteiligt war, was besprochen wurde und was daraus zu tun ist. Der Eintrag verbindet Kontakte, Aufgaben und Termine, damit ich bei der Ausarbeitung nachsehen kann, woher etwas kommt (Q-INT-01-104, Q-INT-01-107). |
| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen und das Adressbuch sind Nachbarsysteme |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Sekundärakteure** | Apple Erinnerungen (wenn aus dem Eintrag eine Erinnerung entsteht, UC-12), Adressbuch (wenn ein Kontakt von dort gewählt wird, UC-05) |
| **Häufigkeit** | Mehrmals pro Woche, meist unmittelbar nach einem Gespräch, oft auf dem iPhone |

## Stakeholder und Interessen

- **Nutzer direkt nach dem Gespräch:** will den Eintrag rasch festhalten, bevor er Einzelheiten vergisst; Verknüpfungen dürfen ihn nicht aufhalten.
- **Nutzer bei der Ausarbeitung:** will von einer Aufgabe zum Gespräch zurückfinden, aus dem sie entstand, und bei einem Kontakt sehen, was mit ihm besprochen wurde (Q-INT-01-107).
- **Nutzer als Dateneigentümer:** will, dass Einträge nicht stillschweigend ihre Verknüpfungen verlieren und dass die Texte die eigenen Geräte bzw. die iCloud nicht verlassen (NFA-DAT-01, RB-KI-01).
- **Erwähnte Personen und Firmen:** was über sie festgehalten wird, bleibt beim Nutzer.

## Vorbedingungen

- Das Vorhaben ist erfasst (UC-01) und geöffnet.

## Minimalgarantie

- Bricht der Nutzer ab oder schlägt ein Schritt fehl, bleiben das Logbuch, die Aufgaben, die Termine und die Kontakte wie vorher.
- Das System legt **nie von sich aus** eine Aufgabe an und verlinkt nie von sich aus einen Kontakt; Vorschläge gelten erst, wenn der Nutzer sie annimmt (FA-LOG-09, FA-LOG-10).
- Der Text eines Eintrags wird nur auf dem Gerät ausgewertet (RB-KI-01, ⚠️ **Annahme A-77**).

## Erfolgsgarantie

- Der Eintrag steht im Logbuch des Vorhabens mit Titel, Beschreibung, Art, Zeitpunkt, den beteiligten Kontakten und den verknüpften Aufgaben und Terminen (FA-LOG-01 bis FA-LOG-04, FA-LOG-06).
- Jede aus dem Eintrag entstandene Aufgabe bzw. jeder Termin steht im Vorhaben dort, wo der Nutzer es gewählt hat, und ist mit dem Eintrag verknüpft (FA-LOG-05).
- Von jeder verknüpften Aufgabe, jedem Termin und jedem beteiligten Kontakt führt ein Rückverweis zum Eintrag (FA-LOG-07).

## Auslöser

Der Nutzer will etwas Geschehenes festhalten, z. B. «Rückruf Elektriker» im Vorhaben «Renovation Gemeinschaftsraum».

## Hauptszenario: Eintrag erfassen

1. Der Nutzer will im Logbuch des Vorhabens einen Eintrag erfassen.
2. Das System fragt **Art** (Telefonat, E-Mail, Gespräch, Notiz), **Titel**, **Beschreibung** und **Zeitpunkt** ab; der Zeitpunkt ist mit «jetzt» vorbelegt (FA-LOG-01, FA-LOG-02, ⚠️ **Annahmen A-71, A-72**).
3. Der Nutzer erfasst Titel und Beschreibung.
4. Der Nutzer fügt die **beteiligten Kontakte** hinzu. Das System bietet dafür dieselbe Suche wie beim Zuordnen von Kontakten (UC-05.2 bis UC-05.5), mit den Kontakten des Vorhabens zuerst (FA-LOG-03, ⚠️ **Annahme A-73**).
5. Der Nutzer legt aus dem Eintrag eine **neue Aufgabe** an: Bezeichnung, Fälligkeitsdatum (freiwillig) und wo sie landet: als lokale Aufgabe, als Erinnerung oder als Termin (FA-LOG-05, ⚠️ **Annahme A-74**).
6. Der Nutzer sichert.
7. Das System speichert den Eintrag, legt die neuen Aufgaben bzw. Termine im Vorhaben an und verknüpft sie mit dem Eintrag.
8. Das System zeigt den Eintrag im Logbuch, neueste zuerst, mit den beteiligten Kontakten und den verknüpften Aufgaben und Terminen samt ihrem Stand (FA-LOG-06, ⚠️ **Annahme A-75**).

## Erweiterungen

- **3a. Der Nutzer erfasst keinen Titel** (⚠️ A-71):
  - 3a1. Beim Sichern zeigt das System das beim Feld und speichert nicht. Weiter bei 3.
- **4a. Der gewählte Kontakt ist dem Vorhaben noch nicht zugeordnet** (⚠️ A-73):
  - 4a1. Das System ordnet ihn beim Sichern auch dem Vorhaben zu, mit leerer Rolle (wie UC-05.5a bzw. UC-05.6), und weist darauf hin.
- **4b. Der Nutzer legt in der Suche einen neuen Kontakt an:**
  - 4b1. Es gilt UC-05.5b. Danach ist der neue Kontakt am Eintrag beteiligt.
- **4c. Der Nutzer fügt keinen Kontakt hinzu:** weiter bei 5. Beteiligte sind freiwillig.
- **5a. Der Nutzer verknüpft etwas Bestehendes** (FA-LOG-04):
  - 5a1. Das System zeigt die Aufgaben (lokale und Erinnerungen) und Termine des Vorhabens, die noch nicht mit dem Eintrag verknüpft sind.
  - 5a2. Der Nutzer wählt eine oder mehrere. Weiter bei 5 oder 6.
- **5b. Die neue Aufgabe soll eine Erinnerung sein:**
  - 5b1. Beim Sichern legt das System sie nach UC-12 in der Liste des Vorhabens an. Schlägt das fehl, meldet das System es und legt sie als lokale Aufgabe an; die Verknüpfung mit dem Eintrag bleibt (NFA-DAT-04).
- **5c. Der Nutzer wählt «Termin»:**
  - 5c1. Das System verlangt Datum und Zeit (wie UC-02). Ohne Datum speichert es den Termin nicht und zeigt das beim Feld.
- **5d. Der Nutzer legt nichts an und verknüpft nichts:** weiter bei 6. Verknüpfungen sind freiwillig.
- **7a. Das System erkennt im Titel oder in der Beschreibung den Namen eines Kontakts, der noch nicht beteiligt ist** (FA-LOG-09, Q-INT-01-109, ⚠️ **Annahme A-77**):
  - 7a1. Das System schlägt beim Eintrag vor, den Kontakt als beteiligt zu verlinken.
  - 7a2. Der Nutzer nimmt den Vorschlag an (der Kontakt ist beteiligt; es gilt 4a) oder verwirft ihn (der Vorschlag erscheint für diesen Eintrag nicht mehr).
- **7b. Das System erkennt in der Beschreibung einen Satz, der nach etwas zu Erledigendem klingt** (z. B. mit Datum oder «muss», «bis») (FA-LOG-10, Q-INT-01-109, ⚠️ A-77):
  - 7b1. Das System schlägt beim Eintrag vor, daraus eine Aufgabe anzulegen.
  - 7b2. Nimmt der Nutzer an, zeigt das System Bezeichnung und ein erkanntes Datum zum Ändern und fragt, wo sie landet (wie 5). Nach dem Bestätigen gilt 7.
  - 7b3. Verwirft der Nutzer, erscheint der Vorschlag für diesen Eintrag nicht mehr.
- **\*a. Der Nutzer ändert einen Eintrag** (FA-LOG-08, ⚠️ **Annahme A-76**):
  - \*a1. Das System zeigt alle Angaben zum Ändern, auch Zeitpunkt, Beteiligte und Verknüpfungen.
  - \*a2. Entfernt der Nutzer eine Verknüpfung, bleibt die Aufgabe bzw. der Termin bestehen; nur der Verweis entfällt.
  - \*a3. Nach dem Sichern gelten 7 und 8.
- **\*b. Der Nutzer löscht einen Eintrag** (FA-LOG-08, ⚠️ A-76):
  - \*b1. Das System fragt nach.
  - \*b2. Der Nutzer bestätigt. Das System löscht den Eintrag. Daraus entstandene Aufgaben und Termine **bleiben** im Vorhaben; die Kontakte bleiben. *(Lehnt er ab, bleibt alles unverändert.)*
- **\*c. Der Nutzer öffnet eine Aufgabe oder einen Termin** (FA-LOG-07):
  - \*c1. Das System zeigt dort die Logbuch-Einträge, aus denen sie entstand oder in denen sie verknüpft ist, und führt auf Wunsch zum Eintrag.
- **\*d. Der Nutzer öffnet einen Kontakt** (FA-LOG-07):
  - \*d1. Das System zeigt auf der Kontaktkarte die Logbuch-Einträge **aller Vorhaben**, an denen der Kontakt beteiligt ist, und führt auf Wunsch zum Eintrag.
- **\*e. Eine verknüpfte Aufgabe oder ein verknüpfter Termin wird entfernt** (UC-14, UC-15):
  - \*e1. Der Eintrag bleibt; der Verweis entfällt. Wird das Entfernen rückgängig gemacht, ist auch der Verweis wieder da.
- **\*f. Ein beteiligter Kontakt wird gelöscht** (UC-05 \*i, FA-KON-16, ⚠️ **Annahme A-79**):
  - \*f1. Der Eintrag bleibt; statt der Verlinkung steht der Name des Kontakts als Text.
- **\*g. Der Nutzer bricht die Erfassung oder das Ändern ab:**
  - \*g1. Das System führt ohne Rückfrage zum Logbuch zurück; nichts wird gespeichert (Q-INT-01-66).

## Technologie- und Datenvariationen

| Angabe | Regel |
|---|---|
| Titel | Pflicht (⚠️ A-71) |
| Beschreibung | freiwillig, mehrzeilig |
| Art | Telefonat, E-Mail, Gespräch, Notiz; Anfangswert Notiz (⚠️ A-72) |
| Zeitpunkt | Datum und Zeit, Anfangswert «jetzt», änderbar (⚠️ A-72) |
| Beteiligte | beliebig viele Kontakte, jeder höchstens einmal |
| Verknüpfungen | beliebig viele Aufgaben (lokal, Erinnerung) und Termine **desselben** Vorhabens; je Verknüpfung ist festgehalten, ob sie aus dem Eintrag **entstanden** ist |
| Wo Neues landet | lokale Aufgabe, Erinnerung oder Termin; **Frist** kommt dazu, sobald Fristen umgesetzt sind (FA-TER-03, ⚠️ A-74) |

**Erkennung** (⚠️ A-77): Für 7a vergleicht das System den Text mit den Namen der Kontakte in Zielgerade. Für 7b genügen einfache Muster und die Datenerkennung des Geräts. Keine externe KI (RB-KI-01). Ein nicht erkannter Vorschlag ist kein Fehler: Der Nutzer kann alles auch von Hand tun (4, 5).

**Abgleich** (⚠️ **Annahme A-78**): Logbuch-Einträge werden wie die übrigen Daten zwischen den Geräten abgeglichen (UC-16), pro Angabe; Beteiligte und Verknüpfungen als Angaben des Eintrags.

**Geräte:** iPhone, iPad und Mac (NFA-BEN-01, NFA-BEN-02, NFA-BEN-03).

**Beispiele** (erfunden): Telefonat «Rückruf Elektriker» mit «Luca Beispiel», daraus die Erinnerung «Offerte Elektro prüfen», verknüpft mit dem Termin «Begehung vor Ort».

## Umfang Inkrement 5

Eine Freigabe, zwei Schritte beim Bauen:

1. **Schritt 1, Formular:** Hauptszenario und die Erweiterungen 3a, 4a bis 4c, 5a bis 5d, \*a bis \*g.
2. **Schritt 2, Vorschläge:** 7a und 7b.

**Später:** Ereignisse des Vorhabens im Verlauf (F-46, BL-12), Mail- und Dokumentverweise am Eintrag (F-47, UC-06), Schreiben mit `@` als Abkürzung (BL-13), Einträge ohne Vorhaben oder über alle Vorhaben (F-42), Frist als Ziel (FA-TER-03).

## Offene Punkte

- F-46 (Ereignisse im Verlauf) und F-47 (Mail- und Dokumentverweise) sind offen und nicht im Umfang. Die übrigen Fragen sind mit der Freigabe beantwortet (Q-INT-01-110).

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-110, Q-INT-01-104, Q-INT-01-105, Q-INT-01-106, Q-INT-01-107, Q-INT-01-108, Q-INT-01-109, Q-INT-01-66 |
| Anforderungen | FA-LOG-01, FA-LOG-02, FA-LOG-03, FA-LOG-04, FA-LOG-05, FA-LOG-06, FA-LOG-07, FA-LOG-08, FA-LOG-09, FA-LOG-10, FA-LOG-11, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-DAT-01, NFA-DAT-02, NFA-DAT-04, RB-KI-01 |
| Datenmodell | DM-Vorhaben, DM-Logbucheintrag, DM-Aufgabe, DM-Termin, DM-Kontakt, DM-Beteiligung |
| Annahmen | A-71, A-72, A-73, A-74, A-75, A-76, A-77, A-78, A-79 |
