# Zielgerade

> 🌐 **Website mit Spezifikation und Rückverfolgbarkeit:** https://goerks.github.io/Zielgerade/  
> Anforderungen, Use Cases, Screens und die Spur vom Interview bis zum Bildschirm, automatisch erzeugt aus diesem Repository (ADR-0010).

Ein persönliches Werkzeug für **zeitlich begrenzte Vorhaben** – Ziel, Abschlusskriterien, Meilensteine, Aufgaben,
Termine, Kontakte, Dokumente – als native App für **iPhone, iPad und Mac**.

Gleichzeitig ein **Vorzeigebeispiel für das Lehrbeispiel**: Das Produkt entsteht mit **agentischer Entwicklung in Rollen**,
**Spec-driven Development**, **KI-gestützter Modellierung** und **Prototyping**. Der Weg wird im Repository mitdokumentiert.

## Stand

| | |
|---|---|
| Etappe | **1 – Spezifikation UC-01/UC-02** (Entwurf, wartet auf Freigabe) |
| Produktcode | noch keiner – erst nach freigegebener Spezifikation |
| Spike 01 | Teil A (Linux-Container) ✅ · Teil B (CI auf macOS) offen |

## Orientierung

| Ordner / Datei | Inhalt |
|---|---|
| [CLAUDE.md](CLAUDE.md) | Arbeitsregeln für Agenten |
| [.claude/agents/](.claude/agents/) | Rollen: Requirements Engineer, Requirements Manager, Modellierer |
| [docs/00-quellen/](docs/00-quellen/) | Interview-Protokoll (wortgetreu) und verdichtete Aussagen Q-INT-… |
| [docs/10-anforderungen/](docs/10-anforderungen/) | Anforderungsliste (FA, NFA, RB), Annahmen A-nn, Fragen F-nn |
| [docs/20-use-cases/](docs/20-use-cases/) | Use-Case-Übersicht mit Diagramm, eine Datei je Use Case (Cockburn) |
| [docs/30-datenmodell/](docs/30-datenmodell/) | Datenmodell (Mermaid) als Glossar, weitere Begriffe |
| [docs/40-architektur/](docs/40-architektur/) | arc42 und Entscheidungen (ADR) |
| [docs/50-prototyp/](docs/50-prototyp/) | Interaktiver Klickprototyp mit Styling-Varianten (Wegwerf) |
| [docs/60-traceability/](docs/60-traceability/) | Rückverfolgbarkeit, erzeugt von `tools/trace.py` |
| [docs/90-vorgehen/](docs/90-vorgehen/) | Vorgehen, Konventionen, Namensfindung, Protokoll |
| [spikes/](spikes/) | Technische Spikes (Wegwerf-Code) |
| [tools/](tools/) | Build-Container, Rückverfolgbarkeitsprüfung, Doku-Build |

Branch `archiv/explorativer-prototyp`: erster, code-first entstandener Prototyp vom 18.12.2026 – nur als Lern- und Vergleichsmaterial.

## Build-Container einrichten

```bash
tools/container-setup.sh                 # Swift 6.4.4 und XcodeGen 2.49.1 nach /opt
spikes/01-swift-durchstich/run.sh        # Durchstich prüfen
```

## Spezifikation prüfen und als Website bauen

```bash
python3 tools/trace.py          # Rückverfolgbarkeit prüfen, Matrix neu schreiben
pip install mkdocs-material     # einmalig
tools/docs-build.sh             # Website nach site/
```
