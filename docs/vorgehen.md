# Vorgehen – Vorschlag

> **Status: Vorschlag zur Diskussion.** Die offenen Fragen stehen am Schluss. Rollen, Notationen und Ablauf werden zu Beginn von Etappe 0 gemeinsam festgelegt.

Das Projekt hat zwei Ziele:

1. **Produkt:** ein persönliches Werkzeug für zeitlich begrenzte Vorhaben ([Interview](quellen/2026-12-18-interview.md)).
2. **Vorzeigebeispiel für das Lehrbeispiel:** Es zeigt nachvollziehbar, wie ein Produkt mit **agentischer Entwicklung in Rollen**, **Spec-driven Development**, **KI-gestützter Modellierung** und **Prototyping** entsteht (Q-INT-01-18).

Für das zweite Ziel gilt: **Der Weg ist genauso Ergebnis wie die App.** Jede Etappe hinterlässt deshalb nachvollziehbare Artefakte im Repository.

## Rollen

| Rolle | Wer | Aufgabe | Ergebnis |
|---|---|---|---|
| **Auftraggeber / Product Owner** | Mensch | Ziele setzen, Fragen beantworten, Specs freigeben, auf Geräten testen, abnehmen | Freigaben, Rückmeldungen |
| **Koordinator** | Agent (Hauptsitzung) | Etappe planen, Rollen beauftragen, Ergebnisse zusammenführen, Protokoll führen | Etappenplan, Protokoll |
| **Requirements Engineer** | Agent | Anforderungen aus den Quellen ableiten, Interviews vorbereiten, Akzeptanzkriterien formulieren | `specs/` |
| **Modellierer** | Agent | Domänen-, Kontext- und Zustandsmodelle ableiten und mit den Specs abgleichen | `models/` |
| **Architekt** | Agent | Technische Struktur, Schnittstellen zu Apple-Frameworks, ADRs | `docs/entscheidungen/` |
| **Prototyper** | Agent | Klick-Prototypen und Spikes, um offene Fragen früh zu klären | `prototypen/`, `spikes/` |
| **Entwickler** | Agent | Umsetzung gegen freigegebene Specs | Code |
| **Tester** | Agent | Tests aus den Akzeptanzkriterien ableiten (unabhängig vom Entwickler), CI pflegen | Tests, CI-Berichte |
| **Reviewer** | Agent, ohne Vorwissen | Prüft Code gegen Spec und Modell, sucht Lücken und Widersprüche | Review-Befunde |

Umsetzung: Die Agentenrollen werden als **Subagenten von Claude Code** definiert (`.claude/agents/<rolle>.md`), jeweils mit Auftrag, erlaubten Werkzeugen und erwarteten Ergebnissen. Der Reviewer erhält bewusst nur Spec und Code, nicht die Überlegungen des Entwicklers. So entsteht ein unabhängiger Blick.

## Spec-driven: Regeln

1. **Kein Produktcode ohne freigegebene Spezifikation.** Ausnahmen sind Spikes und Prototypen; sie sind als Wegwerf-Code gekennzeichnet.
2. **Durchgängige IDs:** Quelle `Q-…` → Anforderung `REQ-…` → Akzeptanzkriterium `AK-…` → Test → Commit.
3. **Akzeptanzkriterien sind ausführbar gedacht.** Formuliert als Szenarien (Gegeben / Wenn / Dann), aus denen der Tester automatische Tests ableitet.
4. **Bei Widersprüchen wird zuerst die Spec geändert, erst danach der Code.** Der Reviewer prüft die Übereinstimmung.

## KI-gestützte Modellierung

- Modelle liegen als **Text** im Repository (z. B. Mermaid). Dadurch sind sie versioniert, vergleichbar und für Agenten les- und schreibbar.
- Der Modellierer leitet Modelle aus Quellen und Specs ab. Der Mensch prüft sie. Der Reviewer prüft später, ob Modell und Code übereinstimmen.
- Geplante Modelle: **Kontextdiagramm** (App, Kalender, Erinnerungen, Kontakte, Dateien, Mail, iCloud), **Domänenmodell** (Vorhaben, Ziel, Kriterium, Meilenstein, Aufgabe …), **Zustandsmodell** (Lebenszyklus eines Vorhabens), **Abgleichsregeln** (App ↔ Kalender/Erinnerungen).

## Prototyping – drei Arten

| Art | Zweck | Beispiel in diesem Projekt |
|---|---|---|
| **Explorativer Prototyp** | Problemraum verstehen, schnell etwas Greifbares haben | Branch `archiv/explorativer-prototyp`: Am 18.12. entstand eine komplette erste App «code-first», ohne Spec. Wird nicht weiterentwickelt, liefert aber Lernstoff und einen **Vergleich code-first ↔ spec-first** |
| **UI-Prototyp** | Bedienung klären, bevor programmiert wird | Klickbare Bildschirme für iPhone und Mac mit Beispieldaten |
| **Technischer Spike** | Technische Machbarkeit prüfen | [Spike 01 – Swift-Durchstich](../spikes/01-swift-durchstich/README.md) |

## Ablauf einer Etappe

```
1. Klärung        Mensch + Requirements Engineer: offene Fragen, Ziele der Etappe
2. Spezifikation  Requirements Engineer, Modellierer, Architekt      → specs/, models/, ADRs
   ── Gate 1: Freigabe der Spec durch den Menschen ──
3. Prototyp       (bei Bedarf) Prototyper                            → prototypen/
4. Umsetzung      Entwickler und Tester parallel                     → Code, Tests
5. Review         Reviewer (unabhängig)                              → Befunde, Korrekturen
6. Integration    CI grün, Screenshots geprüft                        → «bereit zum Testen»
   ── Gate 2: Test auf Geräten und Abnahme durch den Menschen ──
7. Rückblick      Koordinator: Protokoll, Kennzahlen, Lehren          → docs/protokoll/
```

Zwischen Gate 1 und Gate 2 arbeitet der Koordinator selbständig (Q-INT-01-15).

## Nachvollziehbarkeit für das Lehrbeispiel

Pro Etappe ein Protokoll in `docs/protokoll/` mit:

- Auftrag, beteiligte Rollen, wichtigste Entscheidungen
- Kennzahlen: Dauer, Anzahl Iterationen, CI-Läufe, Befunde des Reviewers, vom Menschen gefundene Fehler
- Lehren: Was hat die Spec verhindert? Wo hat der Agent geirrt? Wo musste der Mensch eingreifen?

## Etappenplan (angepasst)

| Etappe | Inhalt |
|---|---|
| **0 Grundlagen** | Name, Repository, Vorgehen festlegen, Rollen definieren, Spike 01 Teil B (CI auf macOS) |
| **1 Fundament** | Specs und Modelle für Vorhaben, Ziel, Kriterien, Meilensteine, Aufgaben, Journal, Agenda → Umsetzung |
| **1b iCloud** | Abgleich zwischen den Geräten (braucht kostenpflichtiges Developer-Konto) |
| **2 Kalender & Erinnerungen** | Termine, Deadlines, Arbeitsblöcke, Aufgaben ↔ Apple-Apps |
| **3 Kontakte, Dokumente, Mails** | Adressbuch, Projektkontakte, Projektordner, Mail-Links |
| **4 Überblick & Komfort** | Zeitachse, Widgets, Siri/Kurzbefehle |
| **5 Vorlagen & Ziel-Assistent** | Interview «Wie starte ich ein Vorhaben?», Vorlagen, optional Apple-KI |

## Offene Fragen an den Auftraggeber

1. **Rollen:** Passt der Rollenschnitt? Fehlt eine Rolle (z. B. UX-Designer separat vom Prototyper) oder ist eine überflüssig?
2. **Spec-Notation:** User Stories mit Gherkin-Szenarien? Use Cases? Eine eigene Vorlage aus der Lehre?
3. **Modell-Notation:** Mermaid (wird auf GitHub direkt dargestellt) oder PlantUML/UML?
4. **Öffentlichkeit:** Soll das Repository für das Lehrbeispiel später **öffentlich** werden? Das hat Folgen für Beispieldaten, Interview-Quelle und die Kosten der macOS-Minuten (öffentliche Repositories sind gratis).
5. **Sprache:** Artefakte auf Deutsch (Vorschlag), Code-Bezeichner auf Englisch?
