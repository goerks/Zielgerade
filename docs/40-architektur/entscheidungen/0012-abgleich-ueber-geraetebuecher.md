# ADR-0012: Abgleich über Gerätebücher in einem selbst gewählten iCloud-Drive-Ordner, später CloudKit

- **Status:** Entwurf · vorgeschlagen (Weg vom Auftraggeber gewählt, Q-INT-01-100; Umsetzung mit UC-16 v1.0 freigegeben, Q-INT-01-102; das technische Konzept ist ein Vorschlag des Agenten in der Rolle Architekt)
- **Datum:** 2026-12-22
- **Rolle:** Architekt (Agent)
- **Quellen:** Q-INT-01-99, Q-INT-01-100, Q-INT-01-101, NFA-DAT-01, NFA-DAT-02, NFA-DAT-05, NFA-DAT-06, NFA-DAT-07, UC-16

## Kontext

Die Daten liegen heute pro Gerät in einem JSON-Dokument (ADR-0007). Der Auftraggeber will sie zwischen iPhone, iPad und Mac abgleichen: ohne bezahltes Konto, möglichst feingranular und stabil, später einfach auf den Abgleich von Apple umstellbar (Q-INT-01-99). Er hat Weg 4 aus dem Backlog gewählt (BL-03): einen selbst gewählten Ordner in iCloud Drive (Q-INT-01-100).

### Machbarkeit (geprüft am 2026-12-22)

| Frage | Ergebnis | Beleg |
|---|---|---|
| Hat die App ohne bezahltes Konto eine iCloud-Berechtigung? | **Nein.** In Apples Tabelle der Berechtigungen fehlen für «Apple Developer» (ohne Programm) auf iOS und macOS *iCloud: CloudKit*, *iCloud documents*, *key-value storage* und *Push notifications*. | Apple: «Supported capabilities (iOS)» und «(macOS)» |
| Darf die App ohne Konto auf einen Ordner zugreifen, den der Nutzer wählt, auch in iCloud Drive? | **Ja.** Ab iOS 13 wählt der Nutzer einen Ordner aus einem beliebigen Dateianbieter, auch iCloud. Die App darf ihn rekursiv lesen und schreiben, auch Dateien, die später dazukommen, und kann ein **Lesezeichen** speichern, um den Ordner beim nächsten Start wieder zu öffnen. Lesen und Schreiben soll über **Dateikoordination** (`NSFileCoordinator`) laufen. | Apple: «Providing access to directories» (UIKit) |
| Geht das auch auf dem Mac ohne Konto? | **Ja.** *App Sandbox* steht auch ohne Programm zur Verfügung; der Zugriff auf vom Nutzer gewählte Dateien muss von heute «nur lesen» auf **«lesen und schreiben»** erweitert werden, dazu Lesezeichen mit Sicherheitsbereich. | Apple: «Supported capabilities (macOS)»; `app/project.yml` |
| Grenzen ohne Konto | App-Profile auf iPhone und iPad gelten **7 Tage**, danach neu installieren (Daten bleiben); höchstens **3 Apps** und **3 Geräte**. | Apple: «Developer account overview» |
| Lädt iOS geänderte Dateien anderer Geräte von selbst? | **Nicht verlässlich.** Seit iOS 18.4 wird laut Entwicklerforum die neuste Fassung einer Datei nicht mehr sofort geladen. Der Weg: vor dem Lesen das Laden **ausdrücklich anfordern** (`startDownloadingUbiquitousItem`), den Ladezustand prüfen und koordiniert lesen. | Apple Developer Forums, Beitrag 785030 (gemeldet als FB17662379) |
| Kann die App Änderungen im Ordner beobachten? | Nur eingeschränkt: Die Suche nach iCloud-Dateien (`NSMetadataQuery`) braucht die iCloud-Berechtigung. Darum gleicht die App zu festen Anlässen ab (A-65), nicht auf Benachrichtigung. | Archivierte Anleitung von Apple zur Dokumentauswahl |

**Ergebnis:** Weg 4 ist ohne bezahltes Konto möglich. Das verbleibende Risiko ist das Nachladen unter iOS; der Auftraggeber prüft es beim Ausprobieren der fertigen App (Q-INT-01-102).

## Entscheid (Vorschlag)

### 1. Ablage

- Der Nutzer wählt auf jedem Gerät einmal denselben Ordner in iCloud Drive (FA-ABG-01). Die App speichert ein Lesezeichen und öffnet den Ordner bei jedem Abgleich damit; nur auf dem Gerät, nicht abgeglichen.
- Im Ordner liegt **pro Gerät eine Datei, das Gerätebuch**: `geraet-<Kennung des Geräts>.json`. **Jedes Gerät schreibt nur seine eigene Datei** und liest die der anderen. So erzeugt iCloud Drive keine Konfliktkopien (NFA-DAT-06).
- Das Gerätebuch enthält den **vollständigen Stand** des Geräts (kein Änderungsprotokoll), mit Änderungsstempeln und Löschvermerken, dazu Kennung, Name und Formatversion des Buchs. Bei wenigen Vorhaben pro Jahr (NFA-MEN-01) bleibt die Datei klein. Ein vollständiger Stand ist robuster als ein Protokoll: Ein Gerät, das lange nicht abgeglichen hat, braucht nur das neuste Buch jedes anderen Geräts.
- Die eigene Datenhaltung bleibt wie in ADR-0007 (`zielgerade.json` auf dem Gerät, atomar geschrieben). Der Ordner ist nur der Transport.

### 2. Zusammenführen (im Kern, unter Linux testbar)

- **Kennung** jedes Eintrags (gibt es schon) ordnet Einträge zwischen Geräten zu.
- **Änderungsstempel pro Attribut** (A-63, A-64): Zeit, Zähler und Kennung des Geräts (hybride logische Uhr). Pro Attribut gilt der spätere Stempel. Mehrfachwerte (gelöste Erinnerungen) werden vereinigt.
- **Löschvermerke** (FA-ABG-04): Entfernte Einträge hinterlassen Kennung und Stempel und kommen so nicht zurück. Hat ein Gerät denselben Eintrag später geändert, gewinnt die spätere Handlung (Q-INT-01-101): Ein Löschvermerk gilt nur, wenn sein Stempel später ist als jede Änderung des Eintrags.
- Die Regeln sind **kommutativ, assoziativ und idempotent**: Die Reihenfolge, in der Bücher gelesen werden, und wie oft, ändert das Ergebnis nicht. Damit sehen alle Geräte nach dem Abgleich denselben Stand (NFA-DAT-02). Das ist die Grundlage der Tests für NFA-DAT-06.
- Regeln der Fachlichkeit, die über mehrere Einträge gehen (Bezeichnung eindeutig, FA-VOR-18), werden nach dem Zusammenführen **geprüft und angezeigt**, nicht durch Verwerfen von Daten erzwungen (A-67).
- Verknüpfte Erinnerungen: Abgeglichen werden geräteübergreifende Kennung und Rückverweis (ADR-0008), nicht die gerätebezogene Kennung. Doppelte Listen pro Vorhaben: Die Liste mit dem früheren Stempel bleibt, die Erinnerungen der anderen werden verschoben, die leere Liste gelöscht (Q-INT-01-101, UC-16.7d).

### 3. Ablauf eines Abgleichs (UC-16, Schritte 5–9)

1. Eigenes Gerätebuch koordiniert und atomar schreiben.
2. Ordner auflisten, für jedes fremde Gerätebuch das Laden anfordern, Ladezustand prüfen.
3. Geladene Bücher koordiniert lesen, Formatversion prüfen (neuer → nicht übernehmen, A-70), zusammenführen.
4. Bei Änderung: lokal speichern, eigenes Buch neu schreiben.
5. Stand des Abgleichs nachführen (FA-ABG-05).

Ausgelöst wird bei Start, Rückkehr in den Vordergrund, kurz nach Änderungen und regelmässig, solange die App offen ist (A-65).

### 4. Aufbau im Code

| Baustein | Ort | Testbar |
|---|---|---|
| Stempel, Löschvermerke, Zusammenführen, Gerätebuch lesen und schreiben (als Daten) | Kern (`ZielgeradeKern`) | unter Linux, vollständig |
| Speicherformat 5 mit Migration aus v1–v4 (Stempel für bestehende Angaben, `erfasstAm` aus der bisherigen Reihenfolge, A-69) | Kern | unter Linux, mit Beispieldatei `format-v3.json` (NFA-DAT-03) |
| Schnittstelle «Abgleich» (Transport: Bücher schreiben, auflisten, laden, lesen) | Kern (Protokoll) | mit Ersatz-Transport im Speicher, unter Linux |
| Umsetzung «Ordner» (Lesezeichen, Dateikoordination, Laden anfordern) | App (iOS, macOS) | Spike und eigene Geräte; teilweise CI auf macOS |
| Ordnerwahl, Stand des Abgleichs, «Jetzt abgleichen» | App | UI-Tests in der CI, Prüfung auf eigenen Geräten |

### 5. Später mit Abo: Umstellung auf CloudKit (NFA-DAT-07)

| Baustein | Jetzt im Ordner | Später mit CloudKit |
|---|---|---|
| Kennung je Eintrag | Schlüssel beim Zusammenführen | Name des Datensatzes |
| Stempel und Löschvermerke | im Gerätebuch | als Felder im Datensatz |
| Regeln zum Zusammenführen | im Kern | unverändert |
| Schnittstelle «Abgleich» | Umsetzung «Ordner» | Umsetzung «CloudKit» (`CKSyncEngine`, private Datenbank) |

Bei der Umstellung liest die App den Ordner ein letztes Mal, führt zusammen und lädt jeden Eintrag als Datensatz hoch. Danach wird der Ordner nicht mehr gebraucht.

## Betrachtete Alternativen

| Alternative | Bewertung |
|---|---|
| Ein gemeinsames Dokument im Ordner, das alle Geräte schreiben | Gleichzeitiges Schreiben erzeugt in iCloud Drive Konfliktkopien; verstösst gegen NFA-DAT-06. |
| Änderungsprotokoll statt vollständigem Stand | Feiner, aber ein Gerät, das lange nicht abgeglichen hat, braucht alle Protokolldateien; Aufräumen ist heikel. Für die kleine Datenmenge unnötig. |
| Zusammenführen pro Eintrag statt pro Attribut | Einfacher, aber gleichzeitige Änderungen an verschiedenen Angaben gehen verloren; widerspricht «möglichst feingranular» (Q-INT-01-99). |
| Wege 1–3 und 5–7 aus BL-03 | Im Backlog bewertet; Weg 4 vom Auftraggeber gewählt (Q-INT-01-100). |

## Konsequenzen

- Speicherformat 5 mit Migration (Version 4 hat main für die Kontakte vergeben); Kern und Tests wachsen um das Zusammenführen. Kontakte (UC-05) werden mit abgeglichen; ob ein verlinkter Kontakt im Adressbuch fehlt, gilt nur je Gerät, weil die Kennung im Adressbuch je Gerät verschieden sein kann.
- Die Mac-App braucht Lese- und Schreibzugriff auf vom Nutzer gewählte Dateien statt nur Lesezugriff.
- Der Abgleich ist nicht sofort: auf iPhone und iPad nur, solange die App offen ist (A-65).
- **Spike** ([Spike 02](../../../spikes/02-icloud-ordner/README.md), Wegwerf-Code): vom Auftraggeber **nicht getestet**; er lässt direkt umsetzen und prüft beim Ausprobieren (Q-INT-01-102). Der Spike bleibt als Werkzeug zur Fehlersuche. Zu prüfen sind: Ordner wählen, Lesezeichen nach Neustart und nach Neuinstallation nach 7 Tagen, Datei auf einem Gerät schreiben und auf den anderen nachladen, inklusive iOS 18.4 und neuer.
- Erinnerungen: Zu prüfen ist, ob die geräteübergreifende Kennung auf dem anderen Gerät zur selben Erinnerung führt (ADR-0008) und ob die Kennung der Liste eines Vorhabens geräteübergreifend gilt.

## Quellen der Machbarkeitsprüfung

- Apple, Supported capabilities (iOS): https://developer.apple.com/help/account/reference/supported-capabilities-ios
- Apple, Supported capabilities (macOS): https://developer.apple.com/help/account/reference/supported-capabilities-macos
- Apple, Providing access to directories: https://developer.apple.com/documentation/uikit/providing-access-to-directories
- Apple, Developer account overview (Grenzen ohne Programm): https://developer.apple.com/help/account/basics/about-your-developer-account
- Apple Developer Forums, «iCloud Drive changes in iOS 18.4 and later break stated API»: https://developer.apple.com/forums/thread/785030
