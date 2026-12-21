---
status: Entwurf
version: 0.2
---

# Vorgehen

> **Status: Entwurf** · Version 0.2 · Ersetzt den Vorschlag aus Version 0.1 und berücksichtigt den Auftrag vom 19.12.2026 (B-21, Q-INT-01-21 bis Q-INT-01-33).

Das Projekt hat zwei Ziele:

1. **Produkt:** ein persönliches Werkzeug für zeitlich begrenzte Vorhaben.
2. **Lehrbeispiel-Vorzeigebeispiel:** Es zeigt nachvollziehbar, wie ein Produkt mit **agentischer Entwicklung in Rollen**, **Spec-driven Development**, **KI-gestützter Modellierung** und **Prototyping** entsteht (Q-INT-01-18).

Darum gilt: **Der Weg ist genauso Ergebnis wie die App.**

## 1. Artefakte (orientiert am Unified Process)

| Artefakt (UP) | Hier | Verantwortliche Rolle |
|---|---|---|
| Stakeholder-Anfragen | [Interview-Protokoll](../00-quellen/interview-protokoll.md) (wortgetreu, Q-INT-01-29) und [Interview verdichtet](../00-quellen/interview-verdichtet.md) | Koordinator |
| Ergänzende Spezifikation und Anforderungsliste | [Anforderungen](../10-anforderungen/anforderungen.md): funktional, nicht-funktional, Randbedingungen (Q-INT-01-22) | Requirements Engineer |
| Use-Case-Modell | [Use Cases](../20-use-cases/index.md) nach Cockburn | Requirements Engineer |
| Domänenmodell und Glossar | [Datenmodell](../30-datenmodell/datenmodell.md), [Glossar](../30-datenmodell/glossar.md) | Modellierer |
| Software-Architekturdokument | [arc42](../40-architektur/arc42.md) mit [ADR](../40-architektur/entscheidungen/README.md) | Koordinator, später Architekt |
| UI-Prototyp | [Prototyp](../50-prototyp/index.md) | Koordinator, später UX/Prototyper |
| CRUD-Matrix (Use Cases × Datenobjekte) | [CRUD-Matrix](../30-datenmodell/crud-matrix.md), von Hand geführt, von `tools/trace.py` geprüft | Requirements Engineer |
| Rückverfolgbarkeit | [Matrix](../60-traceability/index.md), erzeugt von `tools/trace.py` | Requirements Manager |
| Iterationsplan und -bewertung | [Protokoll](protokoll/README.md) | Koordinator |

## 2. Rollen

### Jetzt aktiv (Spezifikation)

| Rolle | Wer | Aufgabe |
|---|---|---|
| **Auftraggeber / Product Owner** | Mensch | Fragen beantworten, Spezifikation und Prototyp prüfen, korrigieren, **freigeben** |
| **Koordinator** | Agent (Hauptsitzung) | Plant, beauftragt die Rollen, führt zusammen, pflegt Protokoll, arc42 und Prototyp |
| **Requirements Engineer** | Agent, [Definition](https://github.com/goerks/Zielgerade/blob/main/.claude/agents/requirements-engineer.md) | Anforderungen und Use Cases aus den Quellen; Annahmen und Fragen sichtbar machen |
| **Requirements Manager** | Agent, [Definition](https://github.com/goerks/Zielgerade/blob/main/.claude/agents/requirements-manager.md) | Prüft Eindeutigkeit, Rückverfolgbarkeit, Status; Auswirkungsanalyse bei Änderungen. Ändert selbst nichts. |
| **Modellierer** | Agent, [Definition](https://github.com/goerks/Zielgerade/blob/main/.claude/agents/modellierer.md) | Datenmodell und Diagramme in Mermaid; hält Modell, Glossar und Spezifikation konsistent |

### Ab der Umsetzung (nach Freigabe)

| Rolle | Aufgabe | Warum eigene Rolle |
|---|---|---|
| **Architekt** | Ebene 2 der Bausteinsicht, Laufzeitsichten, ADR (z. B. Datenhaltung) | Entscheidungen getrennt von der Umsetzung treffen |
| **UX / Prototyper** | Prototyp verfeinern, Gestaltung festlegen (Farbwelt, Symbole) | Bedienung früh erlebbar machen |
| **Entwickler** | Kern und Oberfläche aus freigegebenen Use Cases umsetzen | – |
| **Tester** | Tests **aus den Use-Case-Schritten** ableiten (z. B. ein Test je Hauptszenario und Erweiterung), unabhängig vom Entwickler | Vier-Augen-Prinzip: Tests prüfen die Spec, nicht den Code |
| **Reviewer** | Prüft Code gegen Spec ohne Vorwissen aus der Umsetzung | Unabhängiger Blick |

## 3. Status und Freigabe

Details: [Konventionen](konventionen.md#1-status-und-freigabe).

```mermaid
stateDiagram-v2
    [*] --> Entwurf : Agent erstellt
    Entwurf --> Entwurf : Korrektur durch Agent
    Entwurf --> Freigegeben : Auftraggeber gibt frei
    Freigegeben --> Entwurf : Änderung nötig (Auswirkungsanalyse durch RM)
    Entwurf --> Verworfen : Auftraggeber verwirft
    Freigegeben --> [*]
```

## 4. Ablauf je Use Case

```mermaid
flowchart TB
    k["1 Klärung<br/>Fragen F-nn, Annahmen A-nn"] --> s["2 Spezifikation<br/>Anforderungen, Use Case, Modell, Prototyp"]
    s --> rm["3 Prüfung Requirements Manager<br/>tools/trace.py + inhaltliche Prüfung"]
    rm --> g1{"Gate 1<br/>Freigabe durch Auftraggeber"}
    g1 -- "Korrekturen" --> s
    g1 -- "freigegeben, Baseline-Tag" --> u["4 Umsetzung in Eigenregie<br/>Kern, Oberfläche, Tests aus Use-Case-Schritten"]
    u --> r["5 Review + CI<br/>Build, Tests, Screenshots"]
    r --> g2{"Gate 2<br/>Test auf Geräten, Abnahme"}
    g2 -- "Fehler" --> u
    g2 -- "abgenommen" --> p["6 Protokoll<br/>Kennzahlen, Lehren"]
```

Zwischen Gate 1 und Gate 2 arbeitet der Koordinator selbständig (Q-INT-01-15, Q-INT-01-26).

**Änderung an einem freigegebenen Use Case:** Der Requirements Manager ermittelt über die Rückverfolgbarkeit alle betroffenen Anforderungen, Modelle, Code-Teile und Tests. Das Geänderte wird wieder zum Entwurf und durchläuft Gate 1 erneut. Danach werden Code und Tests **aus der Spezifikation neu abgeleitet**, nicht von Hand nachgeflickt.

## 5. Prototyping

| Art | Zweck | In diesem Projekt |
|---|---|---|
| Explorativer Prototyp | Problemraum erkunden | Branch `archiv/explorativer-prototyp` (code-first, 18.12.); Vergleichsmaterial code-first ↔ spec-first |
| UI-Prototyp | Bedienung erleben, bevor programmiert wird | [Prototyp zu UC-01 und UC-02](../50-prototyp/index.md) mit Styling-Varianten |
| Technischer Spike | Machbarkeit prüfen | [Spike 01](https://github.com/goerks/Zielgerade/tree/main/spikes/01-swift-durchstich) (Q-INT-01-20) |

## 6. Veröffentlichung für Lernende

Die gesamte Spezifikation wird als **Doku-Website** erzeugt (MkDocs, [ADR-0006](../40-architektur/entscheidungen/0006-doku-website.md)): `tools/docs-build.sh`. Der Veröffentlichungsweg (GitHub Pages, ZIP, PDF) ist noch zu entscheiden.

## 7. Vorschläge zur Verbesserung des Prozesses (Q-INT-01-33)

| Nr. | Vorschlag | Nutzen |
|---|---|---|
| V-1 | **Freigabe über Pull Requests:** Jede Spezifikationsrunde ist ein Pull Request. Kommentare im PR = Korrekturen, *Approve* = Freigabe. Der Agent trägt danach den Status ein und setzt den Baseline-Tag. | Freigaben sind dokumentiert und datiert; Lernende sehen den Diskurs |
| V-2 | **Freigabe je Use Case** statt der ganzen Liste: Anforderungen werden mit «ihrem» Use Case freigegeben. | Schnellere Umsetzung, kleinere Reviews |
| V-3 | **Tests aus Use-Case-Schritten:** Jeder Schritt und jede Erweiterung erhält mindestens einen Test, benannt nach der ID (`test_UC01_9a_endeOhneDatum`). | Lückenlose Prüfung, Rückverfolgbarkeit bis in den Test |
| V-4 | **Trace-Prüfung in der CI:** `tools/trace.py` läuft bei jedem Push; ein Fehler bricht den Build ab. | Spezifikation bleibt konsistent |
| V-5 | **Annahmen-Sprechstunde:** Offene Annahmen und Fragen werden zu Beginn jeder Runde gebündelt beantwortet (kurz, z. B. 15 Minuten per Sprachnachricht). | Annahmen veralten nicht |
| V-6 | **Kennzahlen je Etappe** im Protokoll: Dauer, Anzahl Iterationen, Befunde RM/Reviewer, Fehler beim Gerätetest. | Material für das Lehrbeispiel |
