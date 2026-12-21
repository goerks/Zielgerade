# ADR-0005: Spec-driven nach Artefakten des Unified Process

- **Status:** Entwurf · Entscheid im Gespräch getroffen (B-21), Dokument noch nicht freigegeben
- **Datum:** 2026-12-19
- **Rolle:** Auftraggeber (Entscheid), Koordinator (Ausgestaltung)
- **Quellen:** Q-INT-01-21 bis Q-INT-01-31

## Kontext

Das Projekt soll als Lehrbeispiel zeigen, wie agentische Entwicklung mit klaren Artefakten und Freigaben funktioniert. Der Auftraggeber will vor der Umsetzung prüfen und freigeben.

## Entscheid

- Artefakte nach dem Unified Process:
  - Anforderungsliste (funktional, nicht-funktional, Randbedingungen)
  - Use-Case-Modell (Übersicht und Use Cases nach Cockburn)
  - Datenmodell als Glossar
  - Architektur nach arc42
- Status **Entwurf → Freigegeben** je Artefakt und je Eintrag; umgesetzt wird nur Freigegebenes.
- Umsetzung **je Use Case**. Änderungen an Freigegebenem werden über die Rückverfolgbarkeit in Code und Tests nachgeführt.
- Modelle in **Mermaid**; Rollen **Requirements Engineer**, **Requirements Manager**, **Modellierer**.

## Betrachtete Alternativen

| Alternative | Grund für die Ablehnung |
|---|---|
| Code-first mit nachträglicher Dokumentation | Gerade das soll im Lehrbeispiel kontrastiert werden (siehe explorativer Prototyp) |
| User Stories mit Gherkin statt Use Cases | Vom Auftraggeber nicht gewählt; Gherkin-Szenarien können später aus Use-Case-Schritten für Tests abgeleitet werden |

## Konsequenzen

- Vor jeder Umsetzung braucht es eine Freigaberunde; das verlangsamt den Start, macht aber Änderungen beherrschbar.
- Die Rückverfolgbarkeit wird werkzeuggestützt geprüft (`tools/trace.py`).
