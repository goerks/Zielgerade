# Spike 02 – Abgleich über einen selbst gewählten Ordner in iCloud Drive

| | |
|---|---|
| **Art** | Technischer Spike (**Wegwerf-Code**, wird nicht weiterentwickelt und nicht in die App übernommen) |
| **Rolle** | Architekt / Entwickler (Agent); Test durch den Auftraggeber auf den eigenen Geräten |
| **Datum** | 2026-12-22 |
| **Status** | gebaut · **nicht getestet**: Der Auftraggeber lässt den Abgleich direkt umsetzen (Q-INT-01-102). Der Spike bleibt als Werkzeug zur Fehlersuche. |
| **Bezug** | [ADR-0012](../../docs/40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md), [UC-16](../../docs/20-use-cases/UC-16-datenstand-abgleichen.md), Q-INT-01-101 |

## Fragestellung

Funktioniert der Weg aus ADR-0012 **ohne bezahltes Apple-Konto** auf iPhone, iPad und Mac?

1. Lässt sich auf jedem Gerät derselbe Ordner in iCloud Drive wählen, und bleibt der Zugriff nach einem Neustart und nach dem Neuinstallieren erhalten (Lesezeichen)?
2. Kommt eine Datei, die ein Gerät schreibt, auf den anderen Geräten an, und wie schnell, wenn die App offen ist und wenn sie geschlossen war?
3. Entstehen **keine Konfliktkopien**, wenn jedes Gerät nur seine eigene Datei schreibt?
4. Lädt iOS die Dateien der anderen nach, wenn die App das Laden ausdrücklich anfordert (seit iOS 18.4 nötig)?

## Was die App macht

Eine einzige Ansicht für iPhone, iPad und Mac:

- **Ordner wählen:** Auswahl eines Ordners in iCloud Drive; die App speichert ein Lesezeichen.
- **Eigenes Buch schreiben:** schreibt `geraet-<Kennung>.json` mit Gerätename, Zähler, Zeitpunkt und Notiz (koordiniert und atomar).
- **Abgleichen:** listet den Ordner, fordert für jede fremde Datei das Laden an, liest sie koordiniert und zeigt Zähler, Zeitpunkt und Ladezustand. Läuft automatisch alle 15 s, solange die App offen ist, und beim Zurückkehren in die App.
- **Dauertest:** schreibt auf Wunsch alle 15 s.
- **Protokoll:** jede Beobachtung mit Uhrzeit, z. B. «📥 iPhone: Zähler 3 → 4, angekommen 12 s nach dem Schreiben». Mit «Teilen» lässt es sich verschicken.

Die Mac-App läuft in der Sandbox mit Lese- und Schreibzugriff auf vom Nutzer gewählte Dateien und Lesezeichen mit Sicherheitsbereich. Beides ist laut Apple ohne bezahltes Konto erlaubt.

## Installation

Voraussetzung: Mac mit Xcode, dieselbe Apple-ID wie auf iPhone und iPad, iCloud Drive auf allen Geräten eingeschaltet.

1. `spikes/02-icloud-ordner/SpikeICloudOrdner.xcodeproj` in Xcode öffnen.
2. Bei beiden Zielen (`SpikeOrdnerIOS`, `SpikeOrdnerMac`) unter *Signing & Capabilities* das eigene Team wählen (Personal Team genügt).
3. Mac: Schema `SpikeOrdnerMac`, Ziel «My Mac», ▶︎.
4. iPhone und iPad: Gerät anschliessen bzw. im selben Netz, Schema `SpikeOrdnerIOS`, Gerät wählen, ▶︎. Beim ersten Mal auf dem Gerät unter *Einstellungen › Allgemein › VPN & Geräteverwaltung* dem Entwickler vertrauen.

⚠️ Ohne bezahltes Konto zählt der Spike zu den **höchstens 3 eigenen Apps** pro Gerät. Nach dem Test lässt er sich wie jede App löschen.

## Testprotokoll

Vorbereitung: In der Dateien-App bzw. im Finder unter iCloud Drive einen leeren Ordner `Spike Zielgerade` anlegen. Auf jedem Gerät den Spike starten, einen eindeutigen Namen eintragen (z. B. «Mac», «iPhone», «iPad») und diesen Ordner wählen.

| Nr. | Test | Vorgehen | Erwartung | Ergebnis |
|---|---|---|---|---|
| T1 | Ordner wählen | Auf allen drei Geräten denselben Ordner wählen, dann «Eigenes Buch schreiben». | Keine Fehlermeldung; im Abschnitt «Alle Dateien» erscheint die eigene Datei. | |
| T2 | Ankommen, App offen | Mac: «Eigenes Buch schreiben». iPhone und iPad haben den Spike offen. | Innerhalb kurzer Zeit «📥 Mac: Zähler … angekommen … s nach dem Schreiben». Sekunden notieren. | |
| T3 | Rückweg | Dasselbe vom iPhone aus; Mac und iPad beobachten. | Wie T2. | |
| T4 | App war geschlossen | iPhone: Spike schliessen (aus dem App-Umschalter wegwischen). Mac: zweimal schreiben. Nach 1–2 Minuten den Spike auf dem iPhone öffnen. | Der neue Zähler erscheint beim Öffnen oder spätestens beim nächsten Takt (15 s). Zeit notieren. | |
| T5 | Neustart | Spike auf allen Geräten beenden und neu starten. | «🔖 Lesezeichen aufgelöst», ohne den Ordner neu zu wählen. Abgleich funktioniert weiter. | |
| T6 | Gleichzeitig | Auf allen drei Geräten «Alle 15 s schreiben» einschalten und 5 Minuten laufen lassen. | Im Ordner liegen genau drei Dateien `geraet-….json`, **keine** Konfliktkopien (z. B. «geraet-… 2.json»). Die Zähler aller Geräte steigen sichtbar. | |
| T7 | Offline | iPhone in den Flugmodus, zweimal schreiben, Flugmodus aus. | Die Änderungen kommen nach dem Wiederverbinden auf Mac und iPad an. | |
| T8 | Neu installieren | Spike vom Mac aus erneut auf das iPhone installieren (wie nach Ablauf der 7 Tage), **ohne** ihn vorher zu löschen. | Kennung und Zähler bleiben; das Lesezeichen gilt weiter. | |
| T9 | Speicher optimiert | iPhone: *Einstellungen › [Name] › iCloud › iCloud Drive › iPhone-Speicher optimieren* ist eingeschaltet (falls verfügbar). Mac schreibt; iPhone öffnet den Spike erst nach einiger Zeit. | Zustand wechselt von «nicht geladen» zu «aktuell»; der Inhalt wird gelesen. | |
| T10 | Versionen | iOS- und macOS-Version jedes Geräts notieren. | Mindestens ein Gerät mit iOS 18.4 oder neuer. | |

Am Schluss bitte das **Protokoll** jedes Geräts über «Teilen» schicken (z. B. als Notiz oder Mail an sich selbst) und mir den Inhalt geben, oder die Spalte «Ergebnis» ausfüllen. Persönliche Angaben enthält das Protokoll nicht; die Gerätenamen wählst du selbst.

## Auswertung (nach dem Test)

| Frage | Ergebnis | Folgerung für ADR-0012 |
|---|---|---|
| 1 Ordner und Lesezeichen | | |
| 2 Ankommen (Sekunden, App offen / geschlossen) | | |
| 3 Keine Konfliktkopien | | |
| 4 Nachladen unter iOS 18.4+ | | |

Geht alles auf: UC-16 zur Freigabe vorlegen und den Abgleich bauen. Geht etwas nicht: ADR-0012 anpassen (z. B. anderer Takt, Hinweis an den Nutzer) oder einen anderen Weg aus BL-03 vorschlagen.

## Nicht Teil des Spikes

- Zusammenführen pro Angabe, Löschvermerke, Stempel: Das ist Logik im Kern und wird nach der Freigabe mit Tests unter Linux gebaut.
- Ob die Kennungen von Erinnerungen und Listen auf allen Geräten gleich sind (ADR-0008, UC-16.7d): eigener kleiner Test beim Bau.
