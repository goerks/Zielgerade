---
status: Entwurf
---

# Zielgerade

**Eine persönliche App für zeitlich begrenzte Vorhaben, entwickelt agentisch und spec-driven.**

Vorhaben wie eine Renovation im Eigentümergemeinschaft, eine Abschlussarbeit, ein neues Kurs oder die Reiseplanung haben ein Ziel, Fristen, Termine, Aufgaben, Kontakte und Dokumente und ein klares Ende. *Zielgerade* hilft, das Ziel zu beschreiben und die Eckpunkte festzuhalten, bis das Vorhaben im Ziel ist.

Zugleich ist das Projekt ein **Vorzeigebeispiel für das Lehrbeispiel**: Diese Website zeigt den ganzen Weg vom Interview über Anforderungen, Use Cases, Modelle und Architektur bis zum Prototyp, mit Rückverfolgbarkeit und Freigaben.

!!! warning "Status: Entwurf"
    Alle Inhalte sind **Entwürfe** und noch nicht vom Auftraggeber freigegeben. Umgesetzt wird erst nach Freigabe ([Konventionen](90-vorgehen/konventionen.md)).

## Aufbau

| Teil | Inhalt |
|---|---|
| [Quellen](00-quellen/interview-protokoll.md) | Interview wortgetreu und verdichtet: Woher kommt jede Anforderung? |
| [Anforderungen](10-anforderungen/anforderungen.md) | Funktional, nicht-funktional, Randbedingungen; dazu [Annahmen und offene Fragen](10-anforderungen/annahmen-und-fragen.md) |
| [Use Cases](20-use-cases/index.md) | Übersicht mit Diagramm; ausgearbeitet: UC-01, UC-02 (nach Cockburn) |
| [Datenmodell](30-datenmodell/datenmodell.md) | Entitäten und Attribute in Mermaid, zugleich Glossar |
| [Architektur](40-architektur/arc42.md) | arc42 mit Rahmenbedingungen und Entscheidungen (ADR) |
| [Prototyp](50-prototyp/index.md) | Klickbarer Prototyp mit drei Styling-Varianten |
| [Rückverfolgbarkeit](60-traceability/index.md) | Automatisch erzeugte Matrix und Prüfergebnis |
| [Vorgehen](90-vorgehen/vorgehen.md) | Rollen, Ablauf, Freigabe, Verbesserungsvorschläge |

## Der Weg in einem Bild

```mermaid
flowchart LR
    q["Interview<br/>Q-INT-01-nn"] --> a["Anforderungen<br/>FA · NFA · RB"]
    a --> u["Use Cases<br/>UC-nn"]
    u --> m["Datenmodell<br/>DM-…"]
    u --> p["Prototyp"]
    a --> r["Architektur<br/>arc42 · ADR"]
    u -. "nach Freigabe" .-> c["Code und Tests"]
    m -. "nach Freigabe" .-> c
```
