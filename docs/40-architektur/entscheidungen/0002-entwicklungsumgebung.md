# ADR-0002: Entwicklung in drei Ebenen

- **Status:** Entwurf · Entscheid im Gespräch getroffen (siehe Quellen), Dokument noch nicht freigegeben
- **Datum:** 2026-12-19
- **Rolle:** Koordinator (Vorschlag), Auftraggeber (Entscheid)
- **Quellen:** Q-INT-01-15, Q-INT-01-16, [Spike 01](https://github.com/goerks/Zielgerade/tree/main/spikes/01-swift-durchstich)

## Kontext

Der Agent arbeitet in einem Linux-Container und erhält keinen Zugriff auf den Mac des Auftraggebers. Apple-Apps lassen sich aber nur auf macOS bauen. Trotzdem soll der Agent pro Etappe selbständig bis zu einem testbaren Stand arbeiten können.

## Entscheid

| Ebene | Wo | Was | Wer |
|---|---|---|---|
| A | Linux-Container | Plattformunabhängigen Kern bauen und testen, Xcode-Projekt erzeugen | Agent, sofort |
| B | GitHub Actions (macOS) | Ganze App bauen, im Simulator starten, Screenshots | Agent, über Push und Logs |
| C | Eigene Geräte | iCloud-Abgleich, Installation, Mail-Links, Apple-KI, Alltagstest | Auftraggeber, Rückmeldung an den Agenten |

**Architekturregel:** Die Logik liegt in einem plattformunabhängigen Swift-Paket. Apple-Frameworks wie SwiftUI, EventKit, Contacts und CloudKit werden nur über dünne Adapter angesprochen.

Das Xcode-Projekt wird aus `project.yml` erzeugt (XcodeGen). Die Werkzeuge sind über `tools/container-setup.sh` mit festen Versionen eingerichtet.

## Konsequenzen

- Schnelle Rückmeldung im Container (Sekunden), teurere Rückmeldung in der Cloud (Minuten). Mac-Builds werden deshalb gezielt ausgelöst.
- Für private Repositories ist das Kontingent an macOS-Minuten von GitHub Actions begrenzt.
- Der Auftraggeber liefert für Ebene C Rückmeldungen, Logs und Screenshots.
