---
status: Entwurf
version: 0.2
---

# CRUD-Matrix: Use Cases × Datenobjekte

> **Status: Entwurf** · Version 0.3 (gegenüber v0.2: UC-16 und DM-Gerät) · Version 0.2 (gegenüber v0.1: UC-05 aus dem ausgearbeiteten Use Case abgeleitet) · Erstellt in der Rolle *Requirements Engineer* · Auftrag des Auftraggebers (Q-INT-01-78): Tabelle mit den Use Cases auf der einen und den Datenobjekten auf der anderen Achse, in der nachgeführt ist, wo welcher Use Case ein Datenobjekt anlegt, liest, ändert oder löscht.
> Grundlage: [Use Cases](../20-use-cases/index.md) und [Datenmodell](datenmodell.md). Gepflegt vom Requirements Engineer, geprüft von `tools/trace.py`.

## Matrix

Zeilen: Use Cases UC-01 bis UC-16. Spalten: Entitäten des Datenmodells. Zeilen mit «(vorläufig)» gehören zu Use Cases, die erst identifiziert sind; die Zellen sind aus Titel und abgedeckten Anforderungen abgeleitet. Hochgestellte Ziffern verweisen auf die [Anmerkungen](#anmerkungen).

| UC | Use Case | DM-Vorhaben | DM-Abschlusskriterium | DM-Aufgabe | DM-Frist | DM-Termin | DM-Arbeitsblock | DM-Kontakt | DM-Beteiligung | DM-Dokumentverweis | DM-Mailverweis | DM-Projektordner | DM-Gerät |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| UC-01 | [Vorhaben aufsetzen](../20-use-cases/UC-01-vorhaben-aufsetzen.md) | CR¹ | C | | | | | | | | | | |
| UC-02 | [Eckpunkte erfassen](../20-use-cases/UC-02-eckpunkte-erfassen.md) | RU² | | CR | C³ | CR | | | | | | | |
| UC-03 | Arbeitszeit einplanen (vorläufig) | R | | | | | CR | | | | | | |
| UC-04 | [Aufgabe erledigen](../20-use-cases/UC-04-aufgabe-erledigen.md) | | | RU | | | | | | | | | |
| UC-05 | [Kontakt zuordnen](../20-use-cases/UC-05-kontakt-zuordnen.md) | R | | | | | | CRUD⁸ | CRUD | | | | |
| UC-06 | Dokument oder Mail verlinken (vorläufig) | R | | | | | | | | CR | CR | | |
| UC-07 | Projektordner verwalten (vorläufig) | R | | | | | | | | | | CR | |
| UC-08 | [Vorhaben einsehen, bearbeiten und starten](../20-use-cases/UC-08-vorhaben-bearbeiten.md) | RU | CRUD⁴ | | | | | | | | | | |
| UC-09 | Vorhaben abschliessen (vorläufig) | RU | RU | | | | | | | | | | |
| UC-10 | Mit anderen Apps zusammenführen (vorläufig) | R | | R | R | R | R | | | | CR | | |
| UC-11 | Vorhaben überblicken (vorläufig) | R | R | R | R | R | | | | | | | |
| UC-12 | [Aufgaben mit Erinnerungen verknüpfen](../20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md) | RU | | CRUD⁵ | | | | | | | | | |
| UC-13 | [Aufgabe bearbeiten](../20-use-cases/UC-13-aufgabe-bearbeiten.md) | | | RU | | | | | | | | | |
| UC-14 | [Aufgabe entfernen](../20-use-cases/UC-14-aufgabe-entfernen.md) | U⁶ | | CRD⁷ | | | | | | | | | |
| UC-15 | [Termin bearbeiten oder entfernen](../20-use-cases/UC-15-termin-bearbeiten-entfernen.md) | | | | | CRUD⁷ | | | | | | | |
| UC-16 | [Datenstand abgleichen](../20-use-cases/UC-16-datenstand-abgleichen.md) | CRUD⁹ | CRUD⁹ | CRUD⁹ | | CRUD⁹ | | CRUD⁹ | CRUD⁹ | | | | CRU¹⁰ |

## Lesart

| Buchstabe | Bedeutung | Beispiel |
|---|---|---|
| **C** (Create) | Der Use Case legt ein Exemplar des Datenobjekts an. | UC-01 legt ein Vorhaben an. |
| **R** (Read) | Der Use Case liest oder zeigt das Datenobjekt an, auch um etwas zu prüfen. | UC-02 zeigt das Vorhaben mit seinen Aufgaben. |
| **U** (Update) | Der Use Case ändert Angaben eines bestehenden Exemplars, auch Verknüpfungen und abgeleitete Stände. | UC-04 setzt eine Aufgabe auf *erledigt*. |
| **D** (Delete) | Der Use Case löscht ein Exemplar oder entfernt es aus dem Vorhaben. | UC-14 entfernt eine Aufgabe. |

- Die Buchstaben stehen immer in der Reihenfolge C, R, U, D. Eine leere Zelle heisst: keine Verwendung.
- Gezählt wird, was der Use Case **im System Zielgerade** bewirkt. Was nur in Apple Erinnerungen, im Kalender oder im Adressbuch geschieht, steht nicht in der Matrix (z. B. das Löschen einer Erinnerung in UC-14 ist ein D auf der Aufgabe, nicht auf einem eigenen Datenobjekt).
- Der Anlass zählt, nicht die Häufigkeit: Ein Use Case, der in einer Erweiterung ein Exemplar anlegt, erhält ein C.
- Entitäten, die nur über ihr Vorhaben entstehen und vergehen (Komposition im Datenmodell), erhalten ein D nur, wenn ein Use Case sie ausdrücklich entfernt; das Löschen eines ganzen Vorhabens ist in keinem Use Case beschrieben (siehe Prüfungen).

## Anmerkungen

1. UC-01: R wegen der Prüfung, dass die Bezeichnung eindeutig ist (Vergleich mit den anderen Vorhaben), und der Anzeige des neuen Vorhabens.
2. UC-02: U, weil die erste Aufgabe, die als Erinnerung geführt wird, die Liste des Vorhabens anlegt (Attribut *erinnerungsliste*, Erweiterung 5a1 mit UC-12 Schritt 2).
3. UC-02: Die Frist steht im freigegebenen Use Case nur in «Später» und in der Rückverfolgbarkeit (FA-TER-03), nicht im Ablauf (Q-INT-01-47). Das C ist daher **vorläufig** und aus der Rückverfolgbarkeit abgeleitet. Unsicher.
4. UC-08: Die Abschlusskriterien erscheinen nur in Schritt 3 und in der Tabelle «Technologie- und Datenvariationen» («beliebig viele kurze Texte»). Dass der Nutzer sie auch hinzufügt und entfernt, ist daraus abgeleitet, nicht in Hauptszenario oder Erweiterungen ausdrücklich beschrieben. Unsicher.
5. UC-12: C durch Erweiterung 1b (verlinkte Erinnerung wird zur Aufgabe) und \*c (in Erinnerungen erfasste Erinnerung erscheint als Aufgabe); U durch Umwandeln in beide Richtungen; D durch \*b2 («entfernen») und 1a3 (die Erinnerung wird zur lokalen Aufgabe, die alte Verknüpfung entfällt).
6. UC-14: Das Vorhaben wird geändert, weil die Kennung der gelösten Erinnerung dort vermerkt wird (*geloesteErinnerungen*, Erweiterung 1a2).
7. UC-14 und UC-15: C durch «Rückgängig» (die Aufgabe bzw. der Termin wird mit allen Angaben wiederhergestellt).
8. UC-05: D auf dem Kontakt nur für lokale Kontakte, über das Menü mit Bestätigung (FA-KON-16, ⚠️ A-60); beim Entfernen aus dem Vorhaben entfällt nur die Beteiligung (⚠️ A-52). Kontakte an Aufgaben und Terminen kommen später (Q-INT-01-94).
9. UC-16: Beim Zusammenführen übernimmt das System Einträge anderer Geräte (C), ändert Angaben (U) und entfernt Einträge mit Löschvermerk (D); R durch das Schreiben des Gerätebuchs. Kontakte und Beteiligungen gleich (UC-05; «nicht mehr im Adressbuch» bleibt je Gerät). Frist, Arbeitsblock und die übrigen Entitäten folgen, sobald sie umgesetzt sind.
10. UC-16: Das eigene Gerät wird beim Einrichten angelegt (C), die anderen Geräte werden aus ihren Gerätebüchern übernommen (C) und ihr letzter Abgleich nachgeführt (U). Gerät entfernen ist offen (F-40).

## Prüfungen

Diese Prüfungen führt `tools/trace.py` teilweise automatisch aus (Abschnitt «Pflege»); die Auswertung hier ist der Stand v0.2.

1. **Vollständigkeit:** Jeder Use Case der [Übersicht](../20-use-cases/index.md) (UC-01 bis UC-16) hat eine Zeile, jede Entität des [Datenmodells](datenmodell.md) (12) eine Spalte. *(automatisch)*
2. **Übereinstimmung mit der Rückverfolgbarkeit:** Bei ausgearbeiteten Use Cases entsprechen die Entitäten mit nichtleerer Zelle genau der Zeile «Datenmodell» in der Rückverfolgbarkeit des Use Case. *(automatisch)*
3. **Schreibweise:** Zellen enthalten nur C, R, U, D (und Anmerkungsziffern). *(automatisch)*
4. **Jede Entität wird irgendwo angelegt (mindestens ein C):** erfüllt für alle 11 Entitäten. Die C von DM-Frist (UC-02, Anmerkung 3), DM-Arbeitsblock, DM-Dokumentverweis, DM-Mailverweis und DM-Projektordner stammen jedoch aus nur identifizierten, nicht ausgearbeiteten Use Cases oder aus der Rückverfolgbarkeit und sind vorläufig.
5. **Entitäten ohne D (kein Use Case löscht oder entfernt sie):** DM-Vorhaben, DM-Frist, DM-Arbeitsblock, DM-Kontakt, DM-Dokumentverweis, DM-Mailverweis, DM-Projektordner. Bemerkenswert sind DM-Vorhaben (kein Use Case zum Löschen oder Archivieren eines Vorhabens; UC-09 schliesst nur ab) und DM-Frist (Fristen lassen sich nirgends bearbeiten oder entfernen, UC-15 deckt nur Termine ab). **Befund an den Auftraggeber**, siehe Anmerkung unten.
6. **Entitäten ohne U:** DM-Frist, DM-Dokumentverweis, DM-Mailverweis, DM-Projektordner (vorläufig; bei den nicht ausgearbeiteten Use Cases noch offen).
7. **Entitäten ohne C, aber mit D oder U:** keine.

**Befund an den Auftraggeber:** Weder für das Vorhaben als Ganzes (löschen oder archivieren) noch für Fristen (bearbeiten, entfernen) gibt es einen Use Case. Ob beides gewünscht ist, ist eine offene Frage für die nächste Iteration; hier wurde nichts angenommen.

## Bekannte Abweichungen

Hier stehen Abweichungen zwischen Matrix und Rückverfolgbarkeit eines **freigegebenen** Use Case, den der Requirements Engineer nicht ohne Freigabe ändern darf. `tools/trace.py` meldet sie dann als Warnung statt als Fehler. Abweichungen bei Use Cases im Entwurf werden stattdessen im Use Case behoben.

| UC | Entität | Befund |
|---|---|---|
| – | – | Keine bekannten Abweichungen. |

## Pflege

Der Requirements Engineer führt die Matrix **bei jeder Änderung** an Use Cases oder am Datenmodell nach: neuer Use Case = neue Zeile, neue Entität = neue Spalte, geänderter Ablauf = Zellen prüfen, Version erhöhen. Wird ein vorläufiger Use Case ausgearbeitet, wird die Zeile aus dem Use-Case-Text neu abgeleitet und «(vorläufig)» entfällt.

`tools/trace.py` prüft die Übereinstimmung (fehlende oder unbekannte Zeilen und Spalten, Abweichung von der Rückverfolgbarkeit der Use Cases, ungültige Zeichen in Zellen) und meldet sie als Fehler. Der Auftraggeber hat angeordnet, dass die Matrix aktuell gehalten wird; sie soll später auch auf der geplanten Webseite zur Rückverfolgbarkeit erscheinen.
