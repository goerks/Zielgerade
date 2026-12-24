---
status: Entwurf
version: 0.3
---

# Interview (sinngemäss, anonymisiert)

> **Status: Entwurf** · Sinngemässe, anonymisierte Fassung des Interviews. Ein wortgetreues Protokoll wird nicht aufbewahrt. Konkrete Projekte, Personen, Orte und Organisationen sind durch allgemeine Kategorien ersetzt.
>
> Quelle für alle Anforderungen. Die Beiträge sind knapp zusammengefasst; die Beiträge des Agenten stehen noch knapper. Verdichtete, nummerierte Aussagen: [Interview verdichtet](interview-verdichtet.md).
>
> Diese Fassung gehört **nicht** auf die öffentliche Website (A-48).

| | |
|---|---|
| Form | Chat mit dem Agenten (Claude Code), Spracheingabe |
| Zeitraum | 18.–19. Dezember 2026 |
| Beteiligte | Auftraggeber (späterer Nutzer), Agent als Koordinator |

---

## B-01 · Auftraggeber · Ausgangslage

Der Auftraggeber hat viele projektartige Vorhaben: zeitlich sehr beschränkt, mit klarem Umfang und klarem Ende, darin Aufgaben, Termine und Ähnliches. Geschätzt sind es 4–5 pro Jahr, die aber sehr umfangreich sein können. Gewünscht ist ein kleines Hilfsmittel, das beim Beschreiben des Ziels eines Vorhabens unterstützt und die wichtigsten Eckpunkte festhält: Termine oder Deadlines sowie Aufgaben, auch mit Fälligkeitsdatum.

Beispiele:
- Ein Bauvorhaben einer Eigentümergemeinschaft: Dokumente, Mailverkehr, mehrere eingeholte Angebote, ein Anforderungskatalog, Termine für das Fördergesuch, Sitzungen mit verknüpften Links, Aufgaben wie den Anforderungskatalog erfassen, prüfen und freigeben. Abgeschlossen ist das Vorhaben, wenn die Anlage in Betrieb ist bzw. das Vorhaben abgerechnet ist.
- Eine Abschlussarbeit einer Weiterbildung: einreichen, die Umsetzungszeit einplanen und nachlesen können, Prüfung, Termin für die Bekanntgabe.
- Lehrtätigkeit: mehrere Lehrveranstaltungen überarbeiten, eine neu aufbauen; dazu Zielsetzung und Termine, etwa zum Hochladen von Dokumenten.
- Eine private Reiseplanung mit verlinkten Dokumenten und Zeiten.

Der Zeit-Einplanung dient eine Klammerbemerkung zum Kalender (Rest unverständlich). Kontakte (Anbieter, Fachkolleginnen und -kollegen) sind teils schon im Adressbuch, teils Anbieter, die nicht ins Adressbuch sollen; manche will der Auftraggeber vielleicht doch dort haben. Kontakte sollen mit Terminen und Aufgaben verlinkt werden können, eventuell nur im Tool geführt. Geräte: Mac, iPhone, iPad und PC. Daten möglichst nicht in der Cloud; höchstens Apple-Cloud, maximal OneDrive. Das Ziel: gemeinsam etwas entwickeln, nicht nach bestehenden Lösungen suchen. Der Agent soll etwa fünf Fragen stellen und danach ein erstes kleines Konzept vorschlagen. Er soll als Koordinator möglichst selbständig arbeiten; braucht er ein Team oder eine Einrichtung, meldet er es. Es werden Etappen mit Zielen vereinbart; zu Beginn jeder Etappe werden alle Fragen geklärt, danach arbeitet der Agent komplett selbständig, bis der Auftraggeber testen kann.

## B-02 · Agent · Rückfragen (gekürzt)

Zusammenfassung des Verständnisses, dann sechs Fragen: Geräte und Rollen (Hauptgerät, iPhone nur lesen/abhaken oder voll erfassen, PC voll unterstützen?); Kalender und Kontakte (Apple oder Outlook, Termine nur abonnieren oder zurückfliessen, Kontakte nur verknüpfen oder ins Adressbuch schreiben?); Dokumente und Mails (verlinken oder ablegen, welcher Mail-Client?); Rolle der KI (Tool ohne KI mit Schnittstelle oder KI eingebaut?); Zusammenarbeit (nur der Auftraggeber oder auch andere?); bestehende Werkzeuge und Vorlagen, Abklärung der Abschlussarbeit.

## B-03 · Auftraggeber · Antworten

Der PC ist unwichtig, wichtiger ist das iPad. Hauptsächlich werden iPhone und Mac verwendet, gelegentlich das iPad; es sind vorwiegend Apple-Produkte (Apple Mail, Kalender, Aufgabenliste), die Apple-Welt mit iCloud ist überall da. Dokumente und Mails werden verlinkt; die Dokumente liegen in einem spezifischen Ordner, den das Tool verwalten darf (iCloud oder OneDrive). Mails werden nur verlinkt, nicht kopiert, ausser in ganz seltenen Fällen. Das Tool muss ohne KI auskommen; Apple-eigene KI ist in Ordnung, keine Anbindung von Claude oder ChatGPT. Nutzung allein und in Eigenregie, das bleibt so. Noch keine eigenen Vorlagen; das Vorgehen bei einem Start kann in einem Gespräch erklärt werden.

## B-04 · Agent · Erstes Konzept (gekürzt)

Native App (Swift/SwiftUI) für iPhone, iPad und Mac; lokale Speicherung mit Abgleich über die private iCloud; Anbindung von Kalender, Erinnerungen und Kontakten; Projektordner in iCloud Drive oder OneDrive; Mails als Links; optional Apple-KI auf dem Gerät. Vorgeschlagenes Datenmodell (Projekt, Ziel, Abschlusskriterien, Meilensteine, Aufgaben, Termine, Arbeitsblöcke, Kontakte, Dokumente, Mails, Journal) und Etappenplan 0–5. Fragen: Developer-Konto, Xcode, ein oder mehrere Kalender, Gespräch zum Start eines Vorhabens.

## B-05 · Auftraggeber · Build ohne Mac-Zugriff

Der Agent bekommt keinen Zugriff auf den Mac. Der Auftraggeber kann die App lokal bauen und Logs zurückspielen, wenn etwas nicht funktioniert. Bevorzugt wird aber, dass vorerst alles in der Cloud bzw. im Container des Agenten mit dem eigenen Repository gebaut wird. Frage: Was ist so möglich, was lässt sich simulieren, und ab wann muss es auf dem Gerät laufen?

## B-06 · Agent · Drei Ebenen (gekürzt)

Ebene A Linux-Container (Kern), Ebene B GitHub Actions auf macOS (ganze App, Simulator, Screenshots), Ebene C eigene Geräte (iCloud-Abgleich, Installation, Mail-Links, Apple-KI, Alltagstest). Installation über Xcode oder später TestFlight.

## B-07 · Auftraggeber · Eigengebrauch

Frage, ob sich Apps für iPhone und iPad für den Eigengebrauch entwickeln und einfach installieren lassen oder ob das umständlicher ist.

## B-08 · Agent · Installation (gekürzt)

Gratis-Konto: Installation per Xcode, 7 Tage gültig, kein iCloud-Abgleich. Kostenpflichtiges Konto (99 USD/Jahr): ein Jahr gültig, iCloud, TestFlight ohne App-Review.

## B-09 · Auftraggeber · Erster Prototyp

Der Agent soll die Pipeline in Betrieb nehmen und einen ersten Prototyp erzeugen, für die erste Etappe oder das Ganze, mit der Kernfunktionalität der ersten Etappe. Der Auftraggeber testet und gibt Rückmeldung.

## B-10 · Agent · Explorativer Prototyp (gekürzt)

Code-first-Prototyp erstellt (heute Branch `archiv/explorativer-prototyp`): Kern mit 28 Tests, SwiftUI-Oberfläche, Pipeline-Entwurf. Push mangels Repository nicht möglich.

## B-11 · Auftraggeber · Name und Lehrbeispiel

Vor dem Anlegen eines Repositorys soll der Agent einen guten Namen finden. Das Projekt soll auch als Lehrbeispiel für agentische, spec-driven Entwicklung dienen: verschiedene Rollen, Spec-driven, KI-Modellierung, Prototyping. Der Agent erstellt das lokale Repository und startet die Namenssuche. Noch kein Code, ausser dem Spike für den Durchstich mit Swift im Build-Container.

## B-12 · Agent · Repository und Namenssuche (gekürzt)

Repository neu aufgesetzt (Vorgehen, ADR 0001–0003, Spike 01), Namensvorschläge Etappa, Steinmandli, Wegmarke.

## B-13 · Auftraggeber · Namensidee

Der Auftraggeber schlägt «Planbar» vor (Plan und «bar» im Sinne von machbar); der Satz bricht ab.

## B-14 · Agent · Prüfung «Planbar» (gekürzt)

«Planbar» ist im Planungsumfeld belegt; Variante «Zielbar» frei. Frage nach dem abgebrochenen Satz.

## B-15 · Auftraggeber

Der Agent soll prüfen, ob der Name als Applikation schon besetzt ist; danach legt der Auftraggeber das Repository an.

## B-16 · Agent (gekürzt)

App-Store-Abfrage: Planbar, Etappa, Wegmarke belegt; Zielbar, Steinmandli frei.

## B-17 · Auftraggeber

Der Agent soll bessere Namen finden, auch englische.

## B-18 · Agent (gekürzt)

50 Kandidaten geprüft; engere Wahl DoneWhen, Zielgerade, Zielklar, Waymarker.

## B-19 · Auftraggeber · Entscheid Name

Das Repository steht. Der Auftraggeber fragt, wo er dem Agenten Zugriff geben kann, und braucht dafür einen Link.

## B-20 · Agent (gekürzt)

Anleitung zum Freischalten der Claude GitHub App; Name als ADR-0004 festgehalten.

## B-21 · Auftraggeber · Auftrag Spezifikation

Der Agent soll die Dokumentation aufsetzen und spec-driven arbeiten, orientiert an den Artefakten des Unified Process.
- Eine Anforderungsliste in einer Datei mit drei Kapiteln (funktional, nicht-funktional, Randbedingungen), darunter nach Fachbereich gegliedert. Die bereits aus dem Interview abgeleiteten Anforderungen kommen hinein, mit einem Status. Alles startet als Entwurf; erst nach ausdrücklicher Freigabe durch den Auftraggeber darf umgesetzt werden. Der Auftraggeber korrigiert oder gibt frei.
- Use Cases: eine Übersicht mit Diagramm und ein Ordner mit einer Datei je Use Case. Zuerst die ein bis zwei wichtigsten Use Cases mit ein bis zwei Spezialfällen, nach Cockburn (Writing Effective Use Cases). Keine Annahmen treffen, sondern nachfragen; wo doch, klar kennzeichnen (Vor-/Nachbedingungen, Haupt- und Ausnahmeflüsse).
- Dazu ein interaktiver Prototyp, um das UI-Gefühl zu erleben. Der Auftraggeber prüft Spezifikation und Prototyp, gibt Korrekturen vor und gibt frei. Danach setzt der Agent je Use Case in Eigenregie um. Wird ein freigegebener Use Case geändert, werden Code, Tests usw. spec-driven aus den Anforderungen neu abgeleitet.
- Ein Datenmodell über alles mit den Entitäten und wichtigsten Attributen; es dient als Glossar, weitere Begriffe werden zusätzlich erklärt.
- Die Spezifikation soll nach aussen gegeben werden können (z. B. Webseite oder Dokument), um sie mit Lernenden zu teilen. Die wichtigsten Artefakte bleiben als Entwurf markiert, bis sie freigegeben sind.
- Der Agent soll den Prozess verbessern, wo sinnvoll.
- Das Interview wird so abgelegt, wie es geführt wurde, damit klar ist, woher die Anforderungen kommen.
- Rollen: ein Requirements Engineer (Use Cases, Anforderungen) und ein Requirements Manager (Rückverfolgbarkeit Anforderungen → Use Cases → Datenmodell usw.). Modellierung mit Mermaid, als Skill oder Rolle. Weitere Rollen erst nach Freigabe, aber schon überlegen.
- Ein arc42-Dokument mit den wichtigsten Entscheidungen und Rahmenbedingungen, nachvollziehbar und getrennt vom Spezifikationsteil.
- Der Agent erstellt die Artefakte für die ein bis zwei Use Cases und meldet sich, wenn die Rückverfolgbarkeit eindeutig ist; der Auftraggeber prüft, danach folgen die Entwicklungsschritte einzeln.

## B-22 · Auftraggeber · Styling

Der Agent soll ein Styling definieren und einige Varianten für Icons und Farbwelt vorschlagen.

## B-23 · Auftraggeber · Rückmeldung zum Prototyp

Beim Erfassen eines Vorhabens stört, dass jeder Wert einzeln eingegeben und mit «Weiter» bestätigt werden muss. Die notwendigen Angaben sollen direkt eingegeben werden, die optionalen später oder weiter unten in Teilen; nicht x-mal «Weiter». Auf der Übersicht der Vorhaben fehlen Zustand oder Fortschritt; bei mehreren Vorhaben wäre eine kleine Übersicht sinnvoll. Die Vorhaben sollen sortiert werden, etwa nach Kritikalität oder Termin, und die Sortierung soll sich anpassen lassen (nach Name, nächsten Terminen oder Kritikalität). Der Agent soll weitere Verbesserungen des Prototyps prüfen.

## B-24 · Agent (gekürzt)

Rückmeldung als Q-INT-01-34 bis Q-INT-01-37 aufgenommen. Deutungen der Spracheingabe als Annahme markiert: «Kritik, Qualität» = **Kritikalität**, «Nachnahme» = **nach Name** (A-25). UC-01 auf eine Erfassungsmaske umgestellt, Übersicht mit Zustand, Fortschritt und Sortierung im Prototyp. Fragen F-15 bis F-18 gestellt; weitere Verbesserungsvorschläge im Prototyp-Dokument.

## B-25 · Auftraggeber · Spec-Hinweise verlinken, Zusammenführen mit anderen Apps

Der Auftraggeber geht davon aus, dass die Nummern im Prototyp Referenzen auf Anforderungen sind. Sie sollen anklickbar sein (Sprung zur Anforderung bzw. zum Use Case) und am Desktop beim Darüberfahren anzeigen, worauf sie verweisen. Daten aus anderen Apps, etwa Mails mit Erinnerung oder Aufgaben, sollen in dieser App zusammengeführt werden; eine enge Kopplung zu anderen Apps soll möglich sein. Der Auftraggeber konnte die Use Cases noch nicht ansehen und bittet um Links auf die ein bis zwei Use Cases, damit er sie freigeben kann.

## B-26 · Agent (gekürzt)

Spec-Hinweise im Prototyp anklickbar (Sprung zur Stelle in der Spezifikation auf GitHub) und mit Vorschau beim Darüberfahren. Zusammenführen als Q-INT-01-38/39, FA-INT-01 bis FA-INT-03; Machbarkeit der Mail-Erinnerungen als Frage F-19 und Risiko (Spike). Links auf UC-01 und UC-02 im Chat.

## B-27 · Auftraggeber · Styling-Favorit, Hinweise ausblendbar

Der vorläufige Favorit unter den Styling-Varianten ist «Alpenglühen». Die Spec-Hinweise stören beim Prüfen der Oberfläche; sie sollen sich mit einem Schalter ausblenden lassen, da sie nur für die fachliche Prüfung nötig sind.

## B-28 · Agent (gekürzt)

Alpenglühen als vorläufiger Favorit festgehalten (Q-INT-01-40) und im Prototyp als Standard gesetzt. Gut sichtbarer Schalter «Spec-Hinweise», standardmässig aus, Wahl wird gemerkt (Q-INT-01-41).

## B-29 · Auftraggeber · Freigabe UC-01 und UC-02 mit Korrekturen, Auftrag Durchstich

UC-01: Die Annahme zum Abbruch stimmt (kein halbes Vorhaben; entweder sind die Pflichtangaben gemacht, sonst wird nichts erstellt). Die Kritikalität darf zu Beginn als hoch angenommen werden. Ein Vorhaben läuft erst ab dem Startdatum oder wenn es manuell gestartet wird. Oberflächenbegriffe wie «Erfassungsmaske» sollen entfallen; die Use Cases nennen nur den Nutzer und das System. Leitfragen zum Ziel können z. B. hinter einem Info angeboten werden, sind aber nicht zwingend. Offene Fragen und Spezialfälle werden für beide Use Cases vorerst ignoriert.

UC-02: Im ersten Schritt nur Aufgaben und Termine, in eigenen Abschnitten; eine gemeinsame Darstellung soll später trotzdem möglich sein. Die Frist wird vorerst weggelassen. Zwischen den Umsetzungsschritten sollen die Daten der App aufwärts migriert werden.

Jetzt soll die App gebaut werden, kein Prototyp mehr. Zusätzlich soll es eine Art Web-Variante geben, damit sich die App ohne Mac testen lässt; Frage, ob das mit Swift möglich ist oder ob dafür immer der Mac nötig ist. Die Antwort darauf folgt im Anschluss. Der Ablauf (Flow) beider Use Cases ist freigegeben.

## B-30 · Agent (gekürzt)

Freigabe als Q-INT-01-42 bis Q-INT-01-52 aufgenommen; UC-01 und UC-02 als v1.0 mit den Korrekturen festgehalten und als freigegeben vermerkt (Baseline-Tags). Umfang Inkrement 1 festgelegt. Umsetzung des Durchstichs (Kern, App, CI) begonnen; Antwort zur Testbarkeit ohne Mac im Chat.

## B-31 · Auftraggeber · Kosten fürs Testen und den App Store

Frage, ob sich die App gratis online testen lässt oder ob dafür bezahlt werden muss, und ob es für den App Store eine Vergünstigung gibt, damit die 99 USD nicht anfallen (z. B. ein Testmodus).

## B-32 · Auftraggeber · Geschäftsmodell

Die App wird gratis sein. Frage, wie sich In-App-Käufe anbieten lassen; zumindest zu Beginn soll ein Gratis-Konto reichen.

## B-33 · Auftraggeber · Anbindung von Mail, Aufgaben und Erinnerungen

Frage, wie einfach sich auf Mac und iOS Quellen wie Mail, Aufgaben und Erinnerungen anbinden lassen (Satz bricht ab).

## B-34 · Auftraggeber · Mails nach Stichworten durchsuchen (zurückgestellt)

Wunsch: Mails mit Erinnerung seit der letzten Suche nach Stichworten durchsuchen, auch über Siri, und gefundene Aufgaben mit dem Vorhaben verknüpfen. Wenn das nicht einfach geht, wird es vorerst weggelassen.

## B-35 · Auftraggeber · Absturz auf dem Mac, App in der CI bedienen

Die App liess sich für macOS bauen und starten, beim Anlegen eines Vorhabens stürzte der Prozess ab. Der Agent soll auf GitHub einen macOS-Lauf einrichten, der die echte Mac-App startet und bedient. Frage, ob das geht und was der Plan ist.

## B-36 · Auftraggeber · Auch iOS bedienen

Frage, ob damit sowohl die macOS- als auch die iOS-App getestet wird; falls nicht, soll das auch für iOS eingerichtet werden.

## B-37 · Auftraggeber · Testen ohne Mac, remote im Browser

Frage nach anderen Möglichkeiten, die App ohne Mac zu testen, am liebsten remote mit Webzugriff; der Auftraggeber vermutet, dass das nicht möglich ist.

## B-38 · Auftraggeber · Aufgaben und Apple Erinnerungen

Die Aufgaben eines Vorhabens erscheinen als Liste. Eine Aufgabe ist entweder eine Erinnerung (liegt in Apple Erinnerungen und wird von dort gelesen) oder ein Eintrag nur im Vorhaben mit Kästchen zum Abhaken. Aufgaben lassen sich umwandeln: eine Aufgabe des Vorhabens wird zur Erinnerung in der Erinnerungen-App und umgekehrt, wobei die Erinnerung dann in Erinnerungen gelöscht wird. Das muss sauber verknüpft sein; die beiden Arten werden unterschiedlich dargestellt. Der Agent soll einen technischen Vorschlag machen (wie der Link hergestellt wird, nicht welches Framework). Eine Aufgabe hat Titel, Beschreibung, Fälligkeitsdatum und Priorität, inspiriert von Apple Erinnerungen; alles Weitere lässt sich bei Bedarf in der Erinnerungen-App bearbeiten, dafür soll man aus der App dorthin wechseln können. Auf dem Mac sollte das gehen, auf iOS ist es die grosse Frage. Der Agent soll auch sagen, in welchen Use Cases das vorkommt.

## B-39 · Agent (gekürzt) · Vorschlag Aufgaben und Erinnerungen

Zwei Arten von Aufgaben in einer Liste: **lokale Aufgabe** (nur in Zielgerade, eckiges Kästchen) und **verknüpfte Erinnerung** (in Apple Erinnerungen, die dann massgebend ist; rundes Kästchen mit Glocke und Listenname). Gemeinsame Angaben: Titel, Beschreibung, Fälligkeitsdatum, Priorität, erledigt. Verknüpfung über die geräteübergreifende Kennung der Erinnerung und einen **Rückverweis** im URL-Feld der Erinnerung; neu lesen beim Start, beim Wechsel in den Vordergrund und bei Änderungsmeldungen; in Erinnerungen gelöschte Einträge werden nicht stillschweigend entfernt. **Umwandeln** in beide Richtungen ohne Datenverlust (zuerst das Neue anlegen, dann das Alte ersetzen; Rückfrage vor dem Löschen in Erinnerungen). Mac und iOS: Lesen und Schreiben auf beiden; Öffnen direkt bei der Erinnerung auf dem Mac wahrscheinlich, auf iOS unsicher (Spike). Zu entscheiden: (a) **eigene Liste pro Vorhaben** in Erinnerungen (empfohlen) oder (b) eine gemeinsame Liste; auch **bestehende** Erinnerungen zuordnen?

## B-40 · Auftraggeber · Freigabe des Vorschlags, Suche nach Erinnerungen

Die Empfehlung soll so umgesetzt werden. Zusätzlich soll man nach Erinnerungen suchen und sie verlinken können; der Agent findet einen passenden Weg, das kann auch im Anschluss erfolgen.

## B-41 · Agent (gekürzt)

B-31 bis B-40 als Q-INT-01-53 bis Q-INT-01-62 aufgenommen. Spezifikation für Inkrement 2 als Entwurf: UC-02 v1.1 (Aufgabe mit Beschreibung und Priorität, als Erinnerung führen), neuer UC-12 «Aufgaben mit Apple Erinnerungen verknüpfen», Anforderungen FA-AUF-05 bis FA-AUF-11, FA-INT-04, FA-INT-05, NFA-DAT-04, RB-ORG-04, RB-PRO-07, ADR-0008, Plan [Inkrement 2](../70-umsetzung/inkrement-2.md). Zur Freigabe vorgelegt.

## B-42 · Auftraggeber · Freigabe UC-02 v1.1 und UC-12

UC-02 v1.1 und UC-12 sind freigegeben. Der Agent soll auch die Integration prüfen.

## B-43 · Agent (gekürzt)

Freigabe als Q-INT-01-63 aufgenommen: UC-02 v1.1 und UC-12 v1.0 freigegeben, die darin markierten Annahmen A-32 bis A-35 damit bestätigt. «Integration prüfen» gedeutet als: die Verknüpfung mit Apple Erinnerungen wird an der echten App mit echten Erinnerungen getestet (UI-Tests in der CI), nicht nur mit einer Nachbildung. Umsetzung von [Inkrement 2](../70-umsetzung/inkrement-2.md) begonnen.

## B-44 · Auftraggeber · Test auf dem Mac, Suche über das Plus, Abbrechen ohne Rückfrage

Der Auftraggeber hat auf dem Mac getestet; die Verknüpfung mit Erinnerungen funktioniert wunderbar. Zusätzlich soll man über das Plus nicht nur Neues hinzufügen, sondern auch suchen und eine bestehende Erinnerung direkt einbinden können. Eine kleine Korrektur am Anfang: Beim Abbrechen der Erfassung soll einfach abgebrochen werden, ohne Bestätigung («Verwerfen»). Danach soll der Agent weitermachen (Satz bricht ab).

## B-45 · Agent (gekürzt)

B-44 als Q-INT-01-64 bis Q-INT-01-66 aufgenommen. Suchen und Verlinken bestehender Erinnerungen (UC-12 1b) gibt es schon («Erinnerung verlinken» unter der Aufgabenliste); neu auch im Plus-Menü, ohne Änderung der Spezifikation. Abbrechen ohne Rückfrage ändert die bestätigte Annahme A-10: UC-01 v1.1 und UC-02 v1.2 als Entwurf zur Freigabe vorgelegt. Der abgebrochene Satz am Ende ist unklar (F-24).

## B-46 · Auftraggeber · Freigabe UC-01 v1.1 und UC-02 v1.2, Übernahme in main

Der aktuelle Stand ist freigegeben und soll in den Hauptzweig übernommen werden (ein Wort der Spracheingabe ist unklar, F-24). Der Auftraggeber prüft anschliessend und gibt Rückmeldung; Korrekturen folgen in einem neuen Branch.

## B-47 · Agent (gekürzt)

B-46 als Q-INT-01-67 aufgenommen, gedeutet als Antwort auf die beiden Fragen in B-45: UC-01 v1.1 und UC-02 v1.2 sind freigegeben; der Stand wird in den Hauptzweig main übernommen (unklares Wort = mergen, F-24); Rückmeldungen aus der anschliessenden Prüfung werden in einem neuen Branch korrigiert. Abbrechen ohne Rückfrage umgesetzt.

## B-48 · Auftraggeber · Nächste Iteration: weitere Use Cases, UI-Design und Bedienbarkeit

Die nächste Iteration umfasst mehrere zusätzliche Use Cases und vor allem UI-Design und Bedienbarkeit. Neue Use Cases (erfassen und ausschmücken):
- Erinnerung bearbeiten (lokal und als Erinnerung).
- Erinnerung löschen: bei lokalen ohne Bestätigung; bei verlinkten wird gefragt, ob nur der Link oder auch die Erinnerung gelöscht werden soll, Abbrechen ist erlaubt.
- Ziel, Beschreibung und Name des Vorhabens nachträglich editierbar machen; der Name muss eindeutig sein und nicht leer (mindestens 2 Zeichen).
- Beim Verlinken einer Erinnerung ohne Suchbegriff alle Erinnerungen auflisten.

Bedienbarkeit:
- Einen oder mehrere Prototypen zum Bearbeiten von Erinnerungen im Dialog, inline oder als Kombination.
- Eine Variante für Mac, iPad und iPhone (eventuell als eigenes Paket); bei genügend Platz soll er sinnvoll genutzt werden (z. B. bessere Navigation über die Vorhaben hinweg). Die Bedienung soll geräteoptimiert sein (Touch gegenüber Maus; auf dem iPad wird teils auch die Maus verwendet).

Der Agent schnürt ein sinnvolles Paket für die nächste Runde, baut es auf Basis von main (vorher zusammenführen) und beschreibt mögliche weitere Pakete.

## B-49 · Agent (gekürzt)

B-48 als Q-INT-01-68 bis Q-INT-01-76 aufgenommen. «Erinnerung» in B-48 gedeutet als **Aufgabe** beider Arten (lokale Aufgabe und verknüpfte Erinnerung, ⚠️ A-36). Als Entwurf: neue UC-13 «Aufgabe bearbeiten» und UC-14 «Aufgabe entfernen», UC-08 ausgearbeitet («Vorhaben bearbeiten»), UC-04 «Aufgabe erledigen» ausgearbeitet (gehört zum Bearbeiten), UC-12 v1.1 (alle Erinnerungen ohne Suchbegriff), UC-01 v1.2 (Regel für die Bezeichnung auch beim Aufsetzen, ⚠️ A-39), neue Anforderungen und ein Klick-Prototyp mit drei Bearbeitungsvarianten für iPhone, iPad und Mac. Paket «Inkrement 3: Bearbeiten und Bedienung» und mögliche weitere Pakete in [Inkrement 3](../70-umsetzung/inkrement-3.md). Zur Freigabe vorgelegt.

## B-50 · Auftraggeber · Freigabe Inkrement 3

Die Empfehlung soll nun auf diesem Pull Request umgesetzt werden; der Auftraggeber freut sich auf die Prüfung.

## B-51 · Agent (gekürzt)

B-50 als Q-INT-01-77 aufgenommen, gedeutet als Annahme aller Empfehlungen aus B-49: Variante **C** (Kombination) zum Bearbeiten (F-26), **UC-04** gehört ins Paket, **Termine** sollen sich ebenfalls bearbeiten und entfernen lassen (F-25), und UC-01 v1.2, UC-04, UC-08, UC-12 v1.1, UC-13 und UC-14 sind freigegeben; die darin markierten Annahmen sind damit bestätigt. Für Termine gibt es noch keinen ausgearbeiteten Use Case: UC-15 «Termin bearbeiten oder entfernen» folgt als Entwurf zur Freigabe. Umsetzung auf dem Pull Request des Inkrements 3 begonnen.

## B-52 · Auftraggeber · CRUD-Matrix und Website für die Rückverfolgbarkeit

Der Requirements Engineer soll eine Tabelle führen: auf der einen Achse die Use Cases, auf der anderen die Datenobjekte, nach CRUD (wo welche Verwendung stattfindet), und sie aktuell halten. Später soll eine eigene Website (auf GitHub Pages veröffentlicht) die Anforderungen und die Rückverfolgbarkeit samt interaktiven Prototypen darstellen und so die Idee des Tracings vermitteln. Das kommt in einem späteren Schritt und gehört ins Backlog.

## B-53 · Auftraggeber · Kontakte (später)

Ein Feature für die Zukunft: Kontakte führen. Mindestangabe wie im Apple-Kontaktformular (Spitzname oder Vorname). Vorhabenübergreifende und andere wichtige Kontakte (auch bestehende) sollen ins Adressbuch überführt oder von dort verlinkt werden können. Die Grundidee ist analog zu den Erinnerungen: ein lokaler Kontakt, ein globaler Kontakt verlinken (nur schreibend mit Link) oder einen lokalen in einen globalen umwandeln (nicht umgekehrt); es orientiert sich an den Erinnerungen, ist aber nicht ganz dasselbe.

## B-54 · Agent (gekürzt)

B-52 und B-53 als Q-INT-01-78 bis Q-INT-01-80 aufgenommen. Die [CRUD-Matrix](../30-datenmodell/crud-matrix.md) (Use Cases × Datenobjekte) ist angelegt; der Requirements Engineer führt sie nach, `tools/trace.py` prüft sie. Website auf GitHub Pages und Kontakte stehen im [Backlog](../90-vorgehen/backlog.md). Zu den Kontakten offen: F-28 («nur schreibend mit Link»).

## B-55 · Auftraggeber · Terminverwaltung (später)

Ebenfalls für später: Terminverwaltung. Blocker für Arbeiten und Termine (z. B. Besuche, Telefonate) sollen eingeplant und mit dem Kalender abgeglichen werden können. Termine sind lokal oder global möglich und lassen sich umwandeln, analog zu den Erinnerungen.

## B-56 · Agent (gekürzt)

B-55 als Q-INT-01-81 aufgenommen und im [Backlog](../90-vorgehen/backlog.md) als BL-06 «Terminverwaltung und Kalender» geführt (mit UC-03, UC-10, A-03).

## B-57 · Auftraggeber · Abgleich zwischen Geräten

Frage, welche Möglichkeiten es gibt, die Daten zwischen Mac, iPad und iPhone zu synchronisieren.

## B-58 · Agent (gekürzt)

Zulässig nach NFA-DAT-01 sind nur iCloud und OneDrive. Fünf Wege: (1) CloudKit, private Datenbank mit `CKSyncEngine`; (2) JSON-Dokument im iCloud-Ordner der App; (3) SwiftData oder Core Data mit CloudKit; (4) Datei in OneDrive; (5) ohne Cloud (Export, AirDrop, lokales Netz). Empfehlung: Weg 1. Für die Wege 1 bis 3 braucht es das kostenpflichtige Apple-Developer-Konto.

## B-59 · Auftraggeber · Bewertung ohne bezahltes Konto

Der Auftraggeber fragt, welche dieser Wege auch ohne bezahltes Abo funktionieren, bei dem die App auf iPhone und iPad nur sieben Tage lauffähig ist; das hält er für mässig eingeschränkt. Das soll als zusätzliche Bewertungsspalte aufgenommen werden.

## B-60 · Agent (gekürzt)

Ohne bezahltes Konto fehlt die iCloud-Berechtigung der App; CloudKit und der iCloud-Ordner der App entfallen. Möglich bleiben: Datei in einem **selbst gewählten Ordner in iCloud Drive** (neu ergänzt), Datei in einem selbst gewählten OneDrive-Ordner, OneDrive über die Microsoft-Schnittstelle, ohne Cloud. Empfehlung ohne Abo: iCloud-Drive-Ordner; mit Abo später: CloudKit. Die Bewertung steht im [Backlog](../90-vorgehen/backlog.md#bl-03-abgleich-zwischen-geraten) unter BL-03.

## B-61 · Auftraggeber · Methode mit späterem Wechsel zu CloudKit

Der Agent soll die beste Methode finden, die jetzt ohne Abo zwischen den Geräten abgleicht und sich später möglichst einfach auf die offizielle Synchronisation von Apple überführen lässt (Teile der Spracheingabe unverständlich).

## B-62 · Agent (gekürzt)

Verstanden als: jetzt **ohne** Abo abgleichen, später möglichst einfach auf die offizielle Synchronisation (CloudKit) wechseln. Empfehlung: gemeinsamer Ordner in iCloud Drive mit **einem Gerätebuch pro Gerät** (jedes Gerät schreibt nur seine eigene Datei, liest die anderen und führt zusammen); Änderungszeitpunkt und Löschvermerk je Eintrag; Regeln zum Zusammenführen im Kern; Schnittstelle «Abgleich» mit den Umsetzungen «Ordner» und später «CloudKit». Vorher ein Spike auf den echten Geräten.

## B-63 · Auftraggeber · Abgleich als Nächstes, Entscheid später

Der Abgleich zwischen Geräten wird als Nächstes umgesetzt. Dafür soll ein Backlog-Punkt angelegt und genau so beschrieben werden, wie besprochen. Der Auftraggeber entscheidet sich später für einen Weg. Zusätzlich fragt er, wo der neue Branch mit den zuvor angeforderten zusätzlichen Use Cases liegt.

## B-64 · Agent (gekürzt)

B-57 bis B-63 als Q-INT-01-82 bis Q-INT-01-84 aufgenommen. BL-03 im [Backlog](../90-vorgehen/backlog.md#bl-03-abgleich-zwischen-geraten) ausführlich beschrieben und als **nächstes Paket** markiert; der Entscheid für einen Weg bleibt beim Auftraggeber.

## B-65 · Auftraggeber · Projekt-Website, Prototypen

Als Nächstes braucht der Auftraggeber die Website mit Anforderungen, Spezifikation, Screens und Rückverfolgbarkeit. Der Agent soll zwei bis drei interaktive Prototypen erstellen, aus denen er auswählen kann.

## B-66 · Agent (gekürzt)

Drei Prototypen (Wegwerf-Code, `docs/50-prototyp/website/`) mit denselben Daten aus der Spezifikation: A «Handbuch», B «Spurennetz», C «Vom Satz zum Screen».

## B-67 · Auftraggeber · Favorit

Der Auftraggeber fragt nach dem Favoriten des Agenten; auch Kombinationen sind möglich.

## B-68 · Agent (gekürzt)

Empfehlung: Gerüst aus A (Navigation, Suche, Seite pro Kennung mit Verweisen in beide Richtungen), Use-Case-Seiten als Geschichte aus C, aus B nur die Kette als kleines Spurdiagramm pro Detailseite und die Kennzahlen. Die Website wird aus der Spezifikation erzeugt (`tools/trace.py`). Frage: öffentlich, mit oder ohne Interview?

## B-69 · Auftraggeber · Variante D

Der Agent soll eine Variante D erstellen, die seiner Empfehlung entspricht.

## B-70 · Auftraggeber · Sichtbarkeit

Die Website soll öffentlich auf GitHub Pages erscheinen, aber ohne Interview. Die Einstellungen am Repository sind umgesetzt.

## B-71 · Agent (gekürzt)

B-65 bis B-70 als Q-INT-01-85 bis Q-INT-01-87 aufgenommen. Annahme A-48: «ohne Interview» heisst ohne die Beiträge (B-nn); die verdichteten Quellen (Q-INT) bleiben als Grundlage der Rückverfolgbarkeit sichtbar.

## B-72 · Auftraggeber · Variante D, Anonymisierung, Veröffentlichung

Variante D ist gut. Das Interview darf nicht öffentlich werden, und alle Interviewtexte müssen anonymisiert werden, damit keine Namen enthalten sind. Danach soll die Website veröffentlicht werden.

## B-73 · Agent (gekürzt)

B-72 als Q-INT-01-88 aufgenommen, A-48 bestätigt. Die Website wird mit `tools/website.py` aus der Spezifikation erzeugt und über GitHub Pages bereitgestellt (ADR-0010). Sie liest die Interviewdatei nicht und bricht ab, wenn ein Zitat daraus, eine E-Mail-Adresse oder ein Begriff der Sperrliste auftaucht. Das Interview liegt nur noch in sinngemässer, anonymisierter Fassung vor; ein wortgetreues Protokoll wird nicht aufbewahrt.

## B-74 · Auftraggeber · Interview entfernen, alles anonymisieren

Das wortgetreue Interview soll vollständig aus dem Repository entfernt werden, ebenso alle Bezüge auf konkrete Projekte des Auftraggebers. Stattdessen soll ein stark anonymisiertes Interview geführt werden, das nur allgemeine Kategorien nennt (z. B. Lehrtätigkeit, Bauvorhaben). Das gilt auch für alle künftigen Aussagen. Die Rückverfolgbarkeit von der Quelle bis zum Test soll erhalten bleiben. Der Agent soll zuerst einen Vorschlag machen.

## B-75 · Agent (gekürzt)

Vorschlag: Kennungen B-nn und Q-INT bleiben, der Wortlaut wird sinngemäss und anonymisiert ersetzt; Ersetzungsregeln für konkrete Projekte; Beispiele in App, Tests und Prototypen neutralisieren; neue Regel 6 in CLAUDE.md mit Sperrliste in `trace.py`; Wege für die Git-Geschichte (umschreiben, neues Repository, privat stellen); Sammelfreigabe als redaktionelle Änderung.

## B-76 · Auftraggeber · Vorschlag angenommen

Der Vorschlag ist in Ordnung und soll vollständig umgesetzt werden. Das Repository wird nicht auf privat umgestellt. Welcher Weg für die Git-Geschichte gilt, ist in der Spracheingabe nicht eindeutig erkennbar (Rückfrage gestellt).

## B-77 · Auftraggeber · Kontakte umsetzen, Varianten

Nach dem Merge sollen Kontakte für ein Vorhaben umgesetzt werden: direkt ein lokaler Kontakt oder ein globaler über das Adressbuch. Umwandeln geht nur in Richtung Adressbuch. Globale Kontakte sollen auch gesucht und verlinkt werden können. Zuerst zwei bis drei Mockups als Varianten zur Auswahl.

## B-78 · Agent (gekürzt)

B-77 als Q-INT-01-90 aufgenommen. Drei klickbare Mockups (Artifact «Zielgerade – Kontakte: Varianten»): A Plus-Menü wie bei Erinnerungen, B eine Suche für alles, C Personen über alle Vorhaben. Offene Fragen F-30 bis F-32.

## B-79 · Auftraggeber · Wahl Kontakte

Variante B (eine Suche für alles) soll umgesetzt werden, ergänzt um den Schalter «Gleich ins Adressbuch» beim Neu-Erfassen aus Variante A.

## B-80 · Auftraggeber · Antworten zu den Kontakten

Zu F-35: Antippen öffnet eine Kontaktkarte mit den Einzelheiten; weitere Angaben lassen sich über eine zusätzliche Schaltfläche ergänzen. Dafür möglichst nutzen, was das Betriebssystem schon bereitstellt. Zu F-36: Bei einer Firma genügt der Firmenname, eine Kontaktperson wäre aber sehr hilfreich, weil man meist mit bestimmten Personen zu tun hat. Zu F-33: Kontakte an Aufgaben und Terminen kommen später. Zu F-34: Lokale Kontakte lassen sich über ein Menü löschen, mit Bestätigung; globale lassen sich in Zielgerade nicht löschen, sie werden im Adressbuch gelöscht. Zu F-37: Ist das Standardkonto nicht iCloud, soll die App einen Hinweis geben, was dann geschieht; für den Auftraggeber selbst muss es mit iCloud funktionieren. Die Annahmen sollen nochmals aufgelistet werden.

## B-81 · Auftraggeber · Freigabe Kontakte

UC-05 und alle Annahmen (A-15, A-49 bis A-61) sind freigegeben; die Umsetzung soll starten.

## B-82 · Auftraggeber · Siri-Vorschläge, Merge

Im echten Adressbuch schlägt Siri Kontakte vor, z. B. aus Mails. Frage, ob die App das auch kann. Danach: PR #8 übernehmen.

## B-83 · Agent (gekürzt)

Für fremde Apps ist keine öffentliche Schnittstelle zu den Siri-Vorschlägen bekannt; bestätigte Vorschläge stehen im Adressbuch und sind damit schon heute in der Suche. Ein Hinweis in der Suche ist als Backlog-Idee BL-11 vorgemerkt. Inkrement 4 wird übernommen.

## B-84 · Auftraggeber · Abgleich, Wege zusammenfassen

Der Auftraggeber möchte die Wege für den Abgleich über iCloud zwischen den drei Geräten noch einmal datentechnisch zusammengefasst haben. Der Abgleich soll **ohne bezahltes Konto** funktionieren, **möglichst feingranular** und **möglichst stabil** sein. Später plant er, das bezahlte Konto zu kaufen; dann soll sich **einfach umstellen** lassen. Gefragt ist der am besten geeignete Weg.

## B-85 · Agent (gekürzt)

Zusammenfassung der sieben bewerteten Wege aus dem Backlog (BL-03). Empfehlung: Weg 4, Gerätebücher in einem selbst gewählten Ordner in iCloud Drive, Zusammenführen pro Eintrag oder pro Feld im Kern; später wird nur der Transport auf CloudKit umgestellt. Fragen: A-05 bestätigen; pro Eintrag oder pro Feld zusammenführen?

## B-86 · Auftraggeber · Weg 4 gewählt

Der Auftraggeber will **Weg 4** umgesetzt haben: Abgleich über iCloud mit einem selbst gewählten Ordner. Der Agent soll noch einmal prüfen, ob das wirklich möglich ist, danach mit der **Erarbeitung des Konzepts** beginnen und kurz beschreiben, was er umsetzen möchte.

## B-87 · Agent (gekürzt)

Machbarkeit an den Quellen von Apple geprüft: Ohne bezahltes Konto gibt es keine iCloud-Berechtigung, aber den Zugriff auf einen vom Nutzer gewählten Ordner (auch in iCloud Drive) mit dauerhaftem Lesezeichen und Dateikoordination; auf dem Mac ist die Sandbox mit vom Nutzer gewählten Dateien auch ohne Konto verfügbar. Risiko: Dateien anderer Geräte lädt iOS nicht immer von selbst nach. Konzept als Entwurf angelegt (UC-16, FA-ABG, ADR-0012), mit Annahmen und Fragen.

## B-88 · Auftraggeber · Empfehlung umsetzen

Der Auftraggeber will die Empfehlung so umgesetzt haben: Vorschläge zu F-38 bis F-40 übernehmen, danach den Spike zum iCloud-Drive-Ordner bauen.

## B-89 · Agent (gekürzt)

B-88 als Q-INT-01-101 aufgenommen. F-38: die spätere Handlung gewinnt; F-39: die ältere Liste bleibt, die Erinnerungen der anderen werden verschoben, die leere Liste gelöscht; F-40: später. UC-16 und ADR-0012 nachgeführt (weiterhin Entwurf). Spike 02 in `spikes/02-icloud-ordner` als Wegwerf-Code mit Testprotokoll für die eigenen Geräte. Die Freigabe von UC-16 folgt nach dem Spike.

## B-90 · Auftraggeber · Umsetzen statt Spike testen

Der Auftraggeber will den Spike nicht testen. Der Agent soll den Abgleich für alle drei Gerätetypen umsetzen; der Auftraggeber baut die App danach selbst und probiert sie aus.

## B-91 · Agent (gekürzt)

B-90 als Q-INT-01-102 aufgenommen und als Freigabe von UC-16 v1.0 zur Umsetzung gewertet (mit FA-ABG-01 bis FA-ABG-06, NFA-DAT-02, NFA-DAT-05 bis NFA-DAT-07, A-63 bis A-70). Der Spike entfällt; das Risiko beim Nachladen unter iOS wird beim Ausprobieren auf den eigenen Geräten geprüft. Umsetzung im Kern (Zusammenführen pro Attribut, Speicherformat 4) mit Tests unter Linux, in der App die Ordnerwahl, die Ansicht «Abgleich» und die Auslöser.

## B-92 · Auftraggeber · Offene Branches, Merge

Der Auftraggeber fragt nach den offenen Branches und welche sich ohne Risiko mergen lassen. Der veraltete Prototyp-PR soll geschlossen werden. UC-16 v1.1 (Kontakte im Abgleich) ist freigegeben; umsetzen und den Abgleich direkt mergen. Prüfen will er es später auf den eigenen Geräten.

## B-93 · Agent (gekürzt)

PR zum Spec-Explorer geschlossen (überholt durch die Website). B-92 als Q-INT-01-103 aufgenommen: UC-16 v1.1 freigegeben, Abgleich nach main gemergt.

## B-94 · Auftraggeber · Logbuch, Varianten, Kontakte löschen

Neu soll es eine Art Logbuch geben. Darin lassen sich einzelne Einträge erfassen, z. B. nach einem Telefonat oder dem Erhalt einer E-Mail. Die beteiligten Personen sollen aus den Kontakten verlinkt oder erwähnt werden können. Ein Eintrag hat einen Titel und eine Beschreibung. Wie die Erwähnung und die Verlinkung zu Aufgaben oder Erinnerungen aussieht, ist dem Agenten überlassen; dazu zwei bis vier Varianten als interaktiver Prototyp. Aufgaben sollen sich direkt oder indirekt aus einem Eintrag erstellen lassen, in der richtigen Kategorie landen und sauber verlinkt sein. Das Logbuch verbindet die bestehenden Artefakte so, dass es bei der Ausarbeitung hilft. Zudem: Lokale Kontakte, die noch in anderen Vorhaben erwähnt oder verlinkt sind, sollen sich nicht löschen lassen, ausser nach einer ausdrücklichen Bestätigung.

## B-95 · Agent (gekürzt)

B-94 als Q-INT-01-104 bis Q-INT-01-108 aufgenommen. Drei klickbare Mockups (`docs/50-prototyp/logbuch-varianten.html`, auch als Artifact «Zielgerade – Logbuch: Varianten»): A Formular mit Feldern, B Schreiben mit @ und #, C erst notieren, dann verknüpfen. Offene Fragen F-41 bis F-49. Anforderungen, Use Case und Datenmodell folgen nach der Wahl der Variante.

## B-96 · Auftraggeber · Wahl Logbuch

Auf die Frage nach dem Favoriten empfiehlt der Agent Variante A (Formular mit Feldern) als Grundlage, ergänzt um die Vorschläge aus Variante C. Der Auftraggeber will, dass diese Empfehlung umgesetzt wird.

## B-97 · Agent (gekürzt)

B-96 als Q-INT-01-109 aufgenommen. Freigabe-Paket Inkrement 5 als Entwurf: UC-17, FA-LOG-01 bis FA-LOG-11, FA-KON-16 geändert (UC-05 v1.1), DM-Logbucheintrag, A-71 bis A-79. Produktcode folgt nach der Freigabe.

## B-98 · Auftraggeber · Freigabe Logbuch

Das Freigabe-Paket Inkrement 5 ist freigegeben: UC-17 v0.1, UC-05 v1.1, FA-LOG-01 bis FA-LOG-11, die geänderte FA-KON-16 und die Annahmen A-71 bis A-79.

## B-99 · Agent (gekürzt)

B-98 als Q-INT-01-110 aufgenommen: UC-17 v1.0 und UC-05 v1.1 freigegeben, Annahmen bestätigt. Die Umsetzung von Inkrement 5 startet.
