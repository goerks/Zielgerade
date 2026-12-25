---
status: Entwurf
version: 0.10
---

# Anforderungen

> **Status: Entwurf** · Version 0.10 (gegenüber v0.9: FA-LOG-01 bis FA-LOG-11 und FA-KON-16 freigegeben, B-98 / Q-INT-01-110) · Version 0.9 (gegenüber v0.8: Logbuch FA-LOG-01 bis FA-LOG-11 neu; FA-KON-16 geändert, wieder Entwurf; Q-INT-01-104 bis Q-INT-01-109) · Version 0.8 (gegenüber v0.7: FA-ABG-01 bis FA-ABG-06, NFA-DAT-02 und NFA-DAT-05 bis NFA-DAT-07 freigegeben mit UC-16 v1.0, B-90 / Q-INT-01-102) · Version 0.7 (gegenüber v0.6: Abgleich zwischen Geräten FA-ABG-01 bis FA-ABG-06, NFA-DAT-05 bis NFA-DAT-07; NFA-DAT-02 mit Quelle statt Annahme; FA-ABG-04 mit Regel aus F-38; B-84, B-86, B-88) · Version 0.6 (gegenüber v0.5: Kontakte: FA-KON-01 bis FA-KON-04 präzisiert, FA-KON-05 bis FA-KON-14 neu; Q-INT-01-91) · Version 0.5 (gegenüber v0.4: Bearbeiten und Bedienung FA-VOR-17, FA-VOR-18, FA-AUF-12 bis FA-AUF-14, NFA-BEN-05 bis NFA-BEN-07; FA-VOR-14, FA-AUF-03 ergänzt; FA-AUF-11 geändert, wieder Entwurf; B-48) · Version 0.4 (gegenüber v0.3: Aufgaben und Apple Erinnerungen FA-AUF-05 bis FA-AUF-11, FA-INT-04, FA-INT-05, NFA-DAT-04, RB-ORG-04, RB-PRO-07; B-31 bis B-40) · Version 0.3: FA-VOR-03 «kann», FA-VOR-15/16, NFA-DAT-03; Freigaben gemäss B-29 · Einzelne Anforderungen mit Status **Freigegeben** gehören zum freigegebenen Ablauf von UC-01 und UC-02 v1.0 (B-29, 19.12.2026) bzw. UC-02 v1.1 und UC-12 v1.0 (B-42, 20.12.2026) bzw. UC-01 v1.2, UC-04, UC-08, UC-12 v1.1, UC-13 und UC-14 (B-50, 20.12.2026) · Abgeleitet aus dem [Interview](../00-quellen/interview-verdichtet.md). Nichts davon ist zur Umsetzung freigegeben.
>
> Satzschablone, Verbindlichkeit (muss/soll/kann) und IDs: siehe [Konventionen](../90-vorgehen/konventionen.md). «Ich» bezeichnet den Nutzer (= Auftraggeber). Begriffe in **Fettschrift** sind im [Datenmodell](../30-datenmodell/datenmodell.md) bzw. [Glossar](../30-datenmodell/glossar.md) erklärt.
> Annahmen (⚠️ `A-nn`) und offene Fragen (`F-nn`): [Annahmen und offene Fragen](annahmen-und-fragen.md).

## 1. Funktionale Anforderungen

### 1.1 Vorhaben (VOR)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-VOR-01 | Die App muss mir die Möglichkeit bieten, ein **Vorhaben** mit einer Bezeichnung zu erfassen. | Q-INT-01-01 | Freigegeben |
| FA-VOR-02 | Die App muss mir die Möglichkeit bieten, das **Ziel** eines Vorhabens zu beschreiben. | Q-INT-01-03 | Freigegeben |
| FA-VOR-03 | Die App **kann** mir beim Beschreiben des Ziels **Leitfragen** anbieten, z. B. hinter einem Info-Symbol (freiwillige Hilfe, Q-INT-01-46). Externe KI ist ausgeschlossen (RB-KI-01). | Q-INT-01-03, Q-INT-01-46 | Freigegeben |
| FA-VOR-04 | Die App muss mir die Möglichkeit bieten, festzuhalten, wann ein Vorhaben abgeschlossen ist (**Abschlusskriterien**). | Q-INT-01-01, Q-INT-01-02 | Freigegeben |
| FA-VOR-05 | Die App muss mir die Möglichkeit bieten, das **geplante Ende** eines Vorhabens festzuhalten. | Q-INT-01-01 | Freigegeben |
| FA-VOR-06 | Die App muss mir die Möglichkeit bieten, mehrere Vorhaben nebeneinander zu führen. | Q-INT-01-01, Q-INT-01-02 | Freigegeben |
| FA-VOR-07 | Die App muss mir die Möglichkeit bieten, ein Vorhaben als abgeschlossen zu kennzeichnen. | Q-INT-01-01, Q-INT-01-02 | Entwurf |
| FA-VOR-08 | Die App muss Vorhaben unterschiedlicher Art (z. B. Bauvorhaben, Weiterbildung, Lehrtätigkeit, Reiseplanung) mit denselben Mitteln abbilden können, ohne Felder, die nur für eine Art gelten. ⚠️ *Der Zusatz «ohne Felder, die nur für eine Art gelten» ist ein Vorschlag des Requirements Engineers; im Review bestätigen oder streichen (A-20).* | Q-INT-01-02, A-20 | Entwurf |
| FA-VOR-09 | Die App muss mir die Möglichkeit bieten, alle Angaben zu einem Vorhaben an einem Ort einzusehen. ⚠️ A-21 | Q-INT-01-04, Q-INT-01-05, A-21 | Freigegeben |
| FA-VOR-10 | Die App muss in der **Übersicht der Vorhaben** je Vorhaben den **Zustand** und den **Fortschritt** anzeigen. *Woran Zustand und Fortschritt gemessen werden, ist offen (F-16).* ⚠️ A-27 | Q-INT-01-35, A-27 | Entwurf |
| FA-VOR-11 | Die App muss die Übersicht der Vorhaben **sortiert** anzeigen, mindestens nach **Kritikalität**, **Name** und **nächstem Termin**. ⚠️ A-25 | Q-INT-01-36, A-25 | Entwurf |
| FA-VOR-12 | Die App muss mir die Möglichkeit bieten, die **Sortierung** der Übersicht zu **ändern**. *Standardsortierung offen (F-18).* | Q-INT-01-36 | Entwurf |
| FA-VOR-13 | Die App muss mir die Möglichkeit bieten, einem Vorhaben eine **Kritikalität** zuzuordnen. ⚠️ A-26, F-15 | Q-INT-01-36, A-26 | Freigegeben |
| FA-VOR-14 | Die App muss mir die Möglichkeit bieten, die Angaben eines Vorhabens **nachträglich zu ergänzen und zu ändern**: **Bezeichnung**, **Ziel**, **Beschreibung**, Startdatum, geplantes Ende, Abschlusskriterien und Kritikalität. | Q-INT-01-34, Q-INT-01-71 | Freigegeben |
| FA-VOR-15 | Die App muss mir die Möglichkeit bieten, das **Startdatum** eines Vorhabens festzuhalten. Ein Vorhaben ist *geplant* bis zum Startdatum und *laufend* ab dem Startdatum. | Q-INT-01-44 | Freigegeben |
| FA-VOR-16 | Die App muss mir die Möglichkeit bieten, ein geplantes Vorhaben **manuell zu starten**. ⚠️ A-31 | Q-INT-01-44, A-31 | Freigegeben |
| FA-VOR-17 | Die App muss mir die Möglichkeit bieten, ein Vorhaben mit einer **Beschreibung** (freier Text) zu ergänzen. ⚠️ A-40 | Q-INT-01-71, A-40 | Freigegeben |
| FA-VOR-18 | Die **Bezeichnung** eines Vorhabens muss **eindeutig** sein, darf **nicht leer** sein und muss **mindestens 2 Zeichen** haben. Verletzt eine Eingabe die Regel, muss die App es beim Feld anzeigen und darf nicht speichern. ⚠️ A-38, A-39 | Q-INT-01-71, A-38, A-39 | Freigegeben |

### 1.2 Aufgaben (AUF)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-AUF-01 | Die App muss mir die Möglichkeit bieten, zu einem Vorhaben **Aufgaben** zu erfassen. | Q-INT-01-02, Q-INT-01-04 | Freigegeben |
| FA-AUF-02 | Die App muss mir die Möglichkeit bieten, einer Aufgabe ein **Fälligkeitsdatum** zuzuordnen. Das Fälligkeitsdatum ist freiwillig («vielleicht auch mit Fälligkeitsdatum»). ⚠️ A-22 | Q-INT-01-04, A-22 | Freigegeben |
| FA-AUF-03 | Die App muss mir die Möglichkeit bieten, eine Aufgabe als **erledigt** zu kennzeichnen. Erledigte Aufgaben bleiben sichtbar. ⚠️ A-01, A-44 | A-01, A-44 | Freigegeben |
| FA-AUF-04 | Die App muss mir die Möglichkeit bieten, eine Aufgabe mit **Kontakten** zu verknüpfen. | Q-INT-01-06 | Entwurf |
| FA-AUF-05 | Die App muss mir die Möglichkeit bieten, eine Aufgabe als **Erinnerung in Apple Erinnerungen** zu führen. Eine solche Aufgabe liegt in Erinnerungen und wird **von dort gelesen**; Erinnerungen ist für sie massgebend. | Q-INT-01-56, Q-INT-01-60 | Freigegeben |
| FA-AUF-06 | Die App muss mir die Möglichkeit bieten, einer Aufgabe eine **Beschreibung** zu geben. Die Beschreibung ist freiwillig. | Q-INT-01-59 | Freigegeben |
| FA-AUF-07 | Die App muss mir die Möglichkeit bieten, einer Aufgabe eine **Priorität** zuzuordnen. ⚠️ A-32 | Q-INT-01-59, A-32 | Freigegeben |
| FA-AUF-08 | Die App muss die Aufgaben eines Vorhabens als **eine Liste** zeigen, lokale Aufgaben und Erinnerungen gemeinsam, und die beiden Arten **unterscheidbar darstellen** (Kästchen bzw. Erinnerung mit Name der Liste). | Q-INT-01-56, Q-INT-01-58, Q-INT-01-60 | Freigegeben |
| FA-AUF-09 | Die App muss mir die Möglichkeit bieten, eine **lokale Aufgabe in eine Erinnerung umzuwandeln**. Dabei gehen keine Angaben verloren. | Q-INT-01-57 | Freigegeben |
| FA-AUF-10 | Die App muss mir die Möglichkeit bieten, eine **Erinnerung in eine lokale Aufgabe umzuwandeln**; die Erinnerung wird danach in Erinnerungen **gelöscht**. Vorher fragt die App nach. | Q-INT-01-57, Q-INT-01-60 | Freigegeben |
| FA-AUF-11 | Die App muss mir die Möglichkeit bieten, nach **bestehenden Erinnerungen zu suchen** und sie mit einem Vorhaben zu **verlinken**. **Ohne Suchbegriff** listet sie **alle** Erinnerungen auf. ⚠️ A-34, A-35, A-43 | Q-INT-01-61, Q-INT-01-72, A-34, A-35, A-43 | Freigegeben |
| FA-AUF-12 | Die App muss mir die Möglichkeit bieten, eine **Aufgabe nachträglich zu bearbeiten**, als lokale Aufgabe wie als verknüpfte Erinnerung. ⚠️ A-36, A-37 | Q-INT-01-69, A-36, A-37 | Freigegeben |
| FA-AUF-13 | Die App muss mir die Möglichkeit bieten, eine **lokale Aufgabe ohne Rückfrage zu löschen**. ⚠️ A-42 | Q-INT-01-70, A-42 | Freigegeben |
| FA-AUF-14 | Die App muss mir die Möglichkeit bieten, eine **verknüpfte Erinnerung** aus dem Vorhaben zu **entfernen**. Vorher fragt sie, ob **nur die Verknüpfung** oder **auch die Erinnerung** in Apple Erinnerungen gelöscht werden soll; **Abbrechen** ist möglich. ⚠️ A-41 | Q-INT-01-70, A-41 | Freigegeben |

### 1.3 Termine und Fristen (TER)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-TER-01 | Die App muss mir die Möglichkeit bieten, zu einem Vorhaben **Termine** (z. B. Sitzungen) mit Datum und Zeit zu erfassen. *Ob die Zeit Pflicht ist (ganztägige Termine), siehe F-13.* | Q-INT-01-02, Q-INT-01-04 | Freigegeben |
| FA-TER-02 | Die App muss mir die Möglichkeit bieten, einem Termin einen **Link** (z. B. zur Online-Sitzung) zuzuordnen. | Q-INT-01-02 | Entwurf |
| FA-TER-03 | Die App muss mir die Möglichkeit bieten, zu einem Vorhaben **Fristen** (Deadlines) zu erfassen, z. B. die Einreichfrist eines Förderantrags. | Q-INT-01-02, Q-INT-01-04 | Entwurf |
| FA-TER-04 | Die App muss mir die Möglichkeit bieten, einen Termin mit **Kontakten** zu verknüpfen. | Q-INT-01-06 | Entwurf |
| FA-TER-05 | Die App soll Termine und Fristen im **Apple Kalender** verfügbar machen. ⚠️ A-03 | A-03 | Entwurf |
| FA-TER-06 | Die App muss mir die Möglichkeit bieten, einen **Termin nachträglich zu bearbeiten** und ihn ohne Rückfrage zu **entfernen**. ⚠️ A-42 | Q-INT-01-77, A-42 | Entwurf |

### 1.4 Arbeitszeit (ZEI)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-ZEI-01 | Die App muss mir die Möglichkeit bieten, Zeit für die Umsetzung eines Vorhabens einzuplanen (**Arbeitsblöcke**). | Q-INT-01-05 | Entwurf |
| FA-ZEI-02 | Die App muss mir die Möglichkeit bieten, die eingeplanten Arbeitsblöcke nachzulesen. | Q-INT-01-05 | Entwurf |
| FA-ZEI-03 | Die App soll Arbeitsblöcke im **Apple Kalender** verfügbar machen. ⚠️ A-03 | A-03 | Entwurf |

### 1.5 Kontakte (KON)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-KON-01 | Die App muss mir die Möglichkeit bieten, einem Vorhaben **Kontakte** zuzuordnen und sie beim Vorhaben anzuzeigen. | Q-INT-01-06, Q-INT-01-90 | Freigegeben |
| FA-KON-02 | Die App muss mir die Möglichkeit bieten, einen bestehenden Kontakt aus dem **Adressbuch** zu suchen und mit einem Vorhaben zu **verlinken**. ⚠️ A-49 | Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, A-49 | Freigegeben |
| FA-KON-03 | Die App muss mir die Möglichkeit bieten, einen Kontakt **nur in der App** zu führen, ohne ihn ins Adressbuch aufzunehmen. Pflicht ist **Vorname oder Spitzname oder Firma**; bei einer Firma ohne Person weist die App darauf hin, dass eine Kontaktperson hilfreich wäre. Nachname, Telefon und E-Mail sind freiwillig. ⚠️ A-50, A-58 | Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, Q-INT-01-93, A-50, A-58 | Freigegeben |
| FA-KON-04 | Die App muss mir die Möglichkeit bieten, einen nur in der App geführten Kontakt **ins Adressbuch zu übernehmen**. Vorher fragt sie nach. Der Weg zurück ist nicht möglich. Der Kontakt ist danach in allen Vorhaben, in denen er vorkommt, verlinkt. ⚠️ A-51 (bisher «soll») | Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, A-51 | Freigegeben |
| FA-KON-05 | Die App muss mir beim Hinzufügen **eine Suche** bieten, die Kontakte aus Zielgerade (andere Vorhaben) und aus dem Adressbuch getrennt gruppiert zeigt; bereits zugeordnete erscheinen nicht. Nicht Gefundenes kann ich von dort aus neu anlegen. ⚠️ A-56 | Q-INT-01-91, A-56 | Freigegeben |
| FA-KON-06 | Die App muss mir die Möglichkeit bieten, **denselben Kontakt in mehreren Vorhaben** zu führen, ohne ihn erneut zu erfassen. | Q-INT-01-91 | Freigegeben |
| FA-KON-07 | Die App muss mir die Möglichkeit bieten, je Kontakt und Vorhaben eine **Rolle** zu erfassen und zu ändern. Die Rolle ist freiwillig. ⚠️ A-15, A-57 | Q-INT-01-91, A-15, A-57 | Freigegeben |
| FA-KON-08 | Die App muss mir beim Neu-Erfassen die Wahl **«Gleich ins Adressbuch»** bieten, Anfangswert aus. | Q-INT-01-91 | Freigegeben |
| FA-KON-09 | Die App muss bei jedem Kontakt eines Vorhabens **erkennbar machen**, ob er mit dem Adressbuch verlinkt oder nur in der App ist. ⚠️ A-50 | Q-INT-01-91, A-50 | Freigegeben |
| FA-KON-10 | Die App muss mir die Möglichkeit bieten, einen Kontakt **aus einem Vorhaben zu entfernen**, ohne den Kontakt selbst zu löschen. ⚠️ A-52 | Q-INT-01-91, A-50, A-52 | Freigegeben |
| FA-KON-11 | Die App soll mir die Möglichkeit bieten, einen verlinkten Kontakt **im Adressbuch zu öffnen**. ⚠️ A-50 | Q-INT-01-91, A-50 | Freigegeben |
| FA-KON-12 | Die App muss auch **ohne Zugriff auf das Adressbuch** Kontakte in der App führen lassen, auf den fehlenden Zugriff hinweisen und die Funktionen sperren, die ihn brauchen, mit Erklärung. ⚠️ A-53 | Q-INT-01-91, A-53 | Freigegeben |
| FA-KON-13 | Die App darf einen verlinkten Kontakt, der im Adressbuch gelöscht wurde, **nicht stillschweigend entfernen**; sie zeigt den letzten Namen mit dem Hinweis «nicht mehr im Adressbuch». ⚠️ A-54 | Q-INT-01-91, A-54 | Freigegeben |
| FA-KON-14 | Die App soll beim Neu-Anlegen **darauf hinweisen**, wenn schon ein Kontakt mit diesem Namen besteht, und ihn zur Verwendung anbieten. ⚠️ A-55 | Q-INT-01-91, A-55 | Freigegeben |
| FA-KON-15 | Die App muss beim Antippen eines Kontakts eine **Kontaktkarte** mit allen Angaben zeigen und bei lokalen Kontakten das **Ergänzen und Ändern** über eine Schaltfläche erlauben; sie nutzt dafür möglichst die **Kontaktansicht des Systems**. ⚠️ A-59 | Q-INT-01-92, A-59 | Freigegeben |
| FA-KON-16 | Die App muss mir die Möglichkeit bieten, einen **lokalen** Kontakt über ein Menü **endgültig zu löschen**, nach einer **Bestätigung**. Ist der Kontakt noch **anderswo verwendet** (einem anderen Vorhaben zugeordnet oder an einem Logbuch-Eintrag beteiligt), nennt die App, wo, und löscht erst nach einer **ausdrücklichen** zusätzlichen Bestätigung; sie bietet stattdessen an, ihn nur aus dem Vorhaben zu entfernen. Verlinkte Kontakte löscht sie nicht; dafür verweist sie aufs Adressbuch. ⚠️ A-60, A-79 | Q-INT-01-95, Q-INT-01-108, A-60, A-79 | Freigegeben |
| FA-KON-17 | Die App muss vor dem Anlegen im Adressbuch **darauf hinweisen**, wenn das Standardkonto **nicht iCloud** ist, und sagen, was das bedeutet. ⚠️ A-61 | Q-INT-01-96, A-61 | Freigegeben |

### 1.6 Dokumente und Mails (DOK)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-DOK-01 | Die App muss mir die Möglichkeit bieten, **Dokumente** mit einem Vorhaben zu verlinken. | Q-INT-01-02, Q-INT-01-07 | Entwurf |
| FA-DOK-02 | Die App kann für ein Vorhaben einen **Projektordner** in iCloud Drive oder OneDrive verwalten (anlegen, öffnen, darin ablegen). | Q-INT-01-07 | Entwurf |
| FA-DOK-03 | Die App muss mir die Möglichkeit bieten, **Mails** mit einem Vorhaben zu verlinken. | Q-INT-01-08 | Entwurf |
| FA-DOK-04 | Die App muss Mails als Verweis führen und darf ihren Inhalt nicht kopieren. *Ausnahme laut Quelle «in ganz seltenen Fällen», siehe F-06.* | Q-INT-01-08 | Entwurf |

### 1.7 Zusammenführen mit anderen Apps (INT)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-INT-01 | Die App muss Einträge aus anderen Apps, die zu einem Vorhaben gehören (z. B. Aufgaben aus Apple Erinnerungen, Mails mit Erinnerung), **im Vorhaben zusammengeführt** anzeigen. *Für Erinnerungen geklärt: Liste des Vorhabens oder Verlinkung (FA-INT-04, FA-AUF-11); für andere Apps offen (F-20).* | Q-INT-01-38 | Entwurf |
| FA-INT-02 | Die App muss **Mails, die mit einer Erinnerung versehen sind**, im zugehörigen Vorhaben mit dem Erinnerungszeitpunkt anzeigen. *Machbarkeit ungeklärt (F-19, Risiko in arc42 Kap. 11).* | Q-INT-01-38 | Entwurf |
| FA-INT-03 | Die App muss mir die Möglichkeit bieten, von einem zusammengeführten Eintrag **direkt in die Ursprungs-App** zu wechseln (z. B. die Mail in Apple Mail oder die Erinnerung in Apple Erinnerungen öffnen). *Auf iOS ist das Öffnen direkt bei der Erinnerung ungeklärt (Spike, ADR-0008).* ⚠️ A-29 | Q-INT-01-38, Q-INT-01-59, A-29 | Entwurf |
| FA-INT-04 | Die App muss zu einem Vorhaben eine **eigene Liste in Apple Erinnerungen** führen. Erinnerungen, die ich direkt in dieser Liste erfasse, erscheinen im Vorhaben. ⚠️ A-33 | Q-INT-01-60, A-33 | Freigegeben |
| FA-INT-05 | Die App kann **Mails** seit der letzten Suche nach **Stichworten** durchsuchen und gefundene Mails mit einem Vorhaben verknüpfen. *Vom Auftraggeber zurückgestellt (Q-INT-01-54); technisch nur über eine direkte Verbindung zum Mailserver machbar.* | Q-INT-01-54 | Entwurf |

### 1.8 Abgleich zwischen Geräten (ABG)

> Weg gemäss Q-INT-01-100: selbst gewählter Ordner in iCloud Drive ([ADR-0012](../40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md)). Use Case: [UC-16](../20-use-cases/UC-16-datenstand-abgleichen.md).

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-ABG-01 | Die App muss mir die Möglichkeit bieten, auf jedem Gerät einen **Abgleichsordner** in iCloud Drive zu **wählen**, zu **wechseln** und den Abgleich wieder **auszuschalten**. Ohne gewählten Ordner arbeitet die App nur mit den Daten auf dem Gerät. ⚠️ A-68 | Q-INT-01-100, A-68 | Freigegeben |
| FA-ABG-02 | Die App muss den Datenstand **selbsttätig** mit den anderen Geräten abgleichen, ohne dass ich etwas auslöse. ⚠️ A-65 | Q-INT-01-100, A-65 | Freigegeben |
| FA-ABG-03 | Die App muss Änderungen, die auf verschiedenen Geräten an **verschiedenen Angaben** gemacht wurden, **beide übernehmen** (Zusammenführen pro Angabe). Nur wenn dieselbe Angabe auf zwei Geräten geändert wurde, gilt die spätere Änderung. ⚠️ A-63, A-64 | Q-INT-01-99, A-63, A-64 | Freigegeben |
| FA-ABG-04 | Die App muss **Entferntes** auf allen Geräten entfernen; ein entfernter Eintrag darf nicht von einem anderen Gerät zurückkommen. Hat ein anderes Gerät denselben Eintrag **nach** dem Entfernen geändert, gilt die spätere Handlung: Der Eintrag bleibt mit der Änderung erhalten. | Q-INT-01-100, Q-INT-01-101 | Freigegeben |
| FA-ABG-05 | Die App muss mir den **Stand des Abgleichs** zeigen: wann zuletzt abgeglichen wurde, mit welchen Geräten, und ob etwas nicht abgeglichen werden konnte. ⚠️ A-66 | Q-INT-01-99, A-66 | Freigegeben |
| FA-ABG-06 | Die App kann mir die Möglichkeit bieten, den Abgleich **sofort** auszulösen. ⚠️ A-66 | Q-INT-01-99, A-66 | Freigegeben |

### 1.9 Logbuch (LOG)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| FA-LOG-01 | Die App muss mir die Möglichkeit bieten, je Vorhaben ein **Logbuch** zu führen und darin **Einträge** mit **Titel** und **Beschreibung** zu erfassen. Der Titel ist Pflicht. ⚠️ A-71 | Q-INT-01-104, A-71 | Freigegeben |
| FA-LOG-02 | Die App muss zu jedem Logbuch-Eintrag **Art** (Telefonat, E-Mail, Gespräch, Notiz) und **Zeitpunkt** führen; der Zeitpunkt ist mit «jetzt» vorbelegt und änderbar. ⚠️ A-72 | Q-INT-01-104, A-72 | Freigegeben |
| FA-LOG-03 | Die App muss mir die Möglichkeit bieten, an einem Logbuch-Eintrag die **beteiligten Kontakte** zu verlinken, über dieselbe Suche wie beim Zuordnen (FA-KON-05). Ein Kontakt, der dem Vorhaben noch nicht zugeordnet ist, wird dabei zugeordnet. ⚠️ A-73 | Q-INT-01-105, A-73 | Freigegeben |
| FA-LOG-04 | Die App muss mir die Möglichkeit bieten, einen Logbuch-Eintrag mit **bestehenden Aufgaben** (lokalen und Erinnerungen) und **Terminen** desselben Vorhabens zu verknüpfen. | Q-INT-01-106 | Freigegeben |
| FA-LOG-05 | Die App muss mir die Möglichkeit bieten, **aus einem Logbuch-Eintrag** eine neue Aufgabe anzulegen und zu wählen, **wo sie landet** (lokale Aufgabe, Erinnerung, Termin). Sie erscheint im Vorhaben an der entsprechenden Stelle und ist mit dem Eintrag verknüpft. ⚠️ A-74 | Q-INT-01-106, A-74 | Freigegeben |
| FA-LOG-06 | Die App muss die Einträge eines Logbuchs **nach Zeitpunkt, neueste zuerst**, zeigen, je Eintrag mit den beteiligten Kontakten und den verknüpften Aufgaben und Terminen samt ihrem Stand. ⚠️ A-75 | Q-INT-01-107, A-75 | Freigegeben |
| FA-LOG-07 | Die App muss bei einer **Aufgabe**, einem **Termin** und einem **Kontakt** die Logbuch-Einträge zeigen, in denen sie vorkommen (beim Kontakt über alle Vorhaben), und von dort zum Eintrag führen. Bei Aufgaben und Terminen ist erkennbar, ob sie aus dem Eintrag entstanden sind. | Q-INT-01-106, Q-INT-01-107 | Freigegeben |
| FA-LOG-08 | Die App muss mir die Möglichkeit bieten, einen Logbuch-Eintrag **nachträglich zu ändern** und, nach einer Rückfrage, zu **löschen**. Daraus entstandene Aufgaben und Termine bleiben bestehen. ⚠️ A-76 | A-76 | Freigegeben |
| FA-LOG-09 | Die App soll mir **vorschlagen**, einen Kontakt als beteiligt zu verlinken, wenn sein Name im Eintrag vorkommt. Sie verlinkt nie von sich aus. ⚠️ A-77 | Q-INT-01-109, A-77 | Freigegeben |
| FA-LOG-10 | Die App soll mir **vorschlagen**, aus einem Satz des Eintrags eine Aufgabe anzulegen, wenn er nach etwas zu Erledigendem klingt. Sie legt nie von sich aus etwas an; vor dem Anlegen kann ich Bezeichnung, Datum und Ziel ändern. Externe KI ist ausgeschlossen (RB-KI-01). ⚠️ A-77 | Q-INT-01-109, A-77 | Freigegeben |
| FA-LOG-11 | Die App muss Logbuch-Einträge mit ihren Beteiligten und Verknüpfungen **zwischen den Geräten abgleichen** wie die übrigen Daten (NFA-DAT-02). ⚠️ A-78 | Q-INT-01-100, A-78 | Freigegeben |

## 2. Nicht-funktionale Anforderungen

### 2.1 Benutzbarkeit und Geräte (BEN)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| NFA-BEN-01 | Die App muss auf dem **iPhone** (Hauptgerät neben dem Mac) nutzbar sein, und zwar für alle Funktionen, auch das Erfassen. ⚠️ A-04 | Q-INT-01-09, A-04 | Freigegeben |
| NFA-BEN-02 | Die App muss auf dem **Mac** (Hauptgerät neben dem iPhone) nutzbar sein: Alle Funktionen der ausgearbeiteten Use Cases sind dort ausführbar. | Q-INT-01-09 | Freigegeben |
| NFA-BEN-03 | Die App muss auf dem **iPad** nutzbar sein: Alle Funktionen der ausgearbeiteten Use Cases sind dort ausführbar. | Q-INT-01-09 | Freigegeben |
| NFA-BEN-04 | Ein Vorhaben (und ⚠️ A-30 auch ein Eckpunkt) muss sich in **einer einzigen Erfassungsmaske** anlegen lassen, ohne Schrittfolge mit «Weiter». Die wesentlichen Angaben stehen direkt in der Maske, optionale Angaben weiter unten (eingeklappt) oder lassen sich später ergänzen. Prüfbar: Anlegen mit Bezeichnung erfordert höchstens eine Eingabe und eine Bestätigung. ⚠️ A-28 | Q-INT-01-34, A-28, A-30 | Freigegeben |
| NFA-BEN-05 | Auf Geräten mit **genügend Platz** (iPad, Mac) muss die App den Platz **sinnvoll nutzen**: Die Vorhaben stehen **neben** dem gewählten Vorhaben, sodass man zwischen Vorhaben wechselt, ohne zurückzugehen. ⚠️ A-46 | Q-INT-01-74, A-46 | Freigegeben |
| NFA-BEN-06 | Die Bedienung muss **geräteoptimiert** sein: auf iPhone und iPad für **Touch**, auf dem Mac für **Maus, Trackpad und Tastatur**; auf dem iPad zusätzlich für **Maus und Tastatur**, wenn sie angeschlossen sind. ⚠️ A-47 | Q-INT-01-75, A-47 | Freigegeben |
| NFA-BEN-07 | Aufgaben müssen sich **schnell** bearbeiten lassen: häufige Änderungen (umbenennen, abhaken, Fälligkeit, Priorität) ohne Wechsel in eine andere Ansicht; alle Angaben an einem Ort. Gewählt ist die **Kombination** (F-26, Q-INT-01-77): häufige Änderungen direkt in der Zeile, alle Angaben im Inspektor. | Q-INT-01-73, Q-INT-01-74, Q-INT-01-77 | Freigegeben |

### 2.2 Datenschutz und Datenhaltung (DAT)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| NFA-DAT-01 | Die App darf Daten nur auf meinen Geräten, in meiner **iCloud** oder in meinem **OneDrive** speichern, nirgends sonst. | Q-INT-01-10 | Freigegeben |
| NFA-DAT-02 | Die App muss auf iPhone, iPad und Mac denselben Datenstand zeigen (**Abgleich**), sobald die Geräte abgeglichen haben. *Änderung: Quelle Q-INT-01-100 statt Annahme A-05, «muss» statt «soll».* | Q-INT-01-100 | Freigegeben |
| NFA-DAT-03 | Die App muss beim Wechsel auf eine neue Version alle bisherigen Daten **übernehmen**: ältere Datenstände werden automatisch auf das neue Format **migriert**, ohne Verlust. Prüfbar: Für jedes frühere Datenformat gibt es einen Test, der es fehlerfrei einliest. | Q-INT-01-48 | Freigegeben |
| NFA-DAT-04 | Die Verknüpfung zwischen einer Aufgabe und ihrer Erinnerung muss **sauber** sein: Beim Umwandeln entsteht zuerst das Neue und erst danach wird das Alte ersetzt; schlägt ein Schritt fehl, bleibt alles unverändert. Eine in Erinnerungen gelöschte Erinnerung entfernt die App nicht stillschweigend. | Q-INT-01-57, Q-INT-01-60 | Freigegeben |
| NFA-DAT-05 | Der Abgleich muss **ohne bezahltes Apple-Developer-Konto** funktionieren, also ohne iCloud-Berechtigung der App (kein CloudKit, kein eigener iCloud-Ordner der App). | Q-INT-01-99 | Freigegeben |
| NFA-DAT-06 | Der Abgleich muss **stabil** sein: Er darf keine Konfliktkopien erzeugen und keine Daten verlieren, auch wenn er unterbrochen wird, ein Gerät länger nicht abgleicht oder zwei Geräte gleichzeitig ändern. Prüfbar: Tests im Kern für gleichzeitige Änderungen, Unterbrechung und lange Pausen. | Q-INT-01-99 | Freigegeben |
| NFA-DAT-07 | Der Abgleich muss sich später **ohne Datenverlust** auf den Abgleich von Apple mit bezahltem Konto (CloudKit) **umstellen** lassen; die Regeln zum Zusammenführen bleiben dabei gleich. | Q-INT-01-99 | Freigegeben |

### 2.3 Mengengerüst (MEN)

| ID | Anforderung | Quelle | Status |
|---|---|---|---|
| NFA-MEN-01 | Die App muss mindestens **4–5 Vorhaben pro Jahr** bewältigen, die jeweils **sehr umfangreich** sein können. *Konkrete Grössen siehe F-05. Erst nach Klärung von F-05 freigabefähig, weil sonst nicht prüfbar.* | Q-INT-01-01 | Entwurf |

## 3. Randbedingungen

### 3.1 Technisch (TEC)

| ID | Randbedingung | Quelle | Status |
|---|---|---|---|
| RB-TEC-01 | Zielplattformen sind **iOS, iPadOS und macOS**. Windows wird nicht benötigt. | Q-INT-01-09 | Entwurf |
| RB-TEC-02 | Die Umgebung des Nutzers ist die **Apple-Welt mit iCloud**: Apple Mail, Kalender, Erinnerungen. | Q-INT-01-09 | Entwurf |
| RB-TEC-03 | Dokumente liegen in **iCloud Drive oder OneDrive**. | Q-INT-01-07, Q-INT-01-10 | Entwurf |

### 3.2 Künstliche Intelligenz (KI)

| ID | Randbedingung | Quelle | Status |
|---|---|---|---|
| RB-KI-01 | Die App muss **ohne KI** funktionieren. Erlaubt sind nur **Apple-eigene KI-Funktionen**; externe Dienste wie Claude oder ChatGPT sind ausgeschlossen. | Q-INT-01-11 | Freigegeben |

### 3.3 Organisatorisch (ORG)

| ID | Randbedingung | Quelle | Status |
|---|---|---|---|
| RB-ORG-01 | Es gibt **einen einzigen Nutzer**. Mehrbenutzerbetrieb und Teilen sind nicht vorgesehen. | Q-INT-01-12 | Entwurf |
| RB-ORG-02 | Die App wird **für den Eigengebrauch** auf iPhone, iPad und Mac installiert. | Q-INT-01-17 | Entwurf |
| RB-ORG-03 | Die App ist eine **Eigenentwicklung**. | Q-INT-01-14 | Entwurf |
| RB-ORG-04 | Die App wird (zumindest zu Beginn) **gratis** angeboten; **In-App-Käufe** sind später denkbar (F-23). | Q-INT-01-53 | Entwurf |

### 3.4 Entwicklungsprozess (PRO)

| ID | Randbedingung | Quelle | Status |
|---|---|---|---|
| RB-PRO-01 | Die Entwicklung ist **spec-driven**: Umgesetzt wird nur, was **freigegeben** ist. Alle Artefakte starten als Entwurf. | Q-INT-01-21, Q-INT-01-23 | Entwurf |
| RB-PRO-02 | Umgesetzt wird **je Use Case** in Etappen; nach Klärung arbeitet der Agent selbständig. Änderungen an freigegebenen Use Cases werden spec-driven in Code und Tests nachgeführt. | Q-INT-01-15, Q-INT-01-26 | Entwurf |
| RB-PRO-03 | Der Agent hat **keinen Zugriff auf den Mac** des Auftraggebers. Gebaut wird im Container und in der Cloud; bei Bedarf baut der Auftraggeber selbst und liefert die Protokolle. | Q-INT-01-16 | Entwurf |
| RB-PRO-04 | Das Projekt ist ein **Lehrbeispiel** für agentische, spec-driven Entwicklung. Die Spezifikation muss nachvollziehbar und mit Lernenden teilbar sein. | Q-INT-01-18, Q-INT-01-28 | Entwurf |
| RB-PRO-05 | Agentische **Rollen**: Requirements Engineer, Requirements Manager (Rückverfolgbarkeit), Modellierung mit **Mermaid**. | Q-INT-01-30 | Entwurf |
| RB-PRO-06 | Use Cases folgen der Notation von **Cockburn** (*Writing Effective Use Cases*). | Q-INT-01-24 | Entwurf |
| RB-PRO-07 | Die echte App wird bei jeder Änderung auf GitHub **automatisch gestartet und bedient** (UI-Tests), auf dem **Mac** und im **iPhone-Simulator**. | Q-INT-01-55 | Entwurf |
