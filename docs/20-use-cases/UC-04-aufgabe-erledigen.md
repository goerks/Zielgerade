---
status: Freigegeben
version: 1.0
---

# UC-04: Aufgabe erledigen

> **Status: Freigegeben 2026-12-20, v1.0** (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77) · Notation nach Cockburn (Fully Dressed) · Grundlage: A-01; vorgeschlagen für Inkrement 3, weil Bearbeiten ohne Abhaken unvollständig wäre (B-49)

| | |
|---|---|
| **Ziel im Kontext** | Ich hake eine erledigte Aufgabe ab und sehe, was im Vorhaben noch offen ist. |
| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem |
| **Ebene** | 🌊 Benutzerziel |
| **Primärakteur** | Nutzer |
| **Sekundärakteur** | Apple Erinnerungen (Stand «erledigt» verknüpfter Erinnerungen) |
| **Häufigkeit** | Oft |

## Stakeholder und Interessen

- **Nutzer im Alltag:** will mit einem Tipp oder Klick abhaken, auf jedem Gerät (NFA-BEN-06).
- **Nutzer beim Überblicken:** will sehen, was erledigt ist, ohne dass es die offenen Aufgaben verdeckt (A-44).

## Vorbedingungen

- Das Vorhaben hat mindestens eine Aufgabe.

## Minimalgarantie

- Schlägt das Speichern in Apple Erinnerungen fehl, bleibt der Stand der Aufgabe wie vorher (NFA-DAT-04).

## Erfolgsgarantie

- Die Aufgabe ist *erledigt*, im Vorhaben und bei einer Erinnerung auch in Apple Erinnerungen.

## Auslöser

Der Nutzer hat eine Aufgabe erledigt, z. B. «Offerten vergleichen».

## Hauptszenario

1. Der Nutzer hakt eine offene Aufgabe ab.
2. Das System kennzeichnet die Aufgabe als erledigt und zeigt sie durchgestrichen am Ende der Aufgabenliste an. ⚠️ **Annahme A-44.**

## Erweiterungen

- **1a. Der Nutzer hakt eine erledigte Aufgabe nochmals ab:**
  - 1a1. Das System macht sie wieder offen und zeigt sie wieder bei den offenen Aufgaben.
- **2a. Die Aufgabe ist eine Erinnerung:**
  - 2a1. Das System setzt «erledigt» in Apple Erinnerungen und erst danach im Vorhaben. Schlägt das fehl, meldet es das System, und die Aufgabe bleibt offen (NFA-DAT-04).
- **\*a. Eine verknüpfte Erinnerung wird in Apple Erinnerungen abgehakt:**
  - \*a1. Das System zeigt sie beim nächsten Lesen als erledigt an (UC-12 \*a).

## Technologie- und Datenvariationen

**Geräte** (NFA-BEN-06, ⚠️ A-47): Tippen bzw. Klicken auf das Kästchen; auf iPhone und iPad zusätzlich nach rechts wischen; Mac: Leertaste oder ⌘↩ bei gewählter Aufgabe. Die Kästchen unterscheiden die Arten wie bisher: eckig lokal, rund Erinnerung (FA-AUF-08).

## Rückverfolgbarkeit

| Art | IDs |
|---|---|
| Quellen | Q-INT-01-77, Q-INT-01-56, Q-INT-01-68 |
| Anforderungen | FA-AUF-03, FA-AUF-05, FA-AUF-08, NFA-BEN-06, NFA-DAT-04 |
| Datenmodell | DM-Aufgabe |
| Annahmen | A-01, A-44, A-47 |
