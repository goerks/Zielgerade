---
status: Entwurf
version: 0.1
---

# Spec-Explorer (Prototyp einer Doku-Website)

> **Status: Entwurf** · Wegwerf-Prototyp (kein Produktcode) · Version 0.1 · Ergänzt [ADR-0006](../40-architektur/entscheidungen/0006-doku-website.md) um die Frage, wie die Doku-Website die Rückverfolgbarkeit und die Mock-Screens zeigen könnte.

<a href="spec-explorer.html" target="_blank"><b>▶︎ Spec-Explorer öffnen</b></a> (neues Fenster)

## Idee

Eine einzige Seite, **erzeugt aus der Spezifikation**, mit drei Ansichten:

| Ansicht | Was zu sehen ist |
|---|---|
| **Spezifikation** | Liste aller Kennungen (Anforderungen, Use Cases, Datenmodell, Annahmen, Fragen, Quellen, Mock-Screens) mit Suche. Je Kennung Wortlaut, Status und die **Kette Quelle → Annahme/Frage → Anforderung → Use Case → Datenmodell → Mock-Screen**, direkt und über eine Zwischenstufe. Bei Use Cases der Ablauf mit Angabe, welcher Schritt in welchem Mock umgesetzt ist. Rechts der passende Mock-Screen; die betroffenen Elemente leuchten auf. |
| **Abdeckung** | Matrix Anforderung × Mock-Screen mit Kennzahlen, z. B. «freigegebene FA mit Mock», Filter «nur Lücken». |
| **Screens** | Alle Mock-Screens nebeneinander, mit einblendbaren Spec-Hinweisen; jeder Hinweis führt zurück in die Spezifikation. |

## Wie die Seite entsteht

- `python3 tools/spec-explorer.py` liest `docs/` (gleiche Logik wie die Spec-Hinweise im Klick-Prototyp, `tools/prototyp-spec.py`) und die Mock-Definition `tools/spec-explorer/mocks.json`, und schreibt `docs/50-prototyp/spec-explorer.html`.
- Jedes Element eines Mock-Screens nennt die Kennungen, die es umsetzt. Eine Kennung, die es in der Spezifikation nicht gibt, ist ein **Fehler** (Rückgabewert 1).
- `tools/docs-build.sh` erzeugt die Seite bei jedem Build neu; sie zeigt also nie veraltete Texte.
- Die Mock-Screens zeigen den Stand UC-01 v1.1, UC-02 v1.2 und UC-12 v1.0. Beispieldaten sind fiktiv.

## Fragen an den Auftraggeber

1. Soll der Spec-Explorer die MkDocs-Seiten **ergänzen** (wie jetzt) oder die Einstiegsseite der Doku-Website werden?
2. Sollen die Mock-Screens **Wireframes** bleiben (schnell, neutral) oder Ausschnitte aus dem Klick-Prototyp bzw. Bildschirmfotos der App zeigen?
3. Soll die Mock-Abdeckung in `tools/trace.py` als **Prüfung** einfliessen, z. B. «jede freigegebene FA hat einen Mock»?
