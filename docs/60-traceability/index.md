---
status: Entwurf
---

# Rückverfolgbarkeit

> **Erzeugt** von `tools/trace.py`. Nicht von Hand bearbeiten. Prüft Kennungen und Verweise der gesamten Spezifikation.

Verwandt: [CRUD-Matrix Use Cases × Datenobjekte](../30-datenmodell/crud-matrix.md) (von Hand geführt, von `tools/trace.py` geprüft).

## Stand

| Artefakt | Anzahl | Status |
|---|---|---|
| Quellen (Interview) | 110 | – |
| Anforderungen | 114 | 37 Entwurf, 77 Freigegeben |
| Use Cases | 17 | 13 Entwurf, 4 Freigegeben |
| Entitäten | 13 | – |
| Annahmen | 79 | 53 bestätigt, 1 bestätigt,, 25 offen |
| Offene Fragen | 49 | 14 beantwortet, 13 beantwortet:, 18 offen, 2 offen;, 2 teilweise |

**Prüfung:** 0 Fehler · 12 Warnungen · 1 Hinweise

## Anforderung → Quelle → Use Case → Datenmodell

| Anforderung | Status | Quelle / Annahme | Use Cases | Entitäten |
|---|---|---|---|---|
| FA-VOR-01 | Freigegeben | Q-INT-01-01 | UC-01 | DM-Vorhaben |
| FA-VOR-02 | Freigegeben | Q-INT-01-03 | UC-01 | DM-Vorhaben |
| FA-VOR-03 | Freigegeben | Q-INT-01-03, Q-INT-01-46 | UC-01, UC-08 | – |
| FA-VOR-04 | Freigegeben | Q-INT-01-01, Q-INT-01-02 | UC-01 | DM-Abschlusskriterium |
| FA-VOR-05 | Freigegeben | Q-INT-01-01 | UC-01 | DM-Vorhaben |
| FA-VOR-06 | Freigegeben | Q-INT-01-01, Q-INT-01-02 | UC-01 | – |
| FA-VOR-07 | Entwurf | Q-INT-01-01, Q-INT-01-02 | UC-09 | DM-Vorhaben |
| FA-VOR-08 | Entwurf | Q-INT-01-02, A-20 | UC-01 | – |
| FA-VOR-09 | Freigegeben | Q-INT-01-04, Q-INT-01-05, A-21 | UC-02, UC-08 | – |
| FA-VOR-10 | Entwurf | Q-INT-01-35, A-27 | UC-11 | – |
| FA-VOR-11 | Entwurf | Q-INT-01-36, A-25 | UC-11 | – |
| FA-VOR-12 | Entwurf | Q-INT-01-36 | UC-11 | – |
| FA-VOR-13 | Freigegeben | Q-INT-01-36, A-26 | UC-01 | DM-Vorhaben |
| FA-VOR-14 | Freigegeben | Q-INT-01-34, Q-INT-01-71 | UC-08 | – |
| FA-VOR-15 | Freigegeben | Q-INT-01-44 | UC-01 | DM-Vorhaben |
| FA-VOR-16 | Freigegeben | Q-INT-01-44, A-31 | UC-08 | DM-Vorhaben |
| FA-VOR-17 | Freigegeben | Q-INT-01-71, A-40 | UC-01, UC-08 | DM-Vorhaben |
| FA-VOR-18 | Freigegeben | Q-INT-01-71, A-38, A-39 | UC-01, UC-08 | DM-Vorhaben |
| FA-AUF-01 | Freigegeben | Q-INT-01-02, Q-INT-01-04 | UC-02 | DM-Aufgabe |
| FA-AUF-02 | Freigegeben | Q-INT-01-04, A-22 | UC-02, UC-13 | DM-Aufgabe |
| FA-AUF-03 | Freigegeben | A-01, A-44 | UC-04 | DM-Aufgabe |
| FA-AUF-04 | Entwurf | Q-INT-01-06 | UC-05 | DM-Aufgabe |
| FA-AUF-05 | Freigegeben | Q-INT-01-56, Q-INT-01-60 | UC-02, UC-04, UC-10, UC-12, UC-13, UC-14 | DM-Aufgabe |
| FA-AUF-06 | Freigegeben | Q-INT-01-59 | UC-02, UC-13 | DM-Aufgabe |
| FA-AUF-07 | Freigegeben | Q-INT-01-59, A-32 | UC-02, UC-13 | DM-Aufgabe |
| FA-AUF-08 | Freigegeben | Q-INT-01-56, Q-INT-01-58, Q-INT-01-60 | UC-02, UC-04, UC-12 | DM-Aufgabe |
| FA-AUF-09 | Freigegeben | Q-INT-01-57 | UC-12 | DM-Aufgabe |
| FA-AUF-10 | Freigegeben | Q-INT-01-57, Q-INT-01-60 | UC-12 | – |
| FA-AUF-11 | Freigegeben | Q-INT-01-61, Q-INT-01-72, A-34, A-35, A-43 | UC-12 | DM-Aufgabe |
| FA-AUF-12 | Freigegeben | Q-INT-01-69, A-36, A-37 | UC-13 | – |
| FA-AUF-13 | Freigegeben | Q-INT-01-70, A-42 | UC-14 | – |
| FA-AUF-14 | Freigegeben | Q-INT-01-70, A-41 | UC-14 | DM-Vorhaben |
| FA-TER-01 | Freigegeben | Q-INT-01-02, Q-INT-01-04 | UC-02, UC-15 | DM-Termin |
| FA-TER-02 | Entwurf | Q-INT-01-02 | UC-02 | DM-Termin |
| FA-TER-03 | Entwurf | Q-INT-01-02, Q-INT-01-04 | UC-02 | DM-Frist |
| FA-TER-04 | Entwurf | Q-INT-01-06 | UC-05 | DM-Termin |
| FA-TER-05 | Entwurf | A-03 | UC-10 | – |
| FA-TER-06 | Entwurf | Q-INT-01-77, A-42 | UC-15 | – |
| FA-ZEI-01 | Entwurf | Q-INT-01-05 | UC-03 | DM-Arbeitsblock |
| FA-ZEI-02 | Entwurf | Q-INT-01-05 | UC-03 | – |
| FA-ZEI-03 | Entwurf | A-03 | UC-10 | – |
| FA-KON-01 | Freigegeben | Q-INT-01-06, Q-INT-01-90 | UC-05 | DM-Beteiligung |
| FA-KON-02 | Freigegeben | Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, A-49 | UC-05 | DM-Kontakt |
| FA-KON-03 | Freigegeben | Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, Q-INT-01-93, A-50, A-58 | UC-05 | DM-Kontakt |
| FA-KON-04 | Freigegeben | Q-INT-01-06, Q-INT-01-80, Q-INT-01-90, A-51 | UC-05 | DM-Kontakt |
| FA-KON-05 | Freigegeben | Q-INT-01-91, A-56 | UC-05 | – |
| FA-KON-06 | Freigegeben | Q-INT-01-91 | UC-05 | DM-Kontakt |
| FA-KON-07 | Freigegeben | Q-INT-01-91, A-15, A-57 | UC-05 | DM-Beteiligung |
| FA-KON-08 | Freigegeben | Q-INT-01-91 | UC-05 | – |
| FA-KON-09 | Freigegeben | Q-INT-01-91, A-50 | UC-05 | DM-Kontakt |
| FA-KON-10 | Freigegeben | Q-INT-01-91, A-50, A-52 | UC-05 | – |
| FA-KON-11 | Freigegeben | Q-INT-01-91, A-50 | UC-05 | – |
| FA-KON-12 | Freigegeben | Q-INT-01-91, A-53 | UC-05 | – |
| FA-KON-13 | Freigegeben | Q-INT-01-91, A-54 | UC-05 | DM-Kontakt |
| FA-KON-14 | Freigegeben | Q-INT-01-91, A-55 | UC-05 | – |
| FA-KON-15 | Freigegeben | Q-INT-01-92, A-59 | UC-05 | – |
| FA-KON-16 | Freigegeben | Q-INT-01-95, Q-INT-01-108, A-60, A-79 | UC-05 | DM-Logbucheintrag |
| FA-KON-17 | Freigegeben | Q-INT-01-96, A-61 | UC-05 | – |
| FA-DOK-01 | Entwurf | Q-INT-01-02, Q-INT-01-07 | UC-06 | DM-Dokumentverweis |
| FA-DOK-02 | Entwurf | Q-INT-01-07 | UC-07 | DM-Projektordner |
| FA-DOK-03 | Entwurf | Q-INT-01-08 | UC-06 | DM-Mailverweis |
| FA-DOK-04 | Entwurf | Q-INT-01-08 | UC-06 | DM-Mailverweis |
| FA-INT-01 | Entwurf | Q-INT-01-38 | UC-10, UC-12 | – |
| FA-INT-02 | Entwurf | Q-INT-01-38 | UC-10 | – |
| FA-INT-03 | Entwurf | Q-INT-01-38, Q-INT-01-59, A-29 | UC-10, UC-12 | – |
| FA-INT-04 | Freigegeben | Q-INT-01-60, A-33 | UC-08, UC-12 | DM-Vorhaben |
| FA-INT-05 | Entwurf | Q-INT-01-54 | UC-10 | – |
| FA-ABG-01 | Freigegeben | Q-INT-01-100, A-68 | UC-16 | DM-Gerät |
| FA-ABG-02 | Freigegeben | Q-INT-01-100, A-65 | UC-16 | – |
| FA-ABG-03 | Freigegeben | Q-INT-01-99, A-63, A-64 | UC-16 | DM-Gerät |
| FA-ABG-04 | Freigegeben | Q-INT-01-100, Q-INT-01-101 | UC-16 | DM-Gerät |
| FA-ABG-05 | Freigegeben | Q-INT-01-99, A-66 | UC-16 | DM-Gerät |
| FA-ABG-06 | Freigegeben | Q-INT-01-99, A-66 | UC-16 | – |
| FA-LOG-01 | Freigegeben | Q-INT-01-104, A-71 | UC-17 | DM-Logbucheintrag |
| FA-LOG-02 | Freigegeben | Q-INT-01-104, A-72 | UC-17 | DM-Logbucheintrag |
| FA-LOG-03 | Freigegeben | Q-INT-01-105, A-73 | UC-17 | DM-Logbucheintrag |
| FA-LOG-04 | Freigegeben | Q-INT-01-106 | UC-17 | DM-Logbucheintrag |
| FA-LOG-05 | Freigegeben | Q-INT-01-106, A-74 | UC-17 | DM-Logbucheintrag |
| FA-LOG-06 | Freigegeben | Q-INT-01-107, A-75 | UC-17 | DM-Logbucheintrag |
| FA-LOG-07 | Freigegeben | Q-INT-01-106, Q-INT-01-107 | UC-17 | – |
| FA-LOG-08 | Freigegeben | A-76 | UC-17 | – |
| FA-LOG-09 | Freigegeben | Q-INT-01-109, A-77 | UC-17 | – |
| FA-LOG-10 | Freigegeben | Q-INT-01-109, A-77 | UC-17 | – |
| FA-LOG-11 | Freigegeben | Q-INT-01-100, A-78 | UC-17 | DM-Logbucheintrag |
| NFA-BEN-01 | Freigegeben | Q-INT-01-09, A-04 | UC-01, UC-02, UC-05, UC-12, UC-17 | – |
| NFA-BEN-02 | Freigegeben | Q-INT-01-09 | UC-01, UC-02, UC-05, UC-12, UC-17 | – |
| NFA-BEN-03 | Freigegeben | Q-INT-01-09 | UC-01, UC-02, UC-05, UC-12, UC-17 | – |
| NFA-BEN-04 | Freigegeben | Q-INT-01-34, A-28, A-30 | UC-01 | – |
| NFA-BEN-05 | Freigegeben | Q-INT-01-74, A-46 | UC-08, UC-13 | – |
| NFA-BEN-06 | Freigegeben | Q-INT-01-75, A-47 | UC-04, UC-08, UC-13, UC-14, UC-15 | – |
| NFA-BEN-07 | Freigegeben | Q-INT-01-73, Q-INT-01-74, Q-INT-01-77 | UC-08, UC-13, UC-15 | – |
| NFA-DAT-01 | Freigegeben | Q-INT-01-10 | UC-01, UC-02, UC-05, UC-12, UC-16, UC-17 | – |
| NFA-DAT-02 | Freigegeben | Q-INT-01-100 | UC-16, UC-17 | – |
| NFA-DAT-03 | Freigegeben | Q-INT-01-48 | UC-01, UC-02, UC-16 | – |
| NFA-DAT-04 | Freigegeben | Q-INT-01-57, Q-INT-01-60 | UC-04, UC-08, UC-12, UC-13, UC-14, UC-16, UC-17 | DM-Aufgabe |
| NFA-DAT-05 | Freigegeben | Q-INT-01-99 | UC-16 | – |
| NFA-DAT-06 | Freigegeben | Q-INT-01-99 | UC-16 | – |
| NFA-DAT-07 | Freigegeben | Q-INT-01-99 | UC-16 | DM-Gerät |
| NFA-MEN-01 | Entwurf | Q-INT-01-01 | – | DM-Gerät |
| RB-TEC-01 | Entwurf | Q-INT-01-09 | – | – |
| RB-TEC-02 | Entwurf | Q-INT-01-09 | – | – |
| RB-TEC-03 | Entwurf | Q-INT-01-07, Q-INT-01-10 | – | DM-Dokumentverweis, DM-Projektordner |
| RB-KI-01 | Freigegeben | Q-INT-01-11 | UC-01, UC-17 | – |
| RB-ORG-01 | Entwurf | Q-INT-01-12 | – | – |
| RB-ORG-02 | Entwurf | Q-INT-01-17 | – | – |
| RB-ORG-03 | Entwurf | Q-INT-01-14 | – | – |
| RB-ORG-04 | Entwurf | Q-INT-01-53 | – | – |
| RB-PRO-01 | Entwurf | Q-INT-01-21, Q-INT-01-23 | – | – |
| RB-PRO-02 | Entwurf | Q-INT-01-15, Q-INT-01-26 | – | – |
| RB-PRO-03 | Entwurf | Q-INT-01-16 | – | – |
| RB-PRO-04 | Entwurf | Q-INT-01-18, Q-INT-01-28 | – | – |
| RB-PRO-05 | Entwurf | Q-INT-01-30 | – | – |
| RB-PRO-06 | Entwurf | Q-INT-01-24 | – | – |
| RB-PRO-07 | Entwurf | Q-INT-01-55 | – | – |

## Quelle → Anforderungen und weitere Artefakte

| Quelle | Anforderungen | weitere Artefakte |
|---|---|---|
| Q-INT-01-01 | FA-VOR-01, FA-VOR-04, FA-VOR-05, FA-VOR-06, FA-VOR-07, NFA-MEN-01 | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 40-architektur/entscheidungen/0007-datenhaltung-inkrement-1.md |
| Q-INT-01-02 | FA-VOR-04, FA-VOR-06, FA-VOR-07, FA-VOR-08, FA-AUF-01, FA-TER-01, FA-TER-02, FA-TER-03, FA-DOK-01 | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md |
| Q-INT-01-03 | FA-VOR-02, FA-VOR-03 | 20-use-cases/UC-01-vorhaben-aufsetzen.md |
| Q-INT-01-04 | FA-VOR-09, FA-AUF-01, FA-AUF-02, FA-TER-01, FA-TER-03 | 20-use-cases/UC-02-eckpunkte-erfassen.md, 30-datenmodell/glossar.md |
| Q-INT-01-05 | FA-VOR-09, FA-ZEI-01, FA-ZEI-02 | 90-vorgehen/konventionen.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| Q-INT-01-06 | FA-AUF-04, FA-TER-04, FA-KON-01, FA-KON-02, FA-KON-03, FA-KON-04 | 20-use-cases/UC-05-kontakt-zuordnen.md, 40-architektur/entscheidungen/0001-native-apple-app.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md, 70-umsetzung/inkrement-4.md |
| Q-INT-01-07 | FA-DOK-01, FA-DOK-02, RB-TEC-03 | – |
| Q-INT-01-08 | FA-DOK-03, FA-DOK-04 | – |
| Q-INT-01-09 | NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, RB-TEC-01, RB-TEC-02 | 40-architektur/entscheidungen/vorlage.md |
| Q-INT-01-10 | NFA-DAT-01, RB-TEC-03 | 40-architektur/entscheidungen/0003-keine-externe-ki-im-produkt.md, 40-architektur/entscheidungen/0007-datenhaltung-inkrement-1.md |
| Q-INT-01-11 | RB-KI-01 | 40-architektur/entscheidungen/0003-keine-externe-ki-im-produkt.md |
| Q-INT-01-12 | RB-ORG-01 | 40-architektur/entscheidungen/0001-native-apple-app.md |
| Q-INT-01-13 | – | 10-anforderungen/annahmen-und-fragen.md |
| Q-INT-01-14 | RB-ORG-03 | 40-architektur/entscheidungen/0001-native-apple-app.md |
| Q-INT-01-15 | RB-PRO-02 | 40-architektur/entscheidungen/0002-entwicklungsumgebung.md, 90-vorgehen/vorgehen.md |
| Q-INT-01-16 | RB-PRO-03 | 40-architektur/entscheidungen/0002-entwicklungsumgebung.md |
| Q-INT-01-17 | RB-ORG-02 | 40-architektur/entscheidungen/0001-native-apple-app.md |
| Q-INT-01-18 | RB-PRO-04 | 40-architektur/arc42.md, 40-architektur/entscheidungen/0003-keine-externe-ki-im-produkt.md, 40-architektur/entscheidungen/0004-name-zielgerade.md, 90-vorgehen/namensfindung.md, 90-vorgehen/vorgehen.md |
| Q-INT-01-19 | – | 40-architektur/entscheidungen/0004-name-zielgerade.md, 90-vorgehen/namensfindung.md |
| Q-INT-01-20 | – | 90-vorgehen/vorgehen.md |
| Q-INT-01-21 | RB-PRO-01 | 40-architektur/entscheidungen/0005-spec-driven-vorgehen.md, 90-vorgehen/vorgehen.md |
| Q-INT-01-22 | – | 90-vorgehen/vorgehen.md |
| Q-INT-01-23 | RB-PRO-01 | – |
| Q-INT-01-24 | RB-PRO-06 | – |
| Q-INT-01-25 | – | 50-prototyp/index.md |
| Q-INT-01-26 | RB-PRO-02 | 90-vorgehen/vorgehen.md |
| Q-INT-01-27 | – | 30-datenmodell/datenmodell.md |
| Q-INT-01-28 | RB-PRO-04 | 40-architektur/arc42.md, 40-architektur/entscheidungen/0006-doku-website.md |
| Q-INT-01-29 | – | 90-vorgehen/vorgehen.md |
| Q-INT-01-30 | RB-PRO-05 | – |
| Q-INT-01-31 | – | 40-architektur/entscheidungen/0005-spec-driven-vorgehen.md |
| Q-INT-01-32 | – | 40-architektur/arc42.md, 50-prototyp/index.md |
| Q-INT-01-33 | – | 90-vorgehen/vorgehen.md |
| Q-INT-01-34 | FA-VOR-14, NFA-BEN-04 | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 50-prototyp/index.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| Q-INT-01-35 | FA-VOR-10 | 50-prototyp/index.md |
| Q-INT-01-36 | FA-VOR-11, FA-VOR-12, FA-VOR-13 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 50-prototyp/index.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| Q-INT-01-37 | – | 50-prototyp/index.md |
| Q-INT-01-38 | FA-INT-01, FA-INT-02, FA-INT-03 | 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md |
| Q-INT-01-39 | – | 50-prototyp/index.md |
| Q-INT-01-40 | – | 50-prototyp/index.md, 70-umsetzung/inkrement-1.md |
| Q-INT-01-41 | – | 50-prototyp/index.md |
| Q-INT-01-42 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 70-umsetzung/inkrement-1.md |
| Q-INT-01-43 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 30-datenmodell/datenmodell.md |
| Q-INT-01-44 | FA-VOR-15, FA-VOR-16 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 30-datenmodell/datenmodell.md |
| Q-INT-01-45 | – | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 90-vorgehen/konventionen.md |
| Q-INT-01-46 | FA-VOR-03 | 20-use-cases/UC-01-vorhaben-aufsetzen.md |
| Q-INT-01-47 | – | 20-use-cases/UC-02-eckpunkte-erfassen.md, 30-datenmodell/crud-matrix.md |
| Q-INT-01-48 | NFA-DAT-03 | 40-architektur/entscheidungen/0007-datenhaltung-inkrement-1.md |
| Q-INT-01-49 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md |
| Q-INT-01-50 | – | 40-architektur/entscheidungen/0007-datenhaltung-inkrement-1.md, 70-umsetzung/inkrement-1.md |
| Q-INT-01-51 | – | 70-umsetzung/inkrement-1.md |
| Q-INT-01-52 | – | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 70-umsetzung/inkrement-1.md |
| Q-INT-01-53 | RB-ORG-04 | – |
| Q-INT-01-54 | FA-INT-05 | – |
| Q-INT-01-55 | RB-PRO-07 | – |
| Q-INT-01-56 | FA-AUF-05, FA-AUF-08 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 20-use-cases/UC-04-aufgabe-erledigen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 30-datenmodell/glossar.md, 40-architektur/entscheidungen/0008-verknuepfung-mit-erinnerungen.md |
| Q-INT-01-57 | FA-AUF-09, FA-AUF-10, NFA-DAT-04 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 40-architektur/entscheidungen/0008-verknuepfung-mit-erinnerungen.md |
| Q-INT-01-58 | FA-AUF-08 | 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md |
| Q-INT-01-59 | FA-AUF-06, FA-AUF-07, FA-INT-03 | 20-use-cases/UC-02-eckpunkte-erfassen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md |
| Q-INT-01-60 | FA-AUF-05, FA-AUF-08, FA-AUF-10, FA-INT-04, NFA-DAT-04 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 20-use-cases/index.md, 40-architektur/entscheidungen/0008-verknuepfung-mit-erinnerungen.md |
| Q-INT-01-61 | FA-AUF-11 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 40-architektur/entscheidungen/0008-verknuepfung-mit-erinnerungen.md, 70-umsetzung/inkrement-2.md |
| Q-INT-01-62 | – | 70-umsetzung/inkrement-2.md |
| Q-INT-01-63 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 70-umsetzung/inkrement-2.md |
| Q-INT-01-64 | – | 70-umsetzung/inkrement-2.md |
| Q-INT-01-65 | – | 70-umsetzung/inkrement-2.md, 70-umsetzung/inkrement-3.md |
| Q-INT-01-66 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 20-use-cases/UC-13-aufgabe-bearbeiten.md, 20-use-cases/UC-15-termin-bearbeiten-entfernen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 50-prototyp/index.md, 70-umsetzung/inkrement-2.md |
| Q-INT-01-67 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 70-umsetzung/inkrement-2.md |
| Q-INT-01-68 | – | 20-use-cases/UC-04-aufgabe-erledigen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 20-use-cases/UC-13-aufgabe-bearbeiten.md, 20-use-cases/UC-14-aufgabe-entfernen.md, 70-umsetzung/inkrement-3.md |
| Q-INT-01-69 | FA-AUF-12 | 20-use-cases/UC-13-aufgabe-bearbeiten.md |
| Q-INT-01-70 | FA-AUF-13, FA-AUF-14 | 20-use-cases/UC-14-aufgabe-entfernen.md |
| Q-INT-01-71 | FA-VOR-14, FA-VOR-17, FA-VOR-18 | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md |
| Q-INT-01-72 | FA-AUF-11 | 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md |
| Q-INT-01-73 | NFA-BEN-07 | 20-use-cases/UC-13-aufgabe-bearbeiten.md, 40-architektur/entscheidungen/0009-navigation-und-bearbeiten-je-geraet.md, 70-umsetzung/inkrement-3.md |
| Q-INT-01-74 | NFA-BEN-05, NFA-BEN-07 | – |
| Q-INT-01-75 | NFA-BEN-06 | 40-architektur/entscheidungen/0009-navigation-und-bearbeiten-je-geraet.md |
| Q-INT-01-76 | – | 70-umsetzung/inkrement-3.md |
| Q-INT-01-77 | FA-TER-06, NFA-BEN-07 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-04-aufgabe-erledigen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 20-use-cases/UC-13-aufgabe-bearbeiten.md, 20-use-cases/UC-14-aufgabe-entfernen.md, 20-use-cases/UC-15-termin-bearbeiten-entfernen.md, 40-architektur/entscheidungen/0009-navigation-und-bearbeiten-je-geraet.md, 70-umsetzung/inkrement-3.md |
| Q-INT-01-78 | – | 30-datenmodell/crud-matrix.md |
| Q-INT-01-79 | – | 40-architektur/entscheidungen/0010-oeffentliche-website.md, 90-vorgehen/backlog.md |
| Q-INT-01-80 | FA-KON-02, FA-KON-03, FA-KON-04 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md, 70-umsetzung/inkrement-4.md, 90-vorgehen/backlog.md |
| Q-INT-01-81 | – | 90-vorgehen/backlog.md |
| Q-INT-01-82 | – | 90-vorgehen/backlog.md |
| Q-INT-01-83 | – | 90-vorgehen/backlog.md |
| Q-INT-01-84 | – | 70-umsetzung/uebergabe.md, 90-vorgehen/backlog.md |
| Q-INT-01-85 | – | 40-architektur/entscheidungen/0010-oeffentliche-website.md, 90-vorgehen/backlog.md |
| Q-INT-01-86 | – | 40-architektur/entscheidungen/0010-oeffentliche-website.md, 90-vorgehen/backlog.md |
| Q-INT-01-87 | – | 10-anforderungen/annahmen-und-fragen.md, 40-architektur/entscheidungen/0010-oeffentliche-website.md, 90-vorgehen/backlog.md |
| Q-INT-01-88 | – | 10-anforderungen/annahmen-und-fragen.md, 40-architektur/entscheidungen/0010-oeffentliche-website.md, 70-umsetzung/uebergabe.md, 90-vorgehen/backlog.md |
| Q-INT-01-89 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 40-architektur/entscheidungen/0010-oeffentliche-website.md, 70-umsetzung/inkrement-1.md, 70-umsetzung/uebergabe.md |
| Q-INT-01-90 | FA-KON-01, FA-KON-02, FA-KON-03, FA-KON-04 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 20-use-cases/index.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md, 50-prototyp/index.md, 70-umsetzung/inkrement-4.md, 90-vorgehen/backlog.md |
| Q-INT-01-91 | FA-KON-05, FA-KON-06, FA-KON-07, FA-KON-08, FA-KON-09, FA-KON-10, FA-KON-11, FA-KON-12, FA-KON-13, FA-KON-14 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 20-use-cases/index.md, 30-datenmodell/datenmodell.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md, 70-umsetzung/inkrement-4.md, 90-vorgehen/backlog.md |
| Q-INT-01-92 | FA-KON-15 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md |
| Q-INT-01-93 | FA-KON-03 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md |
| Q-INT-01-94 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/crud-matrix.md, 70-umsetzung/inkrement-4.md |
| Q-INT-01-95 | FA-KON-16 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md |
| Q-INT-01-96 | FA-KON-17 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md |
| Q-INT-01-97 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md, 70-umsetzung/inkrement-4.md |
| Q-INT-01-98 | – | 90-vorgehen/backlog.md |
| Q-INT-01-99 | FA-ABG-03, FA-ABG-05, FA-ABG-06, NFA-DAT-05, NFA-DAT-06, NFA-DAT-07 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 90-vorgehen/backlog.md |
| Q-INT-01-100 | FA-ABG-01, FA-ABG-02, FA-ABG-04, FA-LOG-11, NFA-DAT-02 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/uebergabe.md, 90-vorgehen/backlog.md, 90-vorgehen/konventionen.md |
| Q-INT-01-101 | FA-ABG-04 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/abgleich.md, 90-vorgehen/backlog.md |
| Q-INT-01-102 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/abgleich.md, 70-umsetzung/uebergabe.md, 90-vorgehen/backlog.md |
| Q-INT-01-103 | – | 20-use-cases/UC-16-datenstand-abgleichen.md, 20-use-cases/index.md, 70-umsetzung/abgleich.md, 70-umsetzung/uebergabe.md |
| Q-INT-01-104 | FA-LOG-01, FA-LOG-02 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/datenmodell.md, 50-prototyp/index.md, 70-umsetzung/inkrement-5.md |
| Q-INT-01-105 | FA-LOG-03 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 70-umsetzung/inkrement-5.md |
| Q-INT-01-106 | FA-LOG-04, FA-LOG-05, FA-LOG-07 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 70-umsetzung/inkrement-5.md |
| Q-INT-01-107 | FA-LOG-06, FA-LOG-07 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 70-umsetzung/inkrement-5.md, 90-vorgehen/backlog.md |
| Q-INT-01-108 | FA-KON-16 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 50-prototyp/index.md, 70-umsetzung/inkrement-5.md |
| Q-INT-01-109 | FA-LOG-09, FA-LOG-10 | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/datenmodell.md, 50-prototyp/index.md, 70-umsetzung/inkrement-5.md, 90-vorgehen/backlog.md |
| Q-INT-01-110 | – | 10-anforderungen/annahmen-und-fragen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 70-umsetzung/inkrement-5.md |

## Use Case → Anforderungen, Entitäten, Annahmen

| Use Case | Ausarbeitung | Funktionale Anforderungen | Entitäten | Annahmen |
|---|---|---|---|---|
| UC-01 Vorhaben aufsetzen | ★ ausgearbeitet | FA-VOR-01, FA-VOR-02, FA-VOR-03, FA-VOR-04, FA-VOR-05, FA-VOR-06, FA-VOR-08, FA-VOR-13, FA-VOR-15, FA-VOR-17, FA-VOR-18 | DM-Abschlusskriterium, DM-Vorhaben | A-08, A-09, A-10, A-11, A-20, A-23, A-26, A-31, A-38, A-39, A-40 |
| UC-02 Eckpunkte eines Vorhabens erfassen | ★ ausgearbeitet | FA-AUF-01, FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07, FA-AUF-08, FA-TER-01, FA-TER-02, FA-TER-03, FA-VOR-09 | DM-Aufgabe, DM-Frist, DM-Termin, DM-Vorhaben | A-01, A-10, A-12, A-13, A-14, A-19, A-22, A-24, A-32 |
| UC-03 Arbeitszeit für ein Vorhaben einplanen | identifiziert | FA-ZEI-01, FA-ZEI-02 | – | – |
| UC-04 Aufgabe erledigen | ★ ausgearbeitet | FA-AUF-03, FA-AUF-05, FA-AUF-08 | DM-Aufgabe | A-01, A-44, A-47 |
| UC-05 Kontakt einem Vorhaben zuordnen | ★ ausgearbeitet | FA-AUF-04, FA-KON-01, FA-KON-02, FA-KON-03, FA-KON-04, FA-KON-05, FA-KON-06, FA-KON-07, FA-KON-08, FA-KON-09, FA-KON-10, FA-KON-11, FA-KON-12, FA-KON-13, FA-KON-14, FA-KON-15, FA-KON-16, FA-KON-17, FA-TER-04 | DM-Beteiligung, DM-Kontakt, DM-Logbucheintrag, DM-Vorhaben | A-15, A-49, A-50, A-51, A-52, A-53, A-54, A-55, A-56, A-57, A-58, A-59, A-60, A-61, A-79 |
| UC-06 Dokument oder Mail verlinken | identifiziert | FA-DOK-01, FA-DOK-03, FA-DOK-04 | – | – |
| UC-07 Projektordner verwalten | identifiziert | FA-DOK-02 | – | – |
| UC-08 Vorhaben einsehen, bearbeiten und starten | ★ ausgearbeitet | FA-INT-04, FA-VOR-03, FA-VOR-09, FA-VOR-14, FA-VOR-16, FA-VOR-17, FA-VOR-18 | DM-Abschlusskriterium, DM-Vorhaben | A-31, A-33, A-38, A-40, A-45 |
| UC-09 Vorhaben abschliessen | identifiziert | FA-VOR-07 | – | – |
| UC-10 Vorhaben mit anderen Apps zusammenführen (Kalender, Erinnerungen, Mail) ⚠️ A-02, A-03, A-29 | identifiziert, im Prototyp skizziert | FA-AUF-05, FA-INT-01, FA-INT-02, FA-INT-03, FA-INT-05, FA-TER-05, FA-ZEI-03 | – | – |
| UC-11 Vorhaben überblicken (Zustand, Fortschritt, Sortierung) | identifiziert, im Prototyp skizziert | FA-VOR-10, FA-VOR-11, FA-VOR-12 | – | – |
| UC-12 Aufgaben mit Apple Erinnerungen verknüpfen | ★ ausgearbeitet | FA-AUF-05, FA-AUF-08, FA-AUF-09, FA-AUF-10, FA-AUF-11, FA-INT-01, FA-INT-03, FA-INT-04 | DM-Aufgabe, DM-Vorhaben | A-32, A-33, A-34, A-35, A-43 |
| UC-13 Aufgabe bearbeiten | ★ ausgearbeitet | FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07, FA-AUF-12 | DM-Aufgabe | A-32, A-36, A-37, A-47 |
| UC-14 Aufgabe entfernen | ★ ausgearbeitet | FA-AUF-05, FA-AUF-13, FA-AUF-14 | DM-Aufgabe, DM-Vorhaben | A-41, A-42, A-47 |
| UC-15 Termin bearbeiten oder entfernen | ★ ausgearbeitet | FA-TER-01, FA-TER-06 | DM-Termin | A-13, A-42 |
| UC-16 Datenstand zwischen Geräten abgleichen | ★ ausgearbeitet | FA-ABG-01, FA-ABG-02, FA-ABG-03, FA-ABG-04, FA-ABG-05, FA-ABG-06 | DM-Abschlusskriterium, DM-Aufgabe, DM-Beteiligung, DM-Gerät, DM-Kontakt, DM-Termin, DM-Vorhaben | A-63, A-64, A-65, A-66, A-67, A-68, A-70 |
| UC-17 Logbuch eines Vorhabens führen | ★ ausgearbeitet | FA-LOG-01, FA-LOG-02, FA-LOG-03, FA-LOG-04, FA-LOG-05, FA-LOG-06, FA-LOG-07, FA-LOG-08, FA-LOG-09, FA-LOG-10, FA-LOG-11 | DM-Aufgabe, DM-Beteiligung, DM-Kontakt, DM-Logbucheintrag, DM-Termin, DM-Vorhaben | A-71, A-72, A-73, A-74, A-75, A-76, A-77, A-78, A-79 |

## Annahmen → Verwendung

| Annahme | Status | Verwendet in |
|---|---|---|
| A-01 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 20-use-cases/UC-04-aufgabe-erledigen.md, 30-datenmodell/datenmodell.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-02 | bestätigt (Q-INT-01-56, Q-INT-01-57) | 20-use-cases/index.md, 40-architektur/arc42.md |
| A-03 | offen | 00-quellen/interview-anonymisiert.md, 10-anforderungen/anforderungen.md, 20-use-cases/index.md, 40-architektur/arc42.md, 90-vorgehen/backlog.md, 90-vorgehen/konventionen.md |
| A-04 | offen | 10-anforderungen/anforderungen.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-05 | bestätigt (Weg 4 gewählt, Q-INT-01-100) | 00-quellen/interview-anonymisiert.md, 00-quellen/interview-verdichtet.md, 10-anforderungen/anforderungen.md, 30-datenmodell/glossar.md, 40-architektur/entscheidungen/0007-datenhaltung-inkrement-1.md, 70-umsetzung/inkrement-3.md, 90-vorgehen/backlog.md |
| A-06 | offen | 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-07 | offen | 20-use-cases/index.md |
| A-08 | offen | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 30-datenmodell/datenmodell.md, 30-datenmodell/glossar.md, 50-prototyp/index.md |
| A-09 | offen | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 30-datenmodell/datenmodell.md, 50-prototyp/index.md |
| A-10 | bestätigt, geändert (B-44, Q-INT-01-66) | 00-quellen/interview-anonymisiert.md, 00-quellen/interview-verdichtet.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 50-prototyp/index.md |
| A-11 | offen | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 30-datenmodell/datenmodell.md, 50-prototyp/index.md |
| A-12 | offen | 20-use-cases/UC-02-eckpunkte-erfassen.md, 50-prototyp/index.md |
| A-13 | offen | 20-use-cases/UC-02-eckpunkte-erfassen.md, 20-use-cases/UC-15-termin-bearbeiten-entfernen.md, 30-datenmodell/datenmodell.md, 50-prototyp/index.md |
| A-14 | offen | 20-use-cases/UC-02-eckpunkte-erfassen.md, 30-datenmodell/datenmodell.md, 50-prototyp/index.md |
| A-15 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 00-quellen/interview-anonymisiert.md, 00-quellen/interview-verdichtet.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/datenmodell.md |
| A-16 | offen | 30-datenmodell/datenmodell.md |
| A-17 | offen | 40-architektur/arc42.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-18 | offen | 40-architektur/arc42.md |
| A-19 | offen | 20-use-cases/UC-02-eckpunkte-erfassen.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-20 | offen | 10-anforderungen/anforderungen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-21 | offen | 10-anforderungen/anforderungen.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-22 | offen | 10-anforderungen/anforderungen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-23 | offen | 20-use-cases/UC-01-vorhaben-aufsetzen.md, 30-datenmodell/datenmodell.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-24 | offen | 20-use-cases/UC-02-eckpunkte-erfassen.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-25 | offen | 00-quellen/interview-anonymisiert.md, 10-anforderungen/anforderungen.md, 30-datenmodell/glossar.md, 50-prototyp/index.md |
| A-26 | bestätigt (B-29, Q-INT-01-43) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 30-datenmodell/datenmodell.md, 30-datenmodell/glossar.md, 50-prototyp/index.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-27 | offen | 10-anforderungen/anforderungen.md, 30-datenmodell/datenmodell.md, 30-datenmodell/glossar.md, 50-prototyp/index.md |
| A-28 | offen | 10-anforderungen/anforderungen.md, 50-prototyp/index.md |
| A-29 | offen | 10-anforderungen/anforderungen.md, 20-use-cases/index.md |
| A-30 | offen | 10-anforderungen/anforderungen.md, 90-vorgehen/protokoll/2026-12-19-rm-pruefung.md |
| A-31 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 30-datenmodell/datenmodell.md |
| A-32 | bestätigt (Freigabe UC-12, Q-INT-01-63) | 00-quellen/interview-anonymisiert.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-02-eckpunkte-erfassen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 20-use-cases/UC-13-aufgabe-bearbeiten.md, 30-datenmodell/datenmodell.md |
| A-33 | bestätigt (Freigabe UC-12, Q-INT-01-63) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 30-datenmodell/datenmodell.md |
| A-34 | bestätigt (Freigabe UC-12, Q-INT-01-63) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md, 30-datenmodell/glossar.md, 40-architektur/entscheidungen/0008-verknuepfung-mit-erinnerungen.md |
| A-35 | bestätigt (Freigabe UC-12, Q-INT-01-63) | 00-quellen/interview-anonymisiert.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md |
| A-36 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 00-quellen/interview-anonymisiert.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-13-aufgabe-bearbeiten.md |
| A-37 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-13-aufgabe-bearbeiten.md |
| A-38 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 30-datenmodell/datenmodell.md |
| A-39 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 00-quellen/interview-anonymisiert.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md |
| A-40 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-01-vorhaben-aufsetzen.md, 20-use-cases/UC-08-vorhaben-bearbeiten.md, 30-datenmodell/datenmodell.md |
| A-41 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-14-aufgabe-entfernen.md, 30-datenmodell/datenmodell.md, 30-datenmodell/glossar.md |
| A-42 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-14-aufgabe-entfernen.md, 20-use-cases/UC-15-termin-bearbeiten-entfernen.md, 70-umsetzung/inkrement-3.md |
| A-43 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md |
| A-44 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-04-aufgabe-erledigen.md, 70-umsetzung/inkrement-3.md |
| A-45 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 20-use-cases/UC-08-vorhaben-bearbeiten.md, 30-datenmodell/datenmodell.md |
| A-46 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 30-datenmodell/glossar.md, 40-architektur/entscheidungen/0009-navigation-und-bearbeiten-je-geraet.md, 70-umsetzung/inkrement-3.md, 70-umsetzung/uebergabe.md |
| A-47 | bestätigt (Freigabe Inkrement 3, Q-INT-01-77) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-04-aufgabe-erledigen.md, 20-use-cases/UC-13-aufgabe-bearbeiten.md, 20-use-cases/UC-14-aufgabe-entfernen.md, 40-architektur/entscheidungen/0009-navigation-und-bearbeiten-je-geraet.md, 70-umsetzung/inkrement-3.md |
| A-48 | bestätigt (Q-INT-01-88) | 00-quellen/interview-anonymisiert.md, 40-architektur/entscheidungen/0010-oeffentliche-website.md, 70-umsetzung/uebergabe.md, 90-vorgehen/backlog.md |
| A-49 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 00-quellen/interview-anonymisiert.md, 00-quellen/interview-verdichtet.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/datenmodell.md, 30-datenmodell/glossar.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md, 70-umsetzung/inkrement-4.md |
| A-50 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/datenmodell.md |
| A-51 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md |
| A-52 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/crud-matrix.md, 30-datenmodell/datenmodell.md |
| A-53 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md |
| A-54 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/datenmodell.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md |
| A-55 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md |
| A-56 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/datenmodell.md |
| A-57 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/datenmodell.md |
| A-58 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/datenmodell.md, 70-umsetzung/inkrement-4.md |
| A-59 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md, 70-umsetzung/inkrement-4.md |
| A-60 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 30-datenmodell/crud-matrix.md, 70-umsetzung/inkrement-4.md |
| A-61 | bestätigt (Freigabe Inkrement 4, Q-INT-01-97) | 00-quellen/interview-anonymisiert.md, 00-quellen/interview-verdichtet.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 40-architektur/entscheidungen/0011-verknuepfung-mit-kontakten.md, 70-umsetzung/inkrement-4.md |
| A-62 | offen | 40-architektur/entscheidungen/0010-oeffentliche-website.md, 90-vorgehen/backlog.md |
| A-63 | bestätigt (Freigabe UC-16 v1.0, Q-INT-01-102) | 00-quellen/interview-anonymisiert.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 30-datenmodell/datenmodell.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/abgleich.md, 90-vorgehen/backlog.md |
| A-64 | bestätigt (Freigabe UC-16 v1.0, Q-INT-01-102) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 30-datenmodell/datenmodell.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/abgleich.md, 90-vorgehen/backlog.md |
| A-65 | bestätigt (Freigabe UC-16 v1.0, Q-INT-01-102) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/abgleich.md |
| A-66 | bestätigt (Freigabe UC-16 v1.0, Q-INT-01-102) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 30-datenmodell/datenmodell.md, 70-umsetzung/abgleich.md |
| A-67 | bestätigt (Freigabe UC-16 v1.0, Q-INT-01-102) | 20-use-cases/UC-16-datenstand-abgleichen.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/abgleich.md |
| A-68 | bestätigt (Freigabe UC-16 v1.0, Q-INT-01-102) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 70-umsetzung/abgleich.md |
| A-69 | bestätigt (Freigabe UC-16 v1.0, Q-INT-01-102) | 30-datenmodell/datenmodell.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/abgleich.md |
| A-70 | bestätigt (Freigabe UC-16 v1.0, Q-INT-01-102) | 00-quellen/interview-anonymisiert.md, 20-use-cases/UC-16-datenstand-abgleichen.md, 40-architektur/entscheidungen/0012-abgleich-ueber-geraetebuecher.md, 70-umsetzung/abgleich.md |
| A-71 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 00-quellen/interview-anonymisiert.md, 00-quellen/interview-verdichtet.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/datenmodell.md, 70-umsetzung/inkrement-5.md |
| A-72 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/datenmodell.md, 70-umsetzung/inkrement-5.md |
| A-73 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/datenmodell.md, 70-umsetzung/inkrement-5.md |
| A-74 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 70-umsetzung/inkrement-5.md |
| A-75 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/glossar.md, 70-umsetzung/inkrement-5.md |
| A-76 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/datenmodell.md, 70-umsetzung/inkrement-5.md |
| A-77 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/datenmodell.md, 30-datenmodell/glossar.md, 70-umsetzung/inkrement-5.md |
| A-78 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 10-anforderungen/anforderungen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/crud-matrix.md, 30-datenmodell/datenmodell.md, 70-umsetzung/inkrement-5.md |
| A-79 | bestätigt (Freigabe Inkrement 5, Q-INT-01-110) | 00-quellen/interview-anonymisiert.md, 00-quellen/interview-verdichtet.md, 10-anforderungen/anforderungen.md, 20-use-cases/UC-05-kontakt-zuordnen.md, 20-use-cases/UC-17-logbuch-fuehren.md, 30-datenmodell/crud-matrix.md, 30-datenmodell/datenmodell.md, 70-umsetzung/inkrement-5.md |

## Anforderung → Screens (Bildschirmfotos der UI-Tests, Prototyp-Stellen)

Erzeugt mit `tools/screens.py`. **Direkt:** das Foto bzw. die Prototyp-Stelle nennt die Anforderung oder einen Schritt, dessen Wortlaut sie nennt. **Über Use Case:** nur ein Use Case der Anforderung hat einen Screen.

| | direkt | nur über Use Case | ohne Screen |
|---|---|---|---|
| Freigegebene FA (62) | 26 | 25 | 11 |
| Alle FA (84) | 33 | 32 | 19 |

| Anforderung | Status | direkt | über Use Case |
|---|---|---|---|
| FA-VOR-01 | Freigegeben | Prototyp prototyp | 5 Screens |
| FA-VOR-02 | Freigegeben | Prototyp prototyp | 5 Screens |
| FA-VOR-03 | Freigegeben | Prototyp prototyp | 8 Screens |
| FA-VOR-04 | Freigegeben | Prototyp prototyp | 5 Screens |
| FA-VOR-05 | Freigegeben | Prototyp prototyp | 5 Screens |
| FA-VOR-06 | Freigegeben | Prototyp prototyp | 5 Screens |
| FA-VOR-07 | Entwurf | – | – |
| FA-VOR-08 | Entwurf | – | 6 Screens |
| FA-VOR-09 | Freigegeben | Prototyp prototyp | 9 Screens |
| FA-VOR-10 | Entwurf | Prototyp prototyp | – |
| FA-VOR-11 | Entwurf | Prototyp prototyp | – |
| FA-VOR-12 | Entwurf | Prototyp prototyp | – |
| FA-VOR-13 | Freigegeben | Prototyp prototyp | 5 Screens |
| FA-VOR-14 | Freigegeben | Foto UC08-5a-zu-kurz, Foto UC08-inspektor | 1 Screens |
| FA-VOR-15 | Freigegeben | – | 6 Screens |
| FA-VOR-16 | Freigegeben | – | 3 Screens |
| FA-VOR-17 | Freigegeben | – | 9 Screens |
| FA-VOR-18 | Freigegeben | Foto UC01-5a-meldung, Prototyp prototyp | 7 Screens |
| FA-AUF-01 | Freigegeben | – | 7 Screens |
| FA-AUF-02 | Freigegeben | Prototyp prototyp | 9 Screens |
| FA-AUF-03 | Freigegeben | Prototyp prototyp | 2 Screens |
| FA-AUF-04 | Entwurf | – | 16 Screens |
| FA-AUF-05 | Freigegeben | – | 20 Screens |
| FA-AUF-06 | Freigegeben | – | 10 Screens |
| FA-AUF-07 | Freigegeben | – | 10 Screens |
| FA-AUF-08 | Freigegeben | Foto UC12-1-erinnerung, Foto UC12-d-erinnerungen-app, Foto UC12-d-erinnerungen-app-1 | 14 Screens |
| FA-AUF-09 | Freigegeben | – | 9 Screens |
| FA-AUF-10 | Freigegeben | Foto UC12-1a-lokal, Foto UC12-1a-rueckfrage | 7 Screens |
| FA-AUF-11 | Freigegeben | Foto UC02-5a-erfassen, Foto UC02-5a-ergebnis, Foto UC12-1b-plus, Foto UC12-1b-suche, Foto UC12-1b-verlinkt, Prototyp inkrement-3 | 5 Screens |
| FA-AUF-12 | Freigegeben | – | 3 Screens |
| FA-AUF-13 | Freigegeben | Foto UC14-entfernt | 1 Screens |
| FA-AUF-14 | Freigegeben | – | 2 Screens |
| FA-TER-01 | Freigegeben | Prototyp prototyp | 6 Screens |
| FA-TER-02 | Entwurf | Prototyp prototyp | 6 Screens |
| FA-TER-03 | Entwurf | Prototyp prototyp | 6 Screens |
| FA-TER-04 | Entwurf | – | 16 Screens |
| FA-TER-05 | Entwurf | – | 1 Screens |
| FA-TER-06 | Entwurf | – | – |
| FA-ZEI-01 | Entwurf | – | – |
| FA-ZEI-02 | Entwurf | – | – |
| FA-ZEI-03 | Entwurf | – | 1 Screens |
| FA-KON-01 | Freigegeben | – | 16 Screens |
| FA-KON-02 | Freigegeben | – | 16 Screens |
| FA-KON-03 | Freigegeben | Foto UC05-5b-formular | 15 Screens |
| FA-KON-04 | Freigegeben | Foto UC05-a-rueckfrage, Foto UC05-a-uebernommen | 14 Screens |
| FA-KON-05 | Freigegeben | – | 16 Screens |
| FA-KON-06 | Freigegeben | Foto UC05-5a-suche | 15 Screens |
| FA-KON-07 | Freigegeben | Foto UC05-c-rolle | 15 Screens |
| FA-KON-08 | Freigegeben | Foto UC05-5b-formular, Foto UC05-5b2c-schalter, Foto UC05-5b2c-verlinkt | 13 Screens |
| FA-KON-09 | Freigegeben | Foto UC05-2-suche, Foto UC05-5b-formular, Foto UC05-7-verlinkt, Foto UC05-j-hinweis | 12 Screens |
| FA-KON-10 | Freigegeben | – | 16 Screens |
| FA-KON-11 | Freigegeben | – | 16 Screens |
| FA-KON-12 | Freigegeben | – | 16 Screens |
| FA-KON-13 | Freigegeben | – | 16 Screens |
| FA-KON-14 | Freigegeben | – | 16 Screens |
| FA-KON-15 | Freigegeben | Foto UC05-h-ergaenzt, Foto UC05-h-karte | 14 Screens |
| FA-KON-16 | Freigegeben | Foto UC05-i-rueckfrage | 15 Screens |
| FA-KON-17 | Freigegeben | – | 16 Screens |
| FA-DOK-01 | Entwurf | – | – |
| FA-DOK-02 | Entwurf | – | – |
| FA-DOK-03 | Entwurf | – | – |
| FA-DOK-04 | Entwurf | – | – |
| FA-INT-01 | Entwurf | Prototyp prototyp | 9 Screens |
| FA-INT-02 | Entwurf | – | 1 Screens |
| FA-INT-03 | Entwurf | Foto UC12-1-erinnerung, Foto UC12-d-erinnerungen-app, Foto UC12-d-erinnerungen-app-1, Prototyp prototyp | 6 Screens |
| FA-INT-04 | Freigegeben | – | 11 Screens |
| FA-INT-05 | Entwurf | – | 1 Screens |
| FA-ABG-01 | Freigegeben | Foto UC16-1-ohne-ordner | – |
| FA-ABG-02 | Freigegeben | – | 1 Screens |
| FA-ABG-03 | Freigegeben | – | 1 Screens |
| FA-ABG-04 | Freigegeben | – | 1 Screens |
| FA-ABG-05 | Freigegeben | – | 1 Screens |
| FA-ABG-06 | Freigegeben | – | 1 Screens |
| FA-LOG-01 | Freigegeben | – | – |
| FA-LOG-02 | Freigegeben | – | – |
| FA-LOG-03 | Freigegeben | – | – |
| FA-LOG-04 | Freigegeben | – | – |
| FA-LOG-05 | Freigegeben | – | – |
| FA-LOG-06 | Freigegeben | – | – |
| FA-LOG-07 | Freigegeben | – | – |
| FA-LOG-08 | Freigegeben | – | – |
| FA-LOG-09 | Freigegeben | – | – |
| FA-LOG-10 | Freigegeben | – | – |
| FA-LOG-11 | Freigegeben | – | – |
| NFA-BEN-01 | Freigegeben | – | – |
| NFA-BEN-02 | Freigegeben | – | – |
| NFA-BEN-03 | Freigegeben | – | – |
| NFA-BEN-04 | Freigegeben | Prototyp prototyp | – |
| NFA-BEN-05 | Freigegeben | Prototyp inkrement-3 | – |
| NFA-BEN-06 | Freigegeben | Prototyp inkrement-3 | – |
| NFA-BEN-07 | Freigegeben | – | – |
| NFA-DAT-01 | Freigegeben | – | – |
| NFA-DAT-02 | Freigegeben | – | – |
| NFA-DAT-03 | Freigegeben | – | – |
| NFA-DAT-04 | Freigegeben | – | – |
| NFA-DAT-05 | Freigegeben | – | – |
| NFA-DAT-06 | Freigegeben | – | – |
| NFA-DAT-07 | Freigegeben | – | – |
| NFA-MEN-01 | Entwurf | – | – |
| RB-TEC-01 | Entwurf | – | – |
| RB-TEC-02 | Entwurf | – | – |
| RB-TEC-03 | Entwurf | – | – |
| RB-KI-01 | Freigegeben | – | – |
| RB-ORG-01 | Entwurf | – | – |
| RB-ORG-02 | Entwurf | – | – |
| RB-ORG-03 | Entwurf | – | – |
| RB-ORG-04 | Entwurf | – | – |
| RB-PRO-01 | Entwurf | – | – |
| RB-PRO-02 | Entwurf | – | – |
| RB-PRO-03 | Entwurf | – | – |
| RB-PRO-04 | Entwurf | – | – |
| RB-PRO-05 | Entwurf | – | – |
| RB-PRO-06 | Entwurf | – | – |
| RB-PRO-07 | Entwurf | – | – |

## Befunde der Prüfung

| Stufe | Ort | Befund |
|---|---|---|
| Warnung | Prototyp prototyp | Spec-Hinweise auf Schritte, die es nicht mehr gibt: UC-01.4a, UC-01.4a2, UC-01.6, UC-01.6a, UC-01.7, UC-01.7a, UC-01.8, UC-02.5a2, UC-02.5b1, UC-02.5b2, UC-02.7 |
| Warnung | FA-LOG-01 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-02 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-03 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-04 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-05 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-06 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-07 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-08 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-09 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-10 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Warnung | FA-LOG-11 | freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case) |
| Hinweis | Sperrliste | keine Sperrliste gesetzt (SPERRLISTE oder .sperrliste), Prüfung übersprungen |
