# Vorhaben *(Arbeitstitel – Name wird gesucht, siehe [Namensfindung](docs/namensfindung.md))*

Ein persönliches Werkzeug für **zeitlich begrenzte Vorhaben** – Ziel, Abschlusskriterien, Meilensteine, Aufgaben,
Termine, Kontakte, Dokumente – als native App für **iPhone, iPad und Mac**.

Gleichzeitig ein **Vorzeigebeispiel für das Lehrbeispiel**: Das Produkt entsteht mit **agentischer Entwicklung in Rollen**,
**Spec-driven Development**, **KI-gestützter Modellierung** und **Prototyping**. Der Weg wird im Repository mitdokumentiert.

## Stand

| | |
|---|---|
| Etappe | **0 – Grundlagen** (Name, Vorgehen, technischer Durchstich) |
| Produktcode | noch keiner – erst nach freigegebener Spezifikation |
| Spike 01 | Teil A (Linux-Container) ✅ · Teil B (CI auf macOS) offen |

## Orientierung

| Ordner / Datei | Inhalt |
|---|---|
| [docs/quellen/](docs/quellen/) | Rohquellen, z. B. das [Erstinterview](docs/quellen/2026-12-18-interview.md) |
| [docs/vorgehen.md](docs/vorgehen.md) | Rollen, Spec-Regeln, Modellierung, Prototyping, Ablauf einer Etappe *(Vorschlag)* |
| [docs/entscheidungen/](docs/entscheidungen/) | Architektur- und Vorgehensentscheidungen (ADR) |
| [docs/namensfindung.md](docs/namensfindung.md) | Kriterien, Kandidaten, Empfehlung |
| [docs/protokoll/](docs/protokoll/) | Protokoll pro Etappe |
| [specs/](specs/) | Spezifikationen *(ab Etappe 1)* |
| [models/](models/) | Modelle *(ab Etappe 1)* |
| [spikes/](spikes/) | Technische Spikes (Wegwerf-Code) |
| [tools/](tools/) | Einrichtung des Build-Containers |

Branch `archiv/explorativer-prototyp`: erster, code-first entstandener Prototyp vom 18.12.2026 – nur als Lern- und Vergleichsmaterial.

## Build-Container einrichten

```bash
tools/container-setup.sh                 # Swift 6.4.4 und XcodeGen 2.49.1 nach /opt
spikes/01-swift-durchstich/run.sh        # Durchstich prüfen
```
