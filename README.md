# Vorhaben

Persönliche App für zeitlich begrenzte Vorhaben – von der Renovation über die Abschlussarbeit bis zur Modulentwicklung.
Pro Vorhaben: **Ziel**, **Abschlusskriterien** («fertig, wenn …»), **Meilensteine**, **Aufgaben** und ein **Journal**,
dazu eine projektübergreifende Sicht **«Heute & Woche»**.

Läuft auf **iPhone, iPad und Mac**. Daten bleiben lokal auf dem Gerät (später: Abgleich über die private iCloud).
Keine externen Dienste, keine KI-Anbindung.

- Konzept und Etappenplan: [docs/KONZEPT.md](docs/KONZEPT.md)
- Testanleitung für die aktuelle Etappe: [docs/TESTANLEITUNG.md](docs/TESTANLEITUNG.md)

## Aufbau

```
Packages/VorhabenCore/   Plattformunabhängiger Kern: Datenmodell, Logik, Speicherung (+ Tests, laufen auch unter Linux)
App/Shared/              SwiftUI-Oberfläche für iPhone, iPad und Mac
App/iOS, App/macOS/      Info.plist und Berechtigungen je Plattform (von XcodeGen erzeugt)
Config/                  Build-Einstellungen; persönliche Werte in Config/Local.xcconfig (nicht im Repository)
project.yml              Quelle für Vorhaben.xcodeproj (XcodeGen)
scripts/                 Hilfsskripte (Projekt erzeugen, Screenshots, Icon)
.github/workflows/       CI: Kern-Tests (Linux), Mac- und iOS-Build, Screenshots im Simulator
```

## Lokal bauen (Mac)

1. Xcode installieren (App Store), einmal starten und mit der Apple-ID anmelden (Xcode → Settings → Accounts).
2. `Config/Local.xcconfig.example` nach `Config/Local.xcconfig` kopieren und die eigene Team-ID eintragen.
3. `Vorhaben.xcodeproj` öffnen, oben das Schema **VorhabenMac** (Mac) oder **Vorhaben** (iPhone/iPad) wählen, ▶︎ drücken.

Details inkl. Installation auf iPhone/iPad: [docs/TESTANLEITUNG.md](docs/TESTANLEITUNG.md).

## Entwicklung

- Kern testen: `swift test --package-path Packages/VorhabenCore`
- Nach Änderungen an `project.yml`: `scripts/generate-project.sh` (braucht `brew install xcodegen`)
- Startparameter für Demo/Screenshots: `-vorhaben-demo YES -vorhaben-route agenda|project:0|none`
  (Demo-Modus arbeitet nur im Speicher und lässt echte Daten unberührt.)
