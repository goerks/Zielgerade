---
status: Entwurf
version: 0.2
---

# Interview verdichtet

> **Status: Entwurf** · Die Aussagen des Auftraggebers aus dem [anonymisierten Fassung des Interviews](interview-anonymisiert.md), nach Themen geordnet und nummeriert. Anforderungen verweisen mit `Q-INT-01-nn` hierher, jede Aussage nennt ihren Beleg (`B-nn`).
>
> Wo die Spracheingabe unverständlich ist, steht das ausdrücklich dabei. Die Deutung ist dann eine Annahme oder eine offene Frage.

## Problem und Kontext

| ID | Aussage | Beleg |
|---|---|---|
| Q-INT-01-01 | Es gibt viele **projektartige Vorhaben**, zeitlich **sehr beschränkt**, mit **klarem Umfang und klarem Ende**; darin kommen Aufgaben, Termine usw. vor. Geschätzt **4–5 pro Jahr**, die aber **sehr umfangreich** sein können. | B-01 |
| Q-INT-01-02 | Beispiele: **Bauvorhaben einer Eigentümergemeinschaft** (Dokumente, Mailverkehr, mehrere eingeholte Angebote, Kriterien/Anforderungskatalog, Termine für das Fördergesuch, Sitzungen mit Links, Aufgaben wie Anforderungskatalog erfassen/prüfen/freigeben; *abgeschlossen, wenn die Anlage in Betrieb ist bzw. das Vorhaben abgerechnet ist*). **Abschlussarbeit einer Weiterbildung** (einreichen, Umsetzung zeitlich einplanen, Prüfung, Termin für die Bekanntgabe). **Lehrtätigkeit** (mehrere Lehrveranstaltungen überarbeiten, eine neu aufbauen; Zielsetzung; Termine z. B. zum Hochladen von Dokumenten). **Private Reiseplanung** (verlinkte Dokumente, Zeiten). | B-01 |

## Gewünschte Unterstützung

| ID | Aussage | Beleg |
|---|---|---|
| Q-INT-01-03 | Ein kleines Hilfsmittel, das **unterstützt, das Ziel zu beschreiben**, das mit dem Vorhaben erreicht werden soll. | B-01 |
| Q-INT-01-04 | Die **wichtigsten Eckpunkte** festhalten: **Termine oder Deadlines**, **Aufgaben, auch mit Fälligkeitsdatum**. | B-01 |
| Q-INT-01-05 | **Einplanen, wann ich mir Zeit nehme**, um etwas umzusetzen, und das **nachlesen** können. Dazu eine «Klammerbemerkung Kalender» (Rest unverständlich). | B-01 |
| Q-INT-01-06 | **Kontakte** (z. B. Anbieter, Fachkolleginnen und -kollegen): teils schon **im Adressbuch**, teils Anbieter, die nicht ins Adressbuch sollen; manche will man vielleicht doch im Adressbuch haben. Kontakte mit **Terminen und Aufgaben verlinken**; eventuell **nur im Tool** führen. | B-01 |
| Q-INT-01-07 | **Dokumente verlinken**; sie liegen in einem **spezifischen Ordner**. Das Tool darf diesen Ordner (**iCloud oder OneDrive**) **verwalten**, dort wird abgelegt. | B-01, B-03 |
| Q-INT-01-08 | **Mails nur verlinken**, nicht kopieren und ablegen, ausser in ganz seltenen Fällen («sollte nicht vorkommen»). | B-03 |

## Rahmenbedingungen

| ID | Aussage | Beleg |
|---|---|---|
| Q-INT-01-09 | **Geräte:** hauptsächlich **iPhone** und **Mac**, gelegentlich **iPad**; der PC ist nicht wichtig. Genutzt werden **Apple Mail, Kalender, die Aufgabenliste von Apple** (Erinnerungen); die Apple-Welt mit iCloud ist überall da. | B-01, B-03 |
| Q-INT-01-10 | **Daten** möglichst nicht in der Cloud; höchstens **Apple iCloud**, maximal **OneDrive**, nicht weiter. | B-01 |
| Q-INT-01-11 | Das Tool muss **ohne KI** auskommen. Apple-eigene KI-Funktionen sind in Ordnung, **keine Anbindung von Claude oder ChatGPT**. | B-03 |
| Q-INT-01-12 | Nutzung **allein, in Eigenregie**; andere Leute nutzen es nicht, und das wird so bleiben. | B-03 |
| Q-INT-01-13 | Es gibt **noch keine eigenen Vorlagen**. Das Vorgehen beim Start eines Vorhabens kann in einem Gespräch erklärt werden. | B-03 |

## Zusammenarbeit und Entwicklung

| ID | Aussage | Beleg |
|---|---|---|
| Q-INT-01-14 | Nicht nach bestehenden Lösungen suchen, sondern **gemeinsam entwickeln**. | B-01 |
| Q-INT-01-15 | In **Etappen** mit vereinbarten Zielen; offene Fragen zu Beginn klären, danach arbeitet der Agent **komplett selbständig**, bis getestet werden kann. | B-01 |
| Q-INT-01-16 | **Kein Zugriff auf den Mac.** Bauen möglichst in der Cloud bzw. im Container, mit dem eigenen Repository; bei Bedarf baut der Auftraggeber lokal und spielt die Logs zurück. | B-05 |
| Q-INT-01-17 | Apps für iPhone und iPad **für den Eigengebrauch** installieren. | B-07 |
| Q-INT-01-18 | Das Projekt ist ein **Lehrbeispiel für agentische, spec-driven Entwicklung**: verschiedene Rollen, Spec-driven, KI-Modellierung, Prototyping. | B-11 |
| Q-INT-01-19 | Vor dem Repository einen **guten Namen** finden (entschieden: Zielgerade). | B-11, B-19 |
| Q-INT-01-20 | Vorerst **kein Code** ausser dem **Spike für den Durchstich** im Build-Container. | B-11 |

## Vorgehen Spezifikation (19.12.2026)

| ID | Aussage | Beleg |
|---|---|---|
| Q-INT-01-21 | **Spec-driven**, orientiert an den Artefakten des **Unified Process**. | B-21 |
| Q-INT-01-22 | Eine **Anforderungsliste** in einer Datei mit drei Kapiteln (**funktional, nicht-funktional, Randbedingungen**), darunter nach (Fach-)Bereich gegliedert; mit den bereits abgeleiteten Anforderungen und einem **Status**. | B-21 |
| Q-INT-01-23 | **Status:** Alles startet als **Entwurf**; erst nach **expliziter Freigabe** durch den Auftraggeber darf umgesetzt werden. Der Auftraggeber korrigiert oder gibt frei. | B-21 |
| Q-INT-01-24 | **Use Cases:** Übersicht mit Diagramm, ein Ordner mit einer Datei je Use Case. Zuerst die **ein bis zwei wichtigsten** Use Cases mit **ein bis zwei Spezialfällen**. Nach **Cockburn, *Writing Effective Use Cases***. Keine Annahmen treffen; wo doch, **klar kennzeichnen** (Vor-/Nachbedingungen, Haupt- und Ausnahmeflüsse) und nachfragen. | B-21 |
| Q-INT-01-25 | Ein **interaktiver Prototyp** zu den Use Cases, um das **UI-Gefühl** zu erleben. Review von Spezifikation und Prototyp durch den Auftraggeber. | B-21 |
| Q-INT-01-26 | Nach Freigabe setzt der Agent **je Use Case in Eigenregie** um. Wird ein freigegebener Use Case geändert, werden Code, Tests usw. **spec-driven** aus den Anforderungen neu abgeleitet. | B-21 |
| Q-INT-01-27 | Ein **Datenmodell** über alles mit den Entitäten und wichtigsten Attributen; es dient als **Glossar**. Weitere Begriffe werden zusätzlich erklärt. | B-21 |
| Q-INT-01-28 | Die Spezifikation soll **nach aussen** gegeben werden können (z. B. Webseite oder Dokument), um sie mit **Lernenden** zu teilen. | B-21 |
| Q-INT-01-29 | Das **Interview so ablegen, wie es geführt wurde**, damit klar ist, woher die Anforderungen kommen. | B-21 |
| Q-INT-01-30 | Rollen: **Requirements Engineer** (Use Cases, Anforderungen) und **Requirements Manager** (Rückverfolgbarkeit Anforderungen → Use Cases → Datenmodell …). **Modellierung mit Mermaid**, als Skill oder Rolle. Weitere Rollen erst nach Freigabe, aber schon überlegen. | B-21 |
| Q-INT-01-31 | Ein **arc42-Dokument** mit den wichtigsten **Entscheidungen und Rahmenbedingungen**, nachvollziehbar; getrennt vom Spezifikationsteil. | B-21 |
| Q-INT-01-32 | Ein **Styling** definieren, mit **Varianten für Icons und Farbwelt**. | B-22 |
| Q-INT-01-33 | Den **Prozess verbessern**, wo sinnvoll (Vorschläge erwünscht). | B-21 |

## Rückmeldung zum Prototyp (19.12.2026)

| ID | Aussage | Beleg |
|---|---|---|
| Q-INT-01-34 | Beim Erfassen eines Vorhabens stört am meisten, **jeden Wert einzeln** eingeben und mit «Weiter» bestätigen zu müssen. Die **relevanten, notwendigen Angaben direkt** eingeben; die **optionalen** entweder **später** oder **weiter unten** (in Teilen). Nicht x-mal «Weiter» drücken. | B-23 |
| Q-INT-01-35 | Auf der **Übersicht der Vorhaben** fehlt eine Art **Zustand** oder **Fortschritt** je Vorhaben. Bei mehreren Vorhaben wäre eine **kleine Übersicht** sinnvoll. | B-23 |
| Q-INT-01-36 | Die Vorhaben sollen **sortiert** aufgeführt werden, z. B. nach Kritikalität oder **Termin**; die **Sortierung soll sich anpassen lassen**, etwa nach Name, nach den **nächsten Terminen** oder nach Kritikalität. | B-23 |
| Q-INT-01-37 | **Weitere Verbesserungen** am Prototyp prüfen und vorschlagen. | B-23 |
| Q-INT-01-38 | Daten aus anderen Apps, z. B. **Mails mit einer Erinnerung** oder **Aufgaben** (Tasks), sollen **in dieser App zusammengeführt** werden; eine **enge Kopplung** zu anderen Apps soll möglich sein. | B-25 |
| Q-INT-01-39 | Die Referenzen im Prototyp sollen **anklickbar** sein (Sprung zur Anforderung bzw. zum Use Case) und am Desktop beim **Darüberfahren** zeigen, worauf sie verweisen. | B-25 |
| Q-INT-01-40 | **Alpenglühen** ist «für den Moment» der **Favorit** unter den Styling-Varianten. | B-27 |
| Q-INT-01-41 | Die Spec-Hinweise im Prototyp **stören** beim Ansehen der Oberfläche; sie sollen sich mit einem **Schalter ausblenden** lassen und sind nur für die fachliche Prüfung nötig. | B-27 |

## Freigabe und Auftrag Durchstich (19.12.2026)

| ID | Aussage | Beleg |
|---|---|---|
| Q-INT-01-42 | **Abbruch (A-10) stimmt:** Ein Vorhaben entsteht nur, wenn die Pflichtangaben gemacht sind; sonst wird es nicht erstellt. | B-29 |
| Q-INT-01-43 | **Kritikalität:** Anfangswert ist **hoch**. | B-29 |
| Q-INT-01-44 | Ein Vorhaben **läuft erst ab dem Startdatum** oder wenn es **manuell gestartet** wird. | B-29 |
| Q-INT-01-45 | Use Cases ohne Oberflächenbegriffe wie «Erfassungsmaske»; nur **der Nutzer** und **das System**. | B-29 |
| Q-INT-01-46 | **Leitfragen** zum Ziel können z. B. hinter einem **Info** angeboten werden, sind aber **nicht zwingend**. | B-29 |
| Q-INT-01-47 | **Erster Durchstich** für UC-02: nur **Aufgaben und Termine**, je in **eigenen Abschnitten**; eine gemeinsame Darstellung soll später trotzdem möglich sein. Die **Frist** vorerst weglassen. Weitere Fälle schaut der Auftraggeber noch nicht an. | B-29 |
| Q-INT-01-48 | Zwischen den Umsetzungsschritten sollen die **Daten der App aufwärts migriert** werden. | B-29 |
| Q-INT-01-49 | Offene Fragen und Spezialfälle vorerst für beide Use Cases **ignorieren**. | B-29 |
| Q-INT-01-50 | Jetzt die **App** bauen, keinen Prototyp mehr. | B-29 |
| Q-INT-01-51 | Frage: Gibt es neben der App eine **Web-Variante** o. ä., damit sich die App **ohne Mac testen** lässt? | B-29 |
| Q-INT-01-52 | **Freigabe des Ablaufs (Flow) von UC-01 und UC-02.** | B-29 |

## Testen, Geschäftsmodell, Aufgaben und Erinnerungen (19.12.2026)

| ID | Aussage | Beleg |
|---|---|---|
| Q-INT-01-53 | Die App wird (zumindest zu Beginn) **gratis** sein. Gefragt ist, wie sich **In-App-Käufe** anbieten liessen. | B-32 |
| Q-INT-01-54 | Wunsch: Mails (mit Erinnerung) seit der letzten Suche nach **Stichworten** durchsuchen, z. B. über Siri, und gefundene Aufgaben mit dem Vorhaben **verknüpfen**. Wenn das nicht einfach geht: **vorerst weglassen**. | B-34 |
| Q-INT-01-55 | Die echte App soll auf GitHub **automatisch gestartet und bedient** werden, auf dem **Mac** und auf **iOS**. | B-35, B-36 |
| Q-INT-01-56 | Die **Aufgaben** eines Vorhabens erscheinen als **Liste**. Eine Aufgabe ist entweder eine **Erinnerung** (sie liegt in Apple Erinnerungen und wird **von dort gelesen**) oder ein **Eintrag nur im Vorhaben** mit Kästchen zum Abhaken. | B-38 |
| Q-INT-01-57 | Aufgaben lassen sich **umwandeln**: eine Aufgabe des Vorhabens wird zur Erinnerung in der Erinnerungen-App, und **umgekehrt**, wobei die Erinnerung dann in Erinnerungen **gelöscht** wird. Das Ganze muss **sauber verknüpft** sein. | B-38 |
| Q-INT-01-58 | Die beiden Arten von Aufgaben werden **unterschiedlich dargestellt**. | B-38 |
| Q-INT-01-59 | Eine Aufgabe hat einen **Titel**, eine **Beschreibung**, ein **Fälligkeitsdatum** und eine **Priorität**, inspiriert von Apple Erinnerungen. Alles Weitere kann bei Bedarf in der **Erinnerungen-App** bearbeitet werden; dafür soll man aus Zielgerade **in die Erinnerungen-App wechseln** können (auf dem Mac sollte es gehen, auf iOS ist es die grosse Frage). | B-38 |
| Q-INT-01-60 | **Vorschlag B-39 freigegeben** («Empfehlung so umsetzen»): eigene **Liste pro Vorhaben** in Apple Erinnerungen, Verknüpfung über Kennung und Rückverweis, Umwandeln ohne Datenverlust, unterschiedliche Darstellung, Bearbeiten der gemeinsamen Angaben in Zielgerade. | B-39, B-40 |
| Q-INT-01-61 | Auch **bestehende Erinnerungen** sollen sich einem Vorhaben zuordnen lassen: nach Erinnerungen **suchen** und sie **verlinken**. Der Agent soll einen passenden Weg finden; das **kann auch im Anschluss** erfolgen. | B-40 |
| Q-INT-01-62 | Frage: Kann die App **ohne Mac** getestet werden, am liebsten **remote im Browser**, und was kostet das (Apple-Gebühr von 99 USD, Testangebote)? | B-31, B-37 |
| Q-INT-01-63 | **Freigabe von UC-02 v1.1 und UC-12.** Die **Integration** soll ebenfalls geprüft werden. | B-42 |
| Q-INT-01-64 | Inkrement 2 auf dem eigenen Mac getestet: Die Verknüpfung mit Erinnerungen **funktioniert**. | B-44 |
| Q-INT-01-65 | Bestehende Erinnerungen sollen sich auch **über das Plus** (Hinzufügen) **suchen und direkt einbinden** lassen, nicht nur neue Aufgaben anlegen. | B-44 |
| Q-INT-01-66 | **Abbrechen ohne Rückfrage:** Wer die Erfassung abbricht, bricht ab; es braucht **keine Bestätigung** («Verwerfen») mehr. Ersetzt Q-INT-01-42, soweit dort die Rückfrage bestätigt wurde. | B-44 |
| Q-INT-01-67 | **Freigabe von UC-01 v1.1 und UC-02 v1.2** (Abbrechen ohne Rückfrage). Der Stand soll in den Hauptzweig **main** übernommen werden; Korrekturen nach der Prüfung durch den Auftraggeber folgen in einem **neuen Branch**. | B-46 |
| Q-INT-01-68 | Die nächste Iteration umfasst **weitere Use Cases** und vor allem **UI-Design und Bedienbarkeit**. Die neuen Use Cases sollen erfasst und **ausgeschmückt** werden. | B-48 |
| Q-INT-01-69 | Eine Aufgabe («Erinnerung») muss sich **bearbeiten** lassen, sowohl als **lokale** Aufgabe als auch als verknüpfte **Erinnerung**. | B-48 |
| Q-INT-01-70 | Eine Aufgabe muss sich **löschen** lassen. Eine **lokale** Aufgabe wird **ohne Bestätigung** gelöscht. Bei einer **verlinkten Erinnerung** fragt die App, ob **nur der Link** oder **auch die Erinnerung** gelöscht werden soll; **Abbrechen** muss möglich sein. | B-48 |
| Q-INT-01-71 | **Bezeichnung**, **Ziel** und **Beschreibung** eines Vorhabens müssen sich **nachträglich ändern** lassen. Die Bezeichnung muss **eindeutig** sein, darf **nicht leer** sein und hat **mindestens 2 Zeichen**. | B-48 |
| Q-INT-01-72 | Beim **Verlinken** einer Erinnerung sollen sich **ohne Suchbegriff alle Erinnerungen auflisten** lassen. | B-48 |
| Q-INT-01-73 | Für das Bearbeiten von Aufgaben soll es **einen oder mehrere Prototypen** geben: im **Dialog**, **inline** oder als **Kombination** von beidem. | B-48 |
| Q-INT-01-74 | Es braucht eine **Mac-, iPad- und iPhone-Variante** (allenfalls als eigenes Paket). Ist **genügend Platz** vorhanden, soll er **sinnvoll genutzt** werden, z. B. für eine bessere **Navigation über die Vorhaben hinweg**. | B-48 |
| Q-INT-01-75 | Die Bedienung soll **geräteoptimiert** sein: **Touch** bzw. **Maus**; auf dem **iPad** wird teilweise auch die **Maus** verwendet. | B-48 |
| Q-INT-01-76 | Der Agent schnürt ein **sinnvolles Paket** für die nächste Runde, baut es danach auf Basis von **main** (vorher zusammenführen) und beschreibt **mögliche weitere Pakete**. | B-48 |
| Q-INT-01-77 | **Empfehlung umsetzen** (Freigabe Inkrement 3): Variante C zum Bearbeiten, UC-04 im Paket, Termine ebenfalls bearbeiten und entfernen; UC-01 v1.2, UC-04, UC-08, UC-12 v1.1, UC-13 und UC-14 freigegeben. Umsetzung auf dem bestehenden Pull Request. | B-50 |
| Q-INT-01-78 | Der Requirements Engineer führt eine **CRUD-Matrix**: eine Achse die **Use Cases**, die andere die **Datenobjekte**; je Zelle, ob der Use Case das Datenobjekt anlegt, liest, ändert oder löscht. Sie wird **laufend aktuell gehalten**. | B-52 |
| Q-INT-01-79 | **Später** (Backlog): eine eigene **Website auf GitHub Pages**, die Anforderungen und Rückverfolgbarkeit samt **interaktiven Prototypen** zeigt und so die Idee des Tracings vermittelt. | B-52 |
| Q-INT-01-80 | **Später** (Backlog): **Kontakte** führen. Pflichtangabe wie im Apple-Kontaktformular mindestens **Vorname oder Spitzname**. Vorhabenübergreifende und andere wichtige Kontakte (auch bestehende) lassen sich **ins Adressbuch überführen** oder **von dort verlinken**. Analog zu den Erinnerungen, aber nicht gleich: **lokaler** Kontakt, **verlinkter globaler** Kontakt («nur schreibend mit Link») oder **Umwandeln lokal → global**, **nicht umgekehrt**. | B-53 |
| Q-INT-01-81 | **Später** (Backlog): **Terminverwaltung**. Eingeplant werden **Blocker für Arbeiten** und **Termine** (z. B. Besuche, Telefonate), **abgeglichen mit dem Kalender**. Termine sind **lokal oder global** (im Kalender) möglich und lassen sich **umwandeln**, analog zu den Erinnerungen. | B-55 |
| Q-INT-01-82 | Gesucht sind die **Möglichkeiten**, die Daten zwischen **Mac, iPad und iPhone abzugleichen**, bewertet auch danach, ob sie **ohne bezahltes Apple-Developer-Konto** funktionieren (App auf iPhone und iPad dann 7 Tage lauffähig; der Auftraggeber hält das für «mässig eingeschränkt»). | B-57, B-59 |
| Q-INT-01-83 | Gesucht ist die beste Methode, die **jetzt ohne Abo** abgleicht und sich **später möglichst einfach** auf die offizielle Synchronisation von Apple überführen lässt. | B-61 |
| Q-INT-01-84 | Der **Abgleich zwischen Geräten** ist das **nächste Paket**. Er wird im **Backlog** genau so beschrieben, wie besprochen. **Für welchen Weg, entscheidet der Auftraggeber später.** | B-63 |
| Q-INT-01-85 | Als Nächstes braucht es die **Projekt-Website** mit Anforderungen, Spezifikation, Screens und Rückverfolgbarkeit. Zuerst **2–3 interaktive Prototypen**, aus denen der Auftraggeber auswählt. | B-65 |
| Q-INT-01-86 | Gewählt wird eine **Kombination** nach Empfehlung des Agenten (Variante D): Gerüst «Handbuch», Use-Case-Seiten als Geschichte, Spurdiagramm pro Detailseite. | B-67, B-69 |
| Q-INT-01-87 | Die Website ist **öffentlich auf GitHub Pages**, aber **ohne Interview-Protokoll**. Die Einstellungen am Repository sind gemacht. | B-70 |
| Q-INT-01-88 | **Variante D** wird die Website. Das **Interview** darf **nicht öffentlich** werden, **alle Interviewtexte** sind zu **anonymisieren** (keine Namen). Danach wird die Website **veröffentlicht**. | B-72 |
| Q-INT-01-89 | Das Interview liegt nur **sinngemäss und stark anonymisiert** vor, ohne konkrete Projekte, Personen, Orte und Organisationen (nur allgemeine Kategorien wie Lehrtätigkeit oder Bauvorhaben). Das gilt auch für **alle künftigen Aussagen**. Die **Rückverfolgbarkeit** bis zum Test bleibt erhalten. Das Repository bleibt **öffentlich**. | B-74, B-76 |
| Q-INT-01-90 | **Kontakte** werden als nächstes umgesetzt: ein **lokaler** Kontakt direkt im Vorhaben oder ein **globaler** über das **Adressbuch**; globale lassen sich **suchen und verlinken**; **umwandeln nur Richtung Adressbuch**. Vorher **zwei bis drei Mockups** zur Auswahl. | B-77 |
| Q-INT-01-91 | Für Kontakte gilt **Variante B**: **eine Suche** über Kontakte aus Zielgerade (auch aus anderen Vorhaben) und aus dem Adressbuch; nicht gefunden → **neu anlegen**. Dazu beim Neu-Erfassen der Schalter **«Gleich ins Adressbuch»** (aus Variante A). | B-79 |
| Q-INT-01-92 | Antippen eines Kontakts öffnet eine **Kontaktkarte** mit den Einzelheiten; weitere Angaben lassen sich über eine **zusätzliche Schaltfläche** ergänzen. Dafür möglichst die **Bausteine des Betriebssystems** nutzen. | B-80 |
| Q-INT-01-93 | Bei einer **Firma** genügt der **Firmenname**; eine **Kontaktperson** ist aber sehr hilfreich, weil man meist mit bestimmten Personen zu tun hat. | B-80 |
| Q-INT-01-94 | Kontakte an **Aufgaben und Terminen** kommen **später**. | B-80 |
| Q-INT-01-95 | **Lokale** Kontakte lassen sich über ein **Menü löschen**, mit **Bestätigung**. **Globale** lassen sich in Zielgerade **nicht löschen**; sie werden im Adressbuch gelöscht. | B-80 |
| Q-INT-01-96 | Ist das **Standardkonto** des Adressbuchs **nicht iCloud**, gibt die App einen **Hinweis**, was dann geschieht. Für den Auftraggeber muss es mit **iCloud** funktionieren. | B-80 |
| Q-INT-01-97 | **Freigabe** von UC-05 (v0.2) und **allen Annahmen** dazu (A-15, A-49 bis A-61); die **Umsetzung** (Inkrement 4) startet. | B-81 |
| Q-INT-01-98 | Wunsch: Kontakt-**Vorschläge von Siri** (z. B. aus Mails) auch in der App nutzen. | B-82 |
| Q-INT-01-99 | Der Abgleich zwischen den Geräten soll **ohne bezahltes Konto** funktionieren, **möglichst feingranular** und **möglichst stabil** sein und sich **später einfach** auf den bezahlten Weg (Apple-Abgleich mit Abo) **umstellen** lassen. | B-84 |
| Q-INT-01-100 | **Weg 4 gewählt:** Abgleich über einen **selbst gewählten Ordner in iCloud Drive**. Bestätigt damit, dass die Daten zwischen iPhone, iPad und Mac abgeglichen werden (A-05). Vorher ist die **Machbarkeit zu prüfen**, danach das **Konzept** zu erarbeiten. | B-86 |
| Q-INT-01-101 | **Empfehlung zum Abgleich umsetzen:** Entfernt ein Gerät einen Eintrag, den ein anderes später ändert, gewinnt die **spätere Handlung** (F-38). Legen zwei Geräte für dasselbe Vorhaben je eine Liste in Erinnerungen an, bleibt die **ältere Liste**; die Erinnerungen der anderen werden dorthin verschoben und die leere Liste gelöscht (F-39). Ein Gerät aus dem Abgleich entfernen: **später** (F-40). Als Nächstes der **Spike** zum iCloud-Drive-Ordner. | B-88 |
| Q-INT-01-102 | **Abgleich umsetzen, ohne den Spike zu testen:** für **iPhone, iPad und Mac**. Der Auftraggeber **baut und probiert** die App danach **selbst** aus. Gilt als Freigabe von UC-16 zur Umsetzung. | B-90 |
| Q-INT-01-103 | **Freigabe UC-16 v1.1:** Kontakte und Beteiligungen werden mit abgeglichen; «nicht mehr im Adressbuch» gilt nur auf dem jeweiligen Gerät. Den Abgleich **direkt mergen**; geprüft wird später auf den eigenen Geräten. | B-92 |
| Q-INT-01-104 | Es soll ein **Logbuch** geben: einzelne **Einträge** mit **Titel** und **Beschreibung**, z. B. nach einem Telefonat oder dem Erhalt einer E-Mail. | B-94 |
| Q-INT-01-105 | In einem Logbuch-Eintrag lassen sich die **beteiligten Personen** aus den **Kontakten** verlinken oder erwähnen. | B-94 |
| Q-INT-01-106 | Aus einem Logbuch-Eintrag lassen sich **Aufgaben direkt oder indirekt erstellen**; sie landen in der **richtigen Kategorie** und sind mit dem Eintrag **sauber verlinkt**. Bestehende **Aufgaben und Erinnerungen** lassen sich verlinken. | B-94 |
| Q-INT-01-107 | Das Logbuch **verbindet die bestehenden Artefakte** so, dass es bei der Ausarbeitung hilft. Wie Erwähnung und Verlinkung aussehen, ist offen; dazu **zwei bis vier Varianten** als interaktiver Prototyp. | B-94 |
| Q-INT-01-108 | **Lokale Kontakte**, die noch in **anderen Vorhaben** erwähnt oder verlinkt sind, lassen sich **nicht löschen**, ausser nach einer **ausdrücklichen Bestätigung**. | B-94 |
| Q-INT-01-109 | Für das Logbuch gilt **Variante A** (Formular mit Feldern) als Grundlage, **ergänzt um die Vorschläge** aus Variante C (erkannte Kontakte und Aufgaben, nur als Angebot). Das soll **umgesetzt** werden. | B-96 |
| Q-INT-01-110 | **Freigabe Inkrement 5 (Logbuch):** UC-17, UC-05 v1.1, FA-LOG-01 bis FA-LOG-11, die geänderte FA-KON-16 und die Annahmen A-71 bis A-79; die **Umsetzung** startet. | B-98 |
