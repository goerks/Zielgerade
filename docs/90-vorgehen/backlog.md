---
status: Entwurf
version: 0.3
---

# Backlog

> **Status: Entwurf** · Version 0.3 · Wünsche des Auftraggebers, die **später** umgesetzt werden, und mögliche Pakete. Ein Eintrag wird erst nach Spezifikation und Freigabe gebaut (CLAUDE.md, Regel 1). Die Pakete aus [Inkrement 3](../70-umsetzung/inkrement-3.md#mogliche-weitere-pakete) gehören ebenfalls hierher.

| Nr. | Eintrag | Quelle | Stand | Bemerkung |
|---|---|---|---|---|
| BL-01 | **Website zur Rückverfolgbarkeit auf GitHub Pages:** Anforderungen, Use Cases, CRUD-Matrix und Rückverfolgbarkeit samt den **interaktiven Prototypen** auf einer eigenen, öffentlich erreichbaren Website; zeigt die Idee des Tracings. | Q-INT-01-79, Q-INT-01-85, Q-INT-01-86, Q-INT-01-87, Q-INT-01-88, A-48, ADR-0010 | **umgesetzt** | Variante D, erzeugt mit `tools/website.py`, bereitgestellt über `.github/workflows/website.yml` (ADR-0010). Ohne wortgetreues Interview-Protokoll, Aussagen anonymisiert, Datenschutzprüfung vor jeder Bereitstellung. Offen: F-29 (Repository öffentlich). Ergänzt: Bildschirmfotos und Prototyp-Stellen automatisch der Spur zugeordnet, Prüfung in `trace.py`, Navigation für iPhone, iPad und Mac (ADR-0010 Punkte 4–7, ⚠️ A-62); offen: Prototypen selbst auf die Website. |
| BL-02 | **Kontakte führen:** lokaler Kontakt im Vorhaben; bestehenden Kontakt aus dem Adressbuch **verlinken**; lokalen Kontakt **ins Adressbuch überführen** (nur in diese Richtung). Pflichtangabe mindestens Vorname oder Spitzname (wie Apple Kontakte). Vorhabenübergreifende und wichtige Kontakte. Analog zu den Erinnerungen (UC-12, ADR-0008), aber nicht gleich. | Q-INT-01-80, Q-INT-01-90, Q-INT-01-91, FA-KON-01 bis FA-KON-14 | **spezifiziert (Entwurf)** | [UC-05](../20-use-cases/UC-05-kontakt-zuordnen.md), [ADR-0011](../40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md), [Inkrement 4](../70-umsetzung/inkrement-4.md); wartet auf Freigabe. Variante B mit Schalter gewählt ([Mockups](https://claude.ai/artifact/FM8B46rNTCNM63TaCYQRYu)). Offen F-28, F-33 bis F-37. |
| BL-03 | **Abgleich zwischen Geräten** (Mac, iPad, iPhone): jetzt ohne bezahltes Apple-Konto über einen gemeinsamen Ordner in iCloud Drive, später auf CloudKit überführbar. [Details unten](#bl-03-abgleich-zwischen-geraten). | Q-INT-01-82 bis Q-INT-01-84, Q-INT-01-99, Q-INT-01-100, NFA-DAT-01, NFA-DAT-02 | **umgesetzt** | Weg 4 gewählt (Q-INT-01-100), UC-16 v1.0 freigegeben und umgesetzt (Q-INT-01-102); Test auf den eigenen Geräten offen. [Umsetzung](../70-umsetzung/abgleich.md) |
| BL-04 | Überblick: Zustand, Fortschritt, Sortierung, Sammelansichten | UC-11 | vorgeschlagen | |
| BL-05 | Abschliessen und Archiv | UC-09, F-22 | vorgeschlagen | |
| BL-06 | **Terminverwaltung und Kalender:** Blocker für Arbeiten und Termine (z. B. Besuche, Telefonate) einplanen; **lokal** im Vorhaben oder **global** im Apple Kalender; **umwandeln** und **abgleichen** analog zu den Erinnerungen (UC-12, ADR-0008). Dazu Fristen und ganztägige Termine. | Q-INT-01-81, UC-03, UC-10, FA-TER-05, ⚠️ A-03, F-13 | später | Ob das Umwandeln in beide Richtungen geht (wie bei Erinnerungen) oder nur lokal → global (wie bei Kontakten), wird bei der Ausarbeitung gefragt. |
| BL-07 | Dokumente, Mail, Projektordner | UC-06, UC-07 | vorgeschlagen | |
| BL-08 | Arbeitszeit einplanen | UC-03 | in BL-06 enthalten | Arbeitsblöcke sind Teil der Terminverwaltung (Q-INT-01-81). |
| BL-09 | Verteilung: TestFlight, App Store, In-App-Käufe | F-23, RB-ORG-04 | vorgeschlagen | |
| BL-10 | **Personen-Übersicht** über alle Vorhaben (Idee aus dem Mockup «Variante C»): wer ist wo in welcher Rolle beteiligt. | Q-INT-01-91, F-32 | Idee | Jetzt nicht vorgesehen. |
| BL-11 | **Siri-Vorschläge für Kontakte:** Fremde Apps können die Vorschläge von Siri (z. B. aus Mails) nach heutigem Wissen nicht lesen; bestätigte Vorschläge stehen im Adressbuch und erscheinen schon in der Suche (UC-05). Idee: Hinweis in der Suche «Siri-Vorschläge zuerst in Kontakte bestätigen». | Q-INT-01-98, FA-KON-05 | Idee | Vor Umsetzung spezifizieren und freigeben; Schnittstelle bei neuen Betriebssystem-Versionen erneut prüfen. |
| BL-12 | **Ereignisse im Logbuch:** Der Verlauf zeigt auch, was sonst im Vorhaben geschah (Aufgabe erledigt, Termin angelegt), wie im Mockup «Variante C». | Q-INT-01-107, F-46 | Idee | Nicht in Inkrement 5. |
| BL-13 | **Schreiben mit @ im Logbuch** als Abkürzung im Beschreibungsfeld (aus dem Mockup «Variante B»). | Q-INT-01-109 | Idee | Erst nach Erfahrung mit dem Formular. |

## BL-03: Abgleich zwischen Geräten

**Stand:** **Weg 4 gewählt** (Q-INT-01-100, 22.12.2026). Machbarkeit an den Quellen von Apple geprüft und das Konzept als Entwurf erarbeitet: [UC-16](../20-use-cases/UC-16-datenstand-abgleichen.md), FA-ABG-01 bis FA-ABG-06, NFA-DAT-05 bis NFA-DAT-07, [ADR-0012](../40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md). Die folgende Bewertung bleibt zur Nachvollziehbarkeit stehen.

### Rahmen

- **NFA-DAT-01:** Daten nur auf den eigenen Geräten, in der eigenen iCloud oder im eigenen OneDrive.
- **Ohne bezahltes Apple-Developer-Konto** (Q-INT-01-82): App auf iPhone und iPad 7 Tage lauffähig, dann vom Mac aus neu installieren (Daten bleiben); höchstens drei selbst installierte Apps pro Gerät; die Mac-App läuft ohne Frist. Die App erhält **keine iCloud-Berechtigung** (kein CloudKit, kein eigener iCloud-Ordner der App). Erinnerungen und Kalender funktionieren auch ohne Konto.
- ✅ Die Aussagen zu Berechtigungen und Frist sind an der Quelle (Apple) geprüft, siehe ADR-0012, Abschnitt «Machbarkeit».

### Bewertete Wege

| | Weg | Ohne bezahltes Konto? | Stärken | Schwächen |
|---|---|---|---|---|
| 1 | **CloudKit, private Datenbank** mit `CKSyncEngine` (ab iOS 17, macOS 14) | ❌ nein (iCloud-Berechtigung) | Abgleich pro Eintrag, schnell, offline-fähig; lokale Speicherung bleibt | Mittlerer Aufwand; Datensätze nur in der CI auf macOS testbar |
| 2 | JSON-Dokument im **iCloud-Ordner der App** | ❌ nein (iCloud-Berechtigung) | Kleiner Umbau | Konflikte betreffen die ganze Datei |
| 3 | **SwiftData oder Core Data mit CloudKit** | ❌ nein (iCloud-Berechtigung) | Wenig eigener Code | Speicherung wird ersetzt; keine eindeutigen Felder (Regel «Bezeichnung eindeutig» selbst durchsetzen); bei Konflikten gewinnt die letzte Änderung; Migration nur auf macOS prüfbar |
| 4 | Datei in einem **selbst gewählten Ordner in iCloud Drive** | ✅ ja | Bleibt in der eigenen iCloud; kleiner Umbau; Speicherformat bleibt | Abgleich nicht sofort (auf iPhone und iPad meist erst bei offener App); Ordner einmal pro Gerät wählen; ob iOS die Dateien zuverlässig nachlädt, ist offen (Spike) |
| 5 | Datei in einem selbst gewählten Ordner in **OneDrive** | ✅ ja | Unabhängig von iCloud | Wie 4, aber OneDrive gleicht im Hintergrund auf iPhone und iPad weniger zuverlässig ab |
| 6 | OneDrive über die **Microsoft-Schnittstelle** | ✅ ja (kostenlose App-Registrierung bei Microsoft) | App steuert den Abgleich selbst | Anmeldung bei Microsoft; deutlich mehr Aufwand |
| 7 | **Ohne Cloud** (Export und Import, AirDrop, lokales Netz) | ✅ ja | Keine Cloud | Kein automatischer Abgleich |

Ausgeschlossen wegen NFA-DAT-01: eigene Server, Firebase, Dropbox und Ähnliches.

### Empfehlung (Q-INT-01-83): Weg 4 mit Gerätebüchern, später Weg 1

**Jetzt, ohne Abo:**

1. Auf jedem Gerät wird einmal **derselbe Ordner in iCloud Drive** gewählt (z. B. `iCloud Drive/Zielgerade`). Die App merkt sich den Zugriff dauerhaft (Lesezeichen mit Sicherheitsbereich).
2. **Jedes Gerät schreibt nur seine eigene Datei**, das **Gerätebuch** (z. B. `mac.json`, `iphone.json`, `ipad.json`). Nie schreiben zwei Geräte dieselbe Datei; so entstehen in iCloud Drive **keine Konfliktkopien**.
3. Jedes Gerät **liest die Gerätebücher der anderen** und **führt sie mit dem eigenen Stand zusammen**.
4. Dafür bekommt jeder Eintrag (Vorhaben, Aufgabe, Termin, Abschlusskriterium) einen **Änderungszeitpunkt**; Entferntes wird als **Löschvermerk** geführt, damit es nicht von einem anderen Gerät zurückkommt. Kennungen gibt es schon.
5. Die **Regeln zum Zusammenführen** liegen im **Kern** und sind unter Linux testbar. Vorschlag: pro Eintrag gilt die spätere Änderung; ob pro Feld feiner zusammengeführt wird, ist bei der Spezifikation zu entscheiden.
6. In der App eine Schnittstelle **«Abgleich»** mit der Umsetzung **«Ordner»**.
7. **Verknüpfte Erinnerungen:** Apple gleicht sie selbst ab. Die App speichert schon die geräteübergreifende Kennung (`calendarItemExternalIdentifier`); dass sie auf einem anderen Gerät wiedergefunden wird, ist zu testen.

**Später, mit Abo (Überführung auf CloudKit):**

| Baustein | Jetzt im Ordner | Später mit CloudKit |
|---|---|---|
| Kennung je Eintrag | Schlüssel beim Zusammenführen | wird 1:1 der Name des Datensatzes |
| Änderungszeitpunkt je Eintrag | entscheidet, welche Änderung gilt | gleiche Regel bei Konflikten |
| Löschvermerk | verhindert Wiederauferstehen | entspricht dem Löschen eines Datensatzes |
| Regeln zum Zusammenführen im Kern | werden ausgeführt | werden **unverändert weiterverwendet** |
| Schnittstelle «Abgleich» | Umsetzung «Ordner» | Umsetzung «CloudKit» ersetzt nur den Transport |

Bei der Umstellung liest die App den Ordner ein letztes Mal, führt zusammen und lädt jeden Eintrag als Datensatz in die private iCloud-Datenbank; danach wird der Ordner nicht mehr gebraucht. Daten, Regeln und Tests bleiben.

**Grenzen:** Der Abgleich ist nicht sofort da. Ändern zwei Geräte gleichzeitig dasselbe, gilt die spätere Änderung (zu bestätigen). Das grösste technische Risiko ist das Nachladen aus einem selbst gewählten iCloud-Drive-Ordner unter iOS.

### Vorgehen, sobald entschieden

1. ✅ Spezifikation als Entwurf (22.12.2026): UC-16, Regeln für Konflikte (A-63, A-64, F-38), ADR-0012, A-05 bestätigt, Speicherformat mit Migration (im ADR beschrieben; nach dem Zusammenführen mit den Kontakten Version 5). F-38 bis F-40 beantwortet (Q-INT-01-101).
2. ~~Spike~~ zum iCloud-Drive-Ordner ([Spike 02](../../spikes/02-icloud-ordner/README.md)): vom Auftraggeber ausgelassen (Q-INT-01-102).
3. ✅ Gebaut (22.12.2026): Kern mit Tests, App mit Ordnerwahl ([Umsetzung](../70-umsetzung/abgleich.md)). **← Ausprobieren durch den Auftraggeber**
4. Später mit Abo: Umsetzung «CloudKit» ergänzen und einmal übernehmen.

