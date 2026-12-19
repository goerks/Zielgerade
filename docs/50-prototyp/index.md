---
status: Entwurf
version: 0.1
---

# Prototyp zu UC-01 und UC-02

> **Status: Entwurf** · Wegwerf-Prototyp (kein Produktcode) · Quellen: Q-INT-01-25 (interaktiver Prototyp für das UI-Gefühl), Q-INT-01-32 (Styling-Varianten)

<a href="prototyp.html" target="_blank"><b>▶︎ Prototyp öffnen</b></a> (neues Fenster; auf dem iPhone bildschirmfüllend, Steuerung über «⚙︎ Prototyp»)

Auf dem iPhone auch als privates Claude-Artifact: <https://claude.ai/artifact/6yHWCpcdDnSSmsbnJEesUo> (nur für den Auftraggeber sichtbar)

## Zweck

- **UC-01 Vorhaben aufsetzen** und **UC-02 Eckpunkte eines Vorhabens erfassen** zum Anfassen, bevor programmiert wird.
- **Spec-Hinweise** (einblendbar) zeigen an jedem Bildschirmelement, welcher Use-Case-Schritt, welche Anforderung oder welche Annahme dahintersteht.
- Drei **Styling-Varianten** für Farbwelt und App-Symbol zum Vergleichen.

Der Prototyp speichert nichts. Die Beispieldaten sind fiktiv, angelehnt an die Beispiele aus dem Interview.

## Abläufe

| Ablauf | Use-Case-Schritte | Was zu sehen ist |
|---|---|---|
| Hauptszenario «Neues Vorhaben» | UC-01.1 bis UC-01.10 | Assistent in vier Schritten: Bezeichnung, Ziel mit Leitfragen (⚠️ A-06), Abschlusskriterien, geplantes Ende; danach Angebot, Eckpunkte zu erfassen |
| Bezeichnung fehlt | UC-01.3a | Hinweis, kein Speichern (⚠️ A-09) |
| Ziel noch nicht formulierbar | UC-01.5a | «Ziel später formulieren», Kennzeichnung «Ziel noch offen» (⚠️ A-08) |
| Ende ist ein Ereignis | UC-01.9a | «Kein festes Datum» oder «Ungefähr» (⚠️ A-11) |
| Abbrechen | UC-01 \*a, UC-02 \*a | Rückfrage «Eingaben verwerfen?» (⚠️ A-10) |
| Hauptszenario «Eckpunkt hinzufügen» | UC-02.1 bis UC-02.6 | Auswahl Aufgabe / Frist / Termin (⚠️ A-14), passende Angaben, chronologische Anzeige (⚠️ A-12) |
| Aufgabe ohne Datum | UC-02.5a | Fälligkeitsdatum ausschaltbar, Anzeige unter «Ohne Datum» |
| Termin online | UC-02.5b | Link-Feld, Schaltfläche «Online-Sitzung öffnen» |
| Pflichtangabe fehlt | UC-02.5c | Hinweis, kein Speichern (⚠️ A-13) |

## Styling-Varianten

| Variante | Farbwelt | App-Symbol | Wirkung |
|---|---|---|---|
| **Zielflagge** | Blau → Türkis, helle Flächen | Etappen als Punkte auf einer Linie, am Ende die Zielflagge | ruhig, sachlich, gut lesbar |
| **Alpenglühen** | Orange → Rot → Violett, warme helle Flächen | Abendrot über einem Grat, Flagge auf dem Gipfel | warm, persönlich, Schweizer Bezug |
| **Zielband** | Dunkel mit Signalgrün | Laufbahn, die in die Zielgerade mündet, mit Zielband | sportlich, kontrastreich, auffällig |

Die Varianten lassen sich mischen, z. B. das Symbol der einen mit der Farbwelt der anderen. Der Entscheid fliesst als ADR in die Architektur ein (arc42, Kapitel 8).

## Fragen an den Auftraggeber zum Prototyp

1. Passt der **Assistent mit einer Frage pro Bildschirm** (UC-01), oder lieber alles auf einer Seite?
2. Sind die **Leitfragen** beim Ziel hilfreich (⚠️ A-06, F-01)?
3. Welche **Styling-Variante** (oder welche Mischung)?
4. Die Oberfläche spricht neutral («Was soll … erreicht werden?»). Lieber **du**-Form?
