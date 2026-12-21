---
status: Freigegeben
version: 1.0
---

# UC-14: Aufgabe entfernen

> **Status: Freigegeben 2026-12-20, v1.0** (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77) · Notation nach Cockburn (Fully Dressed) · Grundlage: B-48 (Q-INT-01-70)

| | |
|---|---|
| **Ziel im Kontext** | Ich räume eine Aufgabe weg, die nicht mehr nötig ist. Eine lokale Aufgabe verschwindet ohne Umstände. Bei einer Erinnerung entscheide ich, ob sie nur aus dem Vorhaben verschwindet oder auch aus Apple Erinnerungen (Q-INT-01-70). |
| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Sekundärakteur** | Apple Erinnerungen (löscht die Erinnerung bzw. behält sie ohne Rückverweis) |
| **Häufigkeit** | Gelegentlich |

## Stakeholder und Interessen

- **Nutzer beim Aufräumen:** will eine überflüssige lokale Aufgabe mit einer Geste wegwischen, ohne Rückfrage (Q-INT-01-70).
- **Nutzer als Dateneigentümer:** will nicht aus Versehen eine Erinnerung verlieren, die er auch ausserhalb des Vorhabens braucht; deshalb die Wahl zwischen «nur Verknüpfung» und «auch Erinnerung» (Q-INT-01-70, NFA-DAT-04).

## Vorbedingungen

- Das Vorhaben hat mindestens eine Aufgabe (UC-02, UC-12).

## Minimalgarantie

- Schlägt ein Schritt fehl, bleibt die Aufgabe im Vorhaben und in Apple Erinnerungen wie vorher (NFA-DAT-04).
- Andere Aufgaben und Erinnerungen bleiben unverändert.

## Erfolgsgarantie

- Die Aufgabe erscheint nicht mehr im Vorhaben.
- Bei einer Erinnerung gilt die Wahl des Nutzers: Sie ist in Apple Erinnerungen gelöscht, oder sie besteht dort weiter, ohne Verknüpfung zum Vorhaben.

## Auslöser

Eine Aufgabe hat sich erübrigt, z. B. «Gerüst bestellen», weil der Installateur das Gerüst selbst stellt.

## Hauptszenario: lokale Aufgabe entfernen

1. Der Nutzer wählt bei einer lokalen Aufgabe, sie zu entfernen.
2. Das System entfernt die Aufgabe **ohne Rückfrage** (FA-AUF-13) und bietet kurz an, das Entfernen **rückgängig** zu machen. ⚠️ **Annahme A-42.**

## Erweiterungen

- **1a. Die Aufgabe ist eine Erinnerung** (FA-AUF-14):
  - 1a1. Das System fragt, ob es **nur die Verknüpfung** entfernen oder **auch die Erinnerung** in Apple Erinnerungen löschen soll, oder ob der Nutzer **abbricht**.
  - 1a2. Der Nutzer wählt «nur die Verknüpfung»: Das System entfernt die Aufgabe aus dem Vorhaben und den Rückverweis aus der Erinnerung; die Erinnerung bleibt in ihrer Liste. Das System holt sie nicht wieder ins Vorhaben, auch wenn sie in der Liste des Vorhabens liegt (UC-12 \*c). ⚠️ **Annahme A-41.** Das Szenario endet.
  - 1a3. Der Nutzer wählt «auch die Erinnerung»: Das System löscht die Erinnerung in Apple Erinnerungen und entfernt danach die Aufgabe aus dem Vorhaben. Das Szenario endet.
  - 1a4. Der Nutzer bricht ab: Alles bleibt unverändert.
- **1b. Die Erinnerung ist in Apple Erinnerungen nicht mehr vorhanden** (UC-12 \*b):
  - 1b1. Das System entfernt die Aufgabe ohne Rückfrage, wie eine lokale Aufgabe.
- **1a3a. Das Löschen in Apple Erinnerungen schlägt fehl:**
  - 1a3a1. Das System meldet es; die Aufgabe bleibt im Vorhaben (NFA-DAT-04).
- **2a. Der Nutzer macht das Entfernen rückgängig:**
  - 2a1. Das System stellt die Aufgabe mit allen Angaben am selben Platz wieder her.

## Technologie- und Datenvariationen

**Geräte** (NFA-BEN-06, ⚠️ A-47): iPhone und iPad mit Touch: nach links wischen oder lange drücken und «Entfernen» wählen. Mac: Rechtsklick und «Entfernen» oder die Taste ⌫ bei gewählter Aufgabe; ⌘Z macht rückgängig. Die Rückfrage 1a1 erscheint auf dem iPhone von unten, auf iPad und Mac als Dialog. «Auch die Erinnerung löschen» ist als zerstörende Aktion rot gekennzeichnet.

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-77, Q-INT-01-68, Q-INT-01-70 |
| Anforderungen | FA-AUF-13, FA-AUF-14, FA-AUF-05, NFA-BEN-06, NFA-DAT-04 |
| Datenmodell | DM-Aufgabe, DM-Vorhaben |
| Annahmen | A-41, A-42, A-47 |
