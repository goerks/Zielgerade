---
status: Freigegeben
version: 1.1
---

# UC-05: Kontakt einem Vorhaben zuordnen

> **Status: Freigegeben 2026-12-24, v1.1** (B-98 / Q-INT-01-110; gegenüber v1.0: Erweiterung \*i, Löschen eines noch verwendeten Kontakts nur mit ausdrücklicher Bestätigung; Q-INT-01-108, FA-KON-16, A-79; alles andere unverändert) · v1.0 freigegeben 2026-12-22 (Freigabe durch den Auftraggeber, B-81 / Q-INT-01-97; v0.2 mit Antworten B-80) · Notation nach Cockburn (Fully Dressed) · Grundlage: gewählte Variante B mit dem Schalter «Gleich ins Adressbuch» (Q-INT-01-91) sowie Q-INT-01-06, Q-INT-01-80 und Q-INT-01-90

| | |
|---|---|
| **Ziel im Kontext** | Ich halte bei jedem Vorhaben fest, **mit wem** ich darin zu tun habe, z. B. eine Architektin oder ein Anbieter. Manche Kontakte stehen schon im Adressbuch, andere sollen **nur in Zielgerade** bleiben; einige davon nehme ich später ins Adressbuch auf (Q-INT-01-06, Q-INT-01-90). |
| **Systemgrenze** | System Zielgerade (Black Box); das Adressbuch (Apple Kontakte) ist ein Nachbarsystem |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Sekundärakteur** | Adressbuch (liefert und speichert die globalen Kontakte) |
| **Häufigkeit** | Gelegentlich, vor allem zu Beginn eines Vorhabens und wenn neue Beteiligte dazukommen |

## Stakeholder und Interessen

- **Nutzer beim Planen:** will Beteiligte rasch erfassen, ohne vorher zu überlegen, ob es den Kontakt schon gibt (eine Suche für alles, Q-INT-01-91).
- **Nutzer als Halter des Adressbuchs:** will sein Adressbuch nicht mit Anbietern füllen, die er nur für ein Vorhaben braucht (Q-INT-01-06).
- **Nutzer als Dateneigentümer:** will, dass nichts stillschweigend verschwindet und die Daten auf den eigenen Geräten bzw. in der iCloud bleiben (NFA-DAT-01).
- **Kontaktierte Personen und Firmen:** ihre Angaben werden nur so weit gespeichert, wie nötig (⚠️ **Annahme A-49**).

## Vorbedingungen

- Das Vorhaben ist erfasst (UC-01) und geöffnet.

## Minimalgarantie

- Schlägt ein Schritt fehl oder bricht der Nutzer ab, bleibt alles wie vorher.
- Das System ändert und löscht **keine** bestehenden Einträge im Adressbuch. Es legt dort nur auf ausdrücklichen Wunsch des Nutzers einen neuen an.
- Jeder Kontakt kommt in einem Vorhaben höchstens einmal vor (⚠️ **Annahme A-56**).

## Erfolgsgarantie

- Der Kontakt ist dem Vorhaben zugeordnet und steht dort unter «Kontakte» mit Name, Rolle im Vorhaben (falls erfasst) und Herkunft (verlinkt mit dem Adressbuch oder nur in Zielgerade) (FA-KON-09, ⚠️ **Annahme A-50**).

## Auslöser

Der Nutzer will festhalten, wer an einem Vorhaben beteiligt ist, z. B. «Lea Muster, Architektin» bei «Renovation Gemeinschaftsraum».

## Hauptszenario: Kontakt aus dem Adressbuch verlinken

1. Der Nutzer will dem Vorhaben einen Kontakt hinzufügen.
2. Das System zeigt **eine Suche** über zwei Gruppen: «In Zielgerade (andere Vorhaben)» und «Adressbuch». Kontakte, die dem Vorhaben schon zugeordnet sind, erscheinen nicht (FA-KON-05).
3. Der Nutzer gibt ein Stichwort ein.
4. Das System zeigt in beiden Gruppen nur die passenden Kontakte und bietet an, die Eingabe als neuen Kontakt anzulegen. ⚠️ **Annahme A-56:** Verhalten der Suche.
5. Der Nutzer wählt einen Kontakt der Gruppe «Adressbuch».
6. Das System **verlinkt** den Kontakt und ordnet ihn dem Vorhaben zu; die Rolle ist noch leer (FA-KON-02, ⚠️ **Annahme A-57**). Vom Adressbuch merkt es sich nur die Kennung und den Anzeigenamen (⚠️ **Annahmen A-49, A-54**).
7. Das System zeigt den Kontakt unter «Kontakte» des Vorhabens, als verlinkt gekennzeichnet.

## Erweiterungen

- **2a. Das System darf noch nicht auf das Adressbuch zugreifen** (FA-KON-12, ⚠️ **Annahme A-53**):
  - 2a1. Das System erklärt, wofür es den Zugriff braucht, und bittet darum.
  - 2a2. Erlaubt der Nutzer den Zugriff nicht, zeigt die Gruppe «Adressbuch» einen Hinweis, wo er sich später erlauben lässt. Die Gruppe «In Zielgerade» und das Neu-Anlegen gehen weiter; die Wahl «Gleich ins Adressbuch» ist gesperrt, mit Erklärung. Weiter bei 3.
  - 2a3. Erlaubt der Nutzer nur den Zugriff auf ausgewählte Kontakte, sucht das System nur in diesen und sagt das in der Gruppe «Adressbuch».
- **3a. Der Nutzer gibt kein Stichwort ein:**
  - 3a1. Das System zeigt alle noch nicht zugeordneten Kontakte beider Gruppen. ⚠️ A-56. Weiter bei 5.
- **5a. Der Nutzer wählt einen Kontakt der Gruppe «In Zielgerade»** (FA-KON-06, Q-INT-01-91):
  - 5a1. Das System ordnet **denselben** Kontakt auch diesem Vorhaben zu, mit eigener, noch leerer Rolle (⚠️ A-57). Weiter bei 7, mit seiner Herkunft.
- **5b. Der Nutzer legt einen neuen Kontakt an** (FA-KON-03):
  - 5b1. Das System fragt **Vorname oder Spitzname** oder **Firma** (eines davon Pflicht, Q-INT-01-80, Q-INT-01-93, ⚠️ A-58), Nachname, Firma, Rolle in diesem Vorhaben, Telefon und E-Mail ab und bietet die Wahl **«Gleich ins Adressbuch»** an, Anfangswert *aus* (FA-KON-08, ⚠️ A-50). Die Eingabe aus der Suche ist vorausgefüllt.
  - 5b2. Der Nutzer erfasst die Angaben und sichert.
  - 5b3. Das System legt den Kontakt **nur in Zielgerade** an und ordnet ihn dem Vorhaben zu. Weiter bei 7, als «nur in Zielgerade» gekennzeichnet.
- **5b2a. Weder Vorname/Spitzname noch Firma ist erfasst:**
  - 5b2a1. Das System zeigt das beim Feld und speichert nicht. Weiter bei 5b2.
- **5b2d. Nur die Firma ist erfasst** (Q-INT-01-93):
  - 5b2d1. Das System weist darauf hin, dass eine Kontaktperson hilfreich wäre, und speichert auf Wunsch trotzdem.
- **5b2b. Es gibt schon einen Kontakt mit diesem Namen** (in Zielgerade oder im Adressbuch) (FA-KON-14, ⚠️ **Annahme A-55**):
  - 5b2b1. Das System weist darauf hin und bietet an, den bestehenden zu verwenden.
  - 5b2b2. Der Nutzer verwendet den bestehenden (weiter bei 5a bzw. 6) oder legt trotzdem einen neuen an (weiter bei 5b3 bzw. 5b2c).
  - 5b2b3. Ist der bestehende schon diesem Vorhaben zugeordnet, sagt das System das; ein Verwenden entfällt.
- **5b2c. Die Wahl «Gleich ins Adressbuch» ist eingeschaltet** (FA-KON-08):
  - 5b2c1. Das System legt den Kontakt im Adressbuch an, verlinkt ihn und ordnet ihn dem Vorhaben zu, ohne zusätzliche Rückfrage (⚠️ **Annahme A-51**). Weiter bei 7, als verlinkt gekennzeichnet.
  - 5b2c2. Schlägt das Anlegen im Adressbuch fehl, meldet das System es; die Eingaben bleiben erhalten, nichts wird gespeichert. Weiter bei 5b2.
- **\*a. Der Nutzer übernimmt einen Kontakt, der nur in Zielgerade ist, ins Adressbuch** (FA-KON-04, Q-INT-01-90):
  - \*a1. Das System weist darauf hin, dass sich der Schritt **nicht rückgängig** machen lässt, und fragt nach (⚠️ A-51).
  - \*a2. Der Nutzer bestätigt. *(Lehnt er ab, bleibt alles unverändert.)*
  - \*a3. Das System legt den Kontakt mit seinen Angaben im Adressbuch an und verlinkt ihn erst danach. Er ist damit in **allen** Vorhaben, in denen er vorkommt, verlinkt; die Rollen bleiben.
  - \*a4. Schlägt das Anlegen fehl, meldet das System es; der Kontakt bleibt wie vorher.
  - \*a5. Ohne Zugriff auf das Adressbuch ist das Übernehmen gesperrt, mit Erklärung (⚠️ A-53).
  - \*a6. Ist das Standardkonto des Adressbuchs nicht iCloud, nennt das System in der Rückfrage das Konto und dass der Kontakt dann nicht über iCloud abgeglichen wird (FA-KON-17, ⚠️ A-61). Dasselbe gilt bei 5b2c.
- **\*b. Der Nutzer will einen verlinkten Kontakt im Adressbuch öffnen** (FA-KON-11, ⚠️ A-50):
  - \*b1. Das System zeigt den Kontakt mit den Angaben aus dem Adressbuch; geändert wird er dort (⚠️ A-49, F-28).
- **\*c. Der Nutzer ändert die Rolle eines Kontakts** (FA-KON-07, ⚠️ A-15):
  - \*c1. Der Nutzer gibt eine neue Rolle ein oder leert sie.
  - \*c2. Das System speichert die Rolle **für dieses Vorhaben**; in anderen Vorhaben bleibt sie unverändert.
- **\*d. Der Nutzer entfernt einen Kontakt aus dem Vorhaben** (FA-KON-10):
  - \*d1. Das System löst die Zuordnung zu diesem Vorhaben, ohne Rückfrage (⚠️ **Annahme A-52**). Der Kontakt selbst bleibt: in Zielgerade, in anderen Vorhaben und gegebenenfalls im Adressbuch.
- **\*e. Ein verlinkter Kontakt wurde im Adressbuch gelöscht** (FA-KON-13, ⚠️ **Annahme A-54**):
  - \*e1. Das System entfernt die Zeile nicht, sondern zeigt den zuletzt gelesenen Namen mit dem Hinweis «nicht mehr im Adressbuch».
  - \*e2. Der Nutzer kann die Rolle ändern oder den Kontakt aus dem Vorhaben entfernen. Zurück zu «nur in Zielgerade» geht nicht (Q-INT-01-90).
- **\*f. Ein verlinkter Kontakt wurde im Adressbuch geändert:**
  - \*f1. Das System zeigt beim nächsten Lesen den Stand des Adressbuchs (⚠️ A-49).
- **\*h. Der Nutzer tippt einen Kontakt an** (FA-KON-15, Q-INT-01-92):
  - \*h1. Das System zeigt die **Kontaktkarte** mit allen Angaben, möglichst als Kontaktansicht des Systems (⚠️ A-59).
  - \*h2. Bei einem lokalen Kontakt kann der Nutzer über eine Schaltfläche Angaben ergänzen oder ändern; das System speichert sie in Zielgerade, für alle Vorhaben gleich (⚠️ A-57).
  - \*h3. Bei einem verlinkten Kontakt zeigt die Karte die Angaben aus dem Adressbuch; geändert wird dort (⚠️ A-49).
- **\*i. Der Nutzer löscht einen lokalen Kontakt** (FA-KON-16, Q-INT-01-95, Q-INT-01-108):
  - \*i1. Der Nutzer wählt im Menü «Kontakt löschen».
  - \*i2. Das System fragt nach (⚠️ A-60).
  - \*i3. Der Nutzer bestätigt. Das System löscht den Kontakt. *(Lehnt er ab, bleibt alles unverändert.)*
- **\*i2a. Der Kontakt ist noch anderswo verwendet** (einem anderen Vorhaben zugeordnet oder an einem Logbuch-Eintrag beteiligt, ⚠️ **Annahme A-79**):
  - \*i2a1. Das System nennt die Vorhaben und Logbuch-Einträge, in denen er vorkommt, und bietet an, ihn **nur aus diesem Vorhaben zu entfernen** (\*d).
  - \*i2a2. Löschen ist erst möglich, nachdem der Nutzer **ausdrücklich** bestätigt hat, dass der Kontakt trotzdem überall gelöscht werden soll.
  - \*i2a3. Das System löscht den Kontakt und entfernt ihn aus allen Vorhaben. In den Logbuch-Einträgen bleibt sein Name als Text stehen (UC-17 \*f).
- **\*j. Der Nutzer will einen verlinkten Kontakt löschen:**
  - \*j1. Das Menü bietet kein Löschen an, sondern den Hinweis, den Kontakt im Adressbuch zu löschen (Q-INT-01-95, ⚠️ A-60). Danach gilt \*e.
- **\*g. Der Nutzer bricht die Suche oder die Erfassung ab:**
  - \*g1. Das System führt ohne Rückfrage zum Vorhaben zurück; nichts wird gespeichert (Q-INT-01-66).

## Technologie- und Datenvariationen

| Angabe | Nur in Zielgerade | Verlinkt mit dem Adressbuch |
|---|---|---|
| Vorname oder Spitzname (Pflicht bei neuen Kontakten), Nachname, Firma | in Zielgerade gespeichert | aus dem Adressbuch gelesen |
| Telefon, E-Mail (je eine, ⚠️ A-50) | in Zielgerade gespeichert | aus dem Adressbuch gelesen |
| Verweis | – | Kennung des Eintrags, ADR-0011 |
| Anzeigename als Rückfall | – | zuletzt gelesener Name (⚠️ A-54) |
| Rolle | je Vorhaben, freiwillig | je Vorhaben, freiwillig |

**Darstellung** (⚠️ A-50): je Kontakt eine Zeile mit Name, Rolle und Herkunft; ein **Buch-Zeichen** heisst «verlinkt mit dem Adressbuch», ohne Zeichen lebt der Kontakt nur in Zielgerade. Die Aktionen je Zeile sind «Ins Adressbuch übernehmen» (nur bei nicht verlinkten), «Im Adressbuch öffnen» (nur bei verlinkten), «Rolle ändern» und «Aus Vorhaben entfernen».

**Geräte:** iPhone, iPad und Mac (NFA-BEN-01, NFA-BEN-02, NFA-BEN-03). Wie «Im Adressbuch öffnen» je Gerät aussieht, klärt ADR-0011.

**Beispiele** (erfunden): «Lea Muster» (Architektin, verlinkt), «Schreinerei Holzwerk» (Anbieter, nur in Zielgerade; nur Firma erfasst, Q-INT-01-93).

## Umfang Inkrement 4 (Vorschlag)

Umgesetzt werden nach Freigabe das Hauptszenario und alle oben beschriebenen Erweiterungen.

**Später:** Kontakte mit Aufgaben und Terminen verknüpfen (FA-AUF-04, FA-TER-04, Q-INT-01-94), Übersicht aller Personen (BL-10).

## Offene Punkte

- F-28: Was bedeutet «nur schreibend mit Link»? Bis zur Antwort gilt A-49.
- F-33 bis F-37 sind beantwortet (Q-INT-01-92 bis Q-INT-01-96). Offen bleibt F-28; bis zur Antwort gilt A-49.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-110, Q-INT-01-108, Q-INT-01-97, Q-INT-01-06, Q-INT-01-66, Q-INT-01-80, Q-INT-01-90, Q-INT-01-91, Q-INT-01-92, Q-INT-01-93, Q-INT-01-94, Q-INT-01-95, Q-INT-01-96 |
| Anforderungen | FA-KON-01, FA-KON-02, FA-KON-03, FA-KON-04, FA-KON-05, FA-KON-06, FA-KON-07, FA-KON-08, FA-KON-09, FA-KON-10, FA-KON-11, FA-KON-12, FA-KON-13, FA-KON-14, FA-KON-15, FA-KON-16, FA-KON-17, FA-AUF-04, FA-TER-04, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-DAT-01 |
| Datenmodell | DM-Vorhaben, DM-Kontakt, DM-Beteiligung, DM-Logbucheintrag |
| Annahmen | A-15, A-49, A-50, A-51, A-52, A-53, A-54, A-55, A-56, A-57, A-58, A-59, A-60, A-61, A-79 |
| Architektur | ADR-0011 |
