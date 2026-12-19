# ADR-0006: Spezifikation als Doku-Website (MkDocs)

- **Status:** Entwurf · vorgeschlagen
- **Datum:** 2026-12-19
- **Rolle:** Koordinator (Vorschlag)
- **Quellen:** Q-INT-01-28

## Kontext

Die Spezifikation soll mit Studierenden geteilt werden können (Webseite oder Dokument). Sie liegt als Markdown mit Mermaid-Diagrammen im Repository.

## Entscheid (Vorschlag)

- **MkDocs mit Material-Theme** erzeugt aus `docs/` eine statische Website, inklusive Mermaid-Diagrammen, Suche und dem interaktiven Prototyp.
- Der Status (Entwurf/Freigegeben) ist auf jeder Seite sichtbar.
- **Veröffentlichung**, je nach Entscheid des Auftraggebers:
  1. **GitHub Pages**: am einfachsten, aber bei privaten Repositories nur mit kostenpflichtigem GitHub-Plan; oder das Repository wird öffentlich.
  2. **ZIP der Website** als Download aus der CI, für Moodle o. ä.
  3. **PDF** für einen festen Stand, z. B. je Baseline.

## Betrachtete Alternativen

| Alternative | Bewertung |
|---|---|
| Nur GitHub-Ansicht der Markdown-Dateien | Funktioniert sofort (auch Mermaid), aber nur mit Zugriff auf das Repository |
| Word/PDF-Dokument von Hand | Veraltet schnell, schlecht verlinkbar |

## Konsequenzen

- `mkdocs.yml` und `tools/docs-build.sh` im Repository; Build im Container prüfbar.
- Offene Frage an den Auftraggeber: Welcher Veröffentlichungsweg?
- **Risiko Lebensdauer:** Material for MkDocs wird gemäss Hinweis des Projekts ab 5. Mai 2027 nicht mehr gepflegt; als Nachfolger wird Zensical genannt. Da die Inhalte reines Markdown mit Mermaid sind, ist ein Wechsel mit geringem Aufwand möglich. Wird vor diesem Datum neu beurteilt.
