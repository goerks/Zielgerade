# ADR-0011: Verknüpfung von Kontakten mit dem Adressbuch

- **Status:** Entwurf · vorgeschlagen (fachlicher Kern mit UC-05 und A-49, A-53, A-59, A-61 vom Auftraggeber freigegeben, Q-INT-01-97; technische Einzelheiten sind ein Vorschlag des Agenten in der Rolle Architekt)
- **Datum:** 2026-12-21
- **Rolle:** Architekt (Agent)
- **Quellen:** Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, Q-INT-01-91, FA-KON-01 bis FA-KON-14, NFA-DAT-01, NFA-DAT-03, UC-05

## Kontext

Kontakte sind entweder **nur in Zielgerade** geführt oder mit dem **Adressbuch** (Apple Kontakte) verlinkt. Umwandeln geht nur Richtung Adressbuch. Anders als bei Erinnerungen (ADR-0008) gibt es keinen Rückweg, keine eigene Liste und keinen Rückverweis: Zielgerade verweist auf einen Eintrag, der dem Nutzer auch ohne Zielgerade gehört.

> ⚠️ Die Aussagen zu Apples Schnittstellen sind Wissensstand des Agenten und vor der Umsetzung an der Apple-Dokumentation und mit einem Spike zu prüfen.

## Entscheid (Vorschlag)

1. **Schnittstelle:** Apples **Contacts-Framework** (`CNContactStore`), auf iOS und iPadOS ab 17 und macOS ab 14.
2. **Berechtigung:** Zugriff auf Kontakte mit erklärendem Text (`NSContactsUsageDescription`), erst beim ersten Öffnen der Suche; auf dem Mac zusätzlich die Sandbox-Berechtigung für das Adressbuch. Ohne Zugriff bleiben Kontakte «nur in Zielgerade» voll nutzbar (A-53). Ab iOS 18 gibt es zusätzlich den **eingeschränkten Zugriff** auf ausgewählte Kontakte; die App arbeitet dann nur mit diesen.
3. **Gespeichert wird bei verlinkten Kontakten** nur die Kennung des Eintrags (`CNContact.identifier`), der **zuletzt gelesene Anzeigename** als Rückfall und die Rolle je Vorhaben (A-49, A-54). Weitere Adressbuchdaten (Telefon, E-Mail usw.) werden **nicht kopiert**, sondern bei Bedarf gelesen.
4. **Anlegen beim Übernehmen** und bei «Gleich ins Adressbuch» über `CNSaveRequest` im Standardkonto des Geräts (F-37). **Zwei Phasen** wie in ADR-0008: zuerst im Adressbuch speichern, erst bei Erfolg die Kennung in Zielgerade übernehmen und die lokalen Angaben verwerfen. Die App ändert und löscht keine bestehenden Einträge und schreibt keine Notizen (dafür verlangt Apple eine besondere Berechtigung).
5. **Lesen:** beim Anzeigen eines Vorhabens, beim Wechsel in den Vordergrund und wenn der Adressbuchspeicher eine Änderung meldet (`CNContactStoreDidChange`). Wird die Kennung bei bestehendem Zugriff nicht gefunden, zeigt die App «nicht mehr im Adressbuch» (A-54); sie verlinkt nicht stillschweigend neu. Fehlt nur der Zugriff, zeigt sie den gespeicherten Namen ohne diesen Hinweis.
6. **Im Adressbuch öffnen** (FA-KON-11): auf iPhone und iPad mit der Systemansicht für Kontakte (`CNContactViewController`) innerhalb der App; auf dem Mac in der App Kontakte, voraussichtlich über einen nicht offiziell dokumentierten Link. Ein Spike klärt beides.
7. **Daten:** nächste Formatversion von `zielgerade.json` (ADR-0007) mit Kontakten und Beteiligungen; ältere Stände werden automatisch übernommen (NFA-DAT-03).
8. **Testbarkeit:** Der Kern spricht das Adressbuch nur über eine eigene Schnittstelle an (`Adressbuch`); Tests im Container und die UI-Tests in der CI verwenden eine Nachbildung mit erfundenen Kontakten (`AdressbuchFake`, Startargument `-uitest`).
9. **Umsetzung (Nachtrag, Entwurf):** *Standardkonto (FA-KON-17):* Das Contacts-Framework sagt nicht, ob ein Konto iCloud ist. Heuristik in `ContactsAdressbuch`: Das Standardkonto gilt als iCloud, wenn es ein CardDAV-Konto mit leerem Namen, mit «iCloud» im Namen oder dem Namen «Card» ist, und auch, wenn es sich nicht lesen lässt; lokale, Exchange- und andere CardDAV-Konten (z. B. «Google») gelten als «nicht iCloud». So erscheint mit iCloud kein falscher Hinweis (Q-INT-01-96). *Eingeschränkter Zugriff (iOS 18):* Wird eine Kennung nicht gefunden, zeigt die App «nicht mehr im Adressbuch» nur bei vollem Zugriff; bei eingeschränktem Zugriff kann der Eintrag bloss nicht freigegeben sein. *Öffnen (Punkt 6):* auf iPhone und iPad `CNContactViewController`, auf dem Mac `addressbook://<Kennung>` über `NSWorkspace`; ohne Spike. *Kontaktkarte lokaler Kontakte:* eigene Ansicht (Ausweg nach A-59, siehe Inkrement 4).

## Datenschutz

- Die Daten bleiben auf dem Gerät bzw. dort, wo das Adressbuch des Nutzers sie führt (iCloud); die App nutzt **keine Drittanbieter** und sendet nichts (NFA-DAT-01, ADR-0003).
- Ist das Standardkonto des Adressbuchs nicht iCloud, landet ein übernommener Kontakt in diesem Konto. Die App sagt das vorher (FA-KON-17, A-61, Q-INT-01-96); mit iCloud erscheint kein Hinweis.
- **Kontaktkarte** (FA-KON-15, Q-INT-01-92): möglichst die Kontaktansicht des Systems (`CNContactViewController`, ContactsUI). Ob sie für lokale, nicht im Adressbuch gespeicherte Kontakte das Bearbeiten so erlaubt, dass Zielgerade die Änderungen übernimmt, prüft der Spike; sonst eine eigene, gleich aufgebaute Karte (A-59).
- Von verlinkten Kontakten wird nur das Nötigste gespeichert (Punkt 3).

## Betrachtete Alternativen

| Alternative | Bewertung |
|---|---|
| Alle Angaben verlinkter Kontakte kopieren und abgleichen | Doppelführung und Konflikte; mehr Personendaten in der App. |
| Nur die Kennung speichern, ohne Anzeigenamen | Ohne Zugriff oder nach dem Löschen bliebe eine namenlose Zeile. |
| Systemauswahl `CNContactPickerViewController` statt eigener Suche | Braucht keine Berechtigung, mischt aber nicht mit den Kontakten aus Zielgerade (Q-INT-01-91) und steht so nur auf iPhone und iPad zur Verfügung. |
| Jeden Kontakt ins Adressbuch schreiben | Widerspricht Q-INT-01-06 (manche Kontakte sollen nicht ins Adressbuch). |

## Konsequenzen

- Die App braucht eine weitere Berechtigung.
- `CNContact.identifier` ist auf einem Gerät stabil, aber **nicht** sicher geräteübergreifend gleich und kann sich beim Zusammenführen von Einträgen ändern. Für den Abgleich zwischen Geräten (BL-03) ist ein Wiederfinden zu entwerfen; bis dahin erscheint im Zweifel «nicht mehr im Adressbuch». Risiko.
- Telefon und E-Mail lokaler Kontakte liegen in der Datei der App (ADR-0007), bis der Kontakt übernommen wird.
