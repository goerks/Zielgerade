# ADR-0003: Keine externe KI im Produkt

- **Status:** Entwurf · Entscheid im Gespräch getroffen (siehe Quellen), Dokument noch nicht freigegeben
- **Datum:** 2026-12-18
- **Rolle:** Auftraggeber
- **Quellen:** Q-INT-01-10, Q-INT-01-11

## Kontext

Die Projektdaten sind persönlich und sollen das Gerät, die private iCloud oder höchstens OneDrive nicht verlassen.

## Entscheid

Die App bindet **keine externen KI-Dienste** an, weder Claude noch ChatGPT noch andere. Sie funktioniert vollständig ohne KI. Optional sind **Apple-KI-Funktionen, die auf dem Gerät laufen** (z. B. das Foundation-Models-Framework).

## Abgrenzung

Die **Entwicklung** des Produkts geschieht bewusst KI-gestützt und agentisch (Vorzeigebeispiel Lehrbeispiel, Q-INT-01-18). Die Agenten arbeiten mit Spezifikationen, Code und Testdaten, **nie mit echten Projektdaten**.

## Konsequenzen

- Hilfe beim Formulieren der Ziele erfolgt, vorbehaltlich F-01, regelbasiert (Leitfragen, Vorlagen). Apple-KI ist eine optionale Ergänzung.
- Apple-KI auf dem Gerät setzt neuere Hardware voraus und sollte deshalb abschaltbar sein (Vorschlag; wird mit F-01 als Anforderung geklärt).
