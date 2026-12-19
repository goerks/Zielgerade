---
status: Entwurf
version: 0.4
---

# Namensfindung

- **Status:** entschieden: **Zielgerade** (19.12.2026, Auftraggeber), siehe [ADR-0004](../40-architektur/entscheidungen/0004-name-zielgerade.md)
- **Rolle:** Koordinator
- **Quellen:** Q-INT-01-18, Q-INT-01-19
- **Früherer Arbeitstitel:** «Vorhaben»

## Was der Name leisten muss

Der Name trägt zwei Dinge: die **App auf dem iPhone** und das **Vorzeigeprojekt im Lehrbeispiel** (Repository, Präsentation).

| Nr. | Kriterium | Gewicht |
|---|---|---|
| K1 | Transportiert die Idee: Vorhaben mit **Ziel, Etappen und klarem Ende** | hoch |
| K2 | **Kurz**, unter dem App-Symbol lesbar (≤ 12 Zeichen) | hoch |
| K3 | **Unterscheidbar**: keine bekannte App mit gleichem oder sehr ähnlichem Namen | hoch |
| K4 | Als Repository- und Bundle-Name tauglich (Kleinbuchstaben, ohne Umlaute) | Muss |
| K5 | Auf Deutsch und Englisch aussprechbar (Lehrbeispiel-Präsentation, evtl. öffentliches Repository) | mittel |
| K6 | Erinnerungswert, gern mit Schweizer Bezug | mittel |
| K7 | Trägt auch die **Entwicklungsgeschichte** (agentisch, in Etappen) | mittel |

## Kandidaten (Brainstorming)

| Bildwelt | Kandidaten |
|---|---|
| Weg, Etappen, Berg | **Etappa**, **Steinmandli**, **Wegmarke**, Gipfelbuch, Cairn, Seilschaft, Hüttenbuch, Etappenziel, Zielflagge |
| Ziel und Abschluss | **Zielwerk**, Zielbild, Endpunkt, «Fertig, wenn» |
| Begrenzte Zeit | Zeitbogen, Klammer, Vorhaben, Projektli |
| Englisch | Waymark, Finishline, Milestoner |

## Kollisionsprüfung (Websuche, 19.12.2026)

| Kandidat | Befund |
|---|---|
| **Etappa** | Keine App gefunden. Ähnlich klingen nur *etapAPP* (Elektrotechnik) und *ETAP* (Versicherung, Schulsoftware). |
| **Steinmandli** | Keine App gefunden. Ähnlich: *Steinmandl* (Bikepacking-Routen). |
| **Wegmarke** | Keine App gefunden. |
| **Zielwerk** | Keine Software gefunden. Ähnlich: *Zielnavigator* (Zielmanagement). |
| **Planbar** *(Vorschlag Auftraggeber)* | ⚠️ belegt im Planungsumfeld: App *planbar.app* (Personal- und Auftragsplanung für Handwerksbetriebe, PlanBar GbR), *planbar365*, Eintrag im DPMA-Markenregister (Inhalt noch zu prüfen) |
| Zielbar | Keine App gefunden (Variante zu «Planbar») |
| Gipfelbuch | ❌ belegt: *Gipfelbuch & Wandertouren* im App Store |
| Cairn | ❌ stark belegt: mehrere Apps, u. a. *Cairn: The Trail Safety App*, *Cairn Milestones* |
| Vorhaben, Zeitbogen, Projektli, Waymark | nicht geprüft (nicht in der engeren Wahl) |

Das ist eine **erste Websuche**, keine Markenrecherche. Für den Favoriten folgen noch: Suche im App Store CH/DE, Markenregister (Swissreg, EUIPO) und ein Namens-Check auf GitHub.

## Runde 2: Prüfung im App Store (19.12.2026)

Abfrage der App-Store-Suche für iPhone-, iPad- und Mac-Apps in CH, DE, AT und US mit `tools/appstore-namenscheck.py`. Geprüft wurde, ob der Name im App-Titel vorkommt.

| Kandidat | Ergebnis | Belegt durch |
|---|---|---|
| **Planbar** | ❌ belegt (5 Apps) | *planbar.app* und *planbar365 Terminal* (PlanBar GbR), *PlanBar-App*, *Planbar Wetter*, *planbar – Haushaltsbuch* |
| **Etappa** | ❌ belegt | *Etappa – Reiseplaner / Trip Planner* (CH, DE, AT, US). Die Websuche hatte das nicht gefunden. |
| **Wegmarke** | ❌ belegt | *Wegmarke* (CH, DE, AT, US) |
| **Zielbar** | ✅ frei | – |
| **Steinmandli** | ✅ frei | – |

**Lehre:** Eine allgemeine Websuche reicht für die Kollisionsprüfung nicht. Die direkte Abfrage des App Stores ist zuverlässiger.

## Runde 3: erweiterte Kandidaten, auch Englisch (19.12.2026)

Auftrag: bessere Namen finden, Englisch ist erlaubt. 50 Kandidaten wurden mit `tools/appstore-namenscheck.py` gegen die Titel im App Store geprüft (iPhone/iPad und Mac; CH, DE, US).

**Belegt** (Auswahl): Telos, Throughline, Homestretch, Capstone, Timebox, Endeavor, Doneline, Ridgeline, Signpost, Keystone, Outcome, Finishline, Goalpost, Endpoint, Kickoff, Trailmark, Planwerk, Endspurt, Gipfeli.

**Frei:** DoneWhen, Zielgerade, Zielklar, Waymarker, Milestoned, Undertaking, Zielspur, Zielpfad, Zieltakt, Wegplan, Etappenplan, Planvoll, Kurshalten, Cairnline, Milestonely, Vorhabe.

### Engere Wahl Runde 3

| Name | Idee | Länge | Bemerkung |
|---|---|---|---|
| **DoneWhen** | «Fertig, wenn …»: die Abschlusskriterien als Kern jedes Vorhabens | 8 | Spielt auf *Definition of Done* und Akzeptanzkriterien an, das passt zu Spec-driven und zum Lehrbeispiel. Websuche ohne Treffer. |
| **Zielgerade** | Das Ende ist in Sicht, die Vorhaben werden ins Ziel gebracht | 10 | Positiv und bildhaft, aber nur auf Deutsch verständlich. |
| **Zielklar** | Klares Ziel; Anklang an «startklar» und «glasklar» | 8 | Websuche zeigt einen DPMA-Eintrag, dessen Inhalt noch zu prüfen ist. |
| **Waymarker** | Wegzeichen, englische Entsprechung zu «Steinmandli» | 9 | International, aber blasser. |

## Bewertung der engeren Wahl (Runde 1, vor der App-Store-Prüfung)

| | K1 Idee | K2 kurz | K3 frei | K5 DE/EN | K6 Erinnerung | K7 Geschichte |
|---|---|---|---|---|---|---|
| **Etappa** | ●●● | ●●● (6) | ●●○ | ●●● | ●●○ | ●●● |
| **Steinmandli** | ●●○ | ●●○ (11) | ●●○ | ●○○ | ●●● | ●●● |
| **Wegmarke** | ●●○ | ●●● (8) | ●●● | ●○○ | ●○○ | ●●○ |
| **Zielwerk** | ●●○ | ●●● (8) | ●●● | ●○○ | ●●○ | ●○○ |
| Vorhaben (Arbeitstitel) | ●●○ | ●●● (8) | ? | ●○○ | ●○○ | ●○○ |

## Empfehlung

### 1. Etappa

- Rätoromanisch für «Etappe», nahe am italienischen *tappa*. Die rätoromanische Schreibweise ist noch im Pledari Grond zu bestätigen.
- **Doppelter Bezug:**
  - Im Produkt wird ein Vorhaben in Etappen zum Ziel geführt.
  - In der Entwicklung entsteht die App selbst in Etappen, mit Gates und Rollen.
- Kurz und international aussprechbar, mit leisem Schweizer Bezug über die vierte Landessprache.
- Repository `etappa`, App «Etappa», Lehrbeispiel-Titel z. B. *«Etappa – eine App, agentisch und spec-driven entwickelt»*.

### 2. Steinmandli

- Schweizerdeutsch für den Steinhaufen, der am Weg die Richtung weist.
- Die Metapher ist stark: Jede Etappe hinterlässt eine Markierung für die, die nachkommen. Das passt zu einem Vorzeigeprojekt, das seinen Weg dokumentiert.
- Nachteil: Für Nicht-Deutschsprachige schwer zugänglich und mit 11 Zeichen knapp lang.

### 3. Wegmarke

Klar und frei, aber weniger eigenständig.

## Nächste Schritte

1. Der Auftraggeber wählt einen Favoriten (oder bringt eigene Ideen ein).
2. Vertiefte Prüfung des Favoriten: App Store CH/DE, Swissreg/EUIPO, GitHub.
3. Optional als zusätzliche Runde: eine **moderierte Kreativitätssitzung** (z. B. Walt-Disney-Methode oder 6-3-5 mit simulierten Rollen). Das wäre selbst ein Baustein für das Lehrbeispiel (KI-gestützte RE-Methode).
4. Entscheid als ADR festhalten, Repository anlegen und den lokalen Ordner umbenennen.

## Quellen der Websuche

- [planbar.app (App Store)](https://apps.apple.com/us/app/planbarapp/id1465237946?l=en)
- [planbar (OMR Reviews)](https://omr.com/de/reviews/product/planbar)
- [DPMA-Register, Eintrag 3020212202760](https://register.dpma.de/DPMAregister/marke/register/3020212202760/DE?lang=en)

- [Gipfelbuch & Wandertouren (App Store)](https://apps.apple.com/at/app/gipfelbuch-wandertouren/id545968374)
- [Cairn: The Trail Safety App (App Store)](https://apps.apple.com/us/app/cairn-the-trail-safety-app/id964300002)
- [Cairn Milestones (AlternativeTo)](https://alternativeto.net/software/cairn-milestones/about/)
- [etapAPP (Microsoft Store)](https://apps.microsoft.com/detail/9MSTZXC372ZB?hl=en-US)
- [Steinmandl (App Store)](https://apps.apple.com/mx/app/steinmandl/id6759835802)
- [Zielnavigator (Software Advice)](https://www.softwareadvice.com/project-management/zielnavigator-profile/)
