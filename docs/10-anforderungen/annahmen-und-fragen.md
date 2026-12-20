---
status: Entwurf
version: 0.5
---

# Annahmen und offene Fragen

> **Status: Entwurf** · Version 0.5 (gegenüber v0.4: A-10 geändert, ohne Rückfrage beim Abbrechen; F-24 gestellt und beantwortet) · Version 0.4 (gegenüber v0.3: A-02 bestätigt, A-32 bis A-35, F-02 beantwortet, F-20 teilweise, F-21 bis F-23) · Version 0.3: Bestätigungen aus B-29, A-31 · Alles, was **nicht** direkt aus dem [Interview](../00-quellen/interview-verdichtet.md) folgt, steht hier.
> Wird eine Annahme bestätigt, wird die Bestätigung als neuer Beitrag im [Interview-Protokoll](../00-quellen/interview-protokoll.md) erfasst. Die betroffenen Artefakte verweisen dann auf diese Quelle statt auf die Annahme.

## Annahmen

| ID | Annahme | Begründung | Betrifft | Status |
|---|---|---|---|---|
| A-01 | Aufgaben können als **erledigt** gekennzeichnet werden. | Naheliegend für Aufgaben, im Interview aber nicht ausdrücklich genannt. | FA-AUF-03, DM-Aufgabe | offen |
| A-02 | Aufgaben sollen in **Apple Erinnerungen** erscheinen. | Abgeleitet aus «die Aufgabenliste von Apple» (B-03); ob und in welche Richtung abgeglichen wird, ist offen (F-02). | FA-AUF-05 | bestätigt (Q-INT-01-56, Q-INT-01-57) |
| A-03 | Termine, Fristen und Arbeitsblöcke sollen im **Apple Kalender** erscheinen. | Abgeleitet aus der unvollständigen «Klammerbemerkung Kalender» (B-01) und der Kalendernutzung (B-03); siehe F-03. | FA-TER-05, FA-ZEI-03 | offen |
| A-04 | Auf dem iPhone sind **alle Funktionen** nutzbar, auch das Erfassen, nicht nur das Nachschauen. | iPhone und Mac sind die Hauptgeräte (B-03); die Rückfrage dazu (B-02, Frage 1) wurde nicht ausdrücklich beantwortet. | NFA-BEN-01 | offen |
| A-05 | Die Daten werden zwischen iPhone, iPad und Mac **abgeglichen**. | Mehrere Geräte im Einsatz und «iCloud ist überall» (B-03); ein Abgleich wurde aber nicht ausdrücklich verlangt. | NFA-DAT-02 | offen |
| A-06 | Die Unterstützung beim Beschreiben des Ziels besteht aus **Leitfragen** (z. B. «Was ist am Ende anders als heute?»). | Ohne externe KI (RB-KI-01) ist das eine einfache, regelbasierte Form; siehe F-01. | UC-01.4, FA-VOR-03 | offen |
| A-07 | Die zwei wichtigsten Use Cases sind **UC-01 Vorhaben aufsetzen** und **UC-02 Eckpunkte eines Vorhabens erfassen**. | Im Interview zuerst und am ausführlichsten genannt: Ziel beschreiben, Eckpunkte (Termine, Deadlines, Aufgaben) festhalten (B-01). | UC-01, UC-02 | offen |
| A-08 | Ein Vorhaben darf **ohne Ziel** gespeichert und das Ziel später ergänzt werden. | Erleichtert den Start, wenn das Ziel noch unklar ist. | UC-01.4a | offen |
| A-09 | Die **Bezeichnung** ist die einzige Pflichtangabe eines Vorhabens. | Minimale Hürde beim Erfassen. | UC-01.7a, DM-Vorhaben | offen |
| A-10 | Wer die Erfassung **abbricht**, wird ~~gefragt, ob die Eingaben verworfen werden sollen~~ **ohne Rückfrage** zurückgeführt; die Eingaben gehen verloren. Es entstehen keine halb erfassten Einträge. | Übliches Verhalten, im Interview nicht besprochen. Rückfrage zuerst bestätigt (B-29, Q-INT-01-42), dann vom Auftraggeber gestrichen (B-44, Q-INT-01-66). | UC-01 \*a, UC-02 \*a | bestätigt, geändert (B-44, Q-INT-01-66) |
| A-11 | Das **geplante Ende** darf leer bleiben oder ungefähr sein, wenn das Ende ein Ereignis statt eines Datums ist. | Beispiel Renovation: abgeschlossen, wenn Förderbeiträge verteilt sind und die Anlage läuft (B-01). | UC-01.5a, DM-Vorhaben | offen |
| A-12 | Eckpunkte werden im Vorhaben **chronologisch** angezeigt, solche ohne Datum am Schluss. | Übersichtlichkeit; nicht besprochen. | UC-02.7 | offen |
| A-13 | Ein Termin hat optional ein **Ende** und einen **Ort**, eine Aufgabe optional eine **Notiz**. **Pflicht** sind: Bezeichnung; bei Frist und Termin zusätzlich das Datum. | Übliche Angaben, im Interview nicht genannt. | UC-02.6a, DM-Termin, DM-Aufgabe | offen |
| A-14 | **Aufgabe, Frist und Termin** sind drei verschiedene Arten von Eckpunkten. | «Termine oder Deadlines aber auch Aufgaben» (B-01) nennt sie getrennt; siehe F-09. | DM-Aufgabe, DM-Frist, DM-Termin | offen |
| A-15 | Ein Kontakt hat **je Vorhaben eine Rolle** (z. B. «Anbieter»). | Das Interview nennt Kontakte nach ihrer Rolle: Anbieter, andere Fachpersonen (B-01). | DM-Beteiligung | offen |
| A-16 | Ein Mailverweis zeigt **Betreff, Absender und Datum**, damit er ohne Öffnen der Mail erkennbar ist. | Verlinken allein sagt nicht, woran man den Link erkennt. | DM-Mailverweis | offen |
| A-17 | Rangfolge der **Qualitätsziele**: 1. Datenhoheit, 2. Benutzbarkeit auf dem iPhone, 3. Nachvollziehbarkeit. | Datenschutz und die Geräte wurden im Interview betont; die Reihenfolge selbst nicht besprochen. iPhone vor Mac ist eine Deutung: Genannt wurden «iPhone und Mac» als Hauptgeräte (B-03), mobil erfasst wird aber unterwegs. | arc42 Kap. 1.2 | offen |
| A-18 | Die Oberfläche ist nur **auf Deutsch** nötig. | Einzelner, deutschsprachiger Nutzer (RB-ORG-01). | arc42 Kap. 8 | offen |
| A-19 | Eckpunkte werden **mehrmals pro Woche** erfasst. | Schätzung für die Häufigkeit in UC-02; im Interview nicht genannt (siehe F-05). | UC-02 | offen |
| A-20 | Die **Verbindlichkeit «muss»** gilt für alle Funktionen, die der Auftraggeber im Interview beschrieben hat, auch wo er sie nicht ausdrücklich als zwingend bezeichnet hat. | Im Interview wurden Wünsche beschrieben, aber nicht priorisiert. Im Review je Anforderung bestätigen oder auf «soll» setzen. | alle FA | offen |
| A-21 | Ein Vorhaben ist auf **einer Übersichtsseite** vollständig einsehbar («an einem Ort»). | Das Interview nennt viele Angaben je Vorhaben (B-01); dass sie gesammelt an einer Stelle erscheinen, ist eine Deutung des Ziels der App. | FA-VOR-09 | offen |
| A-22 | Das Fälligkeitsdatum ist **im Einzelfall freiwillig**; die Funktion selbst ist verlangt. | «vielleicht auch mit Fälligkeitsdatum» (B-01) lässt beide Deutungen zu. | FA-AUF-02 | offen |
| A-23 | Das Datenmodell ergänzt Attribute, die für die genannten Funktionen nötig scheinen, aber nicht genannt wurden: **erfüllt** beim Abschlusskriterium (Anfangswert *nein*), **abgeschlossen am** beim Vorhaben, **Kontaktangaben** bei Kontakten nur in der App, Anfangsstatus beim Vorhaben (seit B-29: *geplant*, siehe Q-INT-01-44). | Ohne diese Attribute liessen sich FA-VOR-04, FA-VOR-07 und FA-KON-03 nicht prüfen. | DM-Abschlusskriterium, DM-Vorhaben, DM-Kontakt, UC-01 Erfolgsgarantie | offen |
| A-24 | Ein Online-Link beim Termin lässt sich **direkt öffnen**. | FA-TER-02 verlangt nur das Zuordnen; ohne Öffnen hätte der Link wenig Nutzen. | UC-02.5b | offen |
| A-25 | «Kritik, Qualität» bzw. «Kritik Qualität» meint **Kritikalität**, «Nachnahme» meint **nach Name** (Bezeichnung des Vorhabens). | Deutung von Erkennungsfehlern der Spracheingabe (B-23). | FA-VOR-11, Q-INT-01-36 | offen |
| A-26 | Die **Kritikalität** setzt der Nutzer je Vorhaben selbst, in drei Stufen *hoch*, *mittel*, *tief*; Anfangswert *hoch* (geändert gemäss B-29). | Im Interview nicht näher bestimmt; die einfachste Form (siehe F-15). | FA-VOR-13, DM-Vorhaben, UC-01.6 | bestätigt (B-29, Q-INT-01-43) |
| A-27 | **Fortschritt** = Anteil erledigter Aufgaben und erfüllter Abschlusskriterien. **Zustand** = *überfällig* (eine offene Aufgabe hat ihr Fälligkeitsdatum überschritten), *bald fällig* (Frist, Termin oder Aufgabe in den nächsten 7 Tagen), *im Plan*; zusätzlich *Ziel noch offen*. | Im Interview nicht bestimmt; aus den vorhandenen Daten ableitbar, ohne weitere Eingaben (siehe F-16). | FA-VOR-10 | offen |
| A-28 | In der Erfassungsmaske stehen **Bezeichnung, Ziel und geplantes Ende** direkt sichtbar; **Abschlusskriterien und Kritikalität** stehen eingeklappt darunter. Pflicht bleibt nur die Bezeichnung (A-09). | «relevante, notwendige Punkte direkt, optionale später oder unten» (B-23); welche Angaben relevant sind, wurde nicht gesagt (siehe F-17). | NFA-BEN-04, UC-01.2 | offen |
| A-29 | «Enge Kopplung» heisst: Einträge anderer Apps werden in der App **angezeigt, nicht kopiert**, und lassen sich mit einem Tipp in der **Ursprungs-App öffnen**. | Deutung von «enge Kopplung zu anderen [Apps]» (B-25); passt zu «Mails nur verlinken» (B-03). | FA-INT-03 | offen |
| A-30 | Auch **Eckpunkte** werden in **einer Maske** erfasst, ohne Schrittfolge mit «Weiter». | Die Kritik an der Schrittfolge (B-23) betraf das Erfassen eines Vorhabens; dass sie auch für Eckpunkte gilt, ist eine Übertragung. | UC-02.4, NFA-BEN-04 | offen |
| A-31 | **Manuell starten** heisst: das Startdatum wird auf heute gesetzt. Der Stand *geplant* / *laufend* ergibt sich damit allein aus dem Startdatum. | Einfachste Abbildung von «läuft ab dem Startdatum oder wenn es manuell gestartet wird» (B-29). | DM-Vorhaben, UC-01.3b | offen |
| A-32 | Die **Priorität** einer Aufgabe hat die Stufen von Apple Erinnerungen: *keine*, *tief*, *mittel*, *hoch*. Anfangswert *keine*. | «Du kannst dich dort inspirieren lassen von den Erinnerungen» (B-38); gleiche Stufen machen das Umwandeln verlustfrei. | FA-AUF-07, DM-Aufgabe | bestätigt (Freigabe UC-12, Q-INT-01-63) |
| A-33 | Die **Liste in Erinnerungen** trägt die Bezeichnung des Vorhabens und wird erst angelegt, wenn die erste Aufgabe des Vorhabens zur Erinnerung wird (keine leeren Listen). | Freigegebener Vorschlag «eigene Liste pro Vorhaben» (Q-INT-01-60); wann und mit welchem Namen sie entsteht, ist eine Ergänzung. | FA-INT-04, UC-12 | bestätigt (Freigabe UC-12, Q-INT-01-63) |
| A-34 | Eine **verlinkte** bestehende Erinnerung bleibt in ihrer bisherigen Liste; die App merkt sich nur die Verknüpfung und verschiebt sie nicht. | Deutung von «verlinken» (B-40). | FA-AUF-11, UC-12 | bestätigt (Freigabe UC-12, Q-INT-01-63) |
| A-35 | Die **Suche** nach Erinnerungen findet ein Stichwort in Titel und Beschreibung, über alle Listen. Zuerst erscheinen offene Erinnerungen, erledigte auf Wunsch; jeder Treffer zeigt Liste und Fälligkeit; mehrere Treffer lassen sich auf einmal verlinken. | «Finde einen passenden Weg» (B-40). | FA-AUF-11, UC-12 | bestätigt (Freigabe UC-12, Q-INT-01-63) |

## Offene Fragen

> Gemäss B-29 (Q-INT-01-49) werden die offenen Fragen für den ersten Durchstich von UC-01 und UC-02 **vorerst nicht beantwortet**; wo nötig gilt der heutige Vorschlag.

| ID | Frage | Betrifft | Status |
|---|---|---|---|
| F-01 | Wie soll die **Unterstützung beim Beschreiben des Ziels** aussehen: Leitfragen, Beispiele, eine Vorlage, Apple-KI auf dem Gerät? | FA-VOR-03, A-06, UC-01 | offen |
| F-02 | Sollen Aufgaben in **Apple Erinnerungen** erscheinen? Wenn ja: nur von der App zu Erinnerungen oder in beide Richtungen? | FA-AUF-05, A-02 | beantwortet: in beide Richtungen umwandelbar (Q-INT-01-56, Q-INT-01-57) |
| F-03 | Was war mit der **«Klammerbemerkung Kalender»** gemeint (B-01)? Sollen Termine, Fristen und Arbeitsblöcke im Kalender erscheinen, und in welche Richtung? | FA-TER-05, FA-ZEI-03, A-03 | offen |
| F-04 | Ist eine **projektübergreifende Übersicht** gewünscht, z. B. «was steht diese Woche in allen Vorhaben an»? | (noch keine Anforderung) | offen |
| F-05 | **Mengengerüst:** Wie viele Aufgaben, Termine, Dokumente hat ein grosses Vorhaben ungefähr? Sollen abgeschlossene Vorhaben dauerhaft aufbewahrt werden? | NFA-MEN-01 | offen |
| F-06 | In welchen «ganz seltenen Fällen» braucht es doch eine **Kopie einer Mail**? Kann die Ausnahme entfallen? | FA-DOK-04 | offen |
| F-07 | Genügt ein **Abschlusskriterium** als Text mit «erfüllt / nicht erfüllt»? | FA-VOR-04, DM-Abschlusskriterium | offen |
| F-08 | Brauchen Aufgaben **weitere Zustände** (z. B. «wartet auf …») oder **Abfolgen** (erfassen → prüfen → freigeben)? Im Interview: «ob das ein Prozess ist, ist etwas anderes». | FA-AUF-03, DM-Aufgabe | offen |
| F-09 | Müssen **Frist** und **Termin** unterschieden werden, oder ist eine Frist einfach ein Termin ohne Dauer? | A-14, DM-Frist, DM-Termin | offen |
| F-10 | Braucht ein Vorhaben auch ein **Startdatum**? | DM-Vorhaben | beantwortet: ja, ein Vorhaben läuft ab dem Startdatum oder wenn es manuell gestartet wird (Q-INT-01-44) |
| F-11 | Wie werden Sie **beim Start eines Vorhabens** vorgehen (angebotenes Gespräch, B-03)? Das prägt UC-01 und spätere Vorlagen. | UC-01, Q-INT-01-13 | offen |
| F-12 | Wie soll ein **ungefähres Ende** erfasst werden, z. B. «Sommer 2027» oder «Q3 2027»? Reicht ein Monat? | A-11, DM-Vorhaben, UC-01.5a | offen |
| F-13 | Haben Termine immer eine **Uhrzeit**, oder gibt es **ganztägige** Termine (z. B. «Termin für die Bekanntgabe»)? | FA-TER-01, DM-Termin, UC-02.6a | offen |
| F-14 | Dürfen Ihre **realen Vorhaben** (Renovation, Abschlussarbeit, Module) als Beispiele in Spezifikation und Prototyp stehen, wenn alle Daten darin erfunden sind? Sonst neutralisieren wir die Beispiele. | CLAUDE.md Regel 5, UC-01, UC-02 | offen |
| F-15 | Was bedeutet **Kritikalität** für Sie: eine Stufe, die Sie selbst setzen (z. B. hoch, mittel, tief), oder soll die App sie aus Fristen und Terminen ableiten? | FA-VOR-13, A-26 | offen |
| F-16 | Woran sollen **Zustand** und **Fortschritt** eines Vorhabens gemessen werden: erledigte Aufgaben, erfüllte Abschlusskriterien, verstrichene Zeit bis zum geplanten Ende, eine eigene Einschätzung? | FA-VOR-10, A-27 | offen |
| F-17 | Welche Angaben gehören beim Anlegen **direkt sichtbar** in die Maske, welche **eingeklappt** oder **später**? | NFA-BEN-04, A-28 | offen |
| F-18 | Nach welchem Kriterium soll die Übersicht **standardmässig** sortiert sein, und soll sich die App Ihre letzte Wahl merken? | FA-VOR-12 | offen |
| F-19 | Wie versehen Sie heute eine **Mail mit einer Erinnerung**: mit «Erinnern» in Apple Mail, mit einer Markierung (Fähnchen) oder indem Sie die Mail an Apple Erinnerungen teilen? *Hintergrund: Nach dem Kenntnisstand des Agenten bietet Apple Mail für «Erinnern» keine Schnittstelle für andere Apps; Erinnerungen mit Link zur Mail sind dagegen lesbar. Wird mit einem Spike geprüft.* | FA-INT-02 | offen |
| F-20 | Woran soll die App erkennen, dass ein Eintrag aus einer anderen App zu einem Vorhaben gehört: eigene Liste in Erinnerungen bzw. eigener Kalender je Vorhaben, ein Stichwort (Tag), oder ordnen Sie es in der App zu? | FA-INT-01 | teilweise beantwortet: für Erinnerungen eigene Liste pro Vorhaben oder Verlinkung (Q-INT-01-60, Q-INT-01-61); für Kalender und Mail offen |
| F-21 | Wenn ich ein Vorhaben **umbenenne**: Soll die zugehörige Liste in Erinnerungen mit umbenannt werden? | FA-INT-04, UC-08 | offen |
| F-22 | Was soll mit der **Liste in Erinnerungen** geschehen, wenn ein Vorhaben **abgeschlossen** wird: behalten, löschen oder umbenennen (z. B. «✓ Renovation»)? | FA-INT-04, UC-09 | offen |
| F-23 | Was soll es per **In-App-Kauf** geben, und ab wann? | RB-ORG-04 | offen |
| F-24 | «Danach kannst du das Ganze auf mein chen» (B-44): Ist gemeint, den Stand in den Hauptzweig **main** zu übernehmen (Pull Request zusammenführen)? | UC-01, UC-02 | beantwortet: ja, in main übernehmen; Korrekturen danach in einem neuen Branch (B-46, Q-INT-01-67) |
