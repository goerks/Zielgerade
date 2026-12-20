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
| BL-06 | **Terminverwaltung und Kalender:** Blocker für Arbeiten und Termine (z. B. Besuche, Telefonate) einplanen; **lokal** im Vorhaben oder **global** im Apple Kalender; **umwandeln** und **abgleichen** analog zu den Erinnerungen (UC-12, ADR-0008). Dazu Fristen und ganztägige Termine. | Q-INT-01-81, UC-03, UC-10, FA-TER-05, ⚠️ A-03, F-13 | später | Ob das Umwandeln in beide Richtungen geht (wie bei Erinnerungen) oder nur lokal → global (wie bei Kontakten), wird bei der Ausarbeitung gefragt. |
| BL-07 | Dokumente, Mail, Projektordner | UC-06, UC-07 | vorgeschlagen | |
| BL-08 | Arbeitszeit einplanen | UC-03 | in BL-06 enthalten | Arbeitsblöcke sind Teil der Terminverwaltung (Q-INT-01-81). |
| BL-09 | Verteilung: TestFlight, App Store, In-App-Käufe | F-23, RB-ORG-04 | vorgeschlagen | |
