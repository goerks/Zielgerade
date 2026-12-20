# ADR-0008: Verknüpfung von Aufgaben mit Apple Erinnerungen

- **Status:** Entwurf · vorgeschlagen (fachlicher Kern als Vorschlag B-39 vom Auftraggeber freigegeben, Q-INT-01-60; technische Einzelheiten sind ein Vorschlag des Agenten in der Rolle Architekt)
- **Datum:** 2026-12-19
- **Rolle:** Architekt (Agent)
- **Quellen:** Q-INT-01-56 bis Q-INT-01-61, FA-AUF-05, FA-AUF-08 bis FA-AUF-11, FA-INT-03, FA-INT-04, NFA-DAT-01, NFA-DAT-03, NFA-DAT-04

## Kontext

Aufgaben sollen entweder nur im Vorhaben liegen oder als Erinnerung in Apple Erinnerungen, die dann massgebend ist; beide Arten lassen sich ineinander umwandeln (UC-12). Die Verknüpfung muss «sauber» sein: nichts doppelt, nichts verloren, nichts stillschweigend weg. Erinnerungen werden über iCloud auf alle Geräte verteilt; ihre Kennungen können sich dabei ändern.

## Entscheid (Vorschlag)

1. **Schnittstelle:** Apples EventKit, auf iOS, iPadOS und macOS gleich. Die Daten bleiben bei Apple und in iCloud (NFA-DAT-01). Zugriff: «voller Zugriff auf Erinnerungen» mit erklärendem Text; auf dem Mac zusätzlich die Sandbox-Berechtigung für Kalender und Erinnerungen.
2. **Massgebend ist Erinnerungen.** Zielgerade speichert pro verknüpfter Aufgabe nur:
   - die **geräteübergreifende Kennung** der Erinnerung (und als Ausweichwert die gerätebezogene),
   - eine **Kopie** der gemeinsamen Angaben (Bezeichnung, Beschreibung, Fälligkeit, Priorität, Stand) mit Zeitpunkt des letzten Lesens, damit die Liste auch ohne Zugriff etwas zeigt.
3. **Rückverweis:** Im URL-Feld der Erinnerung steht `zielgerade://aufgabe/<Kennung der Aufgabe>`. Ändert sich die Kennung der Erinnerung, findet Zielgerade sie über diesen Rückverweis wieder. Tippt der Nutzer in Erinnerungen darauf, öffnet sich Zielgerade beim Vorhaben (eigenes URL-Schema).
4. **Liste des Vorhabens:** Zielgerade speichert die Kennung der Liste beim Vorhaben (DM-Vorhaben.erinnerungsliste). Zum Vorhaben gehören alle Erinnerungen dieser Liste **und** die verlinkten Erinnerungen aus anderen Listen (A-34).
5. **Lesen:** beim Start, beim Wechsel in den Vordergrund und wenn EventKit eine Änderung meldet. Fehlt eine verknüpfte Erinnerung, wird sie als «nicht mehr gefunden» gekennzeichnet, nicht entfernt (NFA-DAT-04).
6. **Umwandeln in zwei Phasen:** zuerst das Neue anlegen (Erinnerung bzw. lokale Aufgabe) und speichern, erst danach das Alte ersetzen bzw. löschen. Bricht etwas ab, bleibt der alte Zustand.
7. **Öffnen in der Erinnerungen-App** (FA-INT-03): über den nicht offiziell dokumentierten Link `x-apple-reminderkit://REMCDReminder/<Kennung>`; wird er abgelehnt, öffnet Zielgerade die Erinnerungen-App allgemein. Weil die Erinnerung in der Liste des Vorhabens liegt, findet der Nutzer sie dort rasch.
   **Ergebnis der Prüfung (UI-Test im iPhone-Simulator, CI-Lauf `7d835fc`, iOS 26.5):** Der Link öffnet die Erinnerungen-App **in der Liste, die die Erinnerung enthält**; die Erinnerung ist sichtbar. Auf dem Mac (macOS 26.7, CI-Lauf `4fd9be1`) ebenso: Erinnerungen öffnet sich in der Liste des Vorhabens mit der Erinnerung. Ein eigener Sprung *zur einzelnen Erinnerung* (Markierung) ist auf keiner Plattform zu sehen; das genügt für UC-12\*d1.
8. **Daten:** Formatversion 2 von `zielgerade.json` (ADR-0007) mit den neuen Angaben der Aufgabe; Version 1 wird automatisch übernommen (alle Aufgaben *lokal*, Priorität *keine*).
9. **Testbarkeit:** Der Kern spricht Erinnerungen nur über eine eigene Schnittstelle an («Erinnerungsquelle»). Die Tests im Container verwenden eine Nachbildung; die UI-Tests in der CI erlauben dem iPhone-Simulator den Zugriff auf Erinnerungen und prüfen die echte Verknüpfung.

## Betrachtete Alternativen

| Alternative | Bewertung |
|---|---|
| Aufgaben immer doppelt führen und abgleichen | Konflikte bei gleichzeitigen Änderungen, widerspricht «nicht doppelt» (Q-INT-01-57). |
| Zugehörigkeit nur über ein Stichwort (Tag) in der Erinnerung | Tags sind über EventKit nicht zuverlässig lesbar; eine eigene Liste ist in Erinnerungen sichtbar und bedienbar (Q-INT-01-60). |
| Eine gemeinsame Liste «Zielgerade» für alle Vorhaben | Vom Auftraggeber zugunsten einer Liste pro Vorhaben verworfen (Q-INT-01-60). |
| Nur gerätebezogene Kennung speichern | Ändert sich beim Abgleich über iCloud; darum geräteübergreifende Kennung und Rückverweis. |

## Konsequenzen

- Ohne Zugriff auf Erinnerungen funktionieren lokale Aufgaben unverändert; Erinnerungen zeigen den zuletzt gelesenen Stand.
- Angaben, die nur Erinnerungen kennt (Unteraufgaben, Ort, Anhänge, Uhrzeit), gehen beim Umwandeln in eine lokale Aufgabe verloren; darum fragt die App vorher nach (UC-12.1a).
- Das Öffnen direkt bei der Erinnerung beruht auf einem nicht dokumentierten Link und kann mit einer künftigen Version von macOS oder iOS wegfallen. Risiko in arc42 Kap. 11.
