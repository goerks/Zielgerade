---
status: Entwurf
version: 0.2
---

# Prototyp zu UC-01, UC-02 und UC-11

> **Status: Entwurf** · Wegwerf-Prototyp, **abgelöst durch die App** ([Inkrement 1](../70-umsetzung/inkrement-1.md)); zeigt den Stand vor UC-01/UC-02 v1.0, einige Schrittnummern sind deshalb veraltet · Version 0.2 (Runde 2 nach der Rückmeldung B-23) · Wegwerf-Prototyp (kein Produktcode) · Quellen: Q-INT-01-25 (interaktiver Prototyp), Q-INT-01-32 (Styling-Varianten), Q-INT-01-34 bis Q-INT-01-37 (Rückmeldung)

<a href="prototyp.html" target="_blank"><b>▶︎ Prototyp öffnen</b></a> (neues Fenster; auf dem iPhone bildschirmfüllend, Steuerung über «⚙︎ Prototyp»)

Auf dem iPhone auch als privates Claude-Artifact: <https://claude.ai/artifact/6yHWCpcdDnSSmsbnJEesUo> (nur für den Auftraggeber sichtbar)

## Zweck

- **UC-01 Vorhaben aufsetzen** und **UC-02 Eckpunkte eines Vorhabens erfassen** zum Anfassen, bevor programmiert wird.
- **Spec-Hinweise** (einblendbar) zeigen an jedem Bildschirmelement, welcher Use-Case-Schritt, welche Anforderung oder welche Annahme dahintersteht.
- Drei **Styling-Varianten** für Farbwelt und App-Symbol zum Vergleichen.

Der Prototyp speichert nichts. Die Beispieldaten sind fiktiv, angelehnt an die Beispiele aus dem Interview.

## Was sich in Runde 2 geändert hat

| Rückmeldung (B-23) | Umsetzung im Prototyp | Spezifikation |
|---|---|---|
| Nicht jeden Wert einzeln mit «Weiter» bestätigen (Q-INT-01-34) | **Eine Erfassungsmaske:** Bezeichnung, Ziel, geplantes Ende direkt; Abschlusskriterien und Kritikalität unter «Weitere Angaben» eingeklappt. Sichern oben rechts oder unten. Leitfragen nur auf Wunsch. | UC-01 v0.2, NFA-BEN-04, ⚠️ A-28, F-17 |
| Zustand und Fortschritt in der Übersicht (Q-INT-01-35) | **Fortschrittsring** je Vorhaben, **Zustand** *überfällig / bald fällig / im Plan*, nächster bzw. überfälliger Eckpunkt mit «in 5 Tagen» | FA-VOR-10, ⚠️ A-27, F-16 |
| Kleine Übersicht bei mehreren Vorhaben (Q-INT-01-35) | **Kopfzeile** mit laufenden, überfälligen und in 7 Tagen fälligen Punkten | FA-VOR-10, F-04 |
| Sortierung nach Kritikalität, Name, Termin, anpassbar (Q-INT-01-36) | **«Sortiert nach …»** mit Kritikalität, nächstem Termin, Name, geplantem Ende | FA-VOR-11, FA-VOR-12, FA-VOR-13, ⚠️ A-25, A-26, F-15, F-18 |
| Weitere Verbesserungen prüfen (Q-INT-01-37) | Aufgaben und Abschlusskriterien **abhaken** (Fortschritt ändert sich sofort), **Bearbeiten** und «Ziel ergänzen» im Vorhaben, Überfälliges rot | Vorschau auf UC-04; Vorschläge unten |

## Spec-Hinweise anklicken (Runde 3, Q-INT-01-39)

- **Ein- und ausblenden** (Runde 4, Q-INT-01-41): Schalter «Spec-Hinweise» oben rechts, auf dem iPhone unten links, oder Taste **H**. Standardmässig ausgeblendet; die Wahl wird gemerkt. Standard-Variante ist jetzt Alpenglühen.

- **Darüberfahren** (Desktop): Vorschau mit Text, Art und Status der Anforderung, Annahme, Frage oder des Use-Case-Schritts.
- **Anklicken:** öffnet die Stelle in der Spezifikation auf GitHub (Abschnitt der Anforderung bzw. Hauptszenario oder Erweiterungen des Use Case). Auf dem iPhone: antippen, dann «Öffnen».
- Die Texte erzeugt `tools/prototyp-spec.py` aus der Spezifikation; `tools/docs-build.sh` ruft es auf, damit der Prototyp nie veraltete Texte zeigt.
- Neu im Vorhaben «Renovation»: **Aus anderen Apps** mit einer Mail mit Erinnerung und einer Aufgabe aus Erinnerungen (FA-INT-01 bis FA-INT-03, UC-10 skizziert, F-19, F-20).

## Abläufe

| Ablauf | Use-Case-Schritte | Was zu sehen ist |
|---|---|---|
| Übersicht | FA-VOR-10, UC-11 (skizziert) | Kopfzeile, Fortschritt, Zustand, Kritikalität, nächster Eckpunkt |
| Sortierung ändern | UC-11 (skizziert) | Auswahl Kritikalität / nächster Termin / Name / geplantes Ende |
| Hauptszenario «Neues Vorhaben» | UC-01.1 bis UC-01.8 | Eine Maske; «Weitere Angaben» aufklappbar; danach Angebot, Eckpunkte zu erfassen |
| Ziel noch nicht formulierbar | UC-01.4a | Ziel leer lassen, Kennzeichnung «Ziel noch offen», später «Ziel ergänzen» (⚠️ A-08) |
| Ende ist ein Ereignis | UC-01.5a | «Ereignis» oder «Ungefähr» (⚠️ A-11) |
| Sichern ohne Bezeichnung | UC-01.7a | Hinweis direkt beim Feld, kein Speichern (⚠️ A-09) |
| Abbrechen | UC-01 \*a, UC-02 \*a | Rückfrage «Eingaben verwerfen?» (⚠️ A-10; ab UC-01 v1.1 ohne Rückfrage, Q-INT-01-66) |
| Hauptszenario «Eckpunkt hinzufügen» | UC-02.1 bis UC-02.7 | Auswahl Aufgabe / Frist / Termin (⚠️ A-14), passende Angaben, chronologische Anzeige (⚠️ A-12) |
| Aufgabe ohne Datum | UC-02.5a | Fälligkeitsdatum ausschaltbar, Anzeige unter «Ohne Datum» |
| Termin online | UC-02.5b | Link-Feld, Schaltfläche «Online-Sitzung öffnen» |
| Pflichtangabe fehlt | UC-02.6a | Hinweis, kein Speichern (⚠️ A-13) |

## Weitere Vorschläge (nicht umgesetzt, zur Auswahl)

Jeder Vorschlag wird erst nach Ihrer Auswahl zur Anforderung.

| Nr. | Vorschlag | Nutzen |
|---|---|---|
| P-1 | **Schnellerfassung** eines Eckpunkts in einer Zeile, z. B. «Offerten vergleichen bis 15.1.»; das Datum erkennt das Gerät (Apple-Datenerkennung, keine externe KI) | Erfassen unterwegs in Sekunden |
| P-2 | Ansicht **«Diese Woche»** über alle Vorhaben (F-04) | Wochenplanung an einem Ort |
| P-3 | **Wischgesten** in Listen: erledigt, verschieben, löschen | Weniger Tippen auf dem iPhone |
| P-4 | **Widget** für Home- und Sperrbildschirm mit der nächsten Frist | Überblick ohne App zu öffnen |
| P-5 | **Vorlagen** für wiederkehrende Arten (Lehrveranstaltung, Reise) mit typischen Eckpunkten (F-11) | Schneller Start eines Vorhabens |
| P-6 | **Kurzbefehle/Siri**: «Aufgabe zu Renovation hinzufügen» | Erfassen per Sprache |
| P-7 | **Zeitleiste** im Vorhaben: Eckpunkte bis zum geplanten Ende | Sieht man, ob das Ende realistisch ist |
| P-8 | Auf Mac und iPad **zweispaltig**: Liste links, Vorhaben rechts | Bessere Nutzung grosser Bildschirme |
| P-9 | **Archiv** abgeschlossener Vorhaben mit kurzem Rückblick (UC-09) | Lernen für das nächste Vorhaben |

## Kontakte: drei Varianten (Q-INT-01-90)

Klickbare Mockups im Artifact [Zielgerade – Kontakte: Varianten](https://claude.ai/artifact/FM8B46rNTCNM63TaCYQRYu) (Wegwerf-Prototyp, nicht im Repository): A Plus-Menü wie bei Erinnerungen, B eine Suche für alles, C Personen über alle Vorhaben. Offene Fragen F-28, F-30 bis F-32.

## Logbuch: drei Varianten (Q-INT-01-104 bis Q-INT-01-108)

> **Status: Entwurf** · Wegwerf-Prototyp (kein Produktcode), fiktive Daten, speichert nichts.

<a href="logbuch-varianten.html" target="_blank"><b>▶︎ Logbuch-Varianten öffnen</b></a> · als privates Artifact: <https://claude.ai/artifact/2Je7gNYZu6CFYL3ka3HMjR>

| Variante | Erfassen | Personen und Verknüpfungen | Aufgabe aus dem Eintrag |
|---|---|---|---|
| **A Formular mit Feldern** | Blatt mit Art, Titel, Beschreibung | eigene Felder «Beteiligte» und «Verknüpft mit» | direkt: «Neue Aufgabe» im Formular |
| **B Schreiben mit @ und #** | Titel und Text | `@` erwähnt einen Kontakt, `#` verknüpft Bestehendes, beides steht im Satz | direkt: `+Bezeichnung bis Datum` im Text |
| **C Erst notieren, dann verknüpfen** | Zeile unten wie in einem Chat, sofort gesichert | die App schlägt im Text erkannte Kontakte vor; von Hand ergänzbar | indirekt: Vorschlag aus dem Text, mit Rückfrage; Verlauf zeigt auch Ereignisse des Vorhabens |

In allen Varianten gleich:

- Beim Anlegen wählt man, **wo der Eintrag landet**: Aufgabe (nur im Vorhaben), Erinnerung (Apple Erinnerungen), Frist oder Termin (F-43).
- **Rückverweise:** Die Aufgabe zeigt «Im Logbuch», woraus sie entstand; der Kontakt zeigt alle Erwähnungen über alle Vorhaben.
- **Kontakt löschen** (Q-INT-01-108): Ist ein lokaler Kontakt noch in einem anderen Vorhaben oder im Logbuch verwendet, zeigt die App, wo, und löscht erst nach einem ausdrücklichen Häkchen; angeboten wird auch «Nur aus diesem Vorhaben entfernen». Unbenutzte Kontakte: einfache Rückfrage wie bisher (FA-KON-16).

**Gewählt** (Q-INT-01-109): Variante A als Grundlage, ergänzt um die Vorschläge aus C; ausgearbeitet in [UC-17](../20-use-cases/UC-17-logbuch-fuehren.md) (Entwurf).

Im Prototyp angenommen und als Fragen geführt: F-41 bis F-49. Die Erkennung in Variante C ist nur nachgebildet (einfache Wortmuster); gedacht ist eine Erkennung auf dem Gerät, ohne externe KI.

## Styling-Varianten

| Variante | Farbwelt | App-Symbol | Wirkung |
|---|---|---|---|
| **Zielflagge** | Blau → Türkis, helle Flächen | Etappen als Punkte auf einer Linie, am Ende die Zielflagge | ruhig, sachlich, gut lesbar |
| **Alpenglühen** ★ vorläufiger Favorit (Q-INT-01-40) | Orange → Rot → Violett, warme helle Flächen | Abendrot über einem Grat, Flagge auf dem Gipfel | warm, persönlich, Schweizer Bezug |
| **Zielband** | Dunkel mit Signalgrün | Laufbahn, die in die Zielgerade mündet, mit Zielband | sportlich, kontrastreich, auffällig |

Die Varianten lassen sich mischen, z. B. das Symbol der einen mit der Farbwelt der anderen. Der Entscheid fliesst als ADR in die Architektur ein (arc42, Kapitel 8).

## Fragen an den Auftraggeber zum Prototyp

1. Passt die **eine Maske** mit «Weitere Angaben» eingeklappt? Welche Angaben gehören direkt sichtbar (F-17)?
2. **Kritikalität:** selbst gesetzt in drei Stufen, oder soll die App sie ableiten (F-15)?
3. **Zustand und Fortschritt:** Passt die Ableitung aus erledigten Aufgaben und erfüllten Kriterien (F-16)?
4. **Standardsortierung** und ob sich die App Ihre Wahl merkt (F-18)?
5. Welche **weiteren Vorschläge** P-1 bis P-9 sollen in die Spezifikation?
6. Alpenglühen ist vorläufig gesetzt. Lieber **du**-Form statt neutral?
