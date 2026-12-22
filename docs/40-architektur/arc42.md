---
status: Entwurf
version: 0.1
---

# Architektur (arc42)

> **Status: Entwurf** · Version 0.1 · Gliederung nach [arc42](https://arc42.org). Dieser Teil hält **Rahmenbedingungen und Entscheidungen** nachvollziehbar fest. Die Anforderungen selbst stehen in der [Spezifikation](../10-anforderungen/anforderungen.md).
> Abschnitte mit *folgt* werden ausgearbeitet, sobald die betreffenden Use Cases freigegeben sind.

## 1. Einführung und Ziele

### 1.1 Aufgabenstellung

Zielgerade ist eine persönliche App für **zeitlich begrenzte Vorhaben** mit klarem Ziel und Ende. Wesentlich sind: ein Vorhaben mit Ziel und Abschlusskriterien aufsetzen ([UC-01](../20-use-cases/UC-01-vorhaben-aufsetzen.md)) und seine Eckpunkte erfassen, also Aufgaben, Fristen und Termine ([UC-02](../20-use-cases/UC-02-eckpunkte-erfassen.md)). Übersicht aller Use Cases: [Use Cases](../20-use-cases/index.md).

### 1.2 Qualitätsziele

| Priorität | Qualitätsziel | Bedeutung | Anforderungen |
|---|---|---|---|
| 1 | **Datenhoheit** | Daten bleiben auf den Geräten des Nutzers, in seiner iCloud oder seinem OneDrive; keine externe KI. | NFA-DAT-01, RB-KI-01 |
| 2 | **Benutzbarkeit auf dem iPhone** | iPhone und Mac sind die Hauptgeräte; unterwegs wird auf dem iPhone erfasst. ⚠️ A-17 | NFA-BEN-01 |
| 3 | **Nachvollziehbarkeit** | Von jeder Zeile Code und jedem Test zurück zur Anforderung und zur Quelle; teilbar mit Lernenden. | RB-PRO-01, RB-PRO-04 |

⚠️ **Annahme A-17:** Reihenfolge der Qualitätsziele. Im Interview wurden Datenschutz und das iPhone betont; die Rangfolge selbst wurde nicht besprochen.

### 1.3 Stakeholder

| Rolle | Erwartung |
|---|---|
| Auftraggeber und Nutzer | Funktionierendes Werkzeug für die eigenen Vorhaben; gibt die Spezifikation frei. |
| Lernende | Lesen die Spezifikation und den Entwicklungsweg als Vorzeigebeispiel (Q-INT-01-18, Q-INT-01-28). |
| Agenten-Rollen | Arbeiten ausschliesslich auf Basis freigegebener Spezifikation (siehe [Vorgehen](../90-vorgehen/vorgehen.md)). |

## 2. Randbedingungen

Alle Randbedingungen mit Quelle: [Anforderungen, Kapitel 3](../10-anforderungen/anforderungen.md#3-randbedingungen). Architekturrelevant sind vor allem:

| ID | Randbedingung | Auswirkung auf die Architektur |
|---|---|---|
| RB-TEC-01 | iOS, iPadOS, macOS; kein Windows | Native Apple-App ([ADR-0001](entscheidungen/0001-native-apple-app.md)) |
| RB-TEC-02 | Apple-Welt mit iCloud | Anbindung an Kalender, Erinnerungen, Kontakte über Apple-Frameworks |
| RB-TEC-03 | Dokumente in iCloud Drive oder OneDrive | Dokumente nur verlinken, Zugriff über die Dateien-App bzw. Dateisystem |
| RB-KI-01 | Keine externe KI | Keine Netzwerkdienste ausser iCloud/OneDrive ([ADR-0003](entscheidungen/0003-keine-externe-ki-im-produkt.md)) |
| RB-ORG-01 | Ein Nutzer | Keine Benutzerverwaltung, keine Freigabe an Dritte |
| RB-ORG-02 | Eigengebrauch | Installation über Xcode bzw. TestFlight, kein App-Store-Eintrag |
| RB-PRO-03 | Agent ohne Mac-Zugriff | Entwicklung in drei Ebenen ([ADR-0002](entscheidungen/0002-entwicklungsumgebung.md)) |
| RB-PRO-01 | Spec-driven | Vorgehen und Artefakte ([ADR-0005](entscheidungen/0005-spec-driven-vorgehen.md)) |

## 3. Kontextabgrenzung

### 3.1 Fachlicher Kontext

```mermaid
flowchart LR
    nutzer["👤 Nutzer"]
    app["Zielgerade"]
    kalender["🗓 Apple Kalender"]
    erinnerungen["☑️ Apple Erinnerungen"]
    adressbuch["📇 Adressbuch"]
    mail["✉️ Apple Mail"]
    ablage["📁 iCloud Drive / OneDrive"]
    icloud["☁️ iCloud Drive (Abgleichsordner)"]

    nutzer -- "Vorhaben, Ziele, Eckpunkte" --> app
    app -. "Termine, Fristen, Arbeitsblöcke ⚠️ A-03" .-> kalender
    app -. "Aufgaben ⚠️ A-02" .-> erinnerungen
    app -- "Kontakte verknüpfen / übernehmen" --> adressbuch
    app -- "Mail-Verweise öffnen" --> mail
    app -- "Dokumente verlinken, Projektordner" --> ablage
    app -- "Gerätebuch (ADR-0011)" --> icloud
```

| Nachbar | Austausch | Anforderungen |
|---|---|---|
| Apple Kalender | Termine, Fristen, Arbeitsblöcke (Richtung offen, F-03) | FA-TER-05, FA-ZEI-03 |
| Apple Erinnerungen | Aufgaben (Richtung offen, F-02) | FA-AUF-05 |
| Adressbuch | Kontakte verknüpfen, übernehmen | FA-KON-02, FA-KON-04 |
| Apple Mail | Verweise auf Mails öffnen | FA-DOK-03, FA-DOK-04 |
| iCloud Drive / OneDrive | Dokumente, Projektordner | FA-DOK-01, FA-DOK-02 |
| iCloud Drive (Abgleichsordner) | Abgleich zwischen den Geräten über Gerätebücher (ADR-0011) | NFA-DAT-02, FA-ABG-01 bis FA-ABG-06 |

### 3.2 Technischer Kontext

*Folgt* mit der Entscheidung zur Datenhaltung (siehe Abschnitt 8).

## 4. Lösungsstrategie

| Thema | Strategie | Entscheidung |
|---|---|---|
| Plattform | Native App in Swift/SwiftUI, eine Codebasis für iPhone, iPad und Mac | ADR-0001 |
| Struktur | **Plattformunabhängiger Kern** (Fachlogik, testbar unter Linux) plus **dünne Adapter** zu Apple-Frameworks | ADR-0002 |
| KI | Keine externe KI; Unterstützung beim Ziel vorbehaltlich F-01 regelbasiert, optional Apple-KI auf dem Gerät | ADR-0003 |
| Vorgehen | Spec-driven nach Artefakten des Unified Process, Use Cases nach Cockburn, Modelle in Mermaid | ADR-0005 |
| Dokumentation | Doku-Website aus dem Repository (MkDocs) | ADR-0006 |

## 5. Bausteinsicht

### Ebene 1 (Entwurf)

```mermaid
flowchart TB
    subgraph app["Zielgerade-App"]
        ui["Oberfläche<br/>SwiftUI · iPhone, iPad, Mac"]
        kern["Kern<br/>Datenmodell, Regeln<br/>plattformunabhängig"]
        subgraph adapter["Adapter (Apple-Frameworks)"]
            speicher["Speicherung / Abgleich"]
            kal["Kalender & Erinnerungen"]
            kon["Kontakte"]
            dat["Dateien & Mail-Links"]
        end
    end
    ui --> kern
    kern --> speicher & kal & kon & dat
```

| Baustein | Verantwortung | Testbar im Container |
|---|---|---|
| Oberfläche | Darstellung, Eingabe; setzt die Abläufe der Use Cases um | nein (nur in CI auf macOS) |
| Kern | Entitäten aus dem [Datenmodell](../30-datenmodell/datenmodell.md), Regeln (z. B. Pflichtangaben, Reihenfolge der Eckpunkte) | **ja** |
| Adapter | Zugriff auf Speicherung, Kalender, Erinnerungen, Kontakte, Dateien, Mail | nein; im Kern über Schnittstellen ersetzt durch Testdoubles |

Ebene 2 *folgt* nach Freigabe von UC-01 und UC-02.

## 6. Laufzeitsicht

*Folgt*: je freigegebenem Use Case ein Ablauf (Hauptszenario durch die Bausteine).

## 7. Verteilungssicht

```mermaid
flowchart LR
    subgraph geraete["Geräte des Nutzers"]
        iphone["iPhone"]
        ipad["iPad"]
        mac["Mac"]
    end
    icloud["iCloud des Nutzers"]
    iphone & ipad & mac -- "Abgleich über Gerätebücher (ADR-0011)" --- icloud

    subgraph entwicklung["Entwicklung (ADR-0002)"]
        container["A · Linux-Container<br/>Kern, Tests, Doku"]
        ci["B · GitHub Actions macOS<br/>Build, Simulator"]
    end
    container --> ci
    ci -. "Xcode / TestFlight" .-> geraete
```

## 8. Querschnittliche Konzepte

| Konzept | Stand |
|---|---|
| **Rückverfolgbarkeit** | IDs nach [Konventionen](../90-vorgehen/konventionen.md). Code und Tests nennen die IDs der Anforderungen und Use-Case-Schritte; geprüft durch `tools/trace.py`. |
| **Datenhaltung** | Ab Inkrement 1: versioniertes JSON-Dokument auf dem Gerät, Migration im Kern ([ADR-0007](entscheidungen/0007-datenhaltung-inkrement-1.md), NFA-DAT-03). Abgleich zwischen Geräten über Gerätebücher in einem selbst gewählten iCloud-Drive-Ordner, Zusammenführen pro Attribut im Kern, später CloudKit ([ADR-0011](entscheidungen/0011-abgleich-ueber-geraetebuecher.md), Entwurf). |
| **Sprache** | Oberfläche Deutsch (Schweiz). ⚠️ A-18: keine weiteren Sprachen nötig. |
| **Gestaltung** | Farbwelt und App-Symbol: Varianten im [Prototyp](../50-prototyp/index.md); Entscheid durch den Auftraggeber (Q-INT-01-32). |

## 9. Architekturentscheidungen

Siehe [Entscheidungen](entscheidungen/README.md).

## 10. Qualitätsanforderungen

| Qualitätsziel | Szenario | Anforderung |
|---|---|---|
| Datenhoheit | Der Nutzer erfasst ein Vorhaben; die Angaben werden nur auf dem Gerät, in seiner iCloud oder in OneDrive gespeichert, kein anderer Dienst erhält sie. | NFA-DAT-01 |
| Datenhoheit | Die App ist ohne Verbindung zu einem KI-Dienst voll funktionsfähig. | RB-KI-01 |
| Benutzbarkeit | Der Nutzer erfasst unterwegs auf dem iPhone eine Frist aus einer soeben erhaltenen Mail, ohne den Mac zu brauchen. | NFA-BEN-01, UC-02 |
| Nachvollziehbarkeit | Eine Studentin wählt eine Funktion der App und findet über die Rückverfolgbarkeit Use Case, Anforderung und Interview-Beleg. | RB-PRO-04 |

## 11. Risiken und technische Schulden

| Risiko | Auswirkung | Massnahme |
|---|---|---|
| Mails mit «Erinnern» aus Apple Mail lassen sich vermutlich nicht von anderen Apps auslesen (keine bekannte Schnittstelle; noch nicht geprüft) | FA-INT-02 evtl. nur über den Umweg Apple Erinnerungen erfüllbar | F-19 klären, Spike vor UC-10 |
| Mail-Verweise sind auf iPhone/iPad nur eingeschränkt möglich (Apple bietet dort kaum Unterstützung) | FA-DOK-03 auf dem iPhone evtl. nur Öffnen, nicht Verknüpfen | Spike vor UC-06 |
| Abgleich mit dem Kalender in beide Richtungen ist aufwendig | Aufwand, Konflikte | Erst F-03 klären; ggf. nur eine Richtung. Für Erinnerungen gelöst: Erinnerungen ist massgebend, keine Doppelführung (ADR-0008) |
| Das Öffnen der Erinnerungen-App direkt bei einer Erinnerung beruht auf einem nicht dokumentierten Link (auf iOS 26.5 und macOS 26.7 in der CI geprüft: öffnet die Liste mit der Erinnerung) | FA-INT-03 evtl. nur «Erinnerungen-App öffnen»; Link kann mit neuen Systemversionen wegfallen | Spike vor Inkrement 2 (ADR-0008); Rückfall auf allgemeines Öffnen |
| macOS-Builds in GitHub Actions sind bei privaten Repositories kontingentiert | Kosten, langsamere Rückmeldung | Builds gezielt auslösen; Repository evtl. öffentlich (Q-INT-01-28) |
| Ohne kostenpflichtiges Apple-Developer-Konto keine iCloud-Berechtigung; App auf iPhone und iPad läuft 7 Tage | Abgleich nur über selbst gewählten Ordner; Neuinstallation alle 7 Tage | Abgleich über Gerätebücher (ADR-0011); später CloudKit |
| iOS lädt Dateien anderer Geräte aus dem Ordner nicht verlässlich nach (seit iOS 18.4) | Abgleich verzögert | Laden ausdrücklich anfordern; Spike auf den eigenen Geräten vor dem Bau (ADR-0011) |
| Der explorative Prototyp (Branch `archiv/explorativer-prototyp`) wurde ohne Spezifikation gebaut | Versuchung, Code ungeprüft zu übernehmen | Nur als Lernmaterial; Umsetzung neu aus der freigegebenen Spezifikation |

## 12. Glossar

Siehe [Datenmodell](../30-datenmodell/datenmodell.md) und [Glossar](../30-datenmodell/glossar.md).
