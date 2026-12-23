# ADR-0010: Öffentliche Projekt-Website aus der Spezifikation (GitHub Pages)

- **Status:** Entwurf · vorgeschlagen (Variante D vom Auftraggeber gewählt, B-72) · ergänzt 2026-12-21: Screens und Prototyp-Stellen automatisch zugeordnet, Navigation je Gerät
- **Datum:** 2026-12-21
- **Rolle:** Architekt (Agent)
- **Quellen:** Q-INT-01-79, Q-INT-01-85, Q-INT-01-86, Q-INT-01-87, Q-INT-01-88, Q-INT-01-89, ⚠️ A-48

## Kontext

Die Spezifikation und ihre Rückverfolgbarkeit sollen öffentlich sichtbar sein, als Lehrbeispiel für spec-driven Entwicklung (BL-01). Der Auftraggeber hat aus vier Prototypen die Variante D «Kombination» gewählt (B-72). Das wortgetreue Interview darf nicht auf die Website, und alle Interviewtexte müssen anonymisiert sein (Q-INT-01-87, Q-INT-01-88). Seit Q-INT-01-89 gibt es kein wortgetreues Interview mehr; es liegt nur noch sinngemäss und anonymisiert vor, ohne konkrete Projekte.

## Entscheid

1. **Erzeugt, nicht gepflegt:** `tools/website.py` erzeugt die Website bei jedem Push auf main und nach jedem CI-Lauf auf main aus der Spezifikation. Vorlage ist `website/index.html` (aus Variante D), die Daten stammen aus denselben Dokumenten wie `tools/trace.py`.
2. **Bereitstellung:** GitHub Actions (`.github/workflows/website.yml`) über `actions/deploy-pages`.
3. **Datenschutz:**
   - Das anonymisierte Interview `interview-anonymisiert.md` wird nicht gelesen.
   - Die verdichteten Aussagen (Q-INT) erscheinen anonymisiert, Beitragsnummern B-nn nur als Text (A-48).
   - Vor dem Bereitstellen prüft der Generator, ob ein Zitat aus dem Protokoll, eine E-Mail-Adresse oder ein Begriff der geheimen Sperrliste (`WEBSITE_SPERRLISTE`) enthalten ist. Wenn ja, bricht er ab, und es wird nichts bereitgestellt.
4. **Bildschirmfotos:** alle Fotos der UI-Tests, die neuesten aus dem Branch `ci-ergebnisse` (`neueste/`, dann `laeufe/` nach Zeitpunkt), sonst die Vorlage in `website/bilder/`. Die Zuordnung zu Use Case, Schritt und Anforderungen ergibt sich aus Fotoname und UI-Test (`tools/screens.py`, ⚠️ A-62); eine Liste von Hand gibt es nicht mehr.
5. **Prototyp-Stellen:** Die Spec-Hinweise der Prototypen (`prototyp.html`, `inkrement-3.html`) erscheinen in der Spur jeder Kennung (Spalte «Prototyp») und auf der Seite «Prototypen», mit Link auf die Zeile im Quelltext. Die Prototypen selbst sind (noch) nicht auf der Website.
6. **Prüfung:** `tools/trace.py` prüft Fotonamen und die Kennungen in den UI-Tests (Fehler, wenn es sie nicht gibt), Spec-Hinweise der Prototypen (Warnung) und ob jede freigegebene funktionale Anforderung einen Screen hat (Warnung), und schreibt die Tabelle «Anforderung → Screens».
7. **Navigation je Gerät:** iPhone mit Tab-Leiste unten und Menü als Blatt; iPad mit schmaler Seitenleiste auch im Hochformat; Mac mit Seitenleiste und Tastatur («/» oder ⌘K für die Suche). Spurdiagramm als Grafik, auf schmalen Breiten als Liste.

## Betrachtete Alternativen

| Alternative | Bewertung |
|---|---|
| Bestehende MkDocs-Website (ADR-0006) öffentlich stellen | Enthält das ganze Repository samt Protokoll; keine Spur-Darstellung. |
| Varianten A, B oder C einzeln | Siehe B-68: A ohne roten Faden, B schlecht zum Nachschlagen, C ohne Nachschlagen einzelner Kennungen. |
| Website von Hand pflegen | Veraltet sofort; widerspricht der Idee der Rückverfolgbarkeit. |

## Konsequenzen

- Die Website kann nicht vom Stand der Spezifikation abweichen.
- **Das Repository selbst ist öffentlich.** Damit ist das wortgetreue Protokoll unabhängig von der Website einsehbar, auch in der Git-Geschichte. Ob und wie es aus der Öffentlichkeit genommen wird, entscheidet der Auftraggeber (F-29).
