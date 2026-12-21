---
status: Entwurf
version: 0.1
---

# Inkrement 1 – Durchstich UC-01 und UC-02

> **Status: Entwurf** (Umsetzungsbericht) · Grundlage: UC-01 v1.0 und UC-02 v1.0, freigegeben am 19.12.2026 (Q-INT-01-52) · Auftrag: die App bauen, keinen Prototyp (Q-INT-01-50)

## Umfang

| Use Case | Umgesetzt | Später |
|---|---|---|
| [UC-01 Vorhaben aufsetzen](../20-use-cases/UC-01-vorhaben-aufsetzen.md) | Hauptszenario; Erweiterungen 2a (Leitfragen), 3a (Kritikalität *hoch*), 3b (heute starten), 5a (Bezeichnung fehlt), \*a (Abbruch) | ungefähres Ende (F-12), Bearbeiten (FA-VOR-14), manuell starten nach dem Anlegen (FA-VOR-16) |
| [UC-02 Eckpunkte erfassen](../20-use-cases/UC-02-eckpunkte-erfassen.md) | Aufgaben und Termine in eigenen Abschnitten; 6a (Pflichtangabe fehlt), \*a (Abbruch) | Fristen (FA-TER-03), Link, Ende und Ort, gemeinsame zeitliche Ansicht |

Nicht spezifiziert und deshalb bewusst einfach gelöst: Die Liste der Vorhaben zeigt das neueste zuerst (Sortierung folgt mit UC-11).

## Aufbau

| Teil | Ort | Prüfung |
|---|---|---|
| Kern (Modell, Pflichtangaben, Speicherformat mit Migration) | `app/Sources/ZielgeradeKern` | `swift test` im Container und in der CI (Linux und macOS) |
| Oberfläche (SwiftUI, iPhone, iPad, Mac) | `app/App` | Build in der CI auf macOS, Bildschirmfotos aus dem Simulator |
| Projekt | `app/project.yml` → `app/Zielgerade.xcodeproj` | XcodeGen; CI prüft, dass beides zusammenpasst |
| Datenhaltung | JSON-Dokument mit Formatversion | [ADR-0007](../40-architektur/entscheidungen/0007-datenhaltung-inkrement-1.md), NFA-DAT-03 |
| Gestaltung | Farbwelt und App-Symbol «Alpenglühen» | vorläufiger Favorit (Q-INT-01-40) |

## Tests und Rückverfolgbarkeit

Jeder Test nennt im Namen den Use-Case-Schritt oder die Anforderung, die er prüft, z. B. *«UC-01.5a: ohne Bezeichnung entsteht kein Vorhaben (Q-INT-01-42)»*. Stand: 21 Tests, alle grün im Container.

| Prüft | Testdatei |
|---|---|
| UC-01.3a, UC-01.3b, UC-01.5, UC-01.5a, UC-01\*a, FA-VOR-06, FA-VOR-15 | `app/Tests/ZielgeradeKernTests/UC01VorhabenAufsetzenTests.swift` |
| UC-02.6, UC-02.6a, UC-02\*a, FA-AUF-01, FA-AUF-02, FA-TER-01 | `app/Tests/ZielgeradeKernTests/UC02EckpunkteErfassenTests.swift` |
| NFA-DAT-03, ADR-0007 | `app/Tests/ZielgeradeKernTests/SpeicherformatTests.swift` |
| UC-01 Hauptszenario, UC-01.5a, UC-01\*a, UC-02 Hauptszenario, UC-02.6a – an der echten App bedient (Mac und iPhone-Simulator) | `app/UITests/AppUITests.swift` |

Die UI-Tests starten die App – auf dem Mac und im iPhone-Simulator mit denselben Abläufen – mit `-uitest` (leerer Bestand in einem temporären Ordner, keine echten Daten), klicken und tippen wie ein Nutzer und legen bei jedem Schritt ein Bildschirmfoto ab. Sie laufen in der CI auf einem macOS-Rechner von GitHub (`tools/ci-uitest.sh`); Bildschirmfotos, Protokoll und allfällige Absturzberichte stehen danach im Branch `ci-ergebnisse` unter `neueste/mac-ui/` bzw. `neueste/ios-ui/`. Auf dem eigenen Mac: Schema *ZielgeradeMac* oder *ZielgeradeIOS*, *Product → Test* (⌘U).

## Selbst bauen (auf dem Mac)

1. Repository holen, Branch des Pull Requests auschecken.
2. `app/Zielgerade.xcodeproj` in Xcode öffnen.
3. Ziel **ZielgeradeIOS** (iPhone/iPad) oder **ZielgeradeMac** wählen.
4. Für ein eigenes Gerät unter *Signing & Capabilities* das eigene Team wählen; im Simulator und auf dem Mac geht es ohne.

## Testen ohne Mac (Q-INT-01-51)

| Weg | Was | Voraussetzung | Einschätzung |
|---|---|---|---|
| **Bildschirmfotos aus der CI** | Jeder Push baut die App und fotografiert die wichtigsten Ansichten im iPhone-Simulator; Ablage im Branch `ci-ergebnisse` | keine | **eingerichtet**; zum Anschauen, nicht zum Bedienen |
| **TestFlight** | Die CI baut eine signierte App und lädt sie zu TestFlight; Installation und Updates direkt auf iPhone, iPad und Mac | Apple Developer Program (99 USD/Jahr), einmalig ein App-Store-Connect-Schlüssel als GitHub-Secret | **empfohlen**: echtes Gerät, echte App, kein Mac nötig |
| Web-Variante | SwiftUI läuft nicht im Browser. Swift lässt sich zwar nach WebAssembly übersetzen (der Kern ja), die Oberfläche müsste aber ein zweites Mal gebaut werden | zweite Oberfläche | nicht empfohlen: doppelter Aufwand, anderes Gefühl als die App |
| Simulator im Browser (Cloud-Dienst) | Ein Anbieter streamt einen iOS-Simulator in den Browser | Konto beim Anbieter; App liegt bei Dritten | nur mit Demo-Daten denkbar; widerspricht sonst der Datenhoheit (NFA-DAT-01) |

## Baseline

Freigegebener Stand von UC-01 v1.0 und UC-02 v1.0: Commit `a966dab` auf main (vor dem Umschreiben der Geschichte am 21.12.2026, Q-INT-01-89: `8ce6601` auf dem Branch `spec/uc01-uc02`). Die Git-Tags `baseline/uc-01-v1.0` und `baseline/uc-02-v1.0` liegen lokal vor; der Agent darf aus seiner Umgebung keine Tags auf GitHub setzen. Sie lassen sich auf GitHub unter *Releases → Draft a new release → Choose a tag* oder lokal setzen:

```bash
git tag baseline/uc-01-v1.0 a966dab && git tag baseline/uc-02-v1.0 a966dab && git push origin --tags
```
