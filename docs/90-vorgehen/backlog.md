---
status: Entwurf
version: 0.1
---

# Backlog

> **Status: Entwurf** · Version 0.1 · Wünsche des Auftraggebers, die **später** umgesetzt werden, und mögliche Pakete. Ein Eintrag wird erst nach Spezifikation und Freigabe gebaut (CLAUDE.md, Regel 1). Die Pakete aus [Inkrement 3](../70-umsetzung/inkrement-3.md#mogliche-weitere-pakete) gehören ebenfalls hierher.

| Nr. | Eintrag | Quelle | Stand | Bemerkung |
|---|---|---|---|---|
| BL-01 | **Website zur Rückverfolgbarkeit auf GitHub Pages:** Anforderungen, Use Cases, CRUD-Matrix und Rückverfolgbarkeit samt den **interaktiven Prototypen** auf einer eigenen, öffentlich erreichbaren Website; zeigt die Idee des Tracings. | Q-INT-01-79 | später | Grundlage: heutige Doku-Website (ADR-0006) und `tools/trace.py`. Vorher klären: Was darf öffentlich sein (keine echten Projektdaten, CLAUDE.md Regel 5)? |
| BL-02 | **Kontakte führen:** lokaler Kontakt im Vorhaben; bestehenden Kontakt aus dem Adressbuch **verlinken**; lokalen Kontakt **ins Adressbuch überführen** (nur in diese Richtung). Pflichtangabe mindestens Vorname oder Spitzname (wie Apple Kontakte). Vorhabenübergreifende und wichtige Kontakte. Analog zu den Erinnerungen (UC-12, ADR-0008), aber nicht gleich. | Q-INT-01-80, FA-KON-01 bis FA-KON-04 | später | Wird zu UC-05 «Kontakt einem Vorhaben zuordnen» ausgearbeitet; offen F-28. |
| BL-03 | Abgleich zwischen Geräten (iCloud) | NFA-DAT-02, ⚠️ A-05 | vorgeschlagen | Empfohlen als nächstes Paket nach Inkrement 3. |
| BL-04 | Überblick: Zustand, Fortschritt, Sortierung, Sammelansichten | UC-11 | vorgeschlagen | |
| BL-05 | Abschliessen und Archiv | UC-09, F-22 | vorgeschlagen | |
| BL-06 | Termine und Kalender, Fristen | UC-10, F-13 | vorgeschlagen | |
| BL-07 | Dokumente, Mail, Projektordner | UC-06, UC-07 | vorgeschlagen | |
| BL-08 | Arbeitszeit einplanen | UC-03 | vorgeschlagen | |
| BL-09 | Verteilung: TestFlight, App Store, In-App-Käufe | F-23, RB-ORG-04 | vorgeschlagen | |
