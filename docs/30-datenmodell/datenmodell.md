---
status: Entwurf
version: 0.6
---

# Datenmodell (fachlich) – zugleich Glossar

> **Status: Entwurf** · Version 0.8 (gegenüber v0.7: DM-Logbucheintrag; UC-17, Q-INT-01-104 bis Q-INT-01-109) · Version 0.7 (gegenüber v0.6: Gerät, Angaben für den Abgleich mit Änderungsstempel und Löschvermerk, auch für Kontakte; Aufgabe mit Erfassungszeitpunkt; B-86) · Version 0.6 (gegenüber v0.5: Kontakt mit einzelnen Angaben und Kennung im Adressbuch; Beteiligung je Vorhaben; UC-05, Q-INT-01-91) · Version 0.5 (gegenüber v0.4: Vorhaben mit Beschreibung und Regel für die Bezeichnung; gelöste Verknüpfungen; B-48) · Version 0.4 (gegenüber v0.3: Aufgabe mit Beschreibung, Priorität, Art und Verknüpfung zur Erinnerung; Liste des Vorhabens in Erinnerungen) · Version 0.3: startdatum, Stand *geplant*, Kritikalität Anfangswert *hoch* · Erstellt in der Rolle *Modellierer* · Quelle: Q-INT-01-27.
> Fachliches Modell, kein Datenbankschema. Typen sind fachlich: `Text`, `Datum`, `DatumZeit`, `JaNein`, `Link`, `Aufzählung`. Ein `?` hinter dem Typ heisst: freiwillig.
> Weitere Begriffe ausserhalb des Modells: [Glossar](glossar.md).

## Diagramm

```mermaid
classDiagram
    direction LR

    class Vorhaben {
        Text bezeichnung
        Text ziel ?
        Text beschreibung ?
        Datum startdatum ?
        Datum geplantesEnde ?
        Aufzählung kritikalitaet
        Aufzählung status
        Datum abgeschlossenAm ?
        Kennung erinnerungsliste ?
        Kennung geloesteErinnerungen ?
    }
    class Abschlusskriterium {
        Text beschreibung
        JaNein erfuellt
    }
    class Aufgabe {
        Text bezeichnung
        Text beschreibung ?
        Datum faelligkeitsdatum ?
        Aufzählung prioritaet
        Aufzählung status
        Aufzählung art
        Kennung erinnerung ?
    }
    class Frist {
        Text bezeichnung
        Datum datum
    }
    class Termin {
        Text bezeichnung
        DatumZeit beginn
        DatumZeit ende ?
        Text ort ?
        Link link ?
    }
    class Arbeitsblock {
        DatumZeit beginn
        DatumZeit ende
    }
    class Kontakt {
        Aufzählung herkunft
        Text vorname ?
        Text nachname ?
        Text firma ?
        Text telefon ?
        Text email ?
        Kennung adressbuchKennung ?
        Text anzeigename ?
    }
    class Beteiligung {
        Text rolle ?
    }
    class Logbucheintrag {
        Text titel
        Text beschreibung ?
        Aufzählung art
        DatumZeit zeitpunkt
        Text ehemaligeBeteiligte ?
    }
    class Dokumentverweis {
        Text bezeichnung
        Link ort
    }
    class Mailverweis {
        Text betreff
        Text absender
        DatumZeit datum
        Link link
    }
    class Projektordner {
        Aufzählung speicherort
        Link pfad
    }
    class Geraet["Gerät"] {
        Kennung kennung
        Text name
        DatumZeit zuletztAbgeglichen ?
    }

    Vorhaben "1" *-- "0..*" Abschlusskriterium : wird abgeschlossen, wenn
    Vorhaben "1" *-- "0..*" Aufgabe : umfasst
    Vorhaben "1" *-- "0..*" Frist : hat
    Vorhaben "1" *-- "0..*" Termin : hat
    Vorhaben "1" *-- "0..*" Arbeitsblock : eingeplant für
    Vorhaben "1" *-- "0..*" Beteiligung
    Beteiligung "0..*" --> "1" Kontakt
    Aufgabe "0..*" --> "0..*" Kontakt : betrifft
    Termin "0..*" --> "0..*" Kontakt : mit
    Vorhaben "1" *-- "0..*" Logbucheintrag : führt
    Logbucheintrag "0..*" --> "0..*" Kontakt : beteiligt
    Logbucheintrag "0..*" --> "0..*" Aufgabe : verknüpft, entstanden
    Logbucheintrag "0..*" --> "0..*" Termin : verknüpft, entstanden
    Vorhaben "1" *-- "0..*" Dokumentverweis
    Vorhaben "1" *-- "0..*" Mailverweis
    Vorhaben "1" *-- "0..1" Projektordner
    Geraet "1" --> "0..*" Vorhaben : gleicht ab
```

Eckpunkte (Oberbegriff im Glossar) sind **Aufgabe**, **Frist** und **Termin**.

## Entitäten

### DM-Vorhaben

Ein zeitlich begrenztes Unterfangen mit klarem Umfang, einem Ziel und einem klaren Ende, z. B. ein Bauvorhaben, eine Weiterbildung, eine Lehrveranstaltung, eine Reise. Wird in der Umgangssprache oft «Projekt» genannt.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| bezeichnung | Text | Kurzer Name, z. B. «Renovation Gemeinschaftsraum». Einzige Pflichtangabe; eindeutig über alle Vorhaben, mindestens 2 Zeichen (verglichen ohne Gross-/Kleinschreibung und Randleerzeichen). | FA-VOR-01, FA-VOR-18, ⚠️ A-09, A-38 |
| beschreibung | Text? | Hintergrund und Rahmen des Vorhabens, in eigenen Worten; ergänzt das Ziel. | FA-VOR-17, ⚠️ A-40 |
| ziel | Text? | Was mit dem Vorhaben erreicht werden soll, in eigenen Worten. Leer = «Ziel noch offen». | FA-VOR-02, ⚠️ A-08 |
| geplantesEnde | Datum? | Wann das Vorhaben voraussichtlich abgeschlossen ist. Darf leer oder ungefähr sein; wie «ungefähr» abgebildet wird (z. B. Datum mit Genauigkeit), ist offen (F-12). | FA-VOR-05, ⚠️ A-11 |
| kritikalitaet | Aufzählung: *hoch*, *mittel*, *tief* | Wie kritisch das Vorhaben ist; Grundlage der Sortierung. Anfangswert *hoch* (Q-INT-01-43). | FA-VOR-13, A-26 |
| startdatum | Datum? | Ab wann das Vorhaben läuft. Manuell starten = Startdatum auf heute setzen (⚠️ A-31). | FA-VOR-15, FA-VOR-16 |
| status | Aufzählung: *geplant*, *laufend*, *abgeschlossen* | Stand des Vorhabens: *geplant* ohne oder vor dem Startdatum, *laufend* ab dem Startdatum, *abgeschlossen* nach UC-09. *Geplant* und *laufend* ergeben sich aus dem Startdatum. | FA-VOR-07, FA-VOR-15, Q-INT-01-44 |
| abgeschlossenAm | Datum? | Wann das Vorhaben als abgeschlossen gekennzeichnet wurde. | FA-VOR-07, ⚠️ A-23 |
| erinnerungsliste | Kennung? | Die eigene Liste des Vorhabens in Apple Erinnerungen. Leer, bis die erste Aufgabe zur Erinnerung wird (⚠️ A-33). Trägt die Bezeichnung des Vorhabens, auch nach dem Umbenennen (⚠️ A-45). | FA-INT-04 |
| geloesteErinnerungen | Kennung (mehrere) | Erinnerungen, deren Verknüpfung der Nutzer entfernt hat; das System holt sie nicht wieder ins Vorhaben (UC-14 1a2). | FA-AUF-14, ⚠️ A-41 |

**Zustand** und **Fortschritt** in der Übersicht sind abgeleitete Grössen, keine gespeicherten Attribute (⚠️ A-27, siehe Glossar).

Verwendet in: UC-01, UC-02, UC-03 bis UC-12.

### DM-Abschlusskriterium

Eine prüfbare Aussage, die erfüllt sein muss, damit das Vorhaben abgeschlossen ist. Beispiel: «Förderbeiträge sind verteilt».

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| beschreibung | Text | Die Aussage. | FA-VOR-04 |
| erfuellt | JaNein | Ob das Kriterium erfüllt ist. Anfangswert *nein*. | FA-VOR-04, ⚠️ A-23, F-07 |

Verwendet in: UC-01, UC-09.

### DM-Aufgabe

Etwas, das im Rahmen eines Vorhabens zu tun ist. Eine Art von Eckpunkt.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| bezeichnung | Text | Was zu tun ist (in Erinnerungen: Titel). | FA-AUF-01 |
| beschreibung | Text? | Ergänzende Angaben (in Erinnerungen: Notizen). Freiwillig. Ersetzt die frühere «Notiz» (A-13). | FA-AUF-06 |
| faelligkeitsdatum | Datum? | Bis wann es erledigt sein soll. Freiwillig. | FA-AUF-02 |
| prioritaet | Aufzählung: *keine*, *tief*, *mittel*, *hoch* | Wie wichtig die Aufgabe ist. Anfangswert *keine* (⚠️ A-32). | FA-AUF-07 |
| status | Aufzählung: *offen*, *erledigt* | Stand der Aufgabe. Anfangswert *offen*. Weitere Zustände: siehe F-08. | FA-AUF-03, ⚠️ A-01 |
| art | Aufzählung: *lokal*, *Erinnerung* | *lokal*: nur im Vorhaben. *Erinnerung*: liegt in Apple Erinnerungen, die für alle Angaben massgebend ist; Zielgerade hält eine Kopie zur Anzeige. Anfangswert *lokal*. | FA-AUF-05, FA-AUF-08 |
| erinnerung | Kennung? | Verknüpfung zur Erinnerung (nur bei *Erinnerung*): geräteübergreifende Kennung und Rückverweis, siehe ADR-0008. | FA-AUF-09, FA-AUF-11, NFA-DAT-04 |

Verwendet in: UC-02, UC-04, UC-12; Verknüpfung mit Kontakten später (FA-AUF-04, F-33).

### DM-Frist

Ein Zeitpunkt, bis zu dem etwas geschehen sein muss (Deadline), z. B. die Einreichfrist eines Förderantrags. Eine Art von Eckpunkt.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| bezeichnung | Text | Wofür die Frist gilt. | FA-TER-03 |
| datum | Datum | Wann die Frist abläuft. | FA-TER-03 |

Verwendet in: UC-02. Abgrenzung zum Termin: siehe ⚠️ A-14 und F-09.

### DM-Termin

Ein Ereignis zu einer bestimmten Zeit, z. B. eine Sitzung. Eine Art von Eckpunkt.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| bezeichnung | Text | Worum es geht. | FA-TER-01 |
| beginn | DatumZeit | Wann der Termin beginnt. Ob die Zeit Pflicht ist, siehe F-13. | FA-TER-01 |
| ende | DatumZeit? | Wann der Termin endet. | ⚠️ A-13 |
| ort | Text? | Wo der Termin stattfindet. | ⚠️ A-13 |
| link | Link? | Link zur Online-Sitzung. | FA-TER-02 |

Verwendet in: UC-02; Verknüpfung mit Kontakten später (FA-TER-04, F-33).

### DM-Arbeitsblock

Eine Zeitspanne, die sich der Nutzer für die Umsetzung eines Vorhabens reserviert.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| beginn | DatumZeit | Beginn der reservierten Zeit. | FA-ZEI-01 |
| ende | DatumZeit | Ende der reservierten Zeit. | FA-ZEI-01 |

Verwendet in: UC-03.

### DM-Kontakt

Eine Person oder Firma, mit der der Nutzer im Rahmen von Vorhaben zu tun hat, z. B. ein Anbieter oder eine Fachkollegin.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| herkunft | Aufzählung: *Adressbuch*, *nur in der App* | Ob der Kontakt mit dem Adressbuch verlinkt ist oder nur in der App geführt wird. Wechsel nur von *nur in der App* zu *Adressbuch*. | FA-KON-02, FA-KON-03, FA-KON-04, FA-KON-09 |
| vorname | Text? | Vorname oder Spitzname. Bei *nur in der App* ist vorname **oder** firma Pflicht. | FA-KON-03, ⚠️ A-58 |
| nachname | Text? | Nachname (nur bei *nur in der App*). | FA-KON-03, ⚠️ A-50 |
| firma | Text? | Firma (nur bei *nur in der App*; Firma ohne Person siehe F-36). | FA-KON-03, ⚠️ A-50 |
| telefon | Text? | Eine Telefonnummer (nur bei *nur in der App*). | FA-KON-03, ⚠️ A-50 |
| email | Text? | Eine E-Mail-Adresse (nur bei *nur in der App*). | FA-KON-03, ⚠️ A-50 |
| adressbuchKennung | Kennung? | Verweis auf den Eintrag im Adressbuch (nur bei *Adressbuch*, ADR-0011). | FA-KON-02, ⚠️ A-49 |
| anzeigename | Text? | Zuletzt gelesener Name (nur bei *Adressbuch*), Rückfall ohne Zugriff oder nach dem Löschen. | FA-KON-13, ⚠️ A-54 |

Bei verlinkten Kontakten werden die Angaben aus dem Adressbuch gelesen, nicht gespeichert (⚠️ A-49). Ein Kontakt kann in mehreren Vorhaben vorkommen (FA-KON-06); er bleibt bestehen, wenn er aus einem Vorhaben entfernt wird (⚠️ A-52).

Verwendet in: UC-05.

### DM-Beteiligung

Verbindet einen Kontakt mit einem Vorhaben; je Vorhaben und Kontakt höchstens eine (⚠️ A-56).

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| rolle | Text? | Rolle des Kontakts in diesem Vorhaben, z. B. «Anbieter». | FA-KON-01, FA-KON-07, ⚠️ A-15, A-57 |

Verwendet in: UC-05.

### DM-Logbucheintrag

Ein Eintrag im Logbuch eines Vorhabens: was geschehen ist, wer beteiligt war und was daraus folgt (z. B. nach einem Telefonat). Gehört zu genau einem Vorhaben (⚠️ A-73).

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| titel | Text | Kurze Überschrift, z. B. «Rückruf Elektriker». Pflicht. | FA-LOG-01, ⚠️ A-71 |
| beschreibung | Text? | Was besprochen oder festgestellt wurde, mehrzeilig. | FA-LOG-01 |
| art | Aufzählung: *Telefonat*, *E-Mail*, *Gespräch*, *Notiz* | Anlass des Eintrags. Anfangswert *Notiz*. | FA-LOG-02, ⚠️ A-72 |
| zeitpunkt | DatumZeit | Wann es geschah. Anfangswert «jetzt», änderbar; ordnet das Logbuch. | FA-LOG-02, FA-LOG-06, ⚠️ A-72 |
| ehemaligeBeteiligte | Text (mehrere) | Namen beteiligter Kontakte, die inzwischen gelöscht wurden. | FA-KON-16, ⚠️ A-79 |

Beziehungen: **beteiligt** → DM-Kontakt (beliebig viele, FA-LOG-03); **verknüpft** → DM-Aufgabe und DM-Termin desselben Vorhabens (FA-LOG-04), je Verknüpfung mit dem Merkmal **entstanden** (*ja*, wenn die Aufgabe bzw. der Termin aus dem Eintrag angelegt wurde, FA-LOG-05). Wird eine Aufgabe oder ein Termin entfernt, entfällt die Verknüpfung; der Eintrag bleibt (⚠️ A-76). Verworfene Vorschläge merkt sich der Eintrag, damit sie nicht wieder erscheinen (⚠️ A-77). Wird abgeglichen wie die übrigen Daten (FA-LOG-11, ⚠️ A-78).

Verwendet in: UC-17, UC-05.

### DM-Dokumentverweis

Ein Link auf ein Dokument, das ausserhalb der App liegt, z. B. eine Offerte oder der Anforderungskatalog.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| bezeichnung | Text | Name des Dokuments. | FA-DOK-01 |
| ort | Link | Wo das Dokument liegt (iCloud Drive oder OneDrive). | FA-DOK-01, RB-TEC-03 |

Verwendet in: UC-06.

### DM-Mailverweis

Ein Link auf eine Mail in Apple Mail. Der Inhalt der Mail wird nicht kopiert.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| betreff | Text | Betreff der Mail, damit der Verweis erkennbar ist. | FA-DOK-03, ⚠️ A-16 |
| absender | Text | Absender der Mail. | FA-DOK-03, ⚠️ A-16 |
| datum | DatumZeit | Wann die Mail einging. | FA-DOK-03, ⚠️ A-16 |
| link | Link | Verweis, der die Mail in Apple Mail öffnet. | FA-DOK-03, FA-DOK-04 |

Verwendet in: UC-06.

### DM-Projektordner

Ein Ordner für die Dokumente eines Vorhabens, den die App verwalten kann.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| speicherort | Aufzählung: *iCloud Drive*, *OneDrive* | Wo der Ordner liegt. | FA-DOK-02, RB-TEC-03 |
| pfad | Link | Ort des Ordners. | FA-DOK-02 |

Verwendet in: UC-07.

### DM-Gerät

Ein Gerät (iPhone, iPad, Mac), auf dem Zielgerade installiert ist und das am Abgleich teilnimmt (UC-16). Jedes Gerät führt im Abgleichsordner eine eigene Datei, sein **Gerätebuch**.

| Attribut | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| kennung | Kennung | Eindeutige Kennung der Installation; wird beim ersten Abgleich erzeugt und bleibt beim Neuinstallieren nach sieben Tagen erhalten, solange die App nicht gelöscht wird. Teil jedes Änderungsstempels. | FA-ABG-01, ⚠️ A-63 |
| name | Text | Name, unter dem das Gerät im Stand des Abgleichs erscheint, z. B. «iPhone». | FA-ABG-05 |
| zuletztAbgeglichen | DatumZeit? | Wann das Gerät zuletzt sein Gerätebuch geschrieben hat. | FA-ABG-05, ⚠️ A-66 |

Nur auf dem eigenen Gerät gespeichert (nicht abgeglichen): der gewählte Abgleichsordner (dauerhafter Zugriff) und welche Gerätebücher zuletzt gelesen wurden.

Verwendet in: UC-16.

## Angaben für den Abgleich

Diese Angaben sind Buchhaltung für den Abgleich (UC-16, ADR-0012). Der Nutzer sieht sie nicht; sie gelten für alle abgeglichenen Entitäten (heute DM-Vorhaben, DM-Abschlusskriterium, DM-Aufgabe, DM-Termin, DM-Logbucheintrag und DM-Kontakt; DM-Beteiligung als Attribut des Vorhabens). Ob ein verlinkter Kontakt im Adressbuch fehlt (DM-Kontakt.nichtImAdressbuch), wird nicht abgeglichen: Die Kennung im Adressbuch kann je Gerät verschieden sein.

| Angabe | Typ | Bedeutung | Herkunft |
|---|---|---|---|
| Kennung | Kennung | Jeder Eintrag hat schon heute eine eindeutige Kennung. Über sie werden Einträge verschiedener Geräte einander zugeordnet; später wird sie der Name des CloudKit-Datensatzes. | FA-ABG-03, NFA-DAT-07 |
| Änderungsstempel | Stempel (Zeit, Zähler, Gerät) | Pro **Attribut**: wann und auf welchem Gerät die Angabe zuletzt geändert wurde. Beim Zusammenführen gilt pro Attribut der spätere Stempel. | FA-ABG-03, ⚠️ A-63, A-64 |
| Löschvermerk | Kennung, Art, Stempel | Bleibt nach dem Entfernen eines Eintrags stehen, damit er nicht von einem anderen Gerät zurückkommt. Löschvermerke werden aufbewahrt (bei wenigen Vorhaben pro Jahr unkritisch, NFA-MEN-01). | FA-ABG-04 |
| angelegt (alle) | Stempel | Stempel der Erfassung; ordnet Aufgaben ohne Fälligkeitsdatum und die übrigen untergeordneten Einträge (ersetzt die Position in der gespeicherten Liste), Vorhaben neueste zuerst. | FA-ABG-03, ⚠️ A-69 |

Zusammenführen: Ein Eintrag, den nur ein Gerät kennt, wird übernommen. Kennen ihn beide, wird jedes Attribut einzeln verglichen. Mehrfachwerte (gelöste Erinnerungen) werden vereinigt. Die abgeleiteten Grössen (Stand, Zustand, Fortschritt) werden nach dem Zusammenführen neu berechnet und nie abgeglichen.
