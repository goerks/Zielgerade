# Spike 01 – Swift-Durchstich im Build-Container

| | |
|---|---|
| **Art** | Technischer Spike (Wegwerf-Code, wird nicht weiterentwickelt) |
| **Rolle** | Koordinator / Entwickler (Agent) |
| **Datum** | 2026-12-19 |
| **Status** | Teil A abgeschlossen ✅ · Teil B offen (braucht GitHub-Repository) |
| **Bezug** | [ADR-0002 Entwicklungsumgebung](../../docs/entscheidungen/0002-entwicklungsumgebung.md) |

## Fragestellung

Lässt sich eine native Apple-App so entwickeln, dass ein Agent **ohne Zugriff auf einen Mac** möglichst viel selbständig bauen und prüfen kann?

- **A – Linux-Container:** Baut und testet ein plattformunabhängiges Swift-Paket (Datumslogik, JSON, Observation)? Lässt sich das Xcode-Projekt im Container erzeugen?
- **B – macOS in der Cloud (GitHub Actions):** Lässt sich dieselbe App für iPhone, iPad und Mac bauen und im Simulator starten?

## Vorgehen

```bash
tools/container-setup.sh               # Swift + XcodeGen nach /opt (fixierte Versionen)
spikes/01-swift-durchstich/run.sh      # Werkzeuge, Tests, Projekterzeugung, Syntaxprüfung
```

Inhalt: ein Mini-Paket `DurchstichKern` mit drei Tests und eine Mini-App mit SwiftUI (eine Liste, ein Knopf). Aus der `project.yml` werden zwei Ziele erzeugt: iOS und macOS.

## Ergebnis Teil A (Linux-Container)

| Prüfpunkt | Ergebnis |
|---|---|
| Swift 6.4.4 unter Ubuntu 24.04 installierbar | ✅ ca. 1 GB Download, mit XcodeGen-Build rund 3 Minuten |
| Paket bauen und testen (`swift test`) | ✅ 3/3 Tests grün, ca. 9 s |
| Kalender `de_CH`, Wochenbeginn Montag, Tagesdifferenzen | ✅ |
| JSON mit ISO-8601-Datum (Rundlauf) | ✅ |
| `Observation` (`@Observable`, `withObservationTracking`) | ✅ |
| XcodeGen 2.49.1 aus dem Quellcode bauen | ✅ |
| Xcode-Projekt (iOS + macOS) im Container erzeugen | ✅ 2 Ziele, 2 Schemata |
| SwiftUI-Code kompilieren | ❌ nicht möglich (kein SwiftUI unter Linux), nur Syntaxprüfung mit `swiftc -parse` |

### Erkenntnisse

1. **Unter Linux muss `import Observation` explizit stehen**, auch in Testdateien. Unter macOS wird das Modul häufig mit eingebunden, so dass der Fehler dort nicht auffällt. Der Spike ist genau daran gescheitert und wurde korrigiert.
2. **XcodeGen braucht einen Benutzernamen** (Umgebungsvariable `USER`), sonst bricht es mit «Couldn't find current username» ab. `tools/env.sh` setzt ihn.
3. **ISO-8601 speichert Zeiten nur auf die Sekunde genau.** Für das Speicherformat genügt das, aber Tests dürfen keine exakte Gleichheit mit `Date()` erwarten.
4. **Die Trennlinie ist klar:** Alles, was nicht SwiftUI oder ein Apple-Framework ist, lässt sich im Container vollständig bauen und testen. Daraus folgt die Architekturregel: Logik gehört in den plattformunabhängigen Kern, die Apple-Anbindungen bleiben dünne Adapter.
5. **Rückmeldungen aus dem Container sind schnell** (Sekunden). Mac-Builds in der Cloud dauern Minuten und kosten Kontingent. Deshalb werden sie sparsam und gezielt ausgelöst.

## Teil B (offen)

Sobald das GitHub-Repository besteht:

- [ ] Workflow: `swift test` unter Linux, danach auf macOS `xcodegen generate`, `xcodebuild` für iOS-Simulator und macOS
- [ ] App im Simulator starten und einen Screenshot erzeugen
- [ ] Logs und Screenshot vom Agenten auswerten lassen (Rückkanal ohne Mac-Zugriff)
- [ ] Laufzeit und Verbrauch an Mac-Minuten festhalten
