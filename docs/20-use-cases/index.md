---
status: Entwurf
version: 0.3
---

# Use Cases – Übersicht

> **Status: Entwurf** · Notation nach Alistair Cockburn, *Writing Effective Use Cases* ([Vorlage](vorlage.md)).
> Ausgearbeitet sind die zwei wichtigsten Use Cases (★, Auswahl siehe ⚠️ A-07), für Inkrement 2 UC-12 (Q-INT-01-60) und für Kontakte UC-05 (Q-INT-01-90, Q-INT-01-91, Entwurf). UC-16 (Abgleich) ist ausgearbeitet und in v1.1 freigegeben (Q-INT-01-103). Die übrigen sind **identifiziert**, aber noch nicht ausgearbeitet.

## Diagramm

```mermaid
flowchart LR
    nutzer["👤 Nutzer"]

    subgraph app["Zielgerade (App)"]
        uc01(["★ UC-01 Vorhaben aufsetzen"])
        uc02(["★ UC-02 Eckpunkte eines Vorhabens erfassen"])
        uc03(["UC-03 Arbeitszeit einplanen"])
        uc04(["★ UC-04 Aufgabe erledigen"])
        uc05(["★ UC-05 Kontakt zuordnen"])
        uc06(["UC-06 Dokument oder Mail verlinken"])
        uc07(["UC-07 Projektordner verwalten"])
        uc08(["★ UC-08 Vorhaben einsehen und bearbeiten"])
        uc09(["UC-09 Vorhaben abschliessen"])
        uc10(["UC-10 Mit anderen Apps zusammenführen ⚠️"])
        uc11(["UC-11 Vorhaben überblicken"])
        uc12(["★ UC-12 Aufgaben mit Erinnerungen verknüpfen"])
        uc13(["★ UC-13 Aufgabe bearbeiten"])
        uc14(["★ UC-14 Aufgabe entfernen"])
        uc15(["★ UC-15 Termin bearbeiten oder entfernen"])
        uc16(["★ UC-16 Datenstand zwischen Geräten abgleichen"])
        uc17(["★ UC-17 Logbuch führen"])
    end

    kalender["🗓 Apple Kalender"]
    erinnerungen["☑️ Apple Erinnerungen"]
    adressbuch["📇 Adressbuch"]
    mail["✉️ Apple Mail"]
    ablage["📁 iCloud Drive / OneDrive"]
    abgleich["☁️ Abgleichsordner in iCloud Drive"]

    nutzer --- uc01 & uc02 & uc03 & uc04 & uc05 & uc06 & uc07 & uc08 & uc09 & uc10 & uc11 & uc12 & uc13 & uc14 & uc15 & uc16 & uc17
    uc17 -. "5b" .-> uc12
    uc17 -. "4" .-> uc05
    uc01 -. "danach" .-> uc02
    uc10 -. "⚠️ A-02" .- erinnerungen
    uc12 --- erinnerungen
    uc13 & uc14 & uc04 --- erinnerungen
    uc02 -. "5a" .-> uc12
    uc10 -. "⚠️ A-03" .- kalender
    uc05 --- adressbuch
    uc06 --- mail
    uc10 -. "F-19" .- mail
    uc06 --- ablage
    uc07 --- ablage
    uc16 --- abgleich

    classDef wichtig fill:#fff4d6,stroke:#d08a00,stroke-width:2px
    class uc01,uc02,uc04,uc05,uc08,uc12,uc13,uc14 wichtig
```

Gestrichelte Linien mit ⚠️ stehen für Anbindungen, die auf einer Annahme beruhen.

## Liste

| ID | Use Case (Ziel des Nutzers) | Ebene | Ausarbeitung | Deckt ab | Status |
|---|---|---|---|---|---|
| UC-01 | [Vorhaben aufsetzen](UC-01-vorhaben-aufsetzen.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-VOR-01, FA-VOR-02, FA-VOR-03, FA-VOR-04, FA-VOR-05, FA-VOR-06, FA-VOR-08, FA-VOR-13, FA-VOR-15, FA-VOR-17, FA-VOR-18 | Entwurf (v1.3, redaktionell; v1.2 freigegeben) |
| UC-02 | [Eckpunkte eines Vorhabens erfassen](UC-02-eckpunkte-erfassen.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-AUF-01, FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07, FA-AUF-08, FA-TER-01, FA-TER-02, FA-TER-03, FA-VOR-09 | Entwurf (v1.3, redaktionell; v1.2 freigegeben) |
| UC-03 | Arbeitszeit für ein Vorhaben einplanen | 🌊 Benutzerziel | identifiziert | FA-ZEI-01, FA-ZEI-02 | Entwurf |
| UC-04 | [Aufgabe erledigen](UC-04-aufgabe-erledigen.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-AUF-03, FA-AUF-05, FA-AUF-08 | Entwurf (v1.1, redaktionell; v1.0 freigegeben) |
| UC-05 | [Kontakt einem Vorhaben zuordnen](UC-05-kontakt-zuordnen.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-KON-01, FA-KON-02, FA-KON-03, FA-KON-04, FA-KON-05, FA-KON-06, FA-KON-07, FA-KON-08, FA-KON-09, FA-KON-10, FA-KON-11, FA-KON-12, FA-KON-13, FA-KON-14, FA-KON-15, FA-KON-16, FA-KON-17, FA-AUF-04, FA-TER-04 | Entwurf (v1.1, Änderung von v1.0: \*i) |
| UC-06 | Dokument oder Mail verlinken | 🌊 Benutzerziel | identifiziert | FA-DOK-01, FA-DOK-03, FA-DOK-04 | Entwurf |
| UC-07 | Projektordner verwalten | 🌊 Benutzerziel | identifiziert | FA-DOK-02 | Entwurf |
| UC-08 | [Vorhaben einsehen, bearbeiten und starten](UC-08-vorhaben-bearbeiten.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-VOR-03, FA-VOR-09, FA-VOR-14, FA-VOR-16, FA-VOR-17, FA-VOR-18, FA-INT-04 | Entwurf (v1.1, redaktionell; v1.0 freigegeben) |
| UC-09 | Vorhaben abschliessen | 🌊 Benutzerziel | identifiziert | FA-VOR-07 | Entwurf |
| UC-10 | Vorhaben mit anderen Apps zusammenführen (Kalender, Erinnerungen, Mail) ⚠️ A-02, A-03, A-29 | 🐟 Teilfunktion | identifiziert, im Prototyp skizziert | FA-AUF-05, FA-TER-05, FA-ZEI-03, FA-INT-01, FA-INT-02, FA-INT-03, FA-INT-05 | Entwurf |
| UC-11 | Vorhaben überblicken (Zustand, Fortschritt, Sortierung) | 🌊 Benutzerziel | identifiziert, im Prototyp skizziert | FA-VOR-10, FA-VOR-11, FA-VOR-12 | Entwurf |
| UC-12 | [Aufgaben mit Apple Erinnerungen verknüpfen](UC-12-aufgaben-mit-erinnerungen-verknuepfen.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-AUF-05, FA-AUF-08, FA-AUF-09, FA-AUF-10, FA-AUF-11, FA-INT-01, FA-INT-03, FA-INT-04 | Freigegeben (v1.1) |
| UC-13 | [Aufgabe bearbeiten](UC-13-aufgabe-bearbeiten.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07, FA-AUF-12 | Entwurf (v1.1, redaktionell; v1.0 freigegeben) |
| UC-14 | [Aufgabe entfernen](UC-14-aufgabe-entfernen.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-AUF-05, FA-AUF-13, FA-AUF-14 | Entwurf (v1.1, redaktionell; v1.0 freigegeben) |
| UC-15 | [Termin bearbeiten oder entfernen](UC-15-termin-bearbeiten-entfernen.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-TER-01, FA-TER-06 | Entwurf |
| UC-16 | [Datenstand zwischen Geräten abgleichen](UC-16-datenstand-abgleichen.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-ABG-01, FA-ABG-02, FA-ABG-03, FA-ABG-04, FA-ABG-05, FA-ABG-06 | Freigegeben (v1.1) |
| UC-17 | [Logbuch eines Vorhabens führen](UC-17-logbuch-fuehren.md) | 🌊 Benutzerziel | ★ ausgearbeitet | FA-LOG-01, FA-LOG-02, FA-LOG-03, FA-LOG-04, FA-LOG-05, FA-LOG-06, FA-LOG-07, FA-LOG-08, FA-LOG-09, FA-LOG-10, FA-LOG-11 | Entwurf (v0.1) |

Nicht-funktionale Anforderungen und Randbedingungen gelten für alle Use Cases und sind in den ausgearbeiteten Use Cases unter *Rückverfolgbarkeit* aufgeführt.

## Warum diese zwei zuerst (⚠️ A-07)

Im Interview kommt zuerst und am ausführlichsten vor, was die App leisten soll (B-01):

1. **«… unterstützt, das Ziel zu beschreiben, dass ich mit diesem Projekt erreichen möchte»** → UC-01
2. **«… die wichtigsten Eckpunkte wie irgendwelche Termine oder Deadlines aber auch Aufgaben vielleicht auch mit Fälligkeitsdatum»** → UC-02

Zusammen ergeben sie das kleinste nutzbare Werkzeug: ein Vorhaben mit klarem Ziel und Ende sowie den wichtigsten Fristen, Terminen und Aufgaben.
