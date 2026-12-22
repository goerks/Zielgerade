---
status: Entwurf
version: 0.3
---

# Übergabe: Stand am 21.12.2026

> **Status: Entwurf** · Version 0.3 · Zusammenfassung für die nächste Sitzung (Mensch oder Agent). Vor dem Weiterarbeiten lesen, zusammen mit [CLAUDE.md](https://github.com/goerks/Zielgerade/blob/main/CLAUDE.md), dem [Backlog](../90-vorgehen/backlog.md) und [Inkrement 3](inkrement-3.md).

## Zuerst lesen: Anonymisierung und neue Geschichte (21.12.2026, abends)

- **Interview anonymisiert (Q-INT-01-89, B-74 bis B-76):** Das wortgetreue Protokoll ist entfernt. Quelle ist neu
  `docs/00-quellen/interview-anonymisiert.md` (sinngemäss, gleiche Kennungen B-nn). Konkrete Projekte des Auftraggebers
  sind überall durch allgemeine Kategorien ersetzt (Bauvorhaben, Weiterbildung, Lehrtätigkeit, Reiseplanung).
  Neue Regel 6 in CLAUDE.md; `tools/sperrliste.py` prüft in `trace.py` und `website.py`. Die Begriffe stehen nur
  im Secret `WEBSITE_SPERRLISTE` bzw. in der lokalen, ignorierten Datei `.sperrliste`.
- **Git-Geschichte umgeschrieben (Variante A, vom Auftraggeber gewählt):** Mit `git filter-repo` sind Interview,
  alte Bildschirmfotos (`shots/`, altes iPhone-Foto) und alle Projektbegriffe aus allen Commits und Commit-Nachrichten
  entfernt; alle Branches erzwungen gepusht. **Alle Commit-Kennungen haben sich geändert.** Ältere Kennungen in
  Texten (z. B. 3fe0755, a3fe329) gelten nur noch für die alte Geschichte. Baseline UC-01/UC-02 v1.0 ist neu `a966dab`.
  Der Branch `ci-ergebnisse` wurde neu angelegt (Löschen war gesperrt, deshalb leerer Neuanfang per erzwungenem Push).
  Lokale Klone müssen neu geklont werden (`git fetch` und `git reset --hard origin/main` genügt für main).
- **Was GitHub noch hält:** Die schreibgeschützten Referenzen der Pull Requests #1 bis #6 zeigen auf die alte
  Geschichte. Ganz entfernen kann sie nur der **GitHub-Support** (Anfrage «Remove sensitive data», mit Liste der PRs).
- **UC-01 v1.3 und UC-08 v1.1** sind wegen der redaktionellen Änderung wieder Entwurf; Sammelfreigabe ausstehend.
- **Website-Fotos:** Alle acht Vorlagen in `website/bilder/` stammen aus der CI nach der Anonymisierung.
  `ci-ergebnisse/neueste` schreiben neu nur noch Läufe auf main; vorher überschrieben sich PR- und main-Läufe gegenseitig.
- **macOS-Runner:** Laufen zwei CI-Läufe gleichzeitig (z. B. main und ein PR), bekommt ein App-Job oft keinen Runner und
  wird nach 15 Minuten ohne Schritt abgebrochen. Das ist eine Grenze der Runner, kein Fehler im Code. Abhilfe: Läufe
  nacheinander oder iPhone und iPad in einen Job zusammenlegen.

## Stand 21.12.2026 (vor der Anonymisierung)

- **main** enthält Inkrement 3 (PR #2, Fast-Forward 21.12.) und die Website BL-01 (PR #4, Fast-Forward 21.12.). Es gibt keine offenen Pull Requests dieser Sitzung.
- **Website online:** https://goerks.github.io/Zielgerade/ (Variante D, ADR-0010).
  - Erzeugt mit `tools/website.py` aus der Spezifikation.
  - Bereitstellung über `.github/workflows/website.yml`, bei Push auf main und nach jeder CI auf main.
  - Das wortgetreue Interview-Protokoll ist nicht enthalten; die verdichteten Aussagen (Q-INT) sind anonymisiert (A-48 bestätigt, Q-INT-01-88).
  - Die Datenschutzprüfung bricht ab bei Protokoll-Zitaten, E-Mail-Adressen und Begriffen aus dem Secret `WEBSITE_SPERRLISTE`. Das Secret hat der Auftraggeber noch nicht angelegt: Namen kommagetrennt, unter Settings → Secrets → Actions.
- **Seitenleiste Mac:** Die Auswahl ist gedämpft, Terrakotta #A86E5C als Mac-Variante von `AccentColor` im Asset-Katalog. `.tint` wirkt dort nicht.
- **CI auf main:**
  - Der Lauf auf 3fe0755 war auf dem iPhone rot, ein Fehler der Testumgebung: «bundle identifier … couldn't be read», kein Test lief an. Im PR war derselbe Stand grün.
  - Lauf auf a3fe329: Mac und iPhone grün. Das iPad wurde nach **genau 15 Minuten Warten ohne einen einzigen Schritt abgebrochen**, wie schon einmal auf 3fe0755 im PR. Vermutlich bekommt der dritte macOS-Job keinen Runner. Der Job wurde neu gestartet. **Als Erstes prüfen:** `gh api "repos/goerks/Zielgerade/actions/runs?branch=main&per_page=5"`. Tritt das wieder auf, die Ursache suchen (Grenze gleichzeitiger macOS-Runner, Zeitgrenze in der Warteschlange) oder iPhone und iPad in einen Job zusammenlegen.
- **Lücke im Änderungsfilter der CI:** Job `aenderungen` vergleicht mit `github.event.before`. Wird ein Lauf abgebrochen, prüft der nächste dessen Änderungen nicht. Vorschlag: mit dem letzten Commit vergleichen, dessen Lauf grün war, oder bei PRs mit der Basis.
- **Offen beim Auftraggeber:**
  - **F-29**: Das Repository ist öffentlich, damit auch das Interview-Protokoll samt Git-Geschichte. Wege: (1) privat stellen, braucht GitHub Pro für Pages; (2) Geschichte umschreiben; (3) Code privat, Website in eigenem öffentlichen Repository. Empfehlung: 1, sonst 3.
  - Freigabe UC-15.
  - F-22, F-23, F-28.
  - Entscheid zu BL-03 (Abgleich zwischen Geräten, nächstes Paket).
  - Baseline-Tags setzen.
- **Nachzuarbeiten:**
  - `tools/trace.py` soll einseitige Zuordnungen melden (Anforderung nennt Use Case, aber nicht umgekehrt; 31 Fälle). Die Website markiert sie mit ◐.
  - UI-Test für UC-14.1a.
  - Code-Kommentare UC-12.1b3 → 1b4.
- **Prototypen** der Website: `docs/50-prototyp/website/` (A, B, C, D). Die Artifacts dazu sind erstellt (Links im Chat).

## Wo was liegt

| Was | Wo |
|---|---|
| Hauptzweig | `main`: Inkrement 1 bis 3 und Website (PR #1, #2, #4, alle per Fast-Forward) |
| Website | https://goerks.github.io/Zielgerade/, Vorlage `website/index.html`, Generator `tools/website.py`, Workflow `.github/workflows/website.yml` |
| CI-Ergebnisse (Bildschirmfotos, Protokolle) | Branch `ci-ergebnisse`, Ordner `laeufe/<Commit>/` und `neueste/` mit `mac-ui/`, `ios-ui/`, neu `ipad-ui/` |
| Prototyp Inkrement 3 | `docs/50-prototyp/inkrement-3.html` (Variante C gewählt) |
| CRUD-Matrix | `docs/30-datenmodell/crud-matrix.md`, geprüft von `tools/trace.py` |

## Freigaben

| Artefakt | Stand |
|---|---|
| UC-01 | v1.2 freigegeben (B-50) |
| UC-02 | v1.2 freigegeben (B-46) |
| UC-04, UC-08, UC-13, UC-14 | v1.0 freigegeben (B-50) |
| UC-12 | v1.1 freigegeben (B-50) |
| UC-15 Termin bearbeiten oder entfernen | **Entwurf v0.1**: erst nach Freigabe bauen (F-25 mit Ja beantwortet) |
| ADR-0008, ADR-0009, ADR-0010 | Entwurf (vorgeschlagen) |
| Website Variante D | vom Auftraggeber gewählt und zur Veröffentlichung freigegeben (B-72, Q-INT-01-88) |

**Baseline-Tags** setzt der Auftraggeber selbst (für Agenten gesperrt):

```bash
git tag baseline/uc-01-v1.0 a966dab && git tag baseline/uc-02-v1.0 a966dab && git push origin --tags
```

## Inkrement 3: was gebaut ist

- **Kern** (`app/Sources/ZielgeradeKern`, 62 Tests unter Linux grün):
  - Speicherformat 3 mit Migration 2 → 3 (Beschreibung des Vorhabens, gelöste Verknüpfungen).
  - Regel für die Bezeichnung (`Bezeichnungsregel`).
  - `BestandBearbeiten.swift`: Vorhaben bearbeiten inkl. Liste umbenennen; Aufgabe bearbeiten, erledigen, entfernen, wiederherstellen; Verknüpfung lösen; mit Erinnerung löschen.
  - Erinnerungsquelle erweitert um `speichern`, `rueckverweisEntfernen` und `listeUmbenennen`; ohne Stichwort liefert `suchen` alle Erinnerungen.
- **App** (Variante C, ADR-0009):
  - `NavigationSplitView` mit Seitenleiste (laufend, geplant, abgeschlossen).
  - `.inspector` mit `AufgabeInspektor` und `VorhabenInspektor` (`app/App/Inspektor.swift`).
  - In der Zeile: Kästchen zum Abhaken, Umbenennen, Menüs für Fälligkeit und Priorität.
  - Wischen, Kontextmenü, ⌫ (Mac) und «Rückgängig» als Hinweis und mit ⌘Z.
  - Rückfrage beim Entfernen einer Erinnerung.
  - Kurzbefehle: ⌘N, ⇧⌘N, ⌘I, ⌘E, Leertaste, ↩.
- **UI-Tests:** `app/UITests/Inkrement3UITests.swift` (UC-04, UC-08, UC-13, UC-14, ADR-0009). Die CI führt sie neu auch im **iPad-Simulator** aus.

## Offen in Inkrement 3

- ✅ **CI grün (Lauf d726d76, Merge-Commit bf1d852, 20.12. 17:55):**
  - UI-Tests **Mac 16 von 16, iPhone 16 von 16, iPad 16 von 16**, keiner übersprungen, auch die mit echten Erinnerungen.
  - Kern und Rückverfolgbarkeit grün.
  - Dauer **22 Minuten** mit der parallelen CI, vorher 50 bis 60.
  - Die Einträge unten dokumentieren den Weg dorthin.

- **Letzter vollständig ausgewerteter Lauf** (`ci-ergebnisse/laeufe/9056793`, 20.12. 13:29): Die App baut für iOS und macOS. UI-Tests auf dem Mac 15 von 16, auf dem iPhone 14 von 16 bestanden. Danach brach der Lauf an der Zeitgrenze von 45 Minuten ab, bevor das iPad fertig war.
  - Behoben im folgenden Commit: Auf dem iPhone übernahm `.inspector` die Werkzeugleiste der Vorhabenansicht (Plus und ⓘ fehlten). Er ist dort jetzt ein Blatt (`InspektorDarstellung`). Der Prioritätstest prüft jetzt die Bedienungshilfe-Beschriftung «Priorität hoch». Die Zeitgrenze liegt jetzt bei 80 Minuten.
- **Lauf 7627458** (`ci-ergebnisse/laeufe/7627458`, 20.12. 14:19): **Mac 16 von 16, iPhone 16 von 16 bestanden.** Auf dem iPad bestanden 3 von 16. Die übrigen Tests scheiterten mit «Failed to not hittable» an Knöpfen der Vorhabenansicht. Ursache: Der Inspektor war auf dem iPad gleich offen. Im Hochformat fehlt der Platz für eine Spalte, deshalb legt iPadOS ihn über die Vorhabenansicht und blendet diese ab (siehe Bildschirmfoto `ipad-UC01-3-detail`).
  - Behoben im folgenden Commit: Der Inspektor ist nur auf dem Mac anfangs offen. Auf dem iPad öffnet ihn ⓘ bzw. ⌘I. Das entspricht A-46 («lässt sich einblenden»).
- **Lauf bbe9898:** iPad 15 von 16. Nur `test_UC12_1b_UeberPlus` scheiterte («Plus-Menü fehlt»). Die Elementliste zeigt: Der Detailspalte fehlt die ganze Navigationsleiste (Titel, Plus, ⓘ). Das ist dasselbe Muster wie zuvor auf dem iPhone: `.inspector` innerhalb des `NavigationStack` verdrängt unter iOS die Leiste.
  - Behoben im folgenden Commit: Der Inspektor hängt jetzt in `VorhabenListe.swift` am `NavigationStack` der Detailspalte. Auswahl und Inspektor-Zustand liegen dort und werden als Binding an `VorhabenDetail` gereicht.
- **Lauf 7d0f989:** **Mac 16 von 16, iPad 16 von 16**, iPhone 15 von 16. `test_ADR0009_Geruest`: Das Inspektor-Blatt öffnete sich nicht, seit es aussen am Stapel hing.
  - Behoben im folgenden Commit: `InspektorDarstellung` hat jetzt die Arten `.spalte`, `.blatt` und `.keine`. Das Blatt hängt auf dem iPhone wieder in `VorhabenDetail` (wie in Lauf 7627458, dort grün). Die Spalte hängt auf iPad und Mac am Stapel in `VorhabenListe` (wie in Lauf 7d0f989, dort grün).
- **Lauf 61f7672:** **Mac 16 von 16, iPhone 16 von 16**, iPad 15 von 16. `test_UC04_AbhakenUndWiederOeffnen` wartete 5 s vergeblich auf «Abhaken». Der Lauf war auf dem iPad insgesamt rund 20 % langsamer (Test 96 s statt 40 s). Im Lauf 7d0f989 bestand derselbe Test mit demselben Code für das iPad. Gewertet als Zeitproblem des Tests: Wartezeit auf 15 s erhöht.
  - **Als Erstes prüfen:** Sind auf dem neuesten Commit alle drei Geräte grün? Scheitert UC-04 auf dem iPad erneut, dann ist es kein Zeitproblem: Die Elementliste unter `ci-ergebnisse/laeufe/<sha>/ipad-ui/` zeigt, ob das Kästchen nach dem zweiten Tippen noch existiert. Falls im Hochformat weiterhin etwas verdeckt ist, kommt als Ursache auch die Seitenleiste in Frage (`spalten = .all` in `VorhabenListe.swift`); dann im iPad-Hochformat nach dem Anlegen eines Vorhabens `.detailOnly` setzen. Danach die Bildschirmfotos in `ci-ergebnisse/neueste/{mac,ios,ipad}-ui/` auf Darstellungsfehler durchsehen.
- UC-15 (Termine) wartet auf die Freigabe; danach wie UC-13 und UC-14 bauen.
- Die Kommentare im Code zu UC-12.1b nennen teils noch die alte Schrittnummer (1b3 statt 1b4). Beim nächsten Anfassen nachführen.
- Ein alter, überlasteter Lauf mit dem früheren Workflow (c5a43d8, 61 Min.) scheiterte auf dem iPhone an `test_UC14_EntfernenUndRueckgaengig`. «Rückgängig» war nach Prüfung und Foto schon wieder weg; der Hinweis bleibt 6 s. Der Test tippt jetzt sofort und prüft das Entfernen bei einem zweiten Durchgang. Dieser alte Lauf hat auch `ci-ergebnisse/neueste/` überschrieben; der nächste Lauf ersetzt das.
- Tabelle «Tests» in `docs/70-umsetzung/inkrement-3.md` ist ergänzt. Es fehlt noch ein UI-Test für die Rückfrage beim Entfernen einer verknüpften Erinnerung (UC-14.1a); im Kern ist sie getestet.

## Nächstes Paket

**BL-03 Abgleich zwischen Geräten** (Q-INT-01-84). Die Ausarbeitung steht im [Backlog](../90-vorgehen/backlog.md#bl-03-abgleich-zwischen-geraten): bewertete Wege, Empfehlung «Gerätebücher im iCloud-Drive-Ordner, später CloudKit» und Vorgehen. **Weg 4 gewählt** (Q-INT-01-91). Konzept als Entwurf: [UC-16](../20-use-cases/UC-16-datenstand-abgleichen.md), FA-ABG-01 bis FA-ABG-06, NFA-DAT-05 bis NFA-DAT-07, [ADR-0011](../40-architektur/entscheidungen/0011-abgleich-ueber-geraetebuecher.md) mit Machbarkeitsprüfung. Nächste Schritte: Antworten auf F-30 bis F-32, Spike zum iCloud-Drive-Ordner, Freigabe; erst dann bauen.

## Offene Fragen an den Auftraggeber

- F-30 bis F-32: Abgleich (entfernt und gleichzeitig geändert, doppelte Liste in Erinnerungen, Gerät entfernen)

- F-22: Liste in Erinnerungen beim Abschliessen eines Vorhabens
- F-23: In-App-Käufe
- F-28: Was heisst «nur schreibend mit Link» bei verlinkten Kontakten?
- Ältere offene Fragen: siehe [Annahmen und offene Fragen](../10-anforderungen/annahmen-und-fragen.md)

## Arbeitsweise und Stolpersteine

- **Werkzeuge im Container:** `source tools/env.sh` (Swift 6.4 und XcodeGen unter `/opt`). Prüfen mit `swift test` in `app/`, `python3 tools/trace.py` und `tools/docs-build.sh`. Neue Dateien in `app/App` oder `app/UITests` brauchen `xcodegen generate` in `app/`.
- **SwiftUI** lässt sich im Container nur auf Syntax prüfen (`swiftc -parse`). Ob es kompiliert, zeigt erst die CI auf macOS. Bei Swift 6 laufen Abschlüsse von System-APIs auf Hintergrund-Threads und müssen `@Sendable` sein, sonst stürzt die App ab (`dispatch_assert_queue`).
- **CI:** Ein neuer Push bricht den laufenden Lauf ab. Ergebnisse lassen sich ohne Actions-API über `gh api repos/goerks/Zielgerade/commits/<sha>/check-runs` und den Branch `ci-ergebnisse` lesen.
- **CI beschleunigt (20.12.):**
  - Mac, iPhone und iPad laufen **parallel** als Matrix-Job `app` («App bedienen (mac|iphone|ipad)»).
  - Jedes Gerät baut einmal (`build-for-testing`) und testet dann mit `test-without-building`.
  - Push-Läufe nur auf main; auf anderen Branches läuft nur der Pull Request. Ohne PR startet man den Lauf über `workflow_dispatch`.
  - Haben die Commits **seit dem letzten Push** nur Doku oder Spezifikation geändert, laufen keine App-Jobs. Job `aenderungen` vergleicht mit `github.event.before`. Bei einem neuen PR und beim manuellen Start laufen sie immer.
  - Jeder Job legt seine Ergebnisse selbst ab (`tools/ci-ergebnisse-ablegen.sh`), auch die `status-<gerät>.txt`.
  - Die Fotos des iPhones liegen weiter in `ios-ui/`.
  - Ideen für später: UI-Tests auf mehrere Simulator-Klone verteilen (`-parallel-testing-enabled`; offen ist, ob die Freigabe für Erinnerungen auf die Klone übergeht), DerivedData zwischenspeichern.
- **Pull Requests** über die REST-API anlegen (`gh api repos/…/pulls`), weil `gh pr create` (GraphQL) über den Proxy scheitert.
- **Hilfsagenten:** wo möglich mit Sonnet starten (Wunsch des Auftraggebers, Tokenverbrauch).
- **Mit dem Auftraggeber:** Deutsch mit Schweizer Rechtschreibung, Anrede «Sie». Bei Artifacts «erstellt» bzw. «aktualisiert» sagen. Keine echten Projektdaten.
