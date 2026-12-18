# Testanleitung – Etappe 1 (Prototyp «Fundament»)

Ziel dieser Etappe: Vorhaben mit Ziel, Abschlusskriterien, Meilensteinen, Aufgaben und Journal erfassen,
und über «Heute & Woche» sehen, was ansteht. Die Daten bleiben vorerst **auf dem jeweiligen Gerät**
(noch kein Abgleich zwischen iPhone, iPad und Mac – das folgt in Etappe 1b).

## 1. Einrichten (einmalig, ca. 15 Minuten)

1. **Xcode** aus dem App Store installieren und einmal starten (zusätzliche Komponenten installieren lassen).
2. In Xcode: **Settings → Accounts → +** → mit der Apple-ID anmelden. Ein kostenloses Konto genügt für den Anfang.
3. Repository klonen (z. B. in Xcode: *Integrate → Clone…*, oder im Terminal mit `git clone`).
4. Im Ordner `Config` die Datei `Local.xcconfig.example` kopieren und als `Local.xcconfig` speichern.
   Darin `DEVELOPMENT_TEAM` auf die eigene Team-ID setzen.
   *Team-ID finden:* Xcode → Settings → Accounts → Apple-ID wählen → beim Team steht die ID; oder
   einfach im nächsten Schritt in Xcode unter *Signing & Capabilities* das Team wählen und die angezeigte ID übernehmen.
5. `Vorhaben.xcodeproj` öffnen.

## 2. Auf dem Mac starten

1. Oben links das Schema **VorhabenMac** und als Ziel **My Mac** wählen.
2. **▶︎** (⌘R) drücken.

## 3. Auf iPhone oder iPad starten

1. Gerät per Kabel mit dem Mac verbinden und auf dem Gerät «Vertrauen» bestätigen.
2. Auf dem Gerät **Entwicklermodus** einschalten: *Einstellungen → Datenschutz & Sicherheit → Entwicklermodus*
   (Gerät startet neu). Der Schalter erscheint erst, nachdem das Gerät einmal mit Xcode verbunden war.
3. In Xcode das Schema **Vorhaben** und als Ziel das eigene Gerät wählen, **▶︎** drücken.
4. Beim ersten Start meldet das Gerät eventuell einen «nicht vertrauenswürdigen Entwickler»:
   *Einstellungen → Allgemein → VPN & Geräteverwaltung → (Apple-ID) → Vertrauen*.

Hinweis zum kostenlosen Konto: Die App läuft auf iPhone/iPad **7 Tage**, danach einfach erneut aus Xcode starten
(die Daten bleiben erhalten). Mit dem kostenpflichtigen Konto entfällt das.

Alternativ ohne Gerät: In Xcode als Ziel einen **iPhone- oder iPad-Simulator** wählen.

## 4. Was bitte testen

Zum schnellen Einstieg: In der Seitenleiste **«Beispiel-Vorhaben laden»** (oder Menü **…** → *Beispiel-Vorhaben hinzufügen*).
Die Beispiele lassen sich danach einzeln löschen (Vorhaben öffnen → **…** → *Vorhaben löschen*).

- [ ] **Übersicht**: Vorhaben sind nach Aktiv / Ideen / Pausiert / Abgeschlossen gruppiert, mit nächster Frist.
- [ ] **Heute & Woche**: Überfällige, heutige, morgige und kommende Aufgaben und Meilensteine aller aktiven Vorhaben.
      Abhaken direkt in der Liste; Tippen auf einen Eintrag öffnet das Vorhaben.
- [ ] **Neues Vorhaben** (＋): Name, Ziel (mit Leitfragen), Abschlusskriterien, Zeitraum, Farbe und Symbol.
- [ ] **Vorhaben-Seite**: Fortschritt, nächste Frist, Ziel, «Fertig, wenn …» (abhakbar), Meilensteine, Aufgaben, Journal.
- [ ] **Aufgaben**: Schnell erfassen (Text eingeben + Eingabetaste) oder über «Details …» mit Fälligkeit, Status und Meilenstein.
      Filter Offen / Erledigt / Alle. Wischen zum Löschen.
- [ ] **Meilensteine**: Hinzufügen, Termin setzen, Flagge antippen = erreicht.
- [ ] **Journal**: Notiz hinzufügen, wird mit Datum gespeichert.
- [ ] **Abschliessen**: Sind alle Kriterien erfüllt, erscheint «Vorhaben abschliessen».
- [ ] **Status** ändern (Menü **…**): Idee, Aktiv, Pausiert, Abgeschlossen, Archiviert.
- [ ] **Daten bleiben erhalten**: App beenden und neu starten.
- [ ] **Ein echtes Vorhaben** erfassen (z. B. die Renovation) – passt die Struktur? Was fehlt, was stört?

## 5. Rückmeldung

Am hilfreichsten sind:

- **Was funktioniert nicht?** – kurze Beschreibung und, wenn möglich, ein Screenshot.
- **Build-Fehler in Xcode**: Im Fehlerbereich links (Symbol ⚠︎/✕) Rechtsklick auf die Meldung → *Copy* und in den Chat einfügen.
  Für das ganze Protokoll: *Report Navigator* (⌘9) → letzten Build wählen → rechts oben *Export…*
- **Was fehlt oder stört** in der Bedienung – besonders auf dem iPhone.

## Bekannte Einschränkungen dieses Prototyps

- Kein Abgleich zwischen Geräten (Etappe 1b).
- Noch keine Kalender-, Erinnerungs-, Kontakt-, Dokument- oder Mail-Anbindung (Etappen 2 und 3).
- Fälligkeiten sind tagesgenau (keine Uhrzeiten).
- Nur Deutsch.
