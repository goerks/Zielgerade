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
