# Konzept «Vorhaben»

## Ausgangslage

Mehrere zeitlich begrenzte Vorhaben pro Jahr (ca. 4–5, teils umfangreich), z. B.:

- Renovation der Eigentümergemeinschaft (Anforderungskatalog, Offerten, Förderantrag, Versammlungen, Verteilung der Förderbeiträge)
- Abschlussarbeit (Disposition, Planung der Arbeitszeit, Abgabe, Bewertung, Bekanntgabe)
- Überarbeitung von fünf Kursen und Aufbau des neuen Moduls «Requirements Engineering & KI»
- Reiseplanung

Pro Vorhaben braucht es ein **Ziel**, **klare Abschlusskriterien**, **Termine/Deadlines**, **Aufgaben mit Fälligkeit**,
**Kontakte**, **Dokumente** und **Mails** – und die eigene **Arbeitszeit** soll eingeplant werden können.

## Leitplanken

| Thema | Entscheid |
|---|---|
| Geräte | iPhone (Hauptgerät), Mac, iPad. Windows nicht nötig. |
| Daten | Lokal; Abgleich höchstens über die private iCloud. Kein eigener Server. |
| KI | Keine externen Dienste (kein Claude, kein ChatGPT). Apple-KI auf dem Gerät ist erlaubt, aber optional. |
| Nutzung | Nur für mich selbst. |
| Dokumente | Werden verlinkt (Projektordner in iCloud Drive oder OneDrive), nicht kopiert. |
| Mails | Nur verlinkt (Apple Mail). |
| Kalender, Erinnerungen, Kontakte | Apple (iCloud). |

## Lösung

Native App in Swift/SwiftUI für iPhone, iPad und Mac.

- **Kern (`VorhabenCore`)**: plattformunabhängiges Swift-Paket mit Datenmodell, Regeln und Speicherung.
  Baut und testet auch unter Linux – so kann die Entwicklung grösstenteils in der Cloud stattfinden.
- **Oberfläche**: SwiftUI, eine gemeinsame Codebasis für alle drei Geräte.
- **Apple-Anbindungen** (Kalender, Erinnerungen, Kontakte, iCloud) als dünne Adapter um den Kern.

### Datenmodell

```
Vorhaben
 ├─ Name, Symbol, Farbe, Status (Idee → aktiv → pausiert → abgeschlossen → archiviert)
 ├─ Ziel, Abschlusskriterien («fertig, wenn …»)
 ├─ Startdatum, geplantes Ende
 ├─ Meilensteine (Termin, erreicht am)
 ├─ Aufgaben (Fälligkeit, Status: offen / in Arbeit / wartet / erledigt, Zuordnung zu Meilenstein)
 ├─ Journal (datierte Notizen)
 ├─ Termine, Arbeitsblöcke ↔ Apple Kalender              (Etappe 2)
 ├─ Aufgaben ↔ Apple Erinnerungen                          (Etappe 2)
 ├─ Kontakte (Adressbuch-Verknüpfung oder Projektkontakt)  (Etappe 3)
 └─ Dokumente, Mails, Projektordner (Links)                (Etappe 3)
```

## Entwicklungsumgebung

| Ebene | Wo | Was |
|---|---|---|
| A | Linux-Container (Claude) | Kern entwickeln und testen |
| B | GitHub Actions (macOS) | Ganze App bauen, im Simulator starten, Screenshots |
| C | Eigene Geräte | iCloud-Abgleich, Installation, Mail-Links, Apple-KI, Alltagstest |

## Etappen

| Etappe | Ziel | Status |
|---|---|---|
| 0 Einrichtung | Repository, Xcode-Projekt, Pipeline | in Arbeit |
| 1 Fundament | Vorhaben, Ziel, Kriterien, Meilensteine, Aufgaben, Journal, «Heute & Woche»; lokale Speicherung | Prototyp fertig |
| 1b iCloud | Abgleich zwischen iPhone, iPad und Mac (braucht kostenpflichtiges Developer-Konto) | offen |
| 2 Kalender & Erinnerungen | Termine, Deadlines, Arbeitsblöcke ↔ Kalender; Aufgaben ↔ Erinnerungen | offen |
| 3 Kontakte, Dokumente, Mails | Adressbuch, Projektkontakte, Projektordner, Mail-Links | offen |
| 4 Überblick & Komfort | Zeitachse, Widgets, Siri/Kurzbefehle | offen |
| 5 Vorlagen & Ziel-Assistent | Geführte Zielformulierung, Projektvorlagen, optional Apple-KI auf dem Gerät | offen |

## Offene Punkte

- Interview: Wie wird ein Vorhaben gestartet? (fliesst in Vorlagen und Ziel-Assistent ein)
- Kalender: ein gemeinsamer Kalender «Vorhaben» oder je Vorhaben ein eigener?
- Regeln für den Abgleich mit Erinnerungen und Kalender (was gilt bei Änderungen an beiden Orten?)
- Speicherung für iCloud: Die aktuelle JSON-Datei wird in Etappe 1b durch einen CloudKit-Abgleich ergänzt.
