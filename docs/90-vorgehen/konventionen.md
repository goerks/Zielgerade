---
status: Entwurf
version: 0.1
---

# Konventionen für die Spezifikation

> **Status: Entwurf** · gilt für alle Artefakte unter `docs/`

## 1. Status und Freigabe

| Status | Bedeutung | Wer setzt ihn |
|---|---|---|
| **Entwurf** | Von einem Agenten erstellt oder geändert. **Darf nicht umgesetzt werden.** | Agent |
| **Freigegeben** | Vom Auftraggeber ausdrücklich freigegeben. Grundlage für Umsetzung und Tests. | nur der Auftraggeber (der Agent trägt es ein, mit Datum und Version) |
| **Verworfen** | Bleibt zur Nachvollziehbarkeit stehen, wird nicht umgesetzt. | Auftraggeber |

Regeln:

1. **Alles beginnt als Entwurf.** Der Status steht am Dokumentkopf und zusätzlich bei jeder einzelnen Anforderung bzw. jedem Use Case.
2. **Freigabe ist explizit.** Der Auftraggeber gibt sie im Chat oder als Approval im Pull Request. Der Agent vermerkt sie mit Datum und Version (`Freigegeben 2027-01-05, v1.0`).
3. **Die Freigabe gilt für eine bestimmte Version.** Die freigegebene Version wird mit einem Git-Tag gesichert (z. B. `baseline/uc-01-v1.0`).
4. **Ändert sich etwas Freigegebenes, wird es wieder zum Entwurf.** Vermerk: «Entwurf (Änderung von v1.0)». Der Requirements Manager ermittelt über die Rückverfolgbarkeit, welche Use Cases, Modelle, Code-Teile und Tests betroffen sind. Erst nach erneuter Freigabe werden Code und Tests angepasst.
5. **Umsetzung nur für Freigegebenes.** Code und Tests nennen die Anforderungs- und Use-Case-IDs, die sie umsetzen bzw. prüfen.

## 2. Kennungen (IDs)

| Präfix | Artefakt | Beispiel | Ort |
|---|---|---|---|
| `B-nn` | Beitrag im Interview (sinngemäss, anonymisiert) | `B-07` | [Interview (anonymisiert)](../00-quellen/interview-anonymisiert.md) |
| `Q-INT-01-nn` | Verdichtete Aussage aus dem Interview; ab 100 dreistellig (`Q-INT-01-100`) | `Q-INT-01-05` | [Interview verdichtet](../00-quellen/interview-verdichtet.md) |
| `FA-<BER>-nn` | Funktionale Anforderung, `<BER>` = Bereich | `FA-AUF-02` | [Anforderungen](../10-anforderungen/anforderungen.md) |
| `NFA-<KAT>-nn` | Nicht-funktionale Anforderung, `<KAT>` = Qualitätsmerkmal | `NFA-DAT-01` | ebd. |
| `RB-<KAT>-nn` | Randbedingung | `RB-TEC-01` | ebd. |
| `A-nn` | Annahme (nicht durch eine Quelle belegt) | `A-03` | [Annahmen und offene Fragen](../10-anforderungen/annahmen-und-fragen.md) |
| `F-nn` | Offene Frage an den Auftraggeber | `F-04` | ebd. |
| `UC-nn` | Use Case | `UC-01` | [Use Cases](../20-use-cases/index.md) |
| `UC-nn.s` / `UC-nn.sx` | Schritt / Erweiterung eines Use Case | `UC-01.4`, `UC-01.4a` | im Use Case |
| `DM-<Entität>` | Entität des Datenmodells | `DM-Vorhaben` | [Datenmodell](../30-datenmodell/datenmodell.md) |
| `ADR-nnnn` | Architekturentscheidung | `ADR-0002` | [Entscheidungen](../40-architektur/entscheidungen/README.md) |

IDs werden **nie wiederverwendet**. Gestrichenes erhält den Status *Verworfen*.

## 3. Formulierung von Anforderungen

- Satzschablone (angelehnt an die Anforderungsschablone nach Rupp/SOPHIST):
  *«Die App muss | soll | kann ‹wem?› die Möglichkeit bieten, ‹Objekt› ‹Prozesswort›.»*
- **muss** = ausdrücklich verlangt; **soll** = gewünscht; **kann** = möglich, aber nicht verlangt.
  Die Verbindlichkeit richtet sich nach der Formulierung in der Quelle. Ist sie dort nicht erkennbar, wird sie als Annahme markiert.
- Jede Anforderung nennt mindestens eine **Quelle** (`Q-…`). Wo es keine gibt, steht eine **Annahme** (`A-…`).

## 3a. Use Cases formulieren

- Akteure heissen **«der Nutzer»** und **«das System»** (Q-INT-01-45). Keine Oberflächenbegriffe wie «Maske», «Knopf» oder «Bildschirm»; *wie* das System die Angaben anfordert, entscheidet die Umsetzung.
- Ausgearbeitete Use Cases nennen den **Umfang je Inkrement**; Code und Tests setzen nur diesen Umfang um.

## 4. Annahmen sichtbar machen

Was nicht direkt aus einer Quelle folgt, wird **im Text markiert**:

> ⚠️ **Annahme A-03:** Kurzbeschreibung

und in der [zentralen Liste](../10-anforderungen/annahmen-und-fragen.md) geführt (Status: offen / bestätigt / verworfen).
Eine bestätigte Annahme wird zur Quelle: Die Bestätigung des Auftraggebers wird als neuer Beitrag im Interview-Protokoll erfasst.

## 5. Use Cases

Notation nach **Alistair Cockburn, *Writing Effective Use Cases*** (Fully Dressed), in deutscher Fassung:
Ziel als aktive Verbalphrase, Ebene (☁️ Übersicht, 🌊 Benutzerziel, 🐟 Teilfunktion), Systemgrenze, Primärakteur,
Stakeholder und Interessen, Vor- und Nachbedingungen (Minimal- und Erfolgsgarantie), Auslöser, Hauptszenario,
Erweiterungen, Technologie- und Datenvariationen, offene Punkte, Rückverfolgbarkeit. Vorlage: [UC-Vorlage](../20-use-cases/vorlage.md).

## 6. Modelle (Mermaid)

- Alle Diagramme in **Mermaid**, direkt im Markdown. Sie werden auf GitHub und auf der Doku-Website dargestellt.
- Datenmodell: `classDiagram`. Entitätsnamen deutsch, im Singular und in Grossschreibung (`Vorhaben`, `Aufgabe`).
- Attribute mit fachlichem Typ (`Text`, `Datum`, `DatumZeit`, `JaNein`, `Link`, `Aufzählung`), keine Programmiersprachen-Typen.
- Use-Case-Diagramme: `flowchart` (Mermaid kennt keine UML-Use-Case-Diagramme). Akteure als Rechteck mit 👤, Use Cases als Stadionform `([ … ])`, Systemgrenze als `subgraph`.

## 7. Sprache

Artefakte auf Deutsch (Schweizer Rechtschreibung, «ss»). Code-Bezeichner später auf Englisch, mit Verweis auf die IDs.
