---
status: Entwurf
version: 0.2
---

# Abgleich zwischen Geräten (UC-16)

> **Status: Entwurf** · Version 0.2 (gegenüber v0.1: mit main zusammengeführt; Kontakte werden mit abgeglichen; Speicherformat 5) · Umsetzung von [UC-16](../20-use-cases/UC-16-datenstand-abgleichen.md) v1.1 (freigegeben 2026-12-24, Q-INT-01-103; v1.0 freigegeben 2026-12-22, Q-INT-01-102) nach [ADR-0012](../40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md). Gebaut für iPhone, iPad und Mac; **Test auf den eigenen Geräten durch den Auftraggeber offen.**

## Umfang

| Teil | Inhalt | Spezifikation |
|---|---|---|
| Einrichten | Ordner in iCloud Drive wählen, wechseln, Abgleich ausschalten; Name des Geräts | UC-16.1–4, \*a, FA-ABG-01, A-68 |
| Abgleich | Eigenes Gerätebuch schreiben, die anderen laden und lesen, pro Attribut zusammenführen, Entferntes entfernen | UC-16.5–8, FA-ABG-02 bis FA-ABG-04, A-63, A-64 |
| Auslöser | Beim Start, beim Wechsel in den Vordergrund, 3 s nach jeder Änderung, jede Minute, solange die App offen ist | A-65 |
| Stand | Zuletzt abgeglichen, andere Geräte, Hinweise; «Jetzt abgleichen» | UC-16.9, \*b, \*c, FA-ABG-05, FA-ABG-06, A-66 |
| Regeln | Spätere Änderung gilt; spätere Handlung gewinnt gegen Entfernen; doppelte Bezeichnung wird gekennzeichnet; ältere Liste in Erinnerungen bleibt | UC-16.4a, 7c, 7d, A-67, Q-INT-01-101 |
| Schutz | Nicht geladene, beschädigte und neuere Gerätebücher werden gemeldet und nicht übernommen; ohne Ordner bleibt alles benutzbar | UC-16.6a, 6b, 7a, 7b, A-70, NFA-DAT-06 |
| Kontakte | Kontakte (UC-05) werden wie Vorhaben abgeglichen, pro Angabe; die Beteiligungen eines Vorhabens sind eine Angabe des Vorhabens. «Nicht mehr im Adressbuch» gilt nur auf dem Gerät, das es feststellt | NFA-DAT-02, FA-ABG-03, FA-ABG-04, FA-KON-13 |
| Speicherformat 5 | Buchhaltung des Abgleichs (Gerät, Uhr, Stempel pro Attribut, Löschvermerke); Migration aus den Versionen 1–4 (Version 4 = Kontakte) | NFA-DAT-03, A-69 |

## Aufbau im Code

| Baustein | Ort | Inhalt |
|---|---|---|
| Stempel, Uhr, Regeln | `app/Sources/ZielgeradeKern/Abgleich/Abgleichsstand.swift` | `Stempel`, `Uhr` (hybride logische Uhr), `Abgleichsstand.zusammengefuehrt` |
| Zerlegen und Zusammensetzen | `…/Abgleich/Projektion.swift` | Vorhaben und Kontakte ↔ Einträge mit Attributen (generisch über das Speicherformat) |
| Buchhaltung | `…/Abgleich/Stempelbuch.swift` | Stempel pro Attribut, Löschvermerke, Migration, DM-Gerät |
| Gerätebuch | `…/Abgleich/Geraetebuch.swift` | Datei im Ordner, eigene Formatversion |
| Ablauf | `…/Abgleich/Abgleich.swift`, `…/Abgleich/BestandAbgleich.swift` | Schnittstelle `Abgleichsablage`, Steuerung, Zusammenführen im Bestand |
| Ordner in iCloud Drive | `app/App/OrdnerAblage.swift` | Lesezeichen, Dateikoordination, Laden anfordern |
| Ansicht | `app/App/AbgleichAnsicht.swift` | Einrichten und Stand des Abgleichs (Symbol oben in der Liste der Vorhaben) |
| Mac-Berechtigung | `app/Mac/Zielgerade.entitlements`, `app/project.yml` | Lesen und Schreiben vom Nutzer gewählter Ordner, dauerhafte Lesezeichen |

Angepasst: Die Verknüpfung mit Erinnerungen überschreibt die gerätebezogene Kennung einer Erinnerung nicht mehr, wenn die geräteübergreifende passt (sonst überschrieben sich Geräte gegenseitig). Fehlt die Liste eines Vorhabens unter ihrer Kennung, sucht die App eine gleichnamige Liste, bevor sie eine neue anlegt.

## Tests

| Test | Prüft |
|---|---|
| `UC16AbgleichTests` (28 Tests, Kern, Linux und macOS) | Uhr und Regeln (kommutativ, assoziativ, idempotent), Ankommen, erster Abgleich vereinigt, pro Attribut, spätere gilt, nachgehende Uhr, Entfernen, entfernt und später geändert, «Rückgängig», drei Geräte, Reihenfolge, doppelte Bezeichnung, nicht geladen, nicht erreichbar, neueres und beschädigtes Gerätebuch, Konfliktkopien, doppelte Liste in Erinnerungen, Migration v3 → v5 und v4 → v5, Formatversion 5, Gerätename, Anstossen, Kontakte (Ankommen, pro Angabe, Löschen, «nicht mehr im Adressbuch» nur lokal) |
| `SpeicherformatTests` | Formatversionen 1–4 werden weiterhin gelesen und auf Version 5 geschrieben |
| `AbgleichUITests.test_UC16_AbgleichOhneOrdner` (Mac, iPhone, iPad) | Ansicht «Abgleich» ohne Ordner, Foto `UC16-1-ohne-ordner` |

Nicht automatisch prüfbar: die Ordnerwahl des Systems und iCloud Drive selbst. Das prüft der Auftraggeber beim Ausprobieren.

## Ausprobieren auf den eigenen Geräten

1. In Xcode `app/Zielgerade.xcodeproj` öffnen, eigenes Team wählen, auf Mac, iPhone und iPad installieren (wie bisher).
2. In der Dateien-App bzw. im Finder unter iCloud Drive einen Ordner **Zielgerade** anlegen.
3. Auf jedem Gerät oben in der Liste der Vorhaben auf das Symbol **Abgleich** (☁︎ mit Schrägstrich) tippen, **Ordner in iCloud Drive wählen …**, den Ordner **Zielgerade** wählen. Der Name des Geräts lässt sich anpassen.
4. Prüfen:

| Nr. | Was | Erwartung |
|---|---|---|
| 1 | Auf dem Mac ein Vorhaben anlegen; das iPhone hat Zielgerade offen. | Erscheint auf dem iPhone nach wenigen Sekunden bis etwa einer Minute. |
| 2 | Auf dem iPhone eine Aufgabe ergänzen, auf dem Mac gleichzeitig das Ziel desselben Vorhabens ändern. | Beides ist nachher auf beiden Geräten zu sehen. |
| 3 | Zielgerade auf dem iPhone schliessen, auf dem Mac etwas ändern, iPhone wieder öffnen. | Die Änderung erscheint beim Öffnen. |
| 4 | Eine Aufgabe auf einem Gerät entfernen. | Sie verschwindet überall und kommt nicht zurück. |
| 5 | Ansicht «Abgleich» öffnen. | Zeigt «Zuletzt abgeglichen» und die anderen Geräte; Hinweise nur, wenn etwas nicht ging. |
| 6 | Im Ordner nachsehen. | Pro Gerät genau eine Datei `geraet-….json`, keine Konfliktkopien. |
| 7 | Die bisherigen Daten auf jedem Gerät. | Bleiben erhalten und werden beim ersten Abgleich vereinigt. Gleich benannte Vorhaben sind gekennzeichnet («Bezeichnung doppelt») und lassen sich umbenennen. |
| 8 | Auf dem Mac einen Kontakt nur in Zielgerade erfassen und einem Vorhaben zuordnen. | Kontakt und Rolle erscheinen im Vorhaben auf den anderen Geräten. |

Meldet die Ansicht «noch nicht geladen» über längere Zeit, lädt iOS die Datei nicht nach (das bekannte Risiko aus ADR-0012). Dann bitte Bescheid geben, mit iOS-Version.

## Grenzen

- Kein Abgleich im Hintergrund auf iPhone und iPad (A-65).
- Die Kennung einer Liste in Erinnerungen kann je Gerät verschieden sein; die App findet die Liste dann über ihren Namen. Neue Erinnerungen, die direkt in Erinnerungen in der Liste erfasst werden (UC-12\*c), erscheinen nur auf Geräten, die die Liste unter ihrer Kennung kennen. Zu beobachten.
- Ein Gerät aus dem Abgleich entfernen folgt später (Q-INT-01-101).
- **Verlinkte Kontakte:** Die Kennung eines Eintrags im Adressbuch ist nicht auf jedem Gerät sicher dieselbe. Ein auf dem Mac verlinkter Kontakt kann deshalb auf dem iPhone als «nicht mehr im Adressbuch» erscheinen und dort seine Kontaktkarte nicht öffnen. Der Kontakt bleibt erhalten; der Vermerk gilt nur auf diesem Gerät und wird nicht weitergegeben. Zu beobachten; eine Lösung (z. B. Kennung je Gerät oder Suche über den Namen) braucht eine Änderung an UC-05.
- Die Beteiligungen eines Vorhabens werden als Ganzes abgeglichen: Ordnen zwei Geräte vor dem Abgleich demselben Vorhaben verschiedene Kontakte zu, gilt die spätere Zuordnung; der andere Kontakt bleibt gespeichert, ist aber dem Vorhaben nicht mehr zugeordnet.
