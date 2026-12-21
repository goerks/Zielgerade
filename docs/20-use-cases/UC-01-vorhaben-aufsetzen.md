---
status: Entwurf
version: 1.3
---

# UC-01: Vorhaben aufsetzen

> **Status: Entwurf, v1.3** (Änderung von v1.2, nur redaktionell: Beispiel anonymisiert, Q-INT-01-89; Sammelfreigabe ausstehend) · v1.2: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77; Änderung von v1.1: Regel für die Bezeichnung und Beschreibung, B-48 / Q-INT-01-71, ⚠️ A-39, A-40) · v1.1: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-46 / Q-INT-01-67; Änderung von v1.0: Abbrechen ohne Rückfrage, B-44 / Q-INT-01-66) · v1.0: Freigegeben 2026-12-19 (Freigabe des Ablaufs durch den Auftraggeber, B-29 / Q-INT-01-52; die in B-29 verlangten Korrekturen sind eingearbeitet) · Baseline: Commit `8ce6601` (Git-Tag `baseline/uc-01-v1.0` noch zu setzen, siehe [Inkrement 1](../70-umsetzung/inkrement-1.md)) · Notation nach Cockburn (Fully Dressed)
>
> Gegenüber v0.2: nur noch **Nutzer** und **System**, keine Oberflächenbegriffe (Q-INT-01-45); **Startdatum** und Stand *geplant* / *laufend* (Q-INT-01-44); Kritikalität mit Anfangswert **hoch** (Q-INT-01-43); Leitfragen nur als freiwillige Hilfe (Q-INT-01-46). Die Schritte sind neu nummeriert.

| | |
|---|---|
| **Ziel im Kontext** | Ich lege ein neues Vorhaben rasch an und halte fest, **was ich erreichen will** und **wann es abgeschlossen ist**, soweit ich das schon weiss; Fehlendes ergänze ich später (Q-INT-01-34). |
| **Systemgrenze** | System Zielgerade (Black Box) |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Häufigkeit** | Etwa 4–5-mal pro Jahr (Q-INT-01-01) |

## Stakeholder und Interessen

- **Nutzer beim Aufsetzen:** will ein neues Vorhaben rasch festhalten, auch unterwegs auf dem iPhone (NFA-BEN-01), ohne jede Angabe einzeln bestätigen zu müssen (NFA-BEN-04).
- **Nutzer später, gegen Ende des Vorhabens:** will erkennen können, wann das Vorhaben abgeschlossen ist. Beispiel: «wenn die Förderbeiträge verteilt und die Anlage live ist» (Q-INT-01-02).
- **Nutzer als Dateneigentümer:** will, dass die Angaben nur auf seinen Geräten, in seiner iCloud oder höchstens in OneDrive liegen, an keine KI-Dienste gehen (NFA-DAT-01, RB-KI-01) und bei neuen Versionen der App erhalten bleiben (NFA-DAT-03).

## Vorbedingungen

- Das System ist auf dem verwendeten Gerät installiert.

## Minimalgarantie

- Bereits erfasste Vorhaben bleiben unverändert.
- Keine Angaben verlassen die erlaubten Speicherorte (NFA-DAT-01).
- Ein Vorhaben entsteht nur mit allen Pflichtangaben; sonst entsteht keines (Q-INT-01-42).

## Erfolgsgarantie

- Das Vorhaben ist mit Bezeichnung gespeichert, dazu (sofern angegeben) Ziel, Startdatum, geplantes Ende und Abschlusskriterien.
- Das Vorhaben hat eine Kritikalität: die angegebene oder den Anfangswert *hoch* (Q-INT-01-43).
- Das Vorhaben ist *geplant*, solange das Startdatum fehlt oder in der Zukunft liegt, und *laufend* ab dem Startdatum (Q-INT-01-44). Alle Abschlusskriterien sind *nicht erfüllt*. ⚠️ **Annahme A-23:** Anfangswerte, die das Interview nicht nennt.
- Das Vorhaben erscheint neben den anderen Vorhaben des Nutzers (FA-VOR-06).

## Auslöser

Der Nutzer beginnt ein neues Vorhaben, z. B. weil ein Bauvorhaben ansteht oder eine Lehrveranstaltung neu aufgebaut werden soll (Q-INT-01-02).

## Hauptszenario

1. Der Nutzer wählt, ein neues Vorhaben anzulegen.
2. Das System fordert die Angaben zum Vorhaben an: Bezeichnung (Pflicht), Ziel, Beschreibung, Startdatum, geplantes Ende, Abschlusskriterien und Kritikalität.
3. Der Nutzer gibt die Bezeichnung und die übrigen Angaben ein, soweit er sie schon kennt.
4. Der Nutzer bestätigt die Angaben.
5. Das System prüft die Pflichtangaben, speichert das Vorhaben und zeigt es mit seinem Stand (*geplant* oder *laufend*) an.

## Erweiterungen

- **2a. Der Nutzer möchte Hilfe beim Formulieren des Ziels:**
  - 2a1. Das System zeigt auf Wunsch Leitfragen zum Ziel (FA-VOR-03, Q-INT-01-46). Das Szenario geht bei Schritt 3 weiter.
- **3a. Der Nutzer gibt keine Kritikalität an:**
  - 3a1. Das System verwendet den Anfangswert *hoch* (Q-INT-01-43).
- **3b. Der Nutzer will das Vorhaben sofort starten:**
  - 3b1. Der Nutzer gibt als Startdatum heute an. ⚠️ **Annahme A-31:** «manuell starten» heisst, das Startdatum auf heute zu setzen.
- **5a. Die Bezeichnung fehlt, ist kürzer als 2 Zeichen oder gehört schon einem anderen Vorhaben** (FA-VOR-18):
  - 5a1. Das System weist beim Feld darauf hin, schon während der Eingabe, und speichert nicht. ⚠️ **Annahme A-09:** Die Bezeichnung ist die einzige Pflichtangabe. ⚠️ **Annahmen A-38, A-39:** Regel und Vergleich. Das Szenario geht bei Schritt 3 weiter.
- **\*a. Der Nutzer bricht das Aufsetzen jederzeit ab:**
  - \*a1. Das System verwirft die Eingaben ohne Rückfrage; es entsteht kein Vorhaben (A-10, geändert mit Q-INT-01-66). Der Use Case endet.

## Technologie- und Datenvariationen

| Angabe | Pflicht | Form | Quelle |
|---|---|---|---|
| Bezeichnung | ja, eindeutig, mindestens 2 Zeichen | freier Text | FA-VOR-01, FA-VOR-18, ⚠️ A-09, A-38, A-39 |
| Beschreibung | nein | freier Text, mehrzeilig, bei den weiteren Angaben | FA-VOR-17, ⚠️ A-40 |
| Ziel | nein; ohne Ziel gilt das Vorhaben als «Ziel noch offen» (A-08) | freier Text | FA-VOR-02 |
| Startdatum | nein | Datum | FA-VOR-15 |
| Geplantes Ende | nein; fehlt es, ergibt sich das Ende aus den Abschlusskriterien (A-11) | Datum | FA-VOR-05 |
| Abschlusskriterien | nein | beliebig viele kurze Texte | FA-VOR-04 |
| Kritikalität | nein, Anfangswert *hoch* | *hoch*, *mittel*, *tief* (A-26) | FA-VOR-13 |

Gerät: iPhone, iPad oder Mac (NFA-BEN-01 bis NFA-BEN-03).

## Umfang Inkrement 1 (Durchstich)

Umgesetzt wird das Hauptszenario mit den Erweiterungen 2a, 3a, 3b, 5a und \*a. Gemäss Q-INT-01-49 bleiben die offenen Fragen dieses Use Case vorerst unbeantwortet; es gilt der heutige Vorschlag. Nicht in Inkrement 1: ungefähres Ende (F-12), Bearbeiten nach dem Speichern (FA-VOR-14, UC-08). FA-VOR-08 bleibt Entwurf (Vorschlag A-20).

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-01, Q-INT-01-02, Q-INT-01-03, Q-INT-01-34, Q-INT-01-36, Q-INT-01-42, Q-INT-01-43, Q-INT-01-44, Q-INT-01-45, Q-INT-01-46, Q-INT-01-52, Q-INT-01-66, Q-INT-01-67, Q-INT-01-71, Q-INT-01-77 |
| Anforderungen | FA-VOR-01, FA-VOR-02, FA-VOR-03, FA-VOR-04, FA-VOR-05, FA-VOR-06, FA-VOR-08, FA-VOR-13, FA-VOR-15, FA-VOR-17, FA-VOR-18, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-BEN-04, NFA-DAT-01, NFA-DAT-03, RB-KI-01 |
| Datenmodell | DM-Vorhaben, DM-Abschlusskriterium |
| Annahmen | A-08, A-09, A-10, A-11, A-20, A-23, A-26, A-31, A-38, A-39, A-40 |
| Prototyp | [Prototyp, Ablauf «Neues Vorhaben»](../50-prototyp/index.md) (Stand vor v1.0) |
