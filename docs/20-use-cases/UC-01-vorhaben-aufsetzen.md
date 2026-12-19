---
status: Entwurf
version: 0.1
---

# UC-01: Vorhaben aufsetzen

> **Status: Entwurf** · Version 0.1 · Notation nach Cockburn (Fully Dressed)

| | |
|---|---|
| **Ziel im Kontext** | Ich lege ein neues Vorhaben so an, dass klar ist, **was ich erreichen will** und **wann es abgeschlossen ist**. |
| **Systemgrenze** | App Zielgerade (Black Box) |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Häufigkeit** | Etwa 4–5-mal pro Jahr (Q-INT-01-01) |

## Stakeholder und Interessen

- **Nutzer beim Aufsetzen:** will ein neues Vorhaben rasch festhalten, auch unterwegs auf dem iPhone (NFA-BEN-01), und dabei Hilfe beim Formulieren des Ziels erhalten (FA-VOR-03).
- **Nutzer später, gegen Ende des Vorhabens:** will eindeutig erkennen können, wann das Vorhaben wirklich abgeschlossen ist. Beispiel Renovation: «wenn die Förderbeiträge verteilt und die Anlage live ist» (Q-INT-01-02).
- **Nutzer als Dateneigentümer:** will, dass die Angaben nur auf seinen Geräten, in seiner iCloud oder höchstens in OneDrive liegen und an keine KI-Dienste gehen (NFA-DAT-01, RB-KI-01).

## Vorbedingungen

- Die App ist auf dem verwendeten Gerät installiert.

## Minimalgarantie

- Bereits erfasste Vorhaben bleiben unverändert.
- Keine Angaben verlassen die erlaubten Speicherorte (NFA-DAT-01).
- ⚠️ **Annahme A-10:** Bei Abbruch entsteht kein halb erfasstes Vorhaben.

## Erfolgsgarantie

- Das Vorhaben ist mit Bezeichnung gespeichert, dazu (sofern erfasst) Ziel, Abschlusskriterien und geplantes Ende.
- Das Vorhaben erscheint neben den anderen Vorhaben des Nutzers (FA-VOR-06).
- Das Vorhaben hat den Status *laufend*, alle Abschlusskriterien sind *nicht erfüllt*. ⚠️ **Annahme A-23**

## Auslöser

Der Nutzer beginnt ein neues Vorhaben, z. B. weil die Eigentümergemeinschaft eine Renovation bauen wollen oder ein neues Modul aufzubauen ist (Q-INT-01-02).

## Hauptszenario

1. Der Nutzer wählt, ein neues Vorhaben anzulegen.
2. Die App fragt nach der Bezeichnung des Vorhabens.
3. Der Nutzer gibt die Bezeichnung ein, z. B. «Renovation Eigentümergemeinschaft».
4. Die App bittet, das Ziel zu beschreiben, und bietet dazu Unterstützung an. ⚠️ **Annahme A-06:** in Form von Leitfragen (siehe F-01).
5. Der Nutzer beschreibt das Ziel in eigenen Worten.
6. Die App fragt, woran zu erkennen ist, dass das Vorhaben abgeschlossen ist.
7. Der Nutzer erfasst ein oder mehrere Abschlusskriterien, z. B. «Anlage ist am Netz», «Förderbeiträge sind verteilt».
8. Die App fragt nach dem geplanten Ende.
9. Der Nutzer gibt das geplante Ende an.
10. Die App speichert das Vorhaben, zeigt es an und bietet an, die Eckpunkte zu erfassen (weiter mit UC-02).

## Erweiterungen

- **3a. Der Nutzer gibt keine Bezeichnung ein:**
  - 3a1. Die App weist darauf hin, dass ein Vorhaben eine Bezeichnung braucht, und speichert nicht. ⚠️ **Annahme A-09:** Die Bezeichnung ist die einzige Pflichtangabe.
- **5a. Spezialfall: Der Nutzer kann das Ziel noch nicht formulieren:**
  - 5a1. Der Nutzer überspringt das Ziel.
  - 5a2. Die App kennzeichnet das Vorhaben als «Ziel noch offen». Das Szenario geht bei Schritt 6 weiter. ⚠️ **Annahme A-08:** Das Ziel kann später ergänzt werden.
- **7a. Der Nutzer kann noch keine Abschlusskriterien nennen:**
  - 7a1. Der Nutzer überspringt die Abschlusskriterien. Das Szenario geht bei Schritt 8 weiter.
- **9a. Spezialfall: Das Ende ist kein Datum, sondern ein Ereignis** (Beispiel Renovation, Q-INT-01-02):
  - 9a1. Der Nutzer lässt das geplante Ende leer oder gibt ein ungefähres Datum an. ⚠️ **Annahme A-11**
  - 9a2. Das Ende des Vorhabens ergibt sich aus den Abschlusskriterien (Schritt 7). Das Szenario geht bei Schritt 10 weiter.
- **\*a. Der Nutzer bricht das Aufsetzen jederzeit ab:**
  - \*a1. Die App fragt, ob die Eingaben verworfen werden sollen. ⚠️ **Annahme A-10**
  - \*a2. Bestätigt der Nutzer, verwirft die App die Eingaben. Sonst geht es an der unterbrochenen Stelle weiter.

## Technologie- und Datenvariationen

- **Gerät:** iPhone, iPad oder Mac (NFA-BEN-01 bis NFA-BEN-03).
- **Ziel:** freier Text.
- **Geplantes Ende:** Datum, ungefähres Datum oder leer (9a). Wie ungefähr («Sommer 2027»)? Siehe F-12.

## Offene Punkte

- **F-01:** Art der Unterstützung beim Beschreiben des Ziels.
- **F-07:** Genügt ein Abschlusskriterium als Text mit «erfüllt / nicht erfüllt»?
- **F-10:** Braucht es ein Startdatum?
- **F-12:** Wie wird ein ungefähres Ende erfasst?
- **F-14:** Dürfen reale Vorhaben als Beispiele stehen?
- **F-11:** Wie gehen Sie beim Start eines Vorhabens vor? Das kann die Reihenfolge der Schritte ändern.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-01, Q-INT-01-02, Q-INT-01-03 |
| Anforderungen | FA-VOR-01, FA-VOR-02, FA-VOR-03, FA-VOR-04, FA-VOR-05, FA-VOR-06, FA-VOR-08, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-DAT-01, RB-KI-01 |
| Datenmodell | DM-Vorhaben, DM-Abschlusskriterium |
| Annahmen | A-06, A-08, A-09, A-10, A-11, A-23 |
| Prototyp | [Prototyp, Ablauf «Neues Vorhaben»](../50-prototyp/index.md) |
