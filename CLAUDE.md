# Zielgerade – Arbeitsregeln für Agenten

Persönliche App für zeitlich begrenzte Vorhaben (iPhone, iPad, Mac) und zugleich ein Lehrbeispiel
für agentische, spec-driven Entwicklung. Sprache aller Artefakte: Deutsch (Schweiz, «ss»).

## Unverrückbare Regeln

1. **Spec-driven:** Kein Produktcode und keine Produkttests ohne **freigegebene** Spezifikation.
   Spikes (`spikes/`) und Prototypen (`docs/50-prototyp/`) sind ausgenommen und als Wegwerf-Code gekennzeichnet.
2. **Status:** Alles, was ein Agent erstellt oder ändert, hat den Status **Entwurf**. Freigeben kann nur der Auftraggeber.
   Ändert sich ein freigegebenes Artefakt, wird es wieder zum Entwurf (Vermerk «Änderung von vX»).
3. **Keine stillen Annahmen:** Was nicht aus einer Quelle (`docs/00-quellen/`) folgt, wird als Annahme `A-nn` markiert
   und in `docs/10-anforderungen/annahmen-und-fragen.md` geführt. Unklares wird als Frage `F-nn` gestellt.
4. **Rückverfolgbarkeit:** IDs gemäss `docs/90-vorgehen/konventionen.md`. Nach jeder Änderung an der Spezifikation
   `python3 tools/trace.py` ausführen. Die Prüfung muss fehlerfrei durchlaufen.
5. **Keine echten Projektdaten** des Auftraggebers in Agenten-Arbeit, Tests oder Beispielen.
6. **Aussagen nur anonymisiert ablegen** (Q-INT-01-89): Interviewbeiträge werden sinngemäss und stark anonymisiert
   in `docs/00-quellen/interview-anonymisiert.md` geführt, nie wortgetreu. Konkrete Projekte, Personen, Orte,
   Organisationen und der Beruf des Auftraggebers werden durch allgemeine Kategorien ersetzt
   (z. B. «Bauvorhaben», «Lehrtätigkeit», «Weiterbildung», «Reiseplanung»). Die Sperrliste
   (`tools/sperrliste.py`, Begriffe nur im Secret bzw. in der lokalen Datei `.sperrliste`) prüft das in `trace.py`.

## Rollen

Definiert in `.claude/agents/`: `requirements-engineer`, `requirements-manager`, `modellierer`.
Weitere Rollen (Architekt, UX/Prototyper, Entwickler, Tester, Reviewer) folgen mit der Umsetzung,
siehe `docs/90-vorgehen/vorgehen.md`.

## Wichtige Orte

| Was | Wo |
|---|---|
| Quellen (Interview) | `docs/00-quellen/` |
| Anforderungen, Annahmen, Fragen | `docs/10-anforderungen/` |
| Use Cases | `docs/20-use-cases/` |
| Datenmodell und Glossar | `docs/30-datenmodell/` |
| Architektur (arc42, ADR) | `docs/40-architektur/` |
| Prototyp | `docs/50-prototyp/` |
| Rückverfolgbarkeit | `docs/60-traceability/` (erzeugt von `tools/trace.py`) |
| Vorgehen, Konventionen | `docs/90-vorgehen/` |
| Build-Container | `tools/container-setup.sh`, `source tools/env.sh` |
| Doku-Website | `mkdocs.yml`, `tools/docs-build.sh` |
