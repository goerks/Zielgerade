---
status: Entwurf
version: 0.2
---

# UC-01: Vorhaben aufsetzen

> **Status: Entwurf** · Version 0.2 (gegenüber v0.1: eine Erfassungsmaske statt Schrittfolge; Erweiterungen neu nummeriert, 7a bedeutet jetzt «Sichern ohne Bezeichnung») · Notation nach Cockburn (Fully Dressed)

| | |
|---|---|
| **Ziel im Kontext** | Ich lege ein neues Vorhaben rasch an und halte fest, **was ich erreichen will** und **wann es abgeschlossen ist**, soweit ich das schon weiss; Fehlendes ergänze ich später (Q-INT-01-34, FA-VOR-14). |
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

- Das Vorhaben ist mit Bezeichnung gespeichert, dazu (sofern erfasst) Ziel, geplantes Ende und Abschlusskriterien.
- Das Vorhaben hat eine Kritikalität: die erfasste oder den Anfangswert *mittel*. ⚠️ **Annahme A-26:** drei Stufen, vom Nutzer gesetzt.
- Das Vorhaben erscheint neben den anderen Vorhaben des Nutzers (FA-VOR-06).
- Das Vorhaben hat den Status *laufend*, alle Abschlusskriterien sind *nicht erfüllt*. ⚠️ **Annahme A-23:** Anfangswerte, die das Interview nicht nennt.

## Auslöser

Der Nutzer beginnt ein neues Vorhaben, z. B. weil die Eigentümergemeinschaft eine Renovation bauen wollen oder ein neues Modul aufzubauen ist (Q-INT-01-02).

## Hauptszenario

> Geändert in v0.2 nach der Rückmeldung zum Prototyp (Q-INT-01-34): eine Erfassungsmaske statt einer Schrittfolge mit «Weiter» (NFA-BEN-04).

1. Der Nutzer wählt, ein neues Vorhaben anzulegen.
2. Die App zeigt **eine Erfassungsmaske**: oben die wesentlichen Angaben (Bezeichnung, Ziel, geplantes Ende), darunter eingeklappt die weiteren Angaben (Abschlusskriterien, Kritikalität). ⚠️ **Annahme A-28:** Aufteilung in direkt sichtbare und eingeklappte Angaben (siehe F-17).
3. Der Nutzer gibt die Bezeichnung ein, z. B. «Renovation Eigentümergemeinschaft».
4. Der Nutzer beschreibt das Ziel in eigenen Worten. Die App bietet dazu Unterstützung an. ⚠️ **Annahme A-06:** in Form von Leitfragen, die sich einblenden lassen (siehe F-01).
5. Der Nutzer gibt das geplante Ende an.
6. Der Nutzer klappt die weiteren Angaben auf und erfasst ein oder mehrere Abschlusskriterien, z. B. «Anlage ist am Netz», «Förderbeiträge sind verteilt», sowie die Kritikalität. ⚠️ **Annahme A-26:** Kritikalität in drei Stufen.
7. Der Nutzer sichert das Vorhaben.
8. Die App speichert das Vorhaben, zeigt es an und bietet an, die Eckpunkte zu erfassen (weiter mit UC-02). Das Angebot kann der Nutzer übergehen; das Vorhaben ist bereits gespeichert.

Die Schritte 3 bis 6 kann der Nutzer in beliebiger Reihenfolge ausführen.

## Erweiterungen

- **4a. Spezialfall: Der Nutzer kann das Ziel noch nicht formulieren:**
  - 4a1. Der Nutzer lässt das Ziel leer.
  - 4a2. Die App kennzeichnet das Vorhaben nach dem Sichern als «Ziel noch offen». ⚠️ **Annahme A-08:** Das Ziel kann später ergänzt werden (FA-VOR-14).
- **5a. Spezialfall: Das Ende ist kein Datum, sondern ein Ereignis** (Beispiel Renovation, Q-INT-01-02):
  - 5a1. Der Nutzer lässt das geplante Ende leer oder gibt ein ungefähres Ende an. ⚠️ **Annahme A-11:** Ende darf leer oder ungefähr sein (siehe F-12).
  - 5a2. Das Ende des Vorhabens ergibt sich aus den Abschlusskriterien (Schritt 6), sofern erfasst. Sind noch keine erfasst, bleibt das Ende offen, bis der Nutzer Kriterien oder ein Datum ergänzt (FA-VOR-14).
- **6a. Der Nutzer erfasst die weiteren Angaben nicht:**
  - 6a1. Die weiteren Angaben bleiben eingeklappt und leer; die Kritikalität erhält den Anfangswert *mittel* (⚠️ **Annahme A-26**). Die Angaben lassen sich später ergänzen (FA-VOR-14).
- **7a. Der Nutzer sichert ohne Bezeichnung:**
  - 7a1. Die App weist beim Feld darauf hin, dass ein Vorhaben eine Bezeichnung braucht, und speichert nicht. ⚠️ **Annahme A-09:** Die Bezeichnung ist die einzige Pflichtangabe. Weiter bei Schritt 3.
- **\*a. Der Nutzer bricht das Aufsetzen jederzeit ab:**
  - \*a1. Hat er schon etwas eingegeben, fragt die App, ob die Eingaben verworfen werden sollen. ⚠️ **Annahme A-10**
  - \*a2. Bestätigt der Nutzer, verwirft die App die Eingaben. Sonst geht es in der Maske weiter.

## Technologie- und Datenvariationen

- **Gerät:** iPhone, iPad oder Mac (NFA-BEN-01 bis NFA-BEN-03).
- **Ziel:** freier Text.
- **Kritikalität:** hoch, mittel, tief (⚠️ A-26, F-15).
- **Geplantes Ende:** Datum, ungefähres Datum oder leer (5a). Wie ungefähr («Sommer 2027»)? Siehe F-12.

## Offene Punkte

- **F-01:** Art der Unterstützung beim Beschreiben des Ziels.
- **F-07:** Genügt ein Abschlusskriterium als Text mit «erfüllt / nicht erfüllt»?
- **F-10:** Braucht es ein Startdatum?
- **F-12:** Wie wird ein ungefähres Ende erfasst?
- **F-14:** Dürfen reale Vorhaben als Beispiele stehen?
- **F-15:** Was bedeutet Kritikalität?
- **F-17:** Welche Angaben gehören direkt in die Maske?
- **F-11:** Wie gehen Sie beim Start eines Vorhabens vor? Das kann die Gliederung der Maske ändern.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-01, Q-INT-01-02, Q-INT-01-03, Q-INT-01-34, Q-INT-01-36 |
| Anforderungen | FA-VOR-01, FA-VOR-02, FA-VOR-03, FA-VOR-04, FA-VOR-05, FA-VOR-06, FA-VOR-08, FA-VOR-13, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-BEN-04, NFA-DAT-01, RB-KI-01 |
| Datenmodell | DM-Vorhaben, DM-Abschlusskriterium |
| Annahmen | A-04, A-06, A-08, A-09, A-10, A-11, A-20, A-23, A-26, A-28 |
| Prototyp | [Prototyp, Ablauf «Neues Vorhaben»](../50-prototyp/index.md) |
