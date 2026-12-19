# ADR-0001: Native App für iPhone, iPad und Mac

- **Status:** Entwurf · Entscheid im Gespräch getroffen (siehe Quellen), Dokument noch nicht freigegeben
- **Datum:** 2026-12-18
- **Rolle:** Koordinator (Vorschlag), Auftraggeber (Entscheid)
- **Quellen:** Q-INT-01-06 bis Q-INT-01-12, Q-INT-01-17

## Kontext

Das Werkzeug wird vorwiegend auf iPhone und Mac genutzt, gelegentlich auf dem iPad. Es soll Kalender, Erinnerungen, Kontakte, Dateien und Apple Mail einbinden. Die Daten bleiben lokal oder liegen in der privaten iCloud oder höchstens in OneDrive. Nur eine Person nutzt das Werkzeug.

## Entscheid

Eine **native App in Swift/SwiftUI** mit gemeinsamer Codebasis für iPhone, iPad und Mac. Sie wird für den Eigengebrauch installiert: zuerst direkt aus Xcode, später über TestFlight (kein öffentlicher App-Store-Eintrag).

## Betrachtete Alternativen

| Alternative | Grund für die Ablehnung |
|---|---|
| Web-App / PWA | Kein Zugriff auf Kalender, Erinnerungen und Kontakte auf iOS |
| Bestehendes Produkt (z. B. Notion, OmniFocus, Things) | Eigenentwicklung gewünscht (Q-INT-01-14), Daten teils bei Drittanbietern |
| Markdown-Ablage (z. B. Obsidian) | Schwache Anbindung an Kalender und Erinnerungen, keine geführte Zielformulierung |
| Plattformübergreifend (z. B. Flutter) | Windows nicht nötig; Apple-Frameworks sind nativ einfacher anzubinden |

## Konsequenzen

- Gebaut werden kann nur auf macOS. Daraus folgt [ADR-0002](0002-entwicklungsumgebung.md).
- Für den iCloud-Abgleich und die dauerhafte Installation braucht es das kostenpflichtige Apple-Developer-Konto (99 USD pro Jahr). Mit dem Gratis-Konto läuft eine selbst installierte App jeweils nur 7 Tage.
- Windows wird nicht unterstützt.
