---
status: Entwurf
version: 0.1
---

# Prüfung durch den Requirements Manager (19.12.2026)

> **Status: Entwurf** · Prüfung durch einen unabhängigen Agenten in der Rolle `requirements-manager`. Er hat nichts geändert, nur Befunde geliefert; eingearbeitet hat der Requirements Engineer.

**Werkzeug:** `tools/trace.py --check` vor und nach der Korrektur: 0 Fehler, 0 Warnungen, 0 Hinweise.
**Inhaltlich:** 3 Fehler, 12 Warnungen, 10 Hinweise.

| Nr. | Schwere | Befund | Umgang |
|---|---|---|---|
| 1 | Fehler | UC-01 verwies für das «ungefähre Ende» auf F-10 (Startdatum) | Neue Frage F-12, Verweis korrigiert |
| 2 | Fehler | Typ `Datum` von geplantesEnde kann «Sommer 2027» nicht abbilden | Im Datenmodell als offen markiert (F-12) |
| 3 | Fehler | Häufigkeit in UC-02 als Schätzung ohne Annahme-ID | A-19 |
| 4 | Warnung | Verbindlichkeit «muss» nicht aus der Quelle belegt | Sammelannahme A-20, im Review je FA bestätigen |
| 5 | Warnung | FA-VOR-08 enthält eine Entwurfsentscheidung | Als Vorschlag gekennzeichnet (A-20) |
| 6 | Warnung | FA-VOR-09 «an einem Ort» nicht belegt; Q-INT-01-05 in UC-02 unpassend | A-21; Quelle aus UC-02 entfernt |
| 7 | Warnung | iPhone als alleiniges Hauptgerät nicht belegt (Quelle: iPhone **und** Mac) | NFA-BEN-01/02, A-04, A-17, arc42, ADR-0001 angepasst |
| 8 | Warnung | Termin: Zeit Pflicht oder ganztägig? | Neue Frage F-13 |
| 9 | Warnung | UC-01: Überspringen der Abschlusskriterien fehlt | Erweiterung 7a |
| 10 | Warnung | Attribute im Datenmodell ohne Beleg (erfüllt, abgeschlossenAm, kontaktangaben) | A-23, inkl. Anfangswerte |
| 11 | Warnung | OneDrive fehlt in ADR-0001, ADR-0003, UC-01, arc42 Kap. 10 | Ergänzt |
| 12 | Warnung | FA-AUF-02 «vielleicht» doppeldeutig | A-22 |
| 13 | Warnung | NFA-MEN-01 nicht prüfbar | Erst nach F-05 freigabefähig (vermerkt) |
| 14 | Warnung | FA-VOR-03, NFA-BEN-02/03 nicht prüfbar | FA-VOR-03 erst nach F-01; NFA-BEN-02/03 mit Kriterium |
| 15 | Warnung | Reale Vorhaben als Beispiele (Regel 5) | Frage F-14 an den Auftraggeber |
| 16 | Hinweis | ADR-0003/arc42 nehmen F-01 vorweg | «vorbehaltlich F-01» |
| 17 | Hinweis | Link direkt öffnen ist nicht verlangt | A-24 |
| 18 | Hinweis | UC-Schritte nennen keine FA-IDs | Offen: mit der Umsetzung (Tests aus UC-Schritten, V-2) |
| 19 | Hinweis | Anfangswerte fehlen | In UC-01-Erfolgsgarantie und Datenmodell (A-23) |
| 20 | Hinweis | «zuordnen», «verknüpfen», «verlinken» nicht abgegrenzt | Offen: beim Ausarbeiten von UC-05 bis UC-08 |
| 21 | Hinweis | Typnamen in Konventionen und Datenmodell verschieden | Angeglichen |
| 22 | Hinweis | «Abschlussarbeit» ist Deutung von «Abschlussarbeit» | Als [Abschlussarbeit] gekennzeichnet |
| 23 | Hinweis | RB-ORG-02 ohne Mac, RB-PRO-03 ohne lokalen Build | Ergänzt |
| 24 | Hinweis | trace.py zählt Beispiel-IDs aus den Konventionen | Offen: Werkzeug später verbessern |
| 25 | Hinweis | ADR ohne einheitlichen Kopf mit Version | Offen: bei der nächsten ADR-Überarbeitung |

## Zweite Prüfung vor der Freigabe (19.12.2026, nach den Rückmeldungen B-23 bis B-27)

**Werkzeug:** 0 Fehler, 0 Warnungen. **Inhaltlich:** 2 Fehler, 5 Warnungen, 7 Hinweise. Urteil vor der Korrektur: UC-01 nicht freigabereif, UC-02 freigabereif mit Vorbehalt.

Hinweis zu Nr. 9 der ersten Prüfung: Die damalige Erweiterung «7a Abschlusskriterien überspringen» heisst seit UC-01 v0.2 «6a»; «7a» bedeutet jetzt «Sichern ohne Bezeichnung».

| Nr. | Schwere | Befund | Umgang |
|---|---|---|---|
| 1 | Fehler | FA-VOR-03 nach eigener Aussage erst nach F-01 prüfbar; UC-01 stützt sich darauf | FA-VOR-03 prüfbar, sobald F-01 beantwortet oder A-06 mit der Freigabe bestätigt ist; Entscheid beim Auftraggeber |
| 2 | Fehler | Ziel im Kontext versprach «klar, wann abgeschlossen», Garantie verlangt nur Bezeichnung; 5a2 verwies auf freiwilligen Schritt 6 | Ziel an Q-INT-01-34 angepasst; 5a2 präzisiert |
| 3 | Warnung | Nachträgliches Bearbeiten ohne Anforderung | FA-VOR-14 (Quelle Q-INT-01-34), UC-08 «einsehen und bearbeiten» |
| 4 | Warnung | Versionen nicht erhöht; «Änderung von» falsch verwendet | Version 0.2 mit Änderungsnotiz; «gegenüber v0.1» |
| 5 | Warnung | UC-02 ohne eigenen Sichern-Schritt, weiterhin Abfolge | UC-02 v0.2: Maske, Schritt 6 «sichern», 5c → 6a; A-30 |
| 6 | Warnung | Kritikalität «sofern erfasst» widerspricht Anfangswert | Erfolgsgarantie mit Anfangswert *mittel* (A-26) |
| 7 | Warnung | Abgrenzung UC-02 zu FA-INT fehlt | «Nicht Teil dieses Use Case» ergänzt, F-20 unter offenen Punkten |
| 8 | Hinweis | Bedeutungswechsel 7a | oben vermerkt, Änderungsnotiz in UC-01 |
| 9 | Hinweis | Annahmenlisten unvollständig | ergänzt (UC-01: A-04, A-20; UC-02: A-01, A-04, A-21, A-22, A-30); A-23 betrifft UC-01 |
| 10 | Hinweis | Annahmen ohne Kurzbeschreibung | ergänzt |
| 11 | Hinweis | Q-INT-01-36 in UC-01, F-13/F-14 in UC-02 fehlten | ergänzt |
| 12 | Hinweis | Anfangswert der Aufgabe fehlt | *offen* in UC-02 und Datenmodell |
| 13 | Hinweis | Angebot in UC-01.8 könnte Bestätigung erzwingen | «kann übergangen werden» |
| 14 | Hinweis | Reihenfolge der Tabellen | nach Nummer sortiert |
