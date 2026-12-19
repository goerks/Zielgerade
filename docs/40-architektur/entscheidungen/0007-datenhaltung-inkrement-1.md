# ADR-0007: Datenhaltung ab Inkrement 1 – versioniertes JSON-Dokument mit Migration im Kern

- **Status:** Entwurf · vorgeschlagen (Umsetzungsentscheid des Agenten in der Rolle Architekt; der Auftraggeber kann ihn kippen)
- **Datum:** 2026-12-19
- **Rolle:** Architekt (Agent)
- **Quellen:** Q-INT-01-10 (Datenhoheit), Q-INT-01-48 (aufwärts migrieren), Q-INT-01-50 (App bauen), NFA-DAT-01, NFA-DAT-03

## Kontext

Für den ersten Durchstich (UC-01, UC-02) braucht es eine Speicherung. arc42 Kap. 8 hatte sie offen gelassen, bis F-05 (Mengengerüst) und A-05 (Abgleich zwischen Geräten) geklärt sind. Neu verlangt der Auftraggeber, dass die Daten zwischen den Umsetzungsschritten **aufwärts migriert** werden (Q-INT-01-48). Der Agent hat keinen Mac; was sich im Linux-Container prüfen lässt, ist deutlich günstiger zu testen.

## Entscheid (Vorschlag)

1. Alle Daten liegen in **einem JSON-Dokument** (`zielgerade.json`) im Dokumentordner der App auf dem Gerät.
2. Das Dokument trägt eine **Formatversion** (`formatVersion`). Der **Kern** (plattformunabhängiges Swift-Paket) liest jede frühere Version und migriert sie Schritt für Schritt auf die aktuelle (v1 → v2 → …).
3. Für jede Formatversion liegt eine **Beispieldatei** in den Tests; ein Test liest sie ein und prüft das Ergebnis (Prüfkriterium von NFA-DAT-03).
4. Geschrieben wird **atomar** (erst temporäre Datei, dann ersetzen), damit bei Abbruch kein halbes Dokument entsteht.

## Betrachtete Alternativen

| Alternative | Bewertung |
|---|---|
| SwiftData (mit späterem CloudKit-Abgleich) | Bequem und mit Migrationsplänen; aber nur auf Apple-Plattformen, im Container weder baubar noch testbar. Migrationen wären nur in der CI auf macOS prüfbar. |
| Core Data | Wie SwiftData, älter und aufwendiger. |
| SQLite (z. B. GRDB) | Gut migrierbar und unter Linux testbar, für ein Mengengerüst von wenigen Vorhaben (Q-INT-01-01) zu schwer. |

## Konsequenzen

- Migrationen und Speicherformat sind im Container vollständig testbar.
- **Kein Abgleich zwischen Geräten** in Inkrement 1. Für A-05/NFA-DAT-02 wird neu entschieden: z. B. Dokument in iCloud Drive mit Konfliktbehandlung, oder Wechsel auf SwiftData/CloudKit mit einer einmaligen Migration aus dem JSON-Dokument.
- Bei sehr vielen Daten (F-05) wäre ein ganzes Dokument je Speichern zu langsam; für das erwartete Mengengerüst unkritisch.
