---
status: Entwurf
version: 0.6
---

# Glossar (ergänzend zum Datenmodell)

> **Status: Entwurf** · Version 0.6 (gegenüber v0.5: Logbuch, Logbuch-Eintrag, beteiligt, Vorschlag) · Version 0.5 (gegenüber v0.4: lokaler und verlinkter Kontakt, Übernehmen) · Version 0.4 (gegenüber v0.3: Entfernen, Inspektor, Seitenleiste, Verknüpfung lösen) · Version 0.3 (gegenüber v0.2: Erinnerung, lokale Aufgabe, Liste des Vorhabens, Umwandeln, Verlinken) · Version 0.2: Fortschritt, Kritikalität, Zustand · Die Entitäten und Attribute sind im [Datenmodell](datenmodell.md) erklärt. Hier stehen nur die **übrigen** Begriffe.

## Fachbegriffe

| Begriff | Bedeutung |
|---|---|
| **Abgleich** | Alle Geräte (iPhone, iPad, Mac) zeigen denselben Datenstand. ⚠️ A-05 |
| **Entfernen** (einer Aufgabe) | Die Aufgabe verschwindet aus dem Vorhaben. Bei einer Erinnerung entweder durch **Verknüpfung lösen** oder zusätzlich durch Löschen in Apple Erinnerungen (UC-14). |
| **Inspektor** | Bereich mit allen Angaben der gewählten Aufgabe; auf iPad und Mac rechts neben der Liste, auf dem iPhone als Blatt (⚠️ A-46, F-26). |
| **Seitenleiste** | Spalte links mit allen Vorhaben auf iPad und Mac, zum Wechseln zwischen Vorhaben ohne zurückzugehen (⚠️ A-46). |
| **Verknüpfung lösen** | Eine Erinnerung gehört nicht mehr zum Vorhaben, bleibt aber in Apple Erinnerungen bestehen (⚠️ A-41). |
| **Logbuch** | Bereich eines Vorhabens mit den **Logbuch-Einträgen**, neueste zuerst (FA-LOG-06, ⚠️ A-75). |
| **Logbuch-Eintrag** | Festgehaltenes Ereignis in einem Vorhaben, z. B. ein Telefonat: Titel, Beschreibung, Art, Zeitpunkt, Beteiligte, Verknüpfungen (UC-17). |
| **Beteiligt** (an einem Eintrag) | Ein Kontakt, der an einem Logbuch-Eintrag verlinkt ist (FA-LOG-03). |
| **Vorschlag** (im Logbuch) | Angebot der App, einen im Text erkannten Kontakt zu verlinken oder eine Aufgabe anzulegen; gilt erst, wenn der Nutzer es annimmt (FA-LOG-09, FA-LOG-10, ⚠️ A-77). |
| **Adressbuch** | Die Apple-App *Kontakte* des Nutzers (iCloud). |
| **Lokaler Kontakt** | Ein Kontakt, der nur in Zielgerade geführt wird (FA-KON-03). |
| **Verlinkter Kontakt** | Ein Kontakt, der im Adressbuch liegt; Zielgerade verweist darauf (FA-KON-02, ⚠️ A-49). |
| **Übernehmen** (ins Adressbuch) | Einen lokalen Kontakt zum verlinkten machen; nur in diese Richtung (FA-KON-04). |
| **Apple Kalender** | Die Kalender-App des Nutzers (iCloud). |
| **Apple Erinnerungen** | Die Aufgabenliste von Apple («Erinnerungen»). |
| **Erinnerung** | Eine Aufgabe in Apple Erinnerungen. Als Art einer Aufgabe: Sie liegt in Erinnerungen und wird von dort gelesen (Gegenstück: **lokale Aufgabe**). |
| **Lokale Aufgabe** | Eine Aufgabe, die nur im Vorhaben liegt, ein Eintrag zum Abhaken (Q-INT-01-56). |
| **Liste des Vorhabens** | Die eigene Liste eines Vorhabens in Apple Erinnerungen (FA-INT-04). |
| **Umwandeln** | Eine lokale Aufgabe zur Erinnerung machen oder umgekehrt, ohne Angaben zu verlieren (FA-AUF-09, FA-AUF-10). |
| **Verlinken** | Eine bestehende Erinnerung mit einem Vorhaben verknüpfen, ohne sie zu verschieben (FA-AUF-11, ⚠️ A-34). |
| **Eckpunkt** | Oberbegriff für die wichtigsten Punkte eines Vorhabens: **Aufgabe**, **Frist** und **Termin** (Q-INT-01-04: «die wichtigsten Eckpunkte wie … Termine oder Deadlines aber auch Aufgaben»). |
| **Deadline** | Umgangssprachlich für **Frist**. |
| **Projekt** | Umgangssprachlich für **Vorhaben**. In der Spezifikation wird nur «Vorhaben» verwendet. |
| **Nutzer** | Die einzige Person, die die App verwendet; zugleich Auftraggeber (RB-ORG-01). |
| **Fortschritt** | Wie weit ein Vorhaben ist, abgeleitet aus seinen Daten, nicht erfasst. ⚠️ A-27, F-16 |
| **Kritikalität** | Wie dringend oder wichtig ein Vorhaben im Vergleich zu den anderen ist; dient der Sortierung. ⚠️ A-25, A-26 |
| **Zustand** | Kurzbewertung eines Vorhabens in der Übersicht (*überfällig*, *bald fällig*, *im Plan*, *Ziel noch offen*), abgeleitet, nicht erfasst. ⚠️ A-27 |
| **Ziel noch offen** | Kennzeichnung eines Vorhabens, dessen Ziel noch nicht beschrieben ist. ⚠️ A-08 |

## Begriffe der Spezifikation und des Vorgehens

| Begriff | Bedeutung |
|---|---|
| **Akteur** | Wer mit der App interagiert. Primärakteur = wer ein Ziel verfolgt (hier immer der Nutzer). |
| **Annahme** | Inhalt, der nicht durch eine Quelle belegt ist. Wird markiert (`A-nn`) und bestätigt oder verworfen. |
| **Auftraggeber** | Wer Anforderungen stellt und freigibt. |
| **Baseline** | Freigegebener, mit einem Git-Tag gesicherter Stand der Spezifikation. |
| **Entwurf** | Status eines Artefakts, das noch nicht freigegeben ist und nicht umgesetzt werden darf. |
| **Erweiterung** | Abweichung vom Hauptszenario eines Use Case (Spezial- oder Fehlerfall), z. B. `UC-01.5a`. |
| **Freigabe** | Ausdrückliche Zustimmung des Auftraggebers; erst dann wird umgesetzt. |
| **Hauptszenario** | Der übliche, erfolgreiche Ablauf eines Use Case. |
| **Prototyp** | Wegwerf-Umsetzung, um Bedienung oder Problem zu erleben (UI-Prototyp, explorativer Prototyp). |
| **Rückverfolgbarkeit** | Nachweis, woher eine Anforderung stammt und wo sie umgesetzt und geprüft wird (Traceability). |
| **Spike** | Kurzer technischer Versuch zur Klärung einer Machbarkeitsfrage (Wegwerf-Code). |
| **Use Case** | Beschreibung, wie ein Akteur mit der App ein Ziel erreicht (nach Cockburn). |
