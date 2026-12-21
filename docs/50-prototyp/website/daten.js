window.ZIELGERADE = {
 "projekt": "Zielgerade",
 "stand": "2026-12-21",
 "anforderungen": [
  {
   "id": "FA-VOR-01",
   "text": "Die App muss mir die Möglichkeit bieten, ein **Vorhaben** mit einer Bezeichnung zu erfassen.",
   "quelle": "Q-INT-01-01",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-VOR-02",
   "text": "Die App muss mir die Möglichkeit bieten, das **Ziel** eines Vorhabens zu beschreiben.",
   "quelle": "Q-INT-01-03",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-VOR-03",
   "text": "Die App **kann** mir beim Beschreiben des Ziels **Leitfragen** anbieten, z. B. hinter einem Info-Symbol (freiwillige Hilfe, Q-INT-01-46). Externe KI ist ausgeschlossen (RB-KI-01).",
   "quelle": "Q-INT-01-03, Q-INT-01-46",
   "status": "Freigegeben",
   "usecases": [
    "UC-01",
    "UC-08"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-VOR-04",
   "text": "Die App muss mir die Möglichkeit bieten, festzuhalten, wann ein Vorhaben abgeschlossen ist (**Abschlusskriterien**).",
   "quelle": "Q-INT-01-01, Q-INT-01-02",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": [
    "DM-Abschlusskriterium"
   ]
  },
  {
   "id": "FA-VOR-05",
   "text": "Die App muss mir die Möglichkeit bieten, das **geplante Ende** eines Vorhabens festzuhalten.",
   "quelle": "Q-INT-01-01",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-VOR-06",
   "text": "Die App muss mir die Möglichkeit bieten, mehrere Vorhaben nebeneinander zu führen.",
   "quelle": "Q-INT-01-01, Q-INT-01-02",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-VOR-07",
   "text": "Die App muss mir die Möglichkeit bieten, ein Vorhaben als abgeschlossen zu kennzeichnen.",
   "quelle": "Q-INT-01-01, Q-INT-01-02",
   "status": "Entwurf",
   "usecases": [
    "UC-09"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-VOR-08",
   "text": "Die App muss Vorhaben unterschiedlicher Art (z. B. Bauvorhaben, Weiterbildung, Lehrtätigkeit, Reiseplanung) mit denselben Mitteln abbilden können, ohne Felder, die nur für eine Art gelten. ⚠️ *Der Zusatz «ohne Felder, die nur für eine Art gelten» ist ein Vorschlag des Requirements Engineers; im Review bestätigen oder streichen (A-20).*",
   "quelle": "Q-INT-01-02, A-20",
   "status": "Entwurf",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-VOR-09",
   "text": "Die App muss mir die Möglichkeit bieten, alle Angaben zu einem Vorhaben an einem Ort einzusehen. ⚠️ A-21",
   "quelle": "Q-INT-01-04, Q-INT-01-05, A-21",
   "status": "Freigegeben",
   "usecases": [
    "UC-02",
    "UC-08"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-VOR-10",
   "text": "Die App muss in der **Übersicht der Vorhaben** je Vorhaben den **Zustand** und den **Fortschritt** anzeigen. *Woran Zustand und Fortschritt gemessen werden, ist offen (F-16).* ⚠️ A-27",
   "quelle": "Q-INT-01-35, A-27",
   "status": "Entwurf",
   "usecases": [
    "UC-11"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-VOR-11",
   "text": "Die App muss die Übersicht der Vorhaben **sortiert** anzeigen, mindestens nach **Kritikalität**, **Name** und **nächstem Termin**. ⚠️ A-25",
   "quelle": "Q-INT-01-36, A-25",
   "status": "Entwurf",
   "usecases": [
    "UC-11"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-VOR-12",
   "text": "Die App muss mir die Möglichkeit bieten, die **Sortierung** der Übersicht zu **ändern**. *Standardsortierung offen (F-18).*",
   "quelle": "Q-INT-01-36",
   "status": "Entwurf",
   "usecases": [
    "UC-11"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-VOR-13",
   "text": "Die App muss mir die Möglichkeit bieten, einem Vorhaben eine **Kritikalität** zuzuordnen. ⚠️ A-26, F-15",
   "quelle": "Q-INT-01-36, A-26",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-VOR-14",
   "text": "Die App muss mir die Möglichkeit bieten, die Angaben eines Vorhabens **nachträglich zu ergänzen und zu ändern**: **Bezeichnung**, **Ziel**, **Beschreibung**, Startdatum, geplantes Ende, Abschlusskriterien und Kritikalität.",
   "quelle": "Q-INT-01-34, Q-INT-01-71",
   "status": "Freigegeben",
   "usecases": [
    "UC-08"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-VOR-15",
   "text": "Die App muss mir die Möglichkeit bieten, das **Startdatum** eines Vorhabens festzuhalten. Ein Vorhaben ist *geplant* bis zum Startdatum und *laufend* ab dem Startdatum.",
   "quelle": "Q-INT-01-44",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-VOR-16",
   "text": "Die App muss mir die Möglichkeit bieten, ein geplantes Vorhaben **manuell zu starten**. ⚠️ A-31",
   "quelle": "Q-INT-01-44, A-31",
   "status": "Freigegeben",
   "usecases": [
    "UC-08"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-VOR-17",
   "text": "Die App muss mir die Möglichkeit bieten, ein Vorhaben mit einer **Beschreibung** (freier Text) zu ergänzen. ⚠️ A-40",
   "quelle": "Q-INT-01-71, A-40",
   "status": "Freigegeben",
   "usecases": [
    "UC-01",
    "UC-08"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-VOR-18",
   "text": "Die **Bezeichnung** eines Vorhabens muss **eindeutig** sein, darf **nicht leer** sein und muss **mindestens 2 Zeichen** haben. Verletzt eine Eingabe die Regel, muss die App es beim Feld anzeigen und darf nicht speichern. ⚠️ A-38, A-39",
   "quelle": "Q-INT-01-71, A-38, A-39",
   "status": "Freigegeben",
   "usecases": [
    "UC-01",
    "UC-08"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-AUF-01",
   "text": "Die App muss mir die Möglichkeit bieten, zu einem Vorhaben **Aufgaben** zu erfassen.",
   "quelle": "Q-INT-01-02, Q-INT-01-04",
   "status": "Freigegeben",
   "usecases": [
    "UC-02"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-02",
   "text": "Die App muss mir die Möglichkeit bieten, einer Aufgabe ein **Fälligkeitsdatum** zuzuordnen. Das Fälligkeitsdatum ist freiwillig («vielleicht auch mit Fälligkeitsdatum»). ⚠️ A-22",
   "quelle": "Q-INT-01-04, A-22",
   "status": "Freigegeben",
   "usecases": [
    "UC-02",
    "UC-13"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-03",
   "text": "Die App muss mir die Möglichkeit bieten, eine Aufgabe als **erledigt** zu kennzeichnen. Erledigte Aufgaben bleiben sichtbar. ⚠️ A-01, A-44",
   "quelle": "A-01, A-44",
   "status": "Freigegeben",
   "usecases": [
    "UC-04"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-04",
   "text": "Die App muss mir die Möglichkeit bieten, eine Aufgabe mit **Kontakten** zu verknüpfen.",
   "quelle": "Q-INT-01-06",
   "status": "Entwurf",
   "usecases": [
    "UC-05"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-AUF-05",
   "text": "Die App muss mir die Möglichkeit bieten, eine Aufgabe als **Erinnerung in Apple Erinnerungen** zu führen. Eine solche Aufgabe liegt in Erinnerungen und wird **von dort gelesen**; Erinnerungen ist für sie massgebend.",
   "quelle": "Q-INT-01-56, Q-INT-01-60",
   "status": "Freigegeben",
   "usecases": [
    "UC-02",
    "UC-04",
    "UC-10",
    "UC-12",
    "UC-13",
    "UC-14"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-06",
   "text": "Die App muss mir die Möglichkeit bieten, einer Aufgabe eine **Beschreibung** zu geben. Die Beschreibung ist freiwillig.",
   "quelle": "Q-INT-01-59",
   "status": "Freigegeben",
   "usecases": [
    "UC-02",
    "UC-13"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-07",
   "text": "Die App muss mir die Möglichkeit bieten, einer Aufgabe eine **Priorität** zuzuordnen. ⚠️ A-32",
   "quelle": "Q-INT-01-59, A-32",
   "status": "Freigegeben",
   "usecases": [
    "UC-02",
    "UC-13"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-08",
   "text": "Die App muss die Aufgaben eines Vorhabens als **eine Liste** zeigen, lokale Aufgaben und Erinnerungen gemeinsam, und die beiden Arten **unterscheidbar darstellen** (Kästchen bzw. Erinnerung mit Name der Liste).",
   "quelle": "Q-INT-01-56, Q-INT-01-58, Q-INT-01-60",
   "status": "Freigegeben",
   "usecases": [
    "UC-02",
    "UC-04",
    "UC-12"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-09",
   "text": "Die App muss mir die Möglichkeit bieten, eine **lokale Aufgabe in eine Erinnerung umzuwandeln**. Dabei gehen keine Angaben verloren.",
   "quelle": "Q-INT-01-57",
   "status": "Freigegeben",
   "usecases": [
    "UC-12"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-10",
   "text": "Die App muss mir die Möglichkeit bieten, eine **Erinnerung in eine lokale Aufgabe umzuwandeln**; die Erinnerung wird danach in Erinnerungen **gelöscht**. Vorher fragt die App nach.",
   "quelle": "Q-INT-01-57, Q-INT-01-60",
   "status": "Freigegeben",
   "usecases": [
    "UC-12"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-AUF-11",
   "text": "Die App muss mir die Möglichkeit bieten, nach **bestehenden Erinnerungen zu suchen** und sie mit einem Vorhaben zu **verlinken**. **Ohne Suchbegriff** listet sie **alle** Erinnerungen auf. ⚠️ A-34, A-35, A-43",
   "quelle": "Q-INT-01-61, Q-INT-01-72, A-34, A-35, A-43",
   "status": "Freigegeben",
   "usecases": [
    "UC-12"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "FA-AUF-12",
   "text": "Die App muss mir die Möglichkeit bieten, eine **Aufgabe nachträglich zu bearbeiten**, als lokale Aufgabe wie als verknüpfte Erinnerung. ⚠️ A-36, A-37",
   "quelle": "Q-INT-01-69, A-36, A-37",
   "status": "Freigegeben",
   "usecases": [
    "UC-13"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-AUF-13",
   "text": "Die App muss mir die Möglichkeit bieten, eine **lokale Aufgabe ohne Rückfrage zu löschen**. ⚠️ A-42",
   "quelle": "Q-INT-01-70, A-42",
   "status": "Freigegeben",
   "usecases": [
    "UC-14"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-AUF-14",
   "text": "Die App muss mir die Möglichkeit bieten, eine **verknüpfte Erinnerung** aus dem Vorhaben zu **entfernen**. Vorher fragt sie, ob **nur die Verknüpfung** oder **auch die Erinnerung** in Apple Erinnerungen gelöscht werden soll; **Abbrechen** ist möglich. ⚠️ A-41",
   "quelle": "Q-INT-01-70, A-41",
   "status": "Freigegeben",
   "usecases": [
    "UC-14"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-TER-01",
   "text": "Die App muss mir die Möglichkeit bieten, zu einem Vorhaben **Termine** (z. B. Sitzungen) mit Datum und Zeit zu erfassen. *Ob die Zeit Pflicht ist (ganztägige Termine), siehe F-13.*",
   "quelle": "Q-INT-01-02, Q-INT-01-04",
   "status": "Freigegeben",
   "usecases": [
    "UC-02",
    "UC-15"
   ],
   "entitaeten": [
    "DM-Termin"
   ]
  },
  {
   "id": "FA-TER-02",
   "text": "Die App muss mir die Möglichkeit bieten, einem Termin einen **Link** (z. B. zur Online-Sitzung) zuzuordnen.",
   "quelle": "Q-INT-01-02",
   "status": "Entwurf",
   "usecases": [
    "UC-02"
   ],
   "entitaeten": [
    "DM-Termin"
   ]
  },
  {
   "id": "FA-TER-03",
   "text": "Die App muss mir die Möglichkeit bieten, zu einem Vorhaben **Fristen** (Deadlines) zu erfassen, z. B. die Einreichfrist eines Förderantrags.",
   "quelle": "Q-INT-01-02, Q-INT-01-04",
   "status": "Entwurf",
   "usecases": [
    "UC-02"
   ],
   "entitaeten": [
    "DM-Frist"
   ]
  },
  {
   "id": "FA-TER-04",
   "text": "Die App muss mir die Möglichkeit bieten, einen Termin mit **Kontakten** zu verknüpfen.",
   "quelle": "Q-INT-01-06",
   "status": "Entwurf",
   "usecases": [
    "UC-05"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-TER-05",
   "text": "Die App soll Termine und Fristen im **Apple Kalender** verfügbar machen. ⚠️ A-03",
   "quelle": "A-03",
   "status": "Entwurf",
   "usecases": [
    "UC-10"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-TER-06",
   "text": "Die App muss mir die Möglichkeit bieten, einen **Termin nachträglich zu bearbeiten** und ihn ohne Rückfrage zu **entfernen**. ⚠️ A-42",
   "quelle": "Q-INT-01-77, A-42",
   "status": "Entwurf",
   "usecases": [
    "UC-15"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-ZEI-01",
   "text": "Die App muss mir die Möglichkeit bieten, Zeit für die Umsetzung eines Vorhabens einzuplanen (**Arbeitsblöcke**).",
   "quelle": "Q-INT-01-05",
   "status": "Entwurf",
   "usecases": [
    "UC-03"
   ],
   "entitaeten": [
    "DM-Arbeitsblock"
   ]
  },
  {
   "id": "FA-ZEI-02",
   "text": "Die App muss mir die Möglichkeit bieten, die eingeplanten Arbeitsblöcke nachzulesen.",
   "quelle": "Q-INT-01-05",
   "status": "Entwurf",
   "usecases": [
    "UC-03"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-ZEI-03",
   "text": "Die App soll Arbeitsblöcke im **Apple Kalender** verfügbar machen. ⚠️ A-03",
   "quelle": "A-03",
   "status": "Entwurf",
   "usecases": [
    "UC-10"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-KON-01",
   "text": "Die App muss mir die Möglichkeit bieten, einem Vorhaben **Kontakte** zuzuordnen.",
   "quelle": "Q-INT-01-06",
   "status": "Entwurf",
   "usecases": [
    "UC-05"
   ],
   "entitaeten": [
    "DM-Beteiligung",
    "DM-Kontakt"
   ]
  },
  {
   "id": "FA-KON-02",
   "text": "Die App muss mir die Möglichkeit bieten, einen bestehenden Kontakt aus dem **Adressbuch** zu verknüpfen.",
   "quelle": "Q-INT-01-06",
   "status": "Entwurf",
   "usecases": [
    "UC-05"
   ],
   "entitaeten": [
    "DM-Kontakt"
   ]
  },
  {
   "id": "FA-KON-03",
   "text": "Die App muss mir die Möglichkeit bieten, einen Kontakt **nur in der App** zu führen, ohne ihn ins Adressbuch aufzunehmen.",
   "quelle": "Q-INT-01-06",
   "status": "Entwurf",
   "usecases": [
    "UC-05"
   ],
   "entitaeten": [
    "DM-Kontakt"
   ]
  },
  {
   "id": "FA-KON-04",
   "text": "Die App soll mir die Möglichkeit bieten, einen nur in der App geführten Kontakt ins Adressbuch zu übernehmen.",
   "quelle": "Q-INT-01-06",
   "status": "Entwurf",
   "usecases": [
    "UC-05"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-DOK-01",
   "text": "Die App muss mir die Möglichkeit bieten, **Dokumente** mit einem Vorhaben zu verlinken.",
   "quelle": "Q-INT-01-02, Q-INT-01-07",
   "status": "Entwurf",
   "usecases": [
    "UC-06"
   ],
   "entitaeten": [
    "DM-Dokumentverweis"
   ]
  },
  {
   "id": "FA-DOK-02",
   "text": "Die App kann für ein Vorhaben einen **Projektordner** in iCloud Drive oder OneDrive verwalten (anlegen, öffnen, darin ablegen).",
   "quelle": "Q-INT-01-07",
   "status": "Entwurf",
   "usecases": [
    "UC-07"
   ],
   "entitaeten": [
    "DM-Projektordner"
   ]
  },
  {
   "id": "FA-DOK-03",
   "text": "Die App muss mir die Möglichkeit bieten, **Mails** mit einem Vorhaben zu verlinken.",
   "quelle": "Q-INT-01-08",
   "status": "Entwurf",
   "usecases": [
    "UC-06"
   ],
   "entitaeten": [
    "DM-Mailverweis"
   ]
  },
  {
   "id": "FA-DOK-04",
   "text": "Die App muss Mails als Verweis führen und darf ihren Inhalt nicht kopieren. *Ausnahme laut Quelle «in ganz seltenen Fällen», siehe F-06.*",
   "quelle": "Q-INT-01-08",
   "status": "Entwurf",
   "usecases": [
    "UC-06"
   ],
   "entitaeten": [
    "DM-Mailverweis"
   ]
  },
  {
   "id": "FA-INT-01",
   "text": "Die App muss Einträge aus anderen Apps, die zu einem Vorhaben gehören (z. B. Aufgaben aus Apple Erinnerungen, Mails mit Erinnerung), **im Vorhaben zusammengeführt** anzeigen. *Für Erinnerungen geklärt: Liste des Vorhabens oder Verlinkung (FA-INT-04, FA-AUF-11); für andere Apps offen (F-20).*",
   "quelle": "Q-INT-01-38",
   "status": "Entwurf",
   "usecases": [
    "UC-10",
    "UC-12"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-INT-02",
   "text": "Die App muss **Mails, die mit einer Erinnerung versehen sind**, im zugehörigen Vorhaben mit dem Erinnerungszeitpunkt anzeigen. *Machbarkeit ungeklärt (F-19, Risiko in arc42 Kap. 11).*",
   "quelle": "Q-INT-01-38",
   "status": "Entwurf",
   "usecases": [
    "UC-10"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-INT-03",
   "text": "Die App muss mir die Möglichkeit bieten, von einem zusammengeführten Eintrag **direkt in die Ursprungs-App** zu wechseln (z. B. die Mail in Apple Mail oder die Erinnerung in Apple Erinnerungen öffnen). *Auf iOS ist das Öffnen direkt bei der Erinnerung ungeklärt (Spike, ADR-0008).* ⚠️ A-29",
   "quelle": "Q-INT-01-38, Q-INT-01-59, A-29",
   "status": "Entwurf",
   "usecases": [
    "UC-10",
    "UC-12"
   ],
   "entitaeten": []
  },
  {
   "id": "FA-INT-04",
   "text": "Die App muss zu einem Vorhaben eine **eigene Liste in Apple Erinnerungen** führen. Erinnerungen, die ich direkt in dieser Liste erfasse, erscheinen im Vorhaben. ⚠️ A-33",
   "quelle": "Q-INT-01-60, A-33",
   "status": "Freigegeben",
   "usecases": [
    "UC-08",
    "UC-12"
   ],
   "entitaeten": [
    "DM-Vorhaben"
   ]
  },
  {
   "id": "FA-INT-05",
   "text": "Die App kann **Mails** seit der letzten Suche nach **Stichworten** durchsuchen und gefundene Mails mit einem Vorhaben verknüpfen. *Vom Auftraggeber zurückgestellt (Q-INT-01-54); technisch nur über eine direkte Verbindung zum Mailserver machbar.*",
   "quelle": "Q-INT-01-54",
   "status": "Entwurf",
   "usecases": [
    "UC-10"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-BEN-01",
   "text": "Die App muss auf dem **iPhone** (Hauptgerät neben dem Mac) nutzbar sein, und zwar für alle Funktionen, auch das Erfassen. ⚠️ A-04",
   "quelle": "Q-INT-01-09, A-04",
   "status": "Freigegeben",
   "usecases": [
    "UC-01",
    "UC-02",
    "UC-12"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-BEN-02",
   "text": "Die App muss auf dem **Mac** (Hauptgerät neben dem iPhone) nutzbar sein: Alle Funktionen der ausgearbeiteten Use Cases sind dort ausführbar.",
   "quelle": "Q-INT-01-09",
   "status": "Freigegeben",
   "usecases": [
    "UC-01",
    "UC-02",
    "UC-12"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-BEN-03",
   "text": "Die App muss auf dem **iPad** nutzbar sein: Alle Funktionen der ausgearbeiteten Use Cases sind dort ausführbar.",
   "quelle": "Q-INT-01-09",
   "status": "Freigegeben",
   "usecases": [
    "UC-01",
    "UC-02",
    "UC-12"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-BEN-04",
   "text": "Ein Vorhaben (und ⚠️ A-30 auch ein Eckpunkt) muss sich in **einer einzigen Erfassungsmaske** anlegen lassen, ohne Schrittfolge mit «Weiter». Die wesentlichen Angaben stehen direkt in der Maske, optionale Angaben weiter unten (eingeklappt) oder lassen sich später ergänzen. Prüfbar: Anlegen mit Bezeichnung erfordert höchstens eine Eingabe und eine Bestätigung. ⚠️ A-28",
   "quelle": "Q-INT-01-34, A-28, A-30",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-BEN-05",
   "text": "Auf Geräten mit **genügend Platz** (iPad, Mac) muss die App den Platz **sinnvoll nutzen**: Die Vorhaben stehen **neben** dem gewählten Vorhaben, sodass man zwischen Vorhaben wechselt, ohne zurückzugehen. ⚠️ A-46",
   "quelle": "Q-INT-01-74, A-46",
   "status": "Freigegeben",
   "usecases": [
    "UC-08",
    "UC-13"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-BEN-06",
   "text": "Die Bedienung muss **geräteoptimiert** sein: auf iPhone und iPad für **Touch**, auf dem Mac für **Maus, Trackpad und Tastatur**; auf dem iPad zusätzlich für **Maus und Tastatur**, wenn sie angeschlossen sind. ⚠️ A-47",
   "quelle": "Q-INT-01-75, A-47",
   "status": "Freigegeben",
   "usecases": [
    "UC-04",
    "UC-08",
    "UC-13",
    "UC-14",
    "UC-15"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-BEN-07",
   "text": "Aufgaben müssen sich **schnell** bearbeiten lassen: häufige Änderungen (umbenennen, abhaken, Fälligkeit, Priorität) ohne Wechsel in eine andere Ansicht; alle Angaben an einem Ort. Gewählt ist die **Kombination** (F-26, Q-INT-01-77): häufige Änderungen direkt in der Zeile, alle Angaben im Inspektor.",
   "quelle": "Q-INT-01-73, Q-INT-01-74, Q-INT-01-77",
   "status": "Freigegeben",
   "usecases": [
    "UC-08",
    "UC-13",
    "UC-15"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-DAT-01",
   "text": "Die App darf Daten nur auf meinen Geräten, in meiner **iCloud** oder in meinem **OneDrive** speichern, nirgends sonst.",
   "quelle": "Q-INT-01-10",
   "status": "Freigegeben",
   "usecases": [
    "UC-01",
    "UC-02",
    "UC-12"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-DAT-02",
   "text": "Die App soll auf iPhone, iPad und Mac denselben Datenstand zeigen (**Abgleich**). ⚠️ A-05",
   "quelle": "A-05",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "NFA-DAT-03",
   "text": "Die App muss beim Wechsel auf eine neue Version alle bisherigen Daten **übernehmen**: ältere Datenstände werden automatisch auf das neue Format **migriert**, ohne Verlust. Prüfbar: Für jedes frühere Datenformat gibt es einen Test, der es fehlerfrei einliest.",
   "quelle": "Q-INT-01-48",
   "status": "Freigegeben",
   "usecases": [
    "UC-01",
    "UC-02"
   ],
   "entitaeten": []
  },
  {
   "id": "NFA-DAT-04",
   "text": "Die Verknüpfung zwischen einer Aufgabe und ihrer Erinnerung muss **sauber** sein: Beim Umwandeln entsteht zuerst das Neue und erst danach wird das Alte ersetzt; schlägt ein Schritt fehl, bleibt alles unverändert. Eine in Erinnerungen gelöschte Erinnerung entfernt die App nicht stillschweigend.",
   "quelle": "Q-INT-01-57, Q-INT-01-60",
   "status": "Freigegeben",
   "usecases": [
    "UC-04",
    "UC-08",
    "UC-12",
    "UC-13",
    "UC-14"
   ],
   "entitaeten": [
    "DM-Aufgabe"
   ]
  },
  {
   "id": "NFA-MEN-01",
   "text": "Die App muss mindestens **4–5 Vorhaben pro Jahr** bewältigen, die jeweils **sehr umfangreich** sein können. *Konkrete Grössen siehe F-05. Erst nach Klärung von F-05 freigabefähig, weil sonst nicht prüfbar.*",
   "quelle": "Q-INT-01-01",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-TEC-01",
   "text": "Zielplattformen sind **iOS, iPadOS und macOS**. Windows wird nicht benötigt.",
   "quelle": "Q-INT-01-09",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-TEC-02",
   "text": "Die Umgebung des Nutzers ist die **Apple-Welt mit iCloud**: Apple Mail, Kalender, Erinnerungen.",
   "quelle": "Q-INT-01-09",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-TEC-03",
   "text": "Dokumente liegen in **iCloud Drive oder OneDrive**.",
   "quelle": "Q-INT-01-07, Q-INT-01-10",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": [
    "DM-Dokumentverweis",
    "DM-Projektordner"
   ]
  },
  {
   "id": "RB-KI-01",
   "text": "Die App muss **ohne KI** funktionieren. Erlaubt sind nur **Apple-eigene KI-Funktionen**; externe Dienste wie Claude oder ChatGPT sind ausgeschlossen.",
   "quelle": "Q-INT-01-11",
   "status": "Freigegeben",
   "usecases": [
    "UC-01"
   ],
   "entitaeten": []
  },
  {
   "id": "RB-ORG-01",
   "text": "Es gibt **einen einzigen Nutzer**. Mehrbenutzerbetrieb und Teilen sind nicht vorgesehen.",
   "quelle": "Q-INT-01-12",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-ORG-02",
   "text": "Die App wird **für den Eigengebrauch** auf iPhone, iPad und Mac installiert.",
   "quelle": "Q-INT-01-17",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-ORG-03",
   "text": "Die App ist eine **Eigenentwicklung**.",
   "quelle": "Q-INT-01-14",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-ORG-04",
   "text": "Die App wird (zumindest zu Beginn) **gratis** angeboten; **In-App-Käufe** sind später denkbar (F-23).",
   "quelle": "Q-INT-01-53",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-PRO-01",
   "text": "Die Entwicklung ist **spec-driven**: Umgesetzt wird nur, was **freigegeben** ist. Alle Artefakte starten als Entwurf.",
   "quelle": "Q-INT-01-21, Q-INT-01-23",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-PRO-02",
   "text": "Umgesetzt wird **je Use Case** in Etappen; nach Klärung arbeitet der Agent selbständig. Änderungen an freigegebenen Use Cases werden spec-driven in Code und Tests nachgeführt.",
   "quelle": "Q-INT-01-15, Q-INT-01-26",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-PRO-03",
   "text": "Der Agent hat **keinen Zugriff auf den Mac** des Auftraggebers. Gebaut wird im Container und in der Cloud; bei Bedarf baut der Auftraggeber selbst und liefert die Protokolle.",
   "quelle": "Q-INT-01-16",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-PRO-04",
   "text": "Das Projekt ist ein **Lehrbeispiel** für agentische, spec-driven Entwicklung. Die Spezifikation muss nachvollziehbar und mit Lernenden teilbar sein.",
   "quelle": "Q-INT-01-18, Q-INT-01-28",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-PRO-05",
   "text": "Agentische **Rollen**: Requirements Engineer, Requirements Manager (Rückverfolgbarkeit), Modellierung mit **Mermaid**.",
   "quelle": "Q-INT-01-30",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-PRO-06",
   "text": "Use Cases folgen der Notation von **Cockburn** (*Writing Effective Use Cases*).",
   "quelle": "Q-INT-01-24",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  },
  {
   "id": "RB-PRO-07",
   "text": "Die echte App wird bei jeder Änderung auf GitHub **automatisch gestartet und bedient** (UI-Tests), auf dem **Mac** und im **iPhone-Simulator**.",
   "quelle": "Q-INT-01-55",
   "status": "Entwurf",
   "usecases": [],
   "entitaeten": []
  }
 ],
 "usecases": [
  {
   "id": "UC-01",
   "titel": "Vorhaben aufsetzen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "★ ausgearbeitet",
   "deckt": [
    "FA-VOR-01",
    "FA-VOR-02",
    "FA-VOR-03",
    "FA-VOR-04",
    "FA-VOR-05",
    "FA-VOR-06",
    "FA-VOR-08",
    "FA-VOR-13",
    "FA-VOR-15",
    "FA-VOR-17",
    "FA-VOR-18"
   ],
   "status": "Entwurf (v1.3, redaktionell; v1.2 freigegeben)",
   "markdown": "\n# UC-01: Vorhaben aufsetzen\n\n> **Status: Entwurf, v1.3** (Änderung von v1.2, nur redaktionell: Beispiel anonymisiert, Q-INT-01-89; Sammelfreigabe ausstehend) · v1.2: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77; Änderung von v1.1: Regel für die Bezeichnung und Beschreibung, B-48 / Q-INT-01-71, ⚠️ A-39, A-40) · v1.1: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-46 / Q-INT-01-67; Änderung von v1.0: Abbrechen ohne Rückfrage, B-44 / Q-INT-01-66) · v1.0: Freigegeben 2026-12-19 (Freigabe des Ablaufs durch den Auftraggeber, B-29 / Q-INT-01-52; die in B-29 verlangten Korrekturen sind eingearbeitet) · Baseline: Commit `8ce6601` (Git-Tag `baseline/uc-01-v1.0` noch zu setzen, siehe Inkrement 1) · Notation nach Cockburn (Fully Dressed)\n>\n> Gegenüber v0.2: nur noch **Nutzer** und **System**, keine Oberflächenbegriffe (Q-INT-01-45); **Startdatum** und Stand *geplant* / *laufend* (Q-INT-01-44); Kritikalität mit Anfangswert **hoch** (Q-INT-01-43); Leitfragen nur als freiwillige Hilfe (Q-INT-01-46). Die Schritte sind neu nummeriert.\n\n| | |\n|---|---|\n| **Ziel im Kontext** | Ich lege ein neues Vorhaben rasch an und halte fest, **was ich erreichen will** und **wann es abgeschlossen ist**, soweit ich das schon weiss; Fehlendes ergänze ich später (Q-INT-01-34). |\n| **Systemgrenze** | System Zielgerade (Black Box) |\n| **Ebene** | 🌊 Benutzerziel |\n| **Primärakteur** | Nutzer |\n| **Häufigkeit** | Etwa 4–5-mal pro Jahr (Q-INT-01-01) |\n\n## Stakeholder und Interessen\n\n- **Nutzer beim Aufsetzen:** will ein neues Vorhaben rasch festhalten, auch unterwegs auf dem iPhone (NFA-BEN-01), ohne jede Angabe einzeln bestätigen zu müssen (NFA-BEN-04).\n- **Nutzer später, gegen Ende des Vorhabens:** will erkennen können, wann das Vorhaben abgeschlossen ist. Beispiel: «wenn die Förderbeiträge verteilt und die Anlage live ist» (Q-INT-01-02).\n- **Nutzer als Dateneigentümer:** will, dass die Angaben nur auf seinen Geräten, in seiner iCloud oder höchstens in OneDrive liegen, an keine KI-Dienste gehen (NFA-DAT-01, RB-KI-01) und bei neuen Versionen der App erhalten bleiben (NFA-DAT-03).\n\n## Vorbedingungen\n\n- Das System ist auf dem verwendeten Gerät installiert.\n\n## Minimalgarantie\n\n- Bereits erfasste Vorhaben bleiben unverändert.\n- Keine Angaben verlassen die erlaubten Speicherorte (NFA-DAT-01).\n- Ein Vorhaben entsteht nur mit allen Pflichtangaben; sonst entsteht keines (Q-INT-01-42).\n\n## Erfolgsgarantie\n\n- Das Vorhaben ist mit Bezeichnung gespeichert, dazu (sofern angegeben) Ziel, Startdatum, geplantes Ende und Abschlusskriterien.\n- Das Vorhaben hat eine Kritikalität: die angegebene oder den Anfangswert *hoch* (Q-INT-01-43).\n- Das Vorhaben ist *geplant*, solange das Startdatum fehlt oder in der Zukunft liegt, und *laufend* ab dem Startdatum (Q-INT-01-44). Alle Abschlusskriterien sind *nicht erfüllt*. ⚠️ **Annahme A-23:** Anfangswerte, die das Interview nicht nennt.\n- Das Vorhaben erscheint neben den anderen Vorhaben des Nutzers (FA-VOR-06).\n\n## Auslöser\n\nDer Nutzer beginnt ein neues Vorhaben, z. B. weil ein Bauvorhaben ansteht oder eine Lehrveranstaltung neu aufgebaut werden soll (Q-INT-01-02).\n\n## Hauptszenario\n\n1. Der Nutzer wählt, ein neues Vorhaben anzulegen.\n2. Das System fordert die Angaben zum Vorhaben an: Bezeichnung (Pflicht), Ziel, Beschreibung, Startdatum, geplantes Ende, Abschlusskriterien und Kritikalität.\n3. Der Nutzer gibt die Bezeichnung und die übrigen Angaben ein, soweit er sie schon kennt.\n4. Der Nutzer bestätigt die Angaben.\n5. Das System prüft die Pflichtangaben, speichert das Vorhaben und zeigt es mit seinem Stand (*geplant* oder *laufend*) an.\n\n## Erweiterungen\n\n- **2a. Der Nutzer möchte Hilfe beim Formulieren des Ziels:**\n  - 2a1. Das System zeigt auf Wunsch Leitfragen zum Ziel (FA-VOR-03, Q-INT-01-46). Das Szenario geht bei Schritt 3 weiter.\n- **3a. Der Nutzer gibt keine Kritikalität an:**\n  - 3a1. Das System verwendet den Anfangswert *hoch* (Q-INT-01-43).\n- **3b. Der Nutzer will das Vorhaben sofort starten:**\n  - 3b1. Der Nutzer gibt als Startdatum heute an. ⚠️ **Annahme A-31:** «manuell starten» heisst, das Startdatum auf heute zu setzen.\n- **5a. Die Bezeichnung fehlt, ist kürzer als 2 Zeichen oder gehört schon einem anderen Vorhaben** (FA-VOR-18):\n  - 5a1. Das System weist beim Feld darauf hin, schon während der Eingabe, und speichert nicht. ⚠️ **Annahme A-09:** Die Bezeichnung ist die einzige Pflichtangabe. ⚠️ **Annahmen A-38, A-39:** Regel und Vergleich. Das Szenario geht bei Schritt 3 weiter.\n- **\\*a. Der Nutzer bricht das Aufsetzen jederzeit ab:**\n  - \\*a1. Das System verwirft die Eingaben ohne Rückfrage; es entsteht kein Vorhaben (A-10, geändert mit Q-INT-01-66). Der Use Case endet.\n\n## Technologie- und Datenvariationen\n\n| Angabe | Pflicht | Form | Quelle |\n|---|---|---|---|\n| Bezeichnung | ja, eindeutig, mindestens 2 Zeichen | freier Text | FA-VOR-01, FA-VOR-18, ⚠️ A-09, A-38, A-39 |\n| Beschreibung | nein | freier Text, mehrzeilig, bei den weiteren Angaben | FA-VOR-17, ⚠️ A-40 |\n| Ziel | nein; ohne Ziel gilt das Vorhaben als «Ziel noch offen» (A-08) | freier Text | FA-VOR-02 |\n| Startdatum | nein | Datum | FA-VOR-15 |\n| Geplantes Ende | nein; fehlt es, ergibt sich das Ende aus den Abschlusskriterien (A-11) | Datum | FA-VOR-05 |\n| Abschlusskriterien | nein | beliebig viele kurze Texte | FA-VOR-04 |\n| Kritikalität | nein, Anfangswert *hoch* | *hoch*, *mittel*, *tief* (A-26) | FA-VOR-13 |\n\nGerät: iPhone, iPad oder Mac (NFA-BEN-01 bis NFA-BEN-03).\n\n## Umfang Inkrement 1 (Durchstich)\n\nUmgesetzt wird das Hauptszenario mit den Erweiterungen 2a, 3a, 3b, 5a und \\*a. Gemäss Q-INT-01-49 bleiben die offenen Fragen dieses Use Case vorerst unbeantwortet; es gilt der heutige Vorschlag. Nicht in Inkrement 1: ungefähres Ende (F-12), Bearbeiten nach dem Speichern (FA-VOR-14, UC-08). FA-VOR-08 bleibt Entwurf (Vorschlag A-20).\n\n## Rückverfolgbarkeit\n\n| Art | IDs |\n|---|---|\n| Quellen | Q-INT-01-01, Q-INT-01-02, Q-INT-01-03, Q-INT-01-34, Q-INT-01-36, Q-INT-01-42, Q-INT-01-43, Q-INT-01-44, Q-INT-01-45, Q-INT-01-46, Q-INT-01-52, Q-INT-01-66, Q-INT-01-67, Q-INT-01-71, Q-INT-01-77 |\n| Anforderungen | FA-VOR-01, FA-VOR-02, FA-VOR-03, FA-VOR-04, FA-VOR-05, FA-VOR-06, FA-VOR-08, FA-VOR-13, FA-VOR-15, FA-VOR-17, FA-VOR-18, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-BEN-04, NFA-DAT-01, NFA-DAT-03, RB-KI-01 |\n| Datenmodell | DM-Vorhaben, DM-Abschlusskriterium |\n| Annahmen | A-08, A-09, A-10, A-11, A-20, A-23, A-26, A-31, A-38, A-39, A-40 |\n| Prototyp | Prototyp, Ablauf «Neues Vorhaben» (Stand vor v1.0) |\n"
  },
  {
   "id": "UC-02",
   "titel": "Eckpunkte eines Vorhabens erfassen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "★ ausgearbeitet",
   "deckt": [
    "FA-AUF-01",
    "FA-AUF-02",
    "FA-AUF-05",
    "FA-AUF-06",
    "FA-AUF-07",
    "FA-AUF-08",
    "FA-TER-01",
    "FA-TER-02",
    "FA-TER-03",
    "FA-VOR-09"
   ],
   "status": "Entwurf (v1.3, redaktionell; v1.2 freigegeben)",
   "markdown": "\n# UC-02: Eckpunkte eines Vorhabens erfassen\n\n> **Status: Freigegeben 2026-12-20, v1.2** (Freigabe durch den Auftraggeber, B-46 / Q-INT-01-67; Änderung von v1.1: Abbrechen ohne Rückfrage wie UC-01 \\*a, B-44 / Q-INT-01-66) · v1.1: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-42 / Q-INT-01-63) · v1.0 freigegeben 2026-12-19, Baseline Commit `8ce6601` (Inkrement 1) · Notation nach Cockburn (Fully Dressed)\n>\n> **Gegenüber v1.0 (für Inkrement 2):** Die Aufgabe hat zusätzlich eine **Beschreibung** und eine **Priorität** (Q-INT-01-59); der Nutzer kann sie gleich als **Erinnerung** in Apple Erinnerungen führen (Erweiterung 5a, Q-INT-01-56); neue Erweiterung 6b (kein Zugriff auf Erinnerungen). Unverändert: Hauptszenario, Termine.\n>\n> Gegenüber v0.2 (v1.0): nur **Nutzer** und **System** (Q-INT-01-45); im ersten Schritt nur **Aufgaben und Termine** in **eigenen Abschnitten**, die **Frist** später (Q-INT-01-47); Spezialfälle vorerst nicht (Q-INT-01-49). Die Schritte sind neu nummeriert.\n\n| | |\n|---|---|\n| **Ziel im Kontext** | Ich halte die wichtigsten **Eckpunkte** eines Vorhabens fest (zuerst **Aufgaben** und **Termine**), damit ich nichts übersehe und alles beim Vorhaben finde. |\n| **Systemgrenze** | System Zielgerade (Black Box) |\n| **Ebene** | 🌊 Benutzerziel |\n| **Primärakteur** | Nutzer |\n| **Häufigkeit** | Laufend während eines Vorhabens, mehrmals pro Woche (⚠️ **Annahme A-19:** Schätzung, siehe F-05) |\n\n## Stakeholder und Interessen\n\n- **Nutzer beim Erfassen:** will eine Aufgabe oder einen Termin mit wenigen Angaben festhalten, sobald er davon erfährt, auch unterwegs auf dem iPhone (NFA-BEN-01).\n- **Nutzer beim Nachschauen:** will die Aufgaben und Termine eines Vorhabens beim Vorhaben sehen (FA-VOR-09).\n- **Nutzer als Dateneigentümer:** wie in UC-01 (NFA-DAT-01, NFA-DAT-03).\n\n## Vorbedingungen\n\n- Das Vorhaben ist erfasst (UC-01).\n\n## Minimalgarantie\n\n- Das Vorhaben und seine bereits erfassten Eckpunkte bleiben unverändert.\n- Ein Eckpunkt entsteht nur mit allen Pflichtangaben (wie Q-INT-01-42 bei UC-01).\n\n## Erfolgsgarantie\n\n- Der Eckpunkt ist gespeichert, dem Vorhaben zugeordnet und beim Vorhaben im Abschnitt seiner Art sichtbar (Q-INT-01-47).\n- Eine neue Aufgabe ist *offen*. ⚠️ **Annahme A-01:** Aufgaben haben einen Stand.\n- Hat der Nutzer die Aufgabe als Erinnerung gewählt (5a), liegt sie in der Liste des Vorhabens in Apple Erinnerungen und ist im Vorhaben als Erinnerung gekennzeichnet (FA-AUF-05, FA-AUF-08).\n\n## Auslöser\n\nDer Nutzer erfährt von einer Aufgabe oder einem Termin, z. B. «Offerten vergleichen» oder «Versammlung am 27. Januar um 19 Uhr» (Q-INT-01-02).\n\n## Hauptszenario\n\n1. Der Nutzer wählt ein Vorhaben.\n2. Das System zeigt das Vorhaben mit seinen Aufgaben und Terminen, je in einem eigenen Abschnitt (Q-INT-01-47).\n3. Der Nutzer wählt, eine **Aufgabe** oder einen **Termin** hinzuzufügen. ⚠️ **Annahme A-14:** verschiedene Arten von Eckpunkten.\n4. Das System fordert die Angaben an, die zu dieser Art gehören (siehe *Datenvariationen*).\n5. Der Nutzer gibt die Angaben ein und bestätigt sie.\n6. Das System prüft die Pflichtangaben, speichert den Eckpunkt und zeigt ihn im Abschnitt seiner Art an, zeitlich geordnet. ⚠️ **Annahme A-12:** nach Datum, Aufgaben ohne Datum am Schluss.\n\nDer Nutzer wiederholt die Schritte 3–6, bis alle bekannten Eckpunkte erfasst sind.\n\n## Erweiterungen\n\n- **5a. Der Nutzer wählt, die Aufgabe in Apple Erinnerungen zu führen** (Q-INT-01-56):\n  - 5a1. Das System legt sie beim Speichern in Schritt 6 als Erinnerung in der Liste des Vorhabens an, wie in UC-12 Schritt 2–4 beschrieben. Ohne diese Wahl bleibt die Aufgabe eine lokale Aufgabe.\n- **6a. Eine Pflichtangabe fehlt** (Bezeichnung; beim Termin Datum und Zeit):\n  - 6a1. Das System weist darauf hin und speichert nicht. ⚠️ **Annahme A-13:** welche Angaben Pflicht sind. Das Szenario geht bei Schritt 5 weiter.\n- **6b. Das System darf nicht auf Apple Erinnerungen zugreifen** (nur bei 5a):\n  - 6b1. Wie UC-12 Erweiterung 2a: Das System erklärt, wofür es den Zugriff braucht, und bittet darum. Erlaubt der Nutzer ihn nicht, bietet das System an, die Aufgabe als lokale Aufgabe zu speichern; sonst bleibt die Erfassung offen.\n- **\\*a. Der Nutzer bricht die Erfassung ab:**\n  - \\*a1. Wie UC-01 \\*a: Das System verwirft die Eingaben ohne Rückfrage; es entsteht kein Eckpunkt (A-10, Q-INT-01-66). Der Use Case endet.\n\n## Technologie- und Datenvariationen\n\n| Art | Angaben | Quelle |\n|---|---|---|\n| **Aufgabe** | Bezeichnung (Pflicht, in Erinnerungen «Titel»); Beschreibung (freiwillig); Fälligkeitsdatum (freiwillig, A-22); Priorität (*keine*, *tief*, *mittel*, *hoch*; Anfangswert *keine*, ⚠️ A-32); als Erinnerung führen (ja/nein, Anfangswert nein) | FA-AUF-01, FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07 |\n| **Termin** | Bezeichnung (Pflicht); Beginn mit Datum und Zeit (Pflicht) | FA-TER-01 |\n\nGerät: iPhone, iPad oder Mac (NFA-BEN-01 bis NFA-BEN-03).\n\n## Umfang Inkrement 2\n\nNeu umgesetzt werden die Angaben Beschreibung und Priorität sowie die Erweiterungen 5a und 6b. Die Aufgaben erscheinen als eine Liste, lokale Aufgaben und Erinnerungen unterscheidbar (FA-AUF-08, UC-12). Die Daten von Inkrement 1 werden übernommen (NFA-DAT-03).\n\n## Umfang Inkrement 1 (Durchstich)\n\nUmgesetzt wird das Hauptszenario für **Aufgaben und Termine** mit den Erweiterungen 6a und \\*a (Q-INT-01-47, Q-INT-01-49).\n\n**Später**, je nach Freigabe eines nächsten Inkrements: **Fristen** (FA-TER-03), Link zur Online-Sitzung (FA-TER-02, A-24), Ende und Ort des Termins (A-13), eine **gemeinsame zeitliche Ansicht** aller Eckpunkte (Q-INT-01-47), ganztägige Termine (F-13). Die Daten von Inkrement 1 werden dabei übernommen (NFA-DAT-03).\n\nNicht Teil dieses Use Case: Kontakte zuordnen (UC-05), Aufgabe erledigen (UC-04), Aufgaben umwandeln und bestehende Erinnerungen verlinken (UC-12), Einträge aus anderen Apps zusammenführen (UC-10, FA-INT-01 bis FA-INT-03).\n\n## Rückverfolgbarkeit\n\n| Art | IDs |\n|---|---|\n| Quellen | Q-INT-01-02, Q-INT-01-04, Q-INT-01-45, Q-INT-01-47, Q-INT-01-49, Q-INT-01-52, Q-INT-01-56, Q-INT-01-59, Q-INT-01-63, Q-INT-01-66, Q-INT-01-67 |\n| Anforderungen | FA-AUF-01, FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07, FA-AUF-08, FA-TER-01, FA-TER-02, FA-TER-03, FA-VOR-09, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-DAT-01, NFA-DAT-03 |\n| Datenmodell | DM-Vorhaben, DM-Aufgabe, DM-Termin, DM-Frist |\n| Annahmen | A-01, A-10, A-12, A-13, A-14, A-19, A-22, A-24, A-32 |\n| Prototyp | Prototyp, Ablauf «Eckpunkt hinzufügen» (Stand vor v1.0) |\n"
  },
  {
   "id": "UC-03",
   "titel": "Arbeitszeit für ein Vorhaben einplanen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "identifiziert",
   "deckt": [
    "FA-ZEI-01",
    "FA-ZEI-02"
   ],
   "status": "Entwurf"
  },
  {
   "id": "UC-04",
   "titel": "Aufgabe erledigen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "★ ausgearbeitet",
   "deckt": [
    "FA-AUF-03",
    "FA-AUF-05",
    "FA-AUF-08"
   ],
   "status": "Entwurf (v1.1, redaktionell; v1.0 freigegeben)",
   "markdown": "\n# UC-04: Aufgabe erledigen\n\n> **Status: Freigegeben 2026-12-20, v1.0** (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77) · Notation nach Cockburn (Fully Dressed) · Grundlage: A-01; vorgeschlagen für Inkrement 3, weil Bearbeiten ohne Abhaken unvollständig wäre (B-49)\n\n| | |\n|---|---|\n| **Ziel im Kontext** | Ich hake eine erledigte Aufgabe ab und sehe, was im Vorhaben noch offen ist. |\n| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem |\n| **Ebene** | 🌊 Benutzerziel |\n| **Primärakteur** | Nutzer |\n| **Sekundärakteur** | Apple Erinnerungen (Stand «erledigt» verknüpfter Erinnerungen) |\n| **Häufigkeit** | Oft |\n\n## Stakeholder und Interessen\n\n- **Nutzer im Alltag:** will mit einem Tipp oder Klick abhaken, auf jedem Gerät (NFA-BEN-06).\n- **Nutzer beim Überblicken:** will sehen, was erledigt ist, ohne dass es die offenen Aufgaben verdeckt (A-44).\n\n## Vorbedingungen\n\n- Das Vorhaben hat mindestens eine Aufgabe.\n\n## Minimalgarantie\n\n- Schlägt das Speichern in Apple Erinnerungen fehl, bleibt der Stand der Aufgabe wie vorher (NFA-DAT-04).\n\n## Erfolgsgarantie\n\n- Die Aufgabe ist *erledigt*, im Vorhaben und bei einer Erinnerung auch in Apple Erinnerungen.\n\n## Auslöser\n\nDer Nutzer hat eine Aufgabe erledigt, z. B. «Offerten vergleichen».\n\n## Hauptszenario\n\n1. Der Nutzer hakt eine offene Aufgabe ab.\n2. Das System kennzeichnet die Aufgabe als erledigt und zeigt sie durchgestrichen am Ende der Aufgabenliste an. ⚠️ **Annahme A-44.**\n\n## Erweiterungen\n\n- **1a. Der Nutzer hakt eine erledigte Aufgabe nochmals ab:**\n  - 1a1. Das System macht sie wieder offen und zeigt sie wieder bei den offenen Aufgaben.\n- **2a. Die Aufgabe ist eine Erinnerung:**\n  - 2a1. Das System setzt «erledigt» in Apple Erinnerungen und erst danach im Vorhaben. Schlägt das fehl, meldet es das System, und die Aufgabe bleibt offen (NFA-DAT-04).\n- **\\*a. Eine verknüpfte Erinnerung wird in Apple Erinnerungen abgehakt:**\n  - \\*a1. Das System zeigt sie beim nächsten Lesen als erledigt an (UC-12 \\*a).\n\n## Technologie- und Datenvariationen\n\n**Geräte** (NFA-BEN-06, ⚠️ A-47): Tippen bzw. Klicken auf das Kästchen; auf iPhone und iPad zusätzlich nach rechts wischen; Mac: Leertaste oder ⌘↩ bei gewählter Aufgabe. Die Kästchen unterscheiden die Arten wie bisher: eckig lokal, rund Erinnerung (FA-AUF-08).\n\n## Rückverfolgbarkeit\n\n| Art | IDs |\n|---|---|\n| Quellen | Q-INT-01-77, Q-INT-01-56, Q-INT-01-68 |\n| Anforderungen | FA-AUF-03, FA-AUF-05, FA-AUF-08, NFA-BEN-06, NFA-DAT-04 |\n| Datenmodell | DM-Aufgabe |\n| Annahmen | A-01, A-44, A-47 |\n"
  },
  {
   "id": "UC-05",
   "titel": "Kontakt einem Vorhaben zuordnen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "identifiziert",
   "deckt": [
    "FA-KON-01",
    "FA-KON-02",
    "FA-KON-03",
    "FA-KON-04",
    "FA-AUF-04",
    "FA-TER-04"
   ],
   "status": "Entwurf"
  },
  {
   "id": "UC-06",
   "titel": "Dokument oder Mail verlinken",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "identifiziert",
   "deckt": [
    "FA-DOK-01",
    "FA-DOK-03",
    "FA-DOK-04"
   ],
   "status": "Entwurf"
  },
  {
   "id": "UC-07",
   "titel": "Projektordner verwalten",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "identifiziert",
   "deckt": [
    "FA-DOK-02"
   ],
   "status": "Entwurf"
  },
  {
   "id": "UC-08",
   "titel": "Vorhaben einsehen, bearbeiten und starten",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "★ ausgearbeitet",
   "deckt": [
    "FA-VOR-03",
    "FA-VOR-09",
    "FA-VOR-14",
    "FA-VOR-16",
    "FA-VOR-17",
    "FA-VOR-18",
    "FA-INT-04"
   ],
   "status": "Entwurf (v1.1, redaktionell; v1.0 freigegeben)",
   "markdown": "\n# UC-08: Vorhaben einsehen, bearbeiten und starten\n\n> **Status: Entwurf, v1.1** (Änderung von v1.0, nur redaktionell: Beispiel anonymisiert, Q-INT-01-89; Sammelfreigabe ausstehend) · v1.0: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77) · Notation nach Cockburn (Fully Dressed) · Grundlage: B-48 (Q-INT-01-71), Q-INT-01-34, Q-INT-01-44 · Bisher nur identifiziert und im Prototyp skizziert\n\n| | |\n|---|---|\n| **Ziel im Kontext** | Ich halte die Angaben eines Vorhabens aktuell: Ich schärfe die Bezeichnung, formuliere das Ziel nach, ergänze eine Beschreibung oder verschiebe das geplante Ende, sobald ich mehr weiss (Q-INT-01-34, Q-INT-01-71). |\n| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem (Liste des Vorhabens) |\n| **Ebene** | 🌊 Benutzerziel |\n| **Primärakteur** | Nutzer |\n| **Sekundärakteur** | Apple Erinnerungen (Liste des Vorhabens, A-45) |\n| **Häufigkeit** | Gelegentlich, vor allem in den ersten Wochen eines Vorhabens |\n\n## Stakeholder und Interessen\n\n- **Nutzer beim Aufsetzen:** will beim Anlegen nicht alles wissen müssen und Fehlendes später ergänzen (Q-INT-01-34).\n- **Nutzer beim Wiederfinden:** will jedes Vorhaben an seiner Bezeichnung eindeutig erkennen, in der App wie in Apple Erinnerungen (Q-INT-01-71, A-33).\n- **Nutzer als Dateneigentümer:** will, dass beim Ändern nichts verloren geht (NFA-DAT-03, NFA-DAT-04).\n\n## Vorbedingungen\n\n- Das Vorhaben ist erfasst (UC-01).\n\n## Minimalgarantie\n\n- Schlägt das Speichern fehl oder bricht der Nutzer ab, bleiben alle Angaben wie vorher.\n- Es gibt nie zwei Vorhaben mit derselben Bezeichnung (FA-VOR-18).\n\n## Erfolgsgarantie\n\n- Das Vorhaben hat die neuen Angaben; Aufgaben und Termine bleiben unverändert.\n- Der Stand (*geplant* oder *laufend*) entspricht dem Startdatum (FA-VOR-15).\n- Wurde die Bezeichnung geändert, trägt die Liste des Vorhabens in Apple Erinnerungen dieselbe Bezeichnung. ⚠️ **Annahme A-45** (Vorschlag zu F-21).\n\n## Auslöser\n\nDer Nutzer weiss mehr über sein Vorhaben, z. B. ist das Ziel der Renovation jetzt «Raum bis Ende Mai nutzbar», oder die Bezeichnung soll kürzer werden.\n\n## Hauptszenario\n\n1. Der Nutzer wählt ein Vorhaben. Das System zeigt alle Angaben an einem Ort (FA-VOR-09).\n2. Der Nutzer wählt, die Angaben zu bearbeiten.\n3. Das System zeigt die Angaben mit ihren aktuellen Werten: Bezeichnung, Ziel, Beschreibung, Startdatum, geplantes Ende, Abschlusskriterien und Kritikalität (FA-VOR-14).\n4. Der Nutzer ändert eine oder mehrere Angaben.\n5. Das System prüft die Bezeichnung **schon während der Eingabe**: nicht leer, mindestens 2 Zeichen, eindeutig (FA-VOR-18). ⚠️ **Annahme A-38.**\n6. Der Nutzer bestätigt.\n7. Das System speichert die Angaben und zeigt das Vorhaben mit den neuen Angaben und seinem Stand an.\n\n## Erweiterungen\n\n- **4a. Der Nutzer ändert nur rasch die Bezeichnung oder das Ziel:**\n  - 4a1. Der Nutzer ändert die Angabe direkt in der Ansicht des Vorhabens (NFA-BEN-07); das Verlassen des Feldes gilt als Bestätigung. Weiter bei Schritt 5.\n- **4b. Der Nutzer möchte Hilfe beim Formulieren des Ziels:**\n  - 4b1. Wie UC-01 2a: Das System zeigt auf Wunsch Leitfragen (FA-VOR-03).\n- **4c. Der Nutzer will ein geplantes Vorhaben jetzt starten** (FA-VOR-16):\n  - 4c1. Der Nutzer setzt das Startdatum auf heute. ⚠️ **Annahme A-31.** Weiter bei Schritt 6.\n- **5a. Die Bezeichnung ist leer oder kürzer als 2 Zeichen:**\n  - 5a1. Das System zeigt beim Feld «Mindestens 2 Zeichen» und lässt nicht speichern. Weiter bei Schritt 4.\n- **5b. Ein anderes Vorhaben hat bereits diese Bezeichnung:**\n  - 5b1. Das System zeigt beim Feld, welches Vorhaben die Bezeichnung schon trägt, und lässt nicht speichern. Weiter bei Schritt 4.\n- **7a. Die Bezeichnung wurde geändert und das Vorhaben hat eine Liste in Apple Erinnerungen:**\n  - 7a1. Das System benennt die Liste mit um (A-45). Gelingt das nicht, speichert es die Angaben trotzdem und meldet, dass die Liste ihren alten Namen behält.\n- **\\*a. Der Nutzer bricht ab:**\n  - \\*a1. Das System verwirft die Änderungen ohne Rückfrage, wie UC-01 \\*a (Q-INT-01-66).\n\n## Technologie- und Datenvariationen\n\n| Angabe | Pflicht | Form | Quelle |\n|---|---|---|---|\n| Bezeichnung | ja, eindeutig, mindestens 2 Zeichen | freier Text | FA-VOR-01, FA-VOR-18, ⚠️ A-38 |\n| Ziel | nein | freier Text | FA-VOR-02 |\n| Beschreibung | nein | freier Text, mehrzeilig | FA-VOR-17, ⚠️ A-40 |\n| Startdatum, geplantes Ende | nein | Datum | FA-VOR-15, FA-VOR-05 |\n| Abschlusskriterien | nein | beliebig viele kurze Texte | FA-VOR-04 |\n| Kritikalität | ja, Anfangswert *hoch* | *hoch*, *mittel*, *tief* | FA-VOR-13 |\n\n**Geräte** (NFA-BEN-05, NFA-BEN-06): Auf iPad und Mac steht das Vorhaben neben der Seitenleiste mit allen Vorhaben; die Bezeichnung lässt sich im Kopf der Ansicht direkt ändern. Auf dem iPhone öffnet «Bearbeiten» ein Blatt mit allen Angaben. Mac: ⌘E bearbeiten, ↩ sichern, Esc abbrechen.\n\n## Rückverfolgbarkeit\n\n| Art | IDs |\n|---|---|\n| Quellen | Q-INT-01-77, Q-INT-01-34, Q-INT-01-44, Q-INT-01-68, Q-INT-01-71, Q-INT-01-66 |\n| Anforderungen | FA-VOR-09, FA-VOR-14, FA-VOR-16, FA-VOR-17, FA-VOR-18, FA-VOR-03, FA-INT-04, NFA-BEN-05, NFA-BEN-06, NFA-BEN-07, NFA-DAT-04 |\n| Datenmodell | DM-Vorhaben, DM-Abschlusskriterium |\n| Annahmen | A-31, A-33, A-38, A-40, A-45 |\n"
  },
  {
   "id": "UC-09",
   "titel": "Vorhaben abschliessen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "identifiziert",
   "deckt": [
    "FA-VOR-07"
   ],
   "status": "Entwurf"
  },
  {
   "id": "UC-10",
   "titel": "Vorhaben mit anderen Apps zusammenführen (Kalender, Erinnerungen, Mail) ⚠️ A-02, A-03, A-29",
   "ebene": "🐟 Teilfunktion",
   "ausarbeitung": "identifiziert, im Prototyp skizziert",
   "deckt": [
    "FA-AUF-05",
    "FA-TER-05",
    "FA-ZEI-03",
    "FA-INT-01",
    "FA-INT-02",
    "FA-INT-03",
    "FA-INT-05"
   ],
   "status": "Entwurf"
  },
  {
   "id": "UC-11",
   "titel": "Vorhaben überblicken (Zustand, Fortschritt, Sortierung)",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "identifiziert, im Prototyp skizziert",
   "deckt": [
    "FA-VOR-10",
    "FA-VOR-11",
    "FA-VOR-12"
   ],
   "status": "Entwurf"
  },
  {
   "id": "UC-12",
   "titel": "Aufgaben mit Apple Erinnerungen verknüpfen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "★ ausgearbeitet",
   "deckt": [
    "FA-AUF-05",
    "FA-AUF-08",
    "FA-AUF-09",
    "FA-AUF-10",
    "FA-AUF-11",
    "FA-INT-01",
    "FA-INT-03",
    "FA-INT-04"
   ],
   "status": "Freigegeben (v1.1)",
   "markdown": "\n# UC-12: Aufgaben mit Apple Erinnerungen verknüpfen\n\n> **Status: Freigegeben 2026-12-20, v1.1** (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77; Änderung von v1.0: ohne Suchbegriff alle Erinnerungen auflisten, B-48 / Q-INT-01-72, ⚠️ A-43; Entfernen siehe UC-14) · v1.0: Freigegeben 2026-12-20 (Freigabe durch den Auftraggeber, B-42 / Q-INT-01-63) · Notation nach Cockburn (Fully Dressed) · Grundlage: freigegebener Vorschlag B-39 (Q-INT-01-60) und B-38, B-40\n\n| | |\n|---|---|\n| **Ziel im Kontext** | Ich führe jede Aufgabe eines Vorhabens dort, wo sie hingehört: als **Erinnerung** in Apple Erinnerungen, wenn ich daran erinnert werden will, oder **nur im Vorhaben** als Eintrag zum Abhaken. Ich kann jederzeit wechseln, ohne etwas doppelt zu führen oder zu verlieren (Q-INT-01-56, Q-INT-01-57). |\n| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem |\n| **Ebene** | 🌊 Benutzerziel |\n| **Primärakteur** | Nutzer |\n| **Sekundärakteur** | Apple Erinnerungen (liefert und speichert die Erinnerungen) |\n| **Häufigkeit** | Gelegentlich, wenn sich zeigt, dass eine Aufgabe eine Erinnerung braucht oder nicht mehr |\n\n## Stakeholder und Interessen\n\n- **Nutzer beim Planen:** will Aufgaben mit Erinnerung in der gewohnten Erinnerungen-App sehen (Benachrichtigung, Siri, alle Geräte) und trotzdem alles beim Vorhaben finden (Q-INT-01-56).\n- **Nutzer beim Nachschauen:** will auf einen Blick erkennen, welche Aufgabe eine Erinnerung ist und welche nur im Vorhaben liegt (Q-INT-01-58).\n- **Nutzer als Dateneigentümer:** will, dass nichts verloren geht und nichts stillschweigend verschwindet (NFA-DAT-04); die Daten bleiben bei Apple und in iCloud (NFA-DAT-01).\n\n## Vorbedingungen\n\n- Das Vorhaben ist erfasst (UC-01) und hat mindestens eine Aufgabe (UC-02), ausser bei Erweiterung 1b.\n\n## Minimalgarantie\n\n- Jede Aufgabe existiert danach genau einmal: entweder als lokale Aufgabe oder als Erinnerung. Schlägt ein Schritt fehl, bleibt alles wie vorher (NFA-DAT-04).\n- Erinnerungen, die nicht zum Vorhaben gehören, bleiben unverändert.\n\n## Erfolgsgarantie\n\n- Die Aufgabe liegt als Erinnerung in der Liste des Vorhabens in Apple Erinnerungen und ist im Vorhaben als Erinnerung gekennzeichnet, am selben Platz wie vorher (FA-AUF-08, FA-AUF-09).\n- Die Erinnerung verweist zurück auf das Vorhaben; Änderungen in Erinnerungen zeigt das System im Vorhaben an (FA-AUF-05).\n\n## Auslöser\n\nDer Nutzer will bei einer Aufgabe erinnert werden, z. B. «Offerten vergleichen» bis Freitag.\n\n## Hauptszenario: lokale Aufgabe zur Erinnerung machen\n\n1. Der Nutzer wählt bei einer lokalen Aufgabe, sie in Apple Erinnerungen zu führen.\n2. Das System legt in der **Liste des Vorhabens** in Erinnerungen eine Erinnerung mit allen Angaben der Aufgabe an (siehe *Datenvariationen*) und vermerkt darin einen **Rückverweis** auf die Aufgabe. Gibt es die Liste noch nicht, legt das System sie an. ⚠️ **Annahme A-33:** Name der Liste und Zeitpunkt.\n3. Erst wenn die Erinnerung gespeichert ist, ersetzt das System die lokale Aufgabe durch die Verknüpfung, am selben Platz in der Liste (NFA-DAT-04).\n4. Das System zeigt die Aufgabe als Erinnerung gekennzeichnet an, mit dem Namen der Liste (FA-AUF-08).\n\n## Erweiterungen\n\n- **1a. Der Nutzer wählt bei einer Erinnerung, sie nur im Vorhaben zu führen** (FA-AUF-10):\n  - 1a1. Das System weist darauf hin, dass die Erinnerung in Apple Erinnerungen gelöscht wird und Angaben verloren gehen, die nur Erinnerungen kennt (z. B. Unteraufgaben, Ort, Anhänge), und fragt nach.\n  - 1a2. Der Nutzer bestätigt. *(Lehnt er ab, bleibt alles unverändert.)*\n  - 1a3. Das System übernimmt die Angaben als lokale Aufgabe am selben Platz und löscht erst danach die Erinnerung in Erinnerungen. Das Szenario endet.\n- **1b. Der Nutzer will eine bestehende Erinnerung mit dem Vorhaben verlinken** (FA-AUF-11, Q-INT-01-61):\n  - 1b1. Das System zeigt **alle offenen Erinnerungen** aus allen Listen, nach Liste gruppiert, jeweils mit Fälligkeit (Q-INT-01-72). ⚠️ **Annahme A-43.**\n  - 1b2. Der Nutzer gibt ein Stichwort ein; das System zeigt nur noch die passenden Erinnerungen. ⚠️ **Annahme A-35:** Suche und Anzeige. *(Ohne Stichwort weiter bei 1b3.)*\n  - 1b3. Der Nutzer wählt eine oder mehrere Erinnerungen.\n  - 1b4. Das System verknüpft sie mit dem Vorhaben und zeigt sie in seiner Aufgabenliste an. Die Erinnerungen bleiben in ihren bisherigen Listen. ⚠️ **Annahme A-34.** Das Szenario endet.\n- **2a. Das System darf nicht auf Apple Erinnerungen zugreifen:**\n  - 2a1. Das System erklärt, wofür es den Zugriff braucht, und bittet darum.\n  - 2a2. Erlaubt der Nutzer den Zugriff nicht, bleibt die Aufgabe lokal; das System zeigt, wo sich der Zugriff später erlauben lässt. Das Szenario endet.\n- **2b. Das Speichern in Erinnerungen schlägt fehl:**\n  - 2b1. Das System meldet es; die lokale Aufgabe bleibt unverändert (NFA-DAT-04). Das Szenario endet.\n- **\\*a. Eine verknüpfte Erinnerung wurde in Apple Erinnerungen geändert** (z. B. abgehakt, verschoben):\n  - \\*a1. Das System zeigt beim nächsten Lesen den Stand aus Erinnerungen an; Erinnerungen ist massgebend (FA-AUF-05).\n- **\\*b. Eine verknüpfte Erinnerung wurde in Apple Erinnerungen gelöscht:**\n  - \\*b1. Das System entfernt sie nicht stillschweigend, sondern kennzeichnet sie als «in Erinnerungen nicht mehr gefunden» (NFA-DAT-04).\n  - \\*b2. Der Nutzer wählt, sie als lokale Aufgabe zu behalten oder sie zu entfernen.\n- **\\*c. Der Nutzer erfasst eine Erinnerung direkt in der Liste des Vorhabens in Apple Erinnerungen:**\n  - \\*c1. Das System zeigt sie beim nächsten Lesen in der Aufgabenliste des Vorhabens an (FA-INT-04).\n- **\\*d. Der Nutzer will eine Erinnerung in der Erinnerungen-App öffnen** (FA-INT-03, Q-INT-01-59):\n  - \\*d1. Das System öffnet die Erinnerungen-App, nach Möglichkeit direkt bei dieser Erinnerung (siehe *Technologievariationen*).\n\n## Technologie- und Datenvariationen\n\n| Angabe in Zielgerade | in Apple Erinnerungen | Bemerkung |\n|---|---|---|\n| Bezeichnung | Titel | |\n| Beschreibung | Notizen | |\n| Fälligkeitsdatum | Datum (ohne Uhrzeit) | |\n| Priorität *keine / tief / mittel / hoch* | Priorität *keine / niedrig / mittel / hoch* | ⚠️ A-32 |\n| Stand *offen / erledigt* | erledigt (ja/nein) | |\n| Verknüpfung | geräteübergreifende Kennung der Erinnerung; Rückverweis im URL-Feld | ADR-0008 |\n\n**Darstellung** (Q-INT-01-58, FA-AUF-08): Eine lokale Aufgabe hat ein **eckiges Kästchen**. Eine Erinnerung hat ein **rundes Kästchen** wie in Apple Erinnerungen, eine **Glocke** und den **Namen ihrer Liste**.\n\n**Geräte:** iPhone, iPad und Mac (NFA-BEN-01 bis NFA-BEN-03). Lesen, Anlegen, Ändern und Löschen von Erinnerungen geht auf allen drei. Das Öffnen der Erinnerungen-App **direkt bei einer Erinnerung** (\\*d1) ist auf dem Mac wahrscheinlich, auf iPhone und iPad ungeklärt; ein Spike klärt das vor der Umsetzung (ADR-0008). Geht es dort nicht, öffnet das System die Erinnerungen-App bei der Liste des Vorhabens oder allgemein.\n\n## Umfang Inkrement 2\n\nUmgesetzt werden das Hauptszenario und die Erweiterungen 1a, 2a, 2b, \\*a, \\*b, \\*c und \\*d. Die Erweiterung **1b** (bestehende Erinnerungen suchen und verlinken) folgt **im Anschluss** als zweiter Schritt desselben Inkrements (Q-INT-01-61).\n\n**Später:** Angaben einer Aufgabe in Zielgerade bearbeiten (UC-13), abhaken (UC-04) und entfernen (UC-14), Liste beim Umbenennen oder Abschliessen des Vorhabens (F-21, F-22), Kalender und Mail (UC-10).\n\n## Rückverfolgbarkeit\n\n| Art | IDs |\n|---|---|\n| Quellen | Q-INT-01-38, Q-INT-01-56, Q-INT-01-57, Q-INT-01-58, Q-INT-01-59, Q-INT-01-60, Q-INT-01-61, Q-INT-01-63, Q-INT-01-72, Q-INT-01-77 |\n| Anforderungen | FA-AUF-05, FA-AUF-08, FA-AUF-09, FA-AUF-10, FA-AUF-11, FA-INT-01, FA-INT-03, FA-INT-04, NFA-BEN-01, NFA-BEN-02, NFA-BEN-03, NFA-DAT-01, NFA-DAT-04 |\n| Datenmodell | DM-Vorhaben, DM-Aufgabe |\n| Annahmen | A-32, A-33, A-34, A-35, A-43 |\n| Architektur | ADR-0008 |\n"
  },
  {
   "id": "UC-13",
   "titel": "Aufgabe bearbeiten",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "★ ausgearbeitet",
   "deckt": [
    "FA-AUF-02",
    "FA-AUF-05",
    "FA-AUF-06",
    "FA-AUF-07",
    "FA-AUF-12"
   ],
   "status": "Entwurf (v1.1, redaktionell; v1.0 freigegeben)",
   "markdown": "\n# UC-13: Aufgabe bearbeiten\n\n> **Status: Freigegeben 2026-12-20, v1.0** (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77) · Notation nach Cockburn (Fully Dressed) · Grundlage: B-48 (Q-INT-01-69, Q-INT-01-73) · Form der Bearbeitung: Variante C (F-26, Q-INT-01-77)\n\n| | |\n|---|---|\n| **Ziel im Kontext** | Ich passe eine Aufgabe an, sobald sich etwas ändert: Bezeichnung schärfen, Beschreibung ergänzen, Fälligkeit verschieben, Priorität anpassen. Dabei ist es egal, ob die Aufgabe nur im Vorhaben liegt oder als Erinnerung in Apple Erinnerungen (Q-INT-01-69). |\n| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem |\n| **Ebene** | 🌊 Benutzerziel |\n| **Primärakteur** | Nutzer |\n| **Sekundärakteur** | Apple Erinnerungen (speichert die Änderungen verknüpfter Erinnerungen) |\n| **Häufigkeit** | Oft, mehrmals pro Woche während eines laufenden Vorhabens |\n\n## Stakeholder und Interessen\n\n- **Nutzer unterwegs auf dem iPhone:** will mit dem Daumen rasch eine Fälligkeit verschieben oder eine Bezeichnung korrigieren, ohne sich durch Masken zu klicken (NFA-BEN-06, NFA-BEN-07).\n- **Nutzer am Mac oder iPad:** will mehrere Aufgaben nacheinander durchgehen und dabei alle Angaben sehen, ohne dass sich jedes Mal ein Fenster öffnet und schliesst; mit Maus und Tastatur (NFA-BEN-05, NFA-BEN-06).\n- **Nutzer als Dateneigentümer:** will, dass eine Änderung an einer Erinnerung auch in Apple Erinnerungen ankommt (Benachrichtigung zur richtigen Zeit) und dass nichts verloren geht, was nur Erinnerungen kennt (FA-AUF-05, NFA-DAT-04).\n\n## Vorbedingungen\n\n- Das Vorhaben hat mindestens eine Aufgabe (UC-02, UC-12).\n\n## Minimalgarantie\n\n- Schlägt das Speichern fehl, bleiben die bisherigen Angaben der Aufgabe erhalten, im Vorhaben wie in Apple Erinnerungen (NFA-DAT-04).\n- Angaben, die nur Apple Erinnerungen kennt (Unteraufgaben, Ort, Anhänge, Uhrzeit), bleiben unverändert. ⚠️ **Annahme A-37.**\n\n## Erfolgsgarantie\n\n- Die Aufgabe hat die neuen Angaben, am selben Platz in der Liste und mit derselben Art (lokal oder Erinnerung).\n- Ist die Aufgabe eine Erinnerung, sind die Änderungen auch in Apple Erinnerungen gespeichert (FA-AUF-05).\n\n## Auslöser\n\nEtwas an einer Aufgabe ändert sich, z. B. «Offerten vergleichen» verschiebt sich auf nächste Woche, weil eine Offerte fehlt.\n\n## Hauptszenario\n\n1. Der Nutzer wählt eine Aufgabe zum Bearbeiten. ⚠️ **Annahme A-36:** gilt für beide Arten von Aufgaben.\n2. Das System zeigt die bearbeitbaren Angaben der Aufgabe mit ihren aktuellen Werten: Bezeichnung, Beschreibung, Fälligkeit und Priorität (A-37), dazu die Art der Aufgabe (lokal oder Erinnerung mit Liste).\n3. Der Nutzer ändert eine oder mehrere Angaben.\n4. Der Nutzer bestätigt die Änderung.\n5. Das System prüft, dass die Bezeichnung nicht leer ist, speichert die Änderung und zeigt die Aufgabe mit den neuen Angaben an.\n\n## Erweiterungen\n\n- **3a. Der Nutzer ändert nur rasch eine einzelne Angabe** (Bezeichnung, Fälligkeit, Priorität):\n  - 3a1. Der Nutzer ändert die Angabe direkt dort, wo die Aufgabe in der Liste steht (NFA-BEN-07); das Verlassen der Angabe gilt als Bestätigung. Weiter bei Schritt 5.\n- **3b. Der Nutzer will die Aufgabe zur Erinnerung machen oder wieder nur im Vorhaben führen:**\n  - 3b1. Weiter mit UC-12 (Hauptszenario bzw. Erweiterung 1a).\n- **3c. Der Nutzer will Angaben ändern, die nur Apple Erinnerungen kennt** (z. B. Uhrzeit, Ort, Unteraufgaben):\n  - 3c1. Das System öffnet die Erinnerung in der Erinnerungen-App (UC-12 \\*d).\n- **5a. Die Bezeichnung ist leer:**\n  - 5a1. Das System weist beim Feld darauf hin und speichert nicht. Weiter bei Schritt 3.\n- **5b. Die Aufgabe ist eine Erinnerung:**\n  - 5b1. Das System speichert die Änderung zuerst in Apple Erinnerungen und übernimmt sie erst danach im Vorhaben (NFA-DAT-04).\n  - 5b2. Schlägt das Speichern in Erinnerungen fehl (kein Zugriff, Erinnerung nicht mehr vorhanden), meldet das System es; die Aufgabe bleibt unverändert. Ist die Erinnerung nicht mehr vorhanden, weiter mit UC-12 \\*b.\n- **\\*a. Der Nutzer bricht ab:**\n  - \\*a1. Das System verwirft die Änderungen ohne Rückfrage, wie UC-01 \\*a (Q-INT-01-66).\n- **\\*b. Die Erinnerung wird gleichzeitig in Apple Erinnerungen geändert:**\n  - \\*b1. Erinnerungen ist massgebend: Das System zeigt nach dem Speichern den Stand aus Erinnerungen an (FA-AUF-05).\n\n## Technologie- und Datenvariationen\n\n| Angabe | lokale Aufgabe | Erinnerung (in Apple Erinnerungen) |\n|---|---|---|\n| Bezeichnung (Pflicht) | im Vorhaben | Titel |\n| Beschreibung | im Vorhaben | Notizen |\n| Fälligkeit | Datum | Datum, eine vorhandene Uhrzeit bleibt erhalten |\n| Priorität | *keine / tief / mittel / hoch* | gemäss A-32 |\n\n**Form der Bearbeitung** (Q-INT-01-73, F-26): Der Prototyp Inkrement 3 zeigt drei Varianten: **A** Dialog (Blatt mit allen Angaben), **B** inline (in der Zeile, die Zeile klappt auf) und **C** Kombination (inline für Schnelles nach 3a, ein **Inspektor** mit allen Angaben: auf Mac und iPad rechts neben der Liste, auf dem iPhone als Blatt). Vorschlag: C.\n\n**Geräte** (NFA-BEN-06, ⚠️ A-47): iPhone und iPad mit Touch (Tippen öffnet, Wischen und langes Drücken für weitere Aktionen); Mac mit Maus und Tastatur (Doppelklick oder ↩ zum Umbenennen, ⌘I für den Inspektor, Esc bricht ab); iPad mit angeschlossener Tastatur oder Maus wie der Mac.\n\n## Rückverfolgbarkeit\n\n| Art | IDs |\n|---|---|\n| Quellen | Q-INT-01-77, Q-INT-01-68, Q-INT-01-69, Q-INT-01-73, Q-INT-01-66 |\n| Anforderungen | FA-AUF-12, FA-AUF-02, FA-AUF-05, FA-AUF-06, FA-AUF-07, NFA-BEN-05, NFA-BEN-06, NFA-BEN-07, NFA-DAT-04 |\n| Datenmodell | DM-Aufgabe |\n| Annahmen | A-32, A-36, A-37, A-47 |\n"
  },
  {
   "id": "UC-14",
   "titel": "Aufgabe entfernen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "★ ausgearbeitet",
   "deckt": [
    "FA-AUF-05",
    "FA-AUF-13",
    "FA-AUF-14"
   ],
   "status": "Entwurf (v1.1, redaktionell; v1.0 freigegeben)",
   "markdown": "\n# UC-14: Aufgabe entfernen\n\n> **Status: Freigegeben 2026-12-20, v1.0** (Freigabe durch den Auftraggeber, B-50 / Q-INT-01-77) · Notation nach Cockburn (Fully Dressed) · Grundlage: B-48 (Q-INT-01-70)\n\n| | |\n|---|---|\n| **Ziel im Kontext** | Ich räume eine Aufgabe weg, die nicht mehr nötig ist. Eine lokale Aufgabe verschwindet ohne Umstände. Bei einer Erinnerung entscheide ich, ob sie nur aus dem Vorhaben verschwindet oder auch aus Apple Erinnerungen (Q-INT-01-70). |\n| **Systemgrenze** | System Zielgerade (Black Box); Apple Erinnerungen ist ein Nachbarsystem |\n| **Ebene** | 🌊 Benutzerziel |\n| **Primärakteur** | Nutzer |\n| **Sekundärakteur** | Apple Erinnerungen (löscht die Erinnerung bzw. behält sie ohne Rückverweis) |\n| **Häufigkeit** | Gelegentlich |\n\n## Stakeholder und Interessen\n\n- **Nutzer beim Aufräumen:** will eine überflüssige lokale Aufgabe mit einer Geste wegwischen, ohne Rückfrage (Q-INT-01-70).\n- **Nutzer als Dateneigentümer:** will nicht aus Versehen eine Erinnerung verlieren, die er auch ausserhalb des Vorhabens braucht; deshalb die Wahl zwischen «nur Verknüpfung» und «auch Erinnerung» (Q-INT-01-70, NFA-DAT-04).\n\n## Vorbedingungen\n\n- Das Vorhaben hat mindestens eine Aufgabe (UC-02, UC-12).\n\n## Minimalgarantie\n\n- Schlägt ein Schritt fehl, bleibt die Aufgabe im Vorhaben und in Apple Erinnerungen wie vorher (NFA-DAT-04).\n- Andere Aufgaben und Erinnerungen bleiben unverändert.\n\n## Erfolgsgarantie\n\n- Die Aufgabe erscheint nicht mehr im Vorhaben.\n- Bei einer Erinnerung gilt die Wahl des Nutzers: Sie ist in Apple Erinnerungen gelöscht, oder sie besteht dort weiter, ohne Verknüpfung zum Vorhaben.\n\n## Auslöser\n\nEine Aufgabe hat sich erübrigt, z. B. «Gerüst bestellen», weil der Installateur das Gerüst selbst stellt.\n\n## Hauptszenario: lokale Aufgabe entfernen\n\n1. Der Nutzer wählt bei einer lokalen Aufgabe, sie zu entfernen.\n2. Das System entfernt die Aufgabe **ohne Rückfrage** (FA-AUF-13) und bietet kurz an, das Entfernen **rückgängig** zu machen. ⚠️ **Annahme A-42.**\n\n## Erweiterungen\n\n- **1a. Die Aufgabe ist eine Erinnerung** (FA-AUF-14):\n  - 1a1. Das System fragt, ob es **nur die Verknüpfung** entfernen oder **auch die Erinnerung** in Apple Erinnerungen löschen soll, oder ob der Nutzer **abbricht**.\n  - 1a2. Der Nutzer wählt «nur die Verknüpfung»: Das System entfernt die Aufgabe aus dem Vorhaben und den Rückverweis aus der Erinnerung; die Erinnerung bleibt in ihrer Liste. Das System holt sie nicht wieder ins Vorhaben, auch wenn sie in der Liste des Vorhabens liegt (UC-12 \\*c). ⚠️ **Annahme A-41.** Das Szenario endet.\n  - 1a3. Der Nutzer wählt «auch die Erinnerung»: Das System löscht die Erinnerung in Apple Erinnerungen und entfernt danach die Aufgabe aus dem Vorhaben. Das Szenario endet.\n  - 1a4. Der Nutzer bricht ab: Alles bleibt unverändert.\n- **1b. Die Erinnerung ist in Apple Erinnerungen nicht mehr vorhanden** (UC-12 \\*b):\n  - 1b1. Das System entfernt die Aufgabe ohne Rückfrage, wie eine lokale Aufgabe.\n- **1a3a. Das Löschen in Apple Erinnerungen schlägt fehl:**\n  - 1a3a1. Das System meldet es; die Aufgabe bleibt im Vorhaben (NFA-DAT-04).\n- **2a. Der Nutzer macht das Entfernen rückgängig:**\n  - 2a1. Das System stellt die Aufgabe mit allen Angaben am selben Platz wieder her.\n\n## Technologie- und Datenvariationen\n\n**Geräte** (NFA-BEN-06, ⚠️ A-47): iPhone und iPad mit Touch: nach links wischen oder lange drücken und «Entfernen» wählen. Mac: Rechtsklick und «Entfernen» oder die Taste ⌫ bei gewählter Aufgabe; ⌘Z macht rückgängig. Die Rückfrage 1a1 erscheint auf dem iPhone von unten, auf iPad und Mac als Dialog. «Auch die Erinnerung löschen» ist als zerstörende Aktion rot gekennzeichnet.\n\n## Rückverfolgbarkeit\n\n| Art | IDs |\n|---|---|\n| Quellen | Q-INT-01-77, Q-INT-01-68, Q-INT-01-70 |\n| Anforderungen | FA-AUF-13, FA-AUF-14, FA-AUF-05, NFA-BEN-06, NFA-DAT-04 |\n| Datenmodell | DM-Aufgabe, DM-Vorhaben |\n| Annahmen | A-41, A-42, A-47 |\n"
  },
  {
   "id": "UC-15",
   "titel": "Termin bearbeiten oder entfernen",
   "ebene": "🌊 Benutzerziel",
   "ausarbeitung": "★ ausgearbeitet",
   "deckt": [
    "FA-TER-01",
    "FA-TER-06"
   ],
   "status": "Entwurf",
   "markdown": "\n# UC-15: Termin bearbeiten oder entfernen\n\n> **Status: Entwurf** · Version 0.1 · Notation nach Cockburn (Fully Dressed) · Grundlage: F-25, beantwortet mit Q-INT-01-77 («Empfehlung umsetzen»: Termine mit demselben Muster wie Aufgaben)\n\n| | |\n|---|---|\n| **Ziel im Kontext** | Ich halte die Termine eines Vorhabens aktuell: Ein Termin verschiebt sich oder fällt weg, und ich passe ihn an, ohne ihn neu zu erfassen. |\n| **Systemgrenze** | System Zielgerade (Black Box) |\n| **Ebene** | 🌊 Benutzerziel |\n| **Primärakteur** | Nutzer |\n| **Häufigkeit** | Gelegentlich |\n\n## Stakeholder und Interessen\n\n- **Nutzer im Alltag:** will Termine genauso bearbeiten und entfernen wie Aufgaben, auf jedem Gerät mit derselben Bedienung (NFA-BEN-06, NFA-BEN-07).\n\n## Vorbedingungen\n\n- Das Vorhaben hat mindestens einen Termin (UC-02).\n\n## Minimalgarantie\n\n- Schlägt das Speichern fehl oder bricht der Nutzer ab, bleibt der Termin wie vorher.\n\n## Erfolgsgarantie\n\n- Der Termin hat die neuen Angaben und steht an seinem zeitlichen Platz in der Liste, oder er ist entfernt.\n\n## Auslöser\n\nEin Termin ändert sich, z. B. die Versammlung der Eigentümergemeinschaft wird um eine Woche verschoben.\n\n## Hauptszenario: Termin bearbeiten\n\n1. Der Nutzer wählt einen Termin zum Bearbeiten.\n2. Das System zeigt Bezeichnung und Beginn (Datum und Zeit) mit ihren aktuellen Werten.\n3. Der Nutzer ändert eine oder beide Angaben.\n4. Das System prüft, dass Bezeichnung und Beginn vorhanden sind (A-13), speichert und ordnet den Termin zeitlich ein (UC-02.6).\n\n## Erweiterungen\n\n- **1a. Der Nutzer will den Termin entfernen:**\n  - 1a1. Das System entfernt den Termin ohne Rückfrage und bietet kurz «Rückgängig» an, wie bei einer lokalen Aufgabe (UC-14, A-42).\n- **4a. Bezeichnung oder Beginn fehlen:**\n  - 4a1. Das System weist beim Feld darauf hin und speichert nicht. Weiter bei Schritt 3.\n- **\\*a. Der Nutzer bricht ab:**\n  - \\*a1. Das System verwirft die Änderungen ohne Rückfrage (Q-INT-01-66).\n\n## Technologie- und Datenvariationen\n\n**Form und Geräte** wie bei Aufgaben (UC-13, UC-14): Die Bezeichnung lässt sich in der Zeile ändern, alle Angaben im Inspektor (Variante C). Entfernen: Wischen nach links, Kontextmenü oder ⌫. Ende und Ort eines Termins folgen später (A-13).\n\n## Rückverfolgbarkeit\n\n| Art | IDs |\n|---|---|\n| Quellen | Q-INT-01-77, Q-INT-01-66 |\n| Anforderungen | FA-TER-06, FA-TER-01, NFA-BEN-06, NFA-BEN-07 |\n| Datenmodell | DM-Termin |\n| Annahmen | A-13, A-42 |\n"
  }
 ],
 "annahmen": [
  {
   "id": "A-01",
   "text": "Aufgaben können als **erledigt** gekennzeichnet werden.",
   "begruendung": "Naheliegend für Aufgaben, im Interview aber nicht ausdrücklich genannt.",
   "betrifft": "FA-AUF-03, DM-Aufgabe",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-02",
   "text": "Aufgaben sollen in **Apple Erinnerungen** erscheinen.",
   "begruendung": "Abgeleitet aus «die Aufgabenliste von Apple» (B-03); ob und in welche Richtung abgeglichen wird, ist offen (F-02).",
   "betrifft": "FA-AUF-05",
   "status": "bestätigt (Q-INT-01-56, Q-INT-01-57)"
  },
  {
   "id": "A-03",
   "text": "Termine, Fristen und Arbeitsblöcke sollen im **Apple Kalender** erscheinen.",
   "begruendung": "Abgeleitet aus der unvollständigen «Klammerbemerkung Kalender» (B-01) und der Kalendernutzung (B-03); siehe F-03.",
   "betrifft": "FA-TER-05, FA-ZEI-03",
   "status": "offen"
  },
  {
   "id": "A-04",
   "text": "Auf dem iPhone sind **alle Funktionen** nutzbar, auch das Erfassen, nicht nur das Nachschauen.",
   "begruendung": "iPhone und Mac sind die Hauptgeräte (B-03); die Rückfrage dazu (B-02, Frage 1) wurde nicht ausdrücklich beantwortet.",
   "betrifft": "NFA-BEN-01",
   "status": "offen"
  },
  {
   "id": "A-05",
   "text": "Die Daten werden zwischen iPhone, iPad und Mac **abgeglichen**.",
   "begruendung": "Mehrere Geräte im Einsatz und «iCloud ist überall» (B-03); ein Abgleich wurde aber nicht ausdrücklich verlangt.",
   "betrifft": "NFA-DAT-02",
   "status": "offen"
  },
  {
   "id": "A-06",
   "text": "Die Unterstützung beim Beschreiben des Ziels besteht aus **Leitfragen** (z. B. «Was ist am Ende anders als heute?»).",
   "begruendung": "Ohne externe KI (RB-KI-01) ist das eine einfache, regelbasierte Form; siehe F-01.",
   "betrifft": "UC-01.4, FA-VOR-03",
   "status": "offen"
  },
  {
   "id": "A-07",
   "text": "Die zwei wichtigsten Use Cases sind **UC-01 Vorhaben aufsetzen** und **UC-02 Eckpunkte eines Vorhabens erfassen**.",
   "begruendung": "Im Interview zuerst und am ausführlichsten genannt: Ziel beschreiben, Eckpunkte (Termine, Deadlines, Aufgaben) festhalten (B-01).",
   "betrifft": "UC-01, UC-02",
   "status": "offen"
  },
  {
   "id": "A-08",
   "text": "Ein Vorhaben darf **ohne Ziel** gespeichert und das Ziel später ergänzt werden.",
   "begruendung": "Erleichtert den Start, wenn das Ziel noch unklar ist.",
   "betrifft": "UC-01.4a",
   "status": "offen"
  },
  {
   "id": "A-09",
   "text": "Die **Bezeichnung** ist die einzige Pflichtangabe eines Vorhabens.",
   "begruendung": "Minimale Hürde beim Erfassen.",
   "betrifft": "UC-01.7a, DM-Vorhaben",
   "status": "offen"
  },
  {
   "id": "A-10",
   "text": "Wer die Erfassung **abbricht**, wird ~~gefragt, ob die Eingaben verworfen werden sollen~~ **ohne Rückfrage** zurückgeführt; die Eingaben gehen verloren. Es entstehen keine halb erfassten Einträge.",
   "begruendung": "Übliches Verhalten, im Interview nicht besprochen. Rückfrage zuerst bestätigt (B-29, Q-INT-01-42), dann vom Auftraggeber gestrichen (B-44, Q-INT-01-66).",
   "betrifft": "UC-01 \\*a, UC-02 \\*a",
   "status": "bestätigt, geändert (B-44, Q-INT-01-66)"
  },
  {
   "id": "A-11",
   "text": "Das **geplante Ende** darf leer bleiben oder ungefähr sein, wenn das Ende ein Ereignis statt eines Datums ist.",
   "begruendung": "Beispiel Bauvorhaben: abgeschlossen, wenn die Anlage in Betrieb und abgerechnet ist (B-01).",
   "betrifft": "UC-01.5a, DM-Vorhaben",
   "status": "offen"
  },
  {
   "id": "A-12",
   "text": "Eckpunkte werden im Vorhaben **chronologisch** angezeigt, solche ohne Datum am Schluss.",
   "begruendung": "Übersichtlichkeit; nicht besprochen.",
   "betrifft": "UC-02.7",
   "status": "offen"
  },
  {
   "id": "A-13",
   "text": "Ein Termin hat optional ein **Ende** und einen **Ort**, eine Aufgabe optional eine **Notiz**. **Pflicht** sind: Bezeichnung; bei Frist und Termin zusätzlich das Datum.",
   "begruendung": "Übliche Angaben, im Interview nicht genannt.",
   "betrifft": "UC-02.6a, DM-Termin, DM-Aufgabe",
   "status": "offen"
  },
  {
   "id": "A-14",
   "text": "**Aufgabe, Frist und Termin** sind drei verschiedene Arten von Eckpunkten.",
   "begruendung": "«Termine oder Deadlines aber auch Aufgaben» (B-01) nennt sie getrennt; siehe F-09.",
   "betrifft": "DM-Aufgabe, DM-Frist, DM-Termin",
   "status": "offen"
  },
  {
   "id": "A-15",
   "text": "Ein Kontakt hat **je Vorhaben eine Rolle** (z. B. «Anbieter»).",
   "begruendung": "Das Interview nennt Kontakte nach ihrer Rolle: Anbieter, Fachkolleginnen und -kollegen (B-01).",
   "betrifft": "DM-Beteiligung",
   "status": "offen"
  },
  {
   "id": "A-16",
   "text": "Ein Mailverweis zeigt **Betreff, Absender und Datum**, damit er ohne Öffnen der Mail erkennbar ist.",
   "begruendung": "Verlinken allein sagt nicht, woran man den Link erkennt.",
   "betrifft": "DM-Mailverweis",
   "status": "offen"
  },
  {
   "id": "A-17",
   "text": "Rangfolge der **Qualitätsziele**: 1. Datenhoheit, 2. Benutzbarkeit auf dem iPhone, 3. Nachvollziehbarkeit.",
   "begruendung": "Datenschutz und die Geräte wurden im Interview betont; die Reihenfolge selbst nicht besprochen. iPhone vor Mac ist eine Deutung: Genannt wurden «iPhone und Mac» als Hauptgeräte (B-03), mobil erfasst wird aber unterwegs.",
   "betrifft": "arc42 Kap. 1.2",
   "status": "offen"
  },
  {
   "id": "A-18",
   "text": "Die Oberfläche ist nur **auf Deutsch** nötig.",
   "begruendung": "Einzelner, deutschsprachiger Nutzer (RB-ORG-01).",
   "betrifft": "arc42 Kap. 8",
   "status": "offen"
  },
  {
   "id": "A-19",
   "text": "Eckpunkte werden **mehrmals pro Woche** erfasst.",
   "begruendung": "Schätzung für die Häufigkeit in UC-02; im Interview nicht genannt (siehe F-05).",
   "betrifft": "UC-02",
   "status": "offen"
  },
  {
   "id": "A-20",
   "text": "Die **Verbindlichkeit «muss»** gilt für alle Funktionen, die der Auftraggeber im Interview beschrieben hat, auch wo er sie nicht ausdrücklich als zwingend bezeichnet hat.",
   "begruendung": "Im Interview wurden Wünsche beschrieben, aber nicht priorisiert. Im Review je Anforderung bestätigen oder auf «soll» setzen.",
   "betrifft": "alle FA",
   "status": "offen"
  },
  {
   "id": "A-21",
   "text": "Ein Vorhaben ist auf **einer Übersichtsseite** vollständig einsehbar («an einem Ort»).",
   "begruendung": "Das Interview nennt viele Angaben je Vorhaben (B-01); dass sie gesammelt an einer Stelle erscheinen, ist eine Deutung des Ziels der App.",
   "betrifft": "FA-VOR-09",
   "status": "offen"
  },
  {
   "id": "A-22",
   "text": "Das Fälligkeitsdatum ist **im Einzelfall freiwillig**; die Funktion selbst ist verlangt.",
   "begruendung": "«vielleicht auch mit Fälligkeitsdatum» (B-01) lässt beide Deutungen zu.",
   "betrifft": "FA-AUF-02",
   "status": "offen"
  },
  {
   "id": "A-23",
   "text": "Das Datenmodell ergänzt Attribute, die für die genannten Funktionen nötig scheinen, aber nicht genannt wurden: **erfüllt** beim Abschlusskriterium (Anfangswert *nein*), **abgeschlossen am** beim Vorhaben, **Kontaktangaben** bei Kontakten nur in der App, Anfangsstatus beim Vorhaben (seit B-29: *geplant*, siehe Q-INT-01-44).",
   "begruendung": "Ohne diese Attribute liessen sich FA-VOR-04, FA-VOR-07 und FA-KON-03 nicht prüfen.",
   "betrifft": "DM-Abschlusskriterium, DM-Vorhaben, DM-Kontakt, UC-01 Erfolgsgarantie",
   "status": "offen"
  },
  {
   "id": "A-24",
   "text": "Ein Online-Link beim Termin lässt sich **direkt öffnen**.",
   "begruendung": "FA-TER-02 verlangt nur das Zuordnen; ohne Öffnen hätte der Link wenig Nutzen.",
   "betrifft": "UC-02.5b",
   "status": "offen"
  },
  {
   "id": "A-25",
   "text": "«Kritik, Qualität» bzw. «Kritik Qualität» meint **Kritikalität**, «Nachnahme» meint **nach Name** (Bezeichnung des Vorhabens).",
   "begruendung": "Deutung von Erkennungsfehlern der Spracheingabe (B-23).",
   "betrifft": "FA-VOR-11, Q-INT-01-36",
   "status": "offen"
  },
  {
   "id": "A-26",
   "text": "Die **Kritikalität** setzt der Nutzer je Vorhaben selbst, in drei Stufen *hoch*, *mittel*, *tief*; Anfangswert *hoch* (geändert gemäss B-29).",
   "begruendung": "Im Interview nicht näher bestimmt; die einfachste Form (siehe F-15).",
   "betrifft": "FA-VOR-13, DM-Vorhaben, UC-01.6",
   "status": "bestätigt (B-29, Q-INT-01-43)"
  },
  {
   "id": "A-27",
   "text": "**Fortschritt** = Anteil erledigter Aufgaben und erfüllter Abschlusskriterien. **Zustand** = *überfällig* (eine offene Aufgabe hat ihr Fälligkeitsdatum überschritten), *bald fällig* (Frist, Termin oder Aufgabe in den nächsten 7 Tagen), *im Plan*; zusätzlich *Ziel noch offen*.",
   "begruendung": "Im Interview nicht bestimmt; aus den vorhandenen Daten ableitbar, ohne weitere Eingaben (siehe F-16).",
   "betrifft": "FA-VOR-10",
   "status": "offen"
  },
  {
   "id": "A-28",
   "text": "In der Erfassungsmaske stehen **Bezeichnung, Ziel und geplantes Ende** direkt sichtbar; **Abschlusskriterien und Kritikalität** stehen eingeklappt darunter. Pflicht bleibt nur die Bezeichnung (A-09).",
   "begruendung": "«relevante, notwendige Punkte direkt, optionale später oder unten» (B-23); welche Angaben relevant sind, wurde nicht gesagt (siehe F-17).",
   "betrifft": "NFA-BEN-04, UC-01.2",
   "status": "offen"
  },
  {
   "id": "A-29",
   "text": "«Enge Kopplung» heisst: Einträge anderer Apps werden in der App **angezeigt, nicht kopiert**, und lassen sich mit einem Tipp in der **Ursprungs-App öffnen**.",
   "begruendung": "Deutung von «enge Kopplung zu anderen [Apps]» (B-25); passt zu «Mails nur verlinken» (B-03).",
   "betrifft": "FA-INT-03",
   "status": "offen"
  },
  {
   "id": "A-30",
   "text": "Auch **Eckpunkte** werden in **einer Maske** erfasst, ohne Schrittfolge mit «Weiter».",
   "begruendung": "Die Kritik an der Schrittfolge (B-23) betraf das Erfassen eines Vorhabens; dass sie auch für Eckpunkte gilt, ist eine Übertragung.",
   "betrifft": "UC-02.4, NFA-BEN-04",
   "status": "offen"
  },
  {
   "id": "A-31",
   "text": "**Manuell starten** heisst: das Startdatum wird auf heute gesetzt. Der Stand *geplant* / *laufend* ergibt sich damit allein aus dem Startdatum.",
   "begruendung": "Einfachste Abbildung von «läuft ab dem Startdatum oder wenn es manuell gestartet wird» (B-29).",
   "betrifft": "DM-Vorhaben, UC-01.3b",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-32",
   "text": "Die **Priorität** einer Aufgabe hat die Stufen von Apple Erinnerungen: *keine*, *tief*, *mittel*, *hoch*. Anfangswert *keine*.",
   "begruendung": "«Du kannst dich dort inspirieren lassen von den Erinnerungen» (B-38); gleiche Stufen machen das Umwandeln verlustfrei.",
   "betrifft": "FA-AUF-07, DM-Aufgabe",
   "status": "bestätigt (Freigabe UC-12, Q-INT-01-63)"
  },
  {
   "id": "A-33",
   "text": "Die **Liste in Erinnerungen** trägt die Bezeichnung des Vorhabens und wird erst angelegt, wenn die erste Aufgabe des Vorhabens zur Erinnerung wird (keine leeren Listen).",
   "begruendung": "Freigegebener Vorschlag «eigene Liste pro Vorhaben» (Q-INT-01-60); wann und mit welchem Namen sie entsteht, ist eine Ergänzung.",
   "betrifft": "FA-INT-04, UC-12",
   "status": "bestätigt (Freigabe UC-12, Q-INT-01-63)"
  },
  {
   "id": "A-34",
   "text": "Eine **verlinkte** bestehende Erinnerung bleibt in ihrer bisherigen Liste; die App merkt sich nur die Verknüpfung und verschiebt sie nicht.",
   "begruendung": "Deutung von «verlinken» (B-40).",
   "betrifft": "FA-AUF-11, UC-12",
   "status": "bestätigt (Freigabe UC-12, Q-INT-01-63)"
  },
  {
   "id": "A-35",
   "text": "Die **Suche** nach Erinnerungen findet ein Stichwort in Titel und Beschreibung, über alle Listen. Zuerst erscheinen offene Erinnerungen, erledigte auf Wunsch; jeder Treffer zeigt Liste und Fälligkeit; mehrere Treffer lassen sich auf einmal verlinken.",
   "begruendung": "«Finde einen passenden Weg» (B-40).",
   "betrifft": "FA-AUF-11, UC-12",
   "status": "bestätigt (Freigabe UC-12, Q-INT-01-63)"
  },
  {
   "id": "A-36",
   "text": "Mit «**Erinnerung** bearbeiten bzw. löschen» (B-48) ist eine **Aufgabe** beider Arten gemeint: die lokale Aufgabe und die verknüpfte Erinnerung.",
   "begruendung": "B-48 nennt «beides lokal und in Erinnerung»; in der App heissen beide «Aufgabe» (FA-AUF-08).",
   "betrifft": "UC-13, UC-14, FA-AUF-12",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-37",
   "text": "Bearbeiten lassen sich dieselben Angaben wie beim Erfassen: **Bezeichnung** (darf nicht leer sein), **Beschreibung**, **Fälligkeit**, **Priorität**. Bei einer Erinnerung schreibt das System die Änderung **sofort** nach Apple Erinnerungen; Angaben, die nur Erinnerungen kennt (Unteraufgaben, Ort, Anhänge), bleiben unberührt.",
   "begruendung": "Gleiche Angaben wie UC-02 und UC-12 (Datenvariationen); Erinnerungen bleibt massgebend (FA-AUF-05).",
   "betrifft": "UC-13, FA-AUF-12",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-38",
   "text": "Die Bezeichnung eines Vorhabens gilt als **eindeutig**, wenn kein anderes Vorhaben (auch kein abgeschlossenes) dieselbe Bezeichnung hat. Verglichen wird **ohne Gross-/Kleinschreibung** und **ohne Leerzeichen am Anfang und Ende**; die **2 Zeichen** zählen ebenfalls ohne diese Leerzeichen.",
   "begruendung": "«Renovation» und «renovation » wären sonst zwei Vorhaben, die man nicht unterscheiden kann; die Liste in Erinnerungen trägt dieselbe Bezeichnung (A-33).",
   "betrifft": "UC-01, UC-08, FA-VOR-18",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-39",
   "text": "Die Regel für die Bezeichnung (eindeutig, nicht leer, mindestens 2 Zeichen) gilt auch beim **Aufsetzen** (UC-01), nicht nur beim nachträglichen Ändern.",
   "begruendung": "Sonst könnte ein Vorhaben mit einer Bezeichnung entstehen, die man danach nicht mehr speichern dürfte.",
   "betrifft": "UC-01, FA-VOR-18",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-40",
   "text": "Die **Beschreibung** eines Vorhabens ist eine neue, freiwillige Angabe (freier Text) für Hintergrund und Rahmen; das **Ziel** bleibt, was erreicht werden soll. Sie lässt sich auch beim Aufsetzen erfassen (bei den weiteren Angaben).",
   "begruendung": "B-48 nennt «Ziel und Beschreibung» getrennt; das Vorhaben hatte bisher keine Beschreibung.",
   "betrifft": "UC-01, UC-08, FA-VOR-17, DM-Vorhaben",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-41",
   "text": "Wird bei einer Erinnerung **nur die Verknüpfung** entfernt, bleibt die Erinnerung in ihrer Liste in Apple Erinnerungen; das System entfernt den **Rückverweis** aus der Erinnerung und merkt sich, dass sie **nicht mehr** zum Vorhaben gehört. Liegt sie in der Liste des Vorhabens, holt das System sie deshalb **nicht wieder** herein (UC-12 \\*c).",
   "begruendung": "Sonst tauchte die Erinnerung beim nächsten Lesen wieder auf.",
   "betrifft": "UC-14, FA-AUF-14, DM-Vorhaben",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-42",
   "text": "Eine **lokale** Aufgabe wird ohne Rückfrage gelöscht; das System bietet danach kurz **«Rückgängig»** an (Mac: auch ⌘Z).",
   "begruendung": "Schutz gegen versehentliches Wischen ohne lästige Rückfrage.",
   "betrifft": "UC-14, FA-AUF-13",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-43",
   "text": "Ohne Suchbegriff zeigt die Suche **alle offenen Erinnerungen** aus allen Listen, **nach Liste gruppiert** und innerhalb nach **Fälligkeit**; bereits verknüpfte fehlen. Mit «Auch erledigte» kommen die erledigten dazu. Sobald ein Suchbegriff eingegeben ist, gilt A-35.",
   "begruendung": "Übersichtlich auch bei vielen Erinnerungen.",
   "betrifft": "UC-12, FA-AUF-11",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-44",
   "text": "Eine **erledigte** Aufgabe bleibt in der Liste des Vorhabens sichtbar, **durchgestrichen** und **am Ende** der Liste; nochmals Abhaken macht sie wieder offen. Bei einer Erinnerung setzt das System «erledigt» auch in Apple Erinnerungen.",
   "begruendung": "Der Fortschritt bleibt sichtbar; entspricht dem Verhalten von Apple Erinnerungen.",
   "betrifft": "UC-04, FA-AUF-03",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-45",
   "text": "Wird ein Vorhaben **umbenannt**, benennt das System die zugehörige **Liste in Erinnerungen mit um** (Vorschlag zu F-21).",
   "begruendung": "Die Liste trägt die Bezeichnung des Vorhabens (A-33); zwei verschiedene Namen wären verwirrend.",
   "betrifft": "UC-08, FA-INT-04",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-46",
   "text": "**Platz nutzen:** Auf iPhone wechselt man zwischen der Liste der Vorhaben und einem Vorhaben (Stapel). Auf iPad und Mac zeigt eine **Seitenleiste** alle Vorhaben (gruppiert nach *laufend* und *geplant*) **neben** dem gewählten Vorhaben; man wechselt ohne zurückzugehen. Rechts lässt sich ein **Inspektor** mit allen Angaben der gewählten Aufgabe einblenden. Im iPad-Hochformat lässt sich die Seitenleiste ein- und ausblenden.",
   "begruendung": "Übliches Muster von Apple (Erinnerungen, Notizen, Mail); erfüllt «vorhabenübergreifende Navigation» (B-48).",
   "betrifft": "NFA-BEN-05",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-47",
   "text": "**Geräteoptimierte Bedienung:** Touch mit Trefferflächen von mindestens 44 Punkten, Wischen (links: entfernen, rechts: erledigt) und langem Drücken für das Kontextmenü; Maus und Trackpad mit Hervorhebung beim Überfahren, Rechtsklick-Kontextmenü und Doppelklick zum Umbenennen; Tastatur mit Kurzbefehlen (⌘N neue Aufgabe, ⇧⌘N neues Vorhaben, ↩ sichern, Esc abbrechen, ⌫ entfernen, ⌘I Inspektor). Auf dem iPad gilt beides: Touch immer, Maus und Tastatur, sobald sie angeschlossen sind.",
   "begruendung": "Konventionen von Apple (Human Interface Guidelines) für iOS, iPadOS und macOS.",
   "betrifft": "NFA-BEN-06",
   "status": "bestätigt (Freigabe Inkrement 3, Q-INT-01-77)"
  },
  {
   "id": "A-48",
   "text": "**Öffentliche Website ohne Interview-Beiträge:** Nicht auf der Website stehen die Beiträge B-nn (`interview-anonymisiert.md`; das wortgetreue Protokoll ist seit Q-INT-01-89 entfernt). Die **verdichteten Quellen** (Q-INT, `interview-verdichtet.md`) sind Teil der Website, weil die Rückverfolgbarkeit bei ihnen beginnt. Kennungen B-nn erscheinen nur als Text, ohne Link.",
   "begruendung": "Q-INT-01-87 nennt nur das Protokoll; ohne Quellen fehlte der Anfang jeder Spur.",
   "betrifft": "BL-01",
   "status": "bestätigt (Q-INT-01-88)"
  }
 ],
 "fragen": [
  {
   "id": "F-01",
   "text": "Wie soll die **Unterstützung beim Beschreiben des Ziels** aussehen: Leitfragen, Beispiele, eine Vorlage, Apple-KI auf dem Gerät?",
   "rest": [
    "FA-VOR-03, A-06, UC-01",
    "offen"
   ]
  },
  {
   "id": "F-02",
   "text": "Sollen Aufgaben in **Apple Erinnerungen** erscheinen? Wenn ja: nur von der App zu Erinnerungen oder in beide Richtungen?",
   "rest": [
    "FA-AUF-05, A-02",
    "beantwortet: in beide Richtungen umwandelbar (Q-INT-01-56, Q-INT-01-57)"
   ]
  },
  {
   "id": "F-03",
   "text": "Was war mit der **«Klammerbemerkung Kalender»** gemeint (B-01)? Sollen Termine, Fristen und Arbeitsblöcke im Kalender erscheinen, und in welche Richtung?",
   "rest": [
    "FA-TER-05, FA-ZEI-03, A-03",
    "offen"
   ]
  },
  {
   "id": "F-04",
   "text": "Ist eine **projektübergreifende Übersicht** gewünscht, z. B. «was steht diese Woche in allen Vorhaben an»?",
   "rest": [
    "(noch keine Anforderung)",
    "offen"
   ]
  },
  {
   "id": "F-05",
   "text": "**Mengengerüst:** Wie viele Aufgaben, Termine, Dokumente hat ein grosses Vorhaben ungefähr? Sollen abgeschlossene Vorhaben dauerhaft aufbewahrt werden?",
   "rest": [
    "NFA-MEN-01",
    "offen"
   ]
  },
  {
   "id": "F-06",
   "text": "In welchen «ganz seltenen Fällen» braucht es doch eine **Kopie einer Mail**? Kann die Ausnahme entfallen?",
   "rest": [
    "FA-DOK-04",
    "offen"
   ]
  },
  {
   "id": "F-07",
   "text": "Genügt ein **Abschlusskriterium** als Text mit «erfüllt / nicht erfüllt»?",
   "rest": [
    "FA-VOR-04, DM-Abschlusskriterium",
    "offen"
   ]
  },
  {
   "id": "F-08",
   "text": "Brauchen Aufgaben **weitere Zustände** (z. B. «wartet auf …») oder **Abfolgen** (erfassen → prüfen → freigeben)? Im Interview: «ob das ein Prozess ist, ist etwas anderes».",
   "rest": [
    "FA-AUF-03, DM-Aufgabe",
    "offen"
   ]
  },
  {
   "id": "F-09",
   "text": "Müssen **Frist** und **Termin** unterschieden werden, oder ist eine Frist einfach ein Termin ohne Dauer?",
   "rest": [
    "A-14, DM-Frist, DM-Termin",
    "offen"
   ]
  },
  {
   "id": "F-10",
   "text": "Braucht ein Vorhaben auch ein **Startdatum**?",
   "rest": [
    "DM-Vorhaben",
    "beantwortet: ja, ein Vorhaben läuft ab dem Startdatum oder wenn es manuell gestartet wird (Q-INT-01-44)"
   ]
  },
  {
   "id": "F-11",
   "text": "Wie werden Sie **beim Start eines Vorhabens** vorgehen (angebotenes Gespräch, B-03)? Das prägt UC-01 und spätere Vorlagen.",
   "rest": [
    "UC-01, Q-INT-01-13",
    "offen"
   ]
  },
  {
   "id": "F-12",
   "text": "Wie soll ein **ungefähres Ende** erfasst werden, z. B. «Sommer 2027» oder «Q3 2027»? Reicht ein Monat?",
   "rest": [
    "A-11, DM-Vorhaben, UC-01.5a",
    "offen"
   ]
  },
  {
   "id": "F-13",
   "text": "Haben Termine immer eine **Uhrzeit**, oder gibt es **ganztägige** Termine (z. B. «Termin für die Bekanntgabe»)?",
   "rest": [
    "FA-TER-01, DM-Termin, UC-02.6a",
    "offen"
   ]
  },
  {
   "id": "F-14",
   "text": "Dürfen Ihre **realen Vorhaben** (Bauvorhaben, Weiterbildung, Lehrtätigkeit) als Beispiele in Spezifikation und Prototyp stehen, wenn alle Daten darin erfunden sind? Sonst neutralisieren wir die Beispiele.",
   "rest": [
    "CLAUDE.md Regel 5, UC-01, UC-02",
    "beantwortet (Q-INT-01-89): keine realen Vorhaben; alle Beispiele sind neutralisiert"
   ]
  },
  {
   "id": "F-15",
   "text": "Was bedeutet **Kritikalität** für Sie: eine Stufe, die Sie selbst setzen (z. B. hoch, mittel, tief), oder soll die App sie aus Fristen und Terminen ableiten?",
   "rest": [
    "FA-VOR-13, A-26",
    "offen"
   ]
  },
  {
   "id": "F-16",
   "text": "Woran sollen **Zustand** und **Fortschritt** eines Vorhabens gemessen werden: erledigte Aufgaben, erfüllte Abschlusskriterien, verstrichene Zeit bis zum geplanten Ende, eine eigene Einschätzung?",
   "rest": [
    "FA-VOR-10, A-27",
    "offen"
   ]
  },
  {
   "id": "F-17",
   "text": "Welche Angaben gehören beim Anlegen **direkt sichtbar** in die Maske, welche **eingeklappt** oder **später**?",
   "rest": [
    "NFA-BEN-04, A-28",
    "offen"
   ]
  },
  {
   "id": "F-18",
   "text": "Nach welchem Kriterium soll die Übersicht **standardmässig** sortiert sein, und soll sich die App Ihre letzte Wahl merken?",
   "rest": [
    "FA-VOR-12",
    "offen"
   ]
  },
  {
   "id": "F-19",
   "text": "Wie versehen Sie heute eine **Mail mit einer Erinnerung**: mit «Erinnern» in Apple Mail, mit einer Markierung (Fähnchen) oder indem Sie die Mail an Apple Erinnerungen teilen? *Hintergrund: Nach dem Kenntnisstand des Agenten bietet Apple Mail für «Erinnern» keine Schnittstelle für andere Apps; Erinnerungen mit Link zur Mail sind dagegen lesbar. Wird mit einem Spike geprüft.*",
   "rest": [
    "FA-INT-02",
    "offen"
   ]
  },
  {
   "id": "F-20",
   "text": "Woran soll die App erkennen, dass ein Eintrag aus einer anderen App zu einem Vorhaben gehört: eigene Liste in Erinnerungen bzw. eigener Kalender je Vorhaben, ein Stichwort (Tag), oder ordnen Sie es in der App zu?",
   "rest": [
    "FA-INT-01",
    "teilweise beantwortet: für Erinnerungen eigene Liste pro Vorhaben oder Verlinkung (Q-INT-01-60, Q-INT-01-61); für Kalender und Mail offen"
   ]
  },
  {
   "id": "F-21",
   "text": "Wenn ich ein Vorhaben **umbenenne**: Soll die zugehörige Liste in Erinnerungen mit umbenannt werden?",
   "rest": [
    "FA-INT-04, UC-08",
    "beantwortet: Liste mit umbenennen (A-45, Q-INT-01-77)"
   ]
  },
  {
   "id": "F-22",
   "text": "Was soll mit der **Liste in Erinnerungen** geschehen, wenn ein Vorhaben **abgeschlossen** wird: behalten, löschen oder umbenennen (z. B. «✓ Renovation»)?",
   "rest": [
    "FA-INT-04, UC-09",
    "offen"
   ]
  },
  {
   "id": "F-23",
   "text": "Was soll es per **In-App-Kauf** geben, und ab wann?",
   "rest": [
    "RB-ORG-04",
    "offen"
   ]
  },
  {
   "id": "F-24",
   "text": "«Danach kannst du das Ganze auf mein chen» (B-44): Ist gemeint, den Stand in den Hauptzweig **main** zu übernehmen (Pull Request zusammenführen)?",
   "rest": [
    "UC-01, UC-02",
    "beantwortet: ja, in main übernehmen; Korrekturen danach in einem neuen Branch (B-46, Q-INT-01-67)"
   ]
  },
  {
   "id": "F-25",
   "text": "Sollen sich auch **Termine** nachträglich bearbeiten und löschen lassen, mit demselben Muster wie Aufgaben? Vorschlag: ja, im selben Paket.",
   "rest": [
    "UC-02, Inkrement 3",
    "beantwortet: ja (Q-INT-01-77); ausgearbeitet in UC-15 (Entwurf)"
   ]
  },
  {
   "id": "F-26",
   "text": "Welche **Variante zum Bearbeiten** von Aufgaben wählen Sie: **A** Dialog, **B** inline in der Zeile oder **C** Kombination (inline für Schnelles, Inspektor bzw. Blatt für alle Angaben)? Siehe Prototyp Inkrement 3. Vorschlag: C.",
   "rest": [
    "UC-13, NFA-BEN-07",
    "beantwortet: Variante C, Kombination (Q-INT-01-77)"
   ]
  },
  {
   "id": "F-27",
   "text": "Sollen **erledigte** Aufgaben in der Liste bleiben (durchgestrichen, am Ende) oder ausgeblendet werden (mit «Erledigte anzeigen»)? Vorschlag: A-44.",
   "rest": [
    "UC-04",
    "beantwortet: Vorschlag A-44 (Q-INT-01-77)"
   ]
  },
  {
   "id": "F-28",
   "text": "Kontakte (B-53): Was heisst bei einem verlinkten Kontakt aus dem Adressbuch «nur schreibend mit Link»? Vorschlag: Zielgerade speichert nur den Link und zeigt die Angaben aus dem Adressbuch an; geändert wird der Kontakt im Adressbuch (wie bei Erinnerungen massgebend), nicht in Zielgerade.",
   "rest": [
    "FA-KON-02, Backlog",
    "offen"
   ]
  },
  {
   "id": "F-29",
   "text": "Das Repository ist **öffentlich**, damit auch das wortgetreue Interview-Protokoll samt Git-Geschichte (Q-INT-01-88: «nicht öffentlich»). Wie soll es aus der Öffentlichkeit? (a) Repository privat stellen; GitHub Pages aus einem privaten Repository braucht ein kostenpflichtiges GitHub-Konto. (b) Protokoll in ein privates Repository verschieben und aus der Geschichte dieses Repositorys entfernen; das schreibt die Geschichte um und braucht einen erzwungenen Push. Kopien in Forks, Caches und alten Pull-Requests bleiben ohne Hilfe von GitHub bestehen. (c) Code-Repository privat, Website in einem eigenen öffentlichen Repository.",
   "rest": [
    "ADR-0010, BL-01",
    "teilweise beantwortet (Q-INT-01-89): Repository bleibt öffentlich, Interview und konkrete Projekte werden entfernt; offen: Bereinigung der Git-Geschichte"
   ]
  }
 ],
 "quellen": [
  {
   "id": "Q-INT-01-01",
   "text": "Es gibt viele **projektartige Vorhaben**, zeitlich **sehr beschränkt**, mit **klarem Umfang und klarem Ende**; darin kommen Aufgaben, Termine usw. vor. Geschätzt **4–5 pro Jahr**, die aber **sehr umfangreich** sein können.",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-02",
   "text": "Beispiele: **Bauvorhaben einer Eigentümergemeinschaft** (Dokumente, Mailverkehr, mehrere eingeholte Angebote, Kriterien/Anforderungskatalog, Termine für das Fördergesuch, Sitzungen mit Links, Aufgaben wie Anforderungskatalog erfassen/prüfen/freigeben; *abgeschlossen, wenn die Anlage in Betrieb ist bzw. das Vorhaben abgerechnet ist*). **Abschlussarbeit einer Weiterbildung** (einreichen, Umsetzung zeitlich einplanen, Prüfung, Termin für die Bekanntgabe). **Lehrtätigkeit** (mehrere Lehrveranstaltungen überarbeiten, eine neu aufbauen; Zielsetzung; Termine z. B. zum Hochladen von Dokumenten). **Private Reiseplanung** (verlinkte Dokumente, Zeiten).",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-03",
   "text": "Ein kleines Hilfsmittel, das **unterstützt, das Ziel zu beschreiben**, das mit dem Vorhaben erreicht werden soll.",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-04",
   "text": "Die **wichtigsten Eckpunkte** festhalten: **Termine oder Deadlines**, **Aufgaben, auch mit Fälligkeitsdatum**.",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-05",
   "text": "**Einplanen, wann ich mir Zeit nehme**, um etwas umzusetzen, und das **nachlesen** können. Dazu eine «Klammerbemerkung Kalender» (Rest unverständlich).",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-06",
   "text": "**Kontakte** (z. B. Anbieter, Fachkolleginnen und -kollegen): teils schon **im Adressbuch**, teils Anbieter, die nicht ins Adressbuch sollen; manche will man vielleicht doch im Adressbuch haben. Kontakte mit **Terminen und Aufgaben verlinken**; eventuell **nur im Tool** führen.",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-07",
   "text": "**Dokumente verlinken**; sie liegen in einem **spezifischen Ordner**. Das Tool darf diesen Ordner (**iCloud oder OneDrive**) **verwalten**, dort wird abgelegt.",
   "beitrag": "B-01, B-03"
  },
  {
   "id": "Q-INT-01-08",
   "text": "**Mails nur verlinken**, nicht kopieren und ablegen, ausser in ganz seltenen Fällen («sollte nicht vorkommen»).",
   "beitrag": "B-03"
  },
  {
   "id": "Q-INT-01-09",
   "text": "**Geräte:** hauptsächlich **iPhone** und **Mac**, gelegentlich **iPad**; der PC ist nicht wichtig. Genutzt werden **Apple Mail, Kalender, die Aufgabenliste von Apple** (Erinnerungen); die Apple-Welt mit iCloud ist überall da.",
   "beitrag": "B-01, B-03"
  },
  {
   "id": "Q-INT-01-10",
   "text": "**Daten** möglichst nicht in der Cloud; höchstens **Apple iCloud**, maximal **OneDrive**, nicht weiter.",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-11",
   "text": "Das Tool muss **ohne KI** auskommen. Apple-eigene KI-Funktionen sind in Ordnung, **keine Anbindung von Claude oder ChatGPT**.",
   "beitrag": "B-03"
  },
  {
   "id": "Q-INT-01-12",
   "text": "Nutzung **allein, in Eigenregie**; andere Leute nutzen es nicht, und das wird so bleiben.",
   "beitrag": "B-03"
  },
  {
   "id": "Q-INT-01-13",
   "text": "Es gibt **noch keine eigenen Vorlagen**. Das Vorgehen beim Start eines Vorhabens kann in einem Gespräch erklärt werden.",
   "beitrag": "B-03"
  },
  {
   "id": "Q-INT-01-14",
   "text": "Nicht nach bestehenden Lösungen suchen, sondern **gemeinsam entwickeln**.",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-15",
   "text": "In **Etappen** mit vereinbarten Zielen; offene Fragen zu Beginn klären, danach arbeitet der Agent **komplett selbständig**, bis getestet werden kann.",
   "beitrag": "B-01"
  },
  {
   "id": "Q-INT-01-16",
   "text": "**Kein Zugriff auf den Mac.** Bauen möglichst in der Cloud bzw. im Container, mit dem eigenen Repository; bei Bedarf baut der Auftraggeber lokal und spielt die Logs zurück.",
   "beitrag": "B-05"
  },
  {
   "id": "Q-INT-01-17",
   "text": "Apps für iPhone und iPad **für den Eigengebrauch** installieren.",
   "beitrag": "B-07"
  },
  {
   "id": "Q-INT-01-18",
   "text": "Das Projekt ist ein **Lehrbeispiel für agentische, spec-driven Entwicklung**: verschiedene Rollen, Spec-driven, KI-Modellierung, Prototyping.",
   "beitrag": "B-11"
  },
  {
   "id": "Q-INT-01-19",
   "text": "Vor dem Repository einen **guten Namen** finden (entschieden: Zielgerade).",
   "beitrag": "B-11, B-19"
  },
  {
   "id": "Q-INT-01-20",
   "text": "Vorerst **kein Code** ausser dem **Spike für den Durchstich** im Build-Container.",
   "beitrag": "B-11"
  },
  {
   "id": "Q-INT-01-21",
   "text": "**Spec-driven**, orientiert an den Artefakten des **Unified Process**.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-22",
   "text": "Eine **Anforderungsliste** in einer Datei mit drei Kapiteln (**funktional, nicht-funktional, Randbedingungen**), darunter nach (Fach-)Bereich gegliedert; mit den bereits abgeleiteten Anforderungen und einem **Status**.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-23",
   "text": "**Status:** Alles startet als **Entwurf**; erst nach **expliziter Freigabe** durch den Auftraggeber darf umgesetzt werden. Der Auftraggeber korrigiert oder gibt frei.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-24",
   "text": "**Use Cases:** Übersicht mit Diagramm, ein Ordner mit einer Datei je Use Case. Zuerst die **ein bis zwei wichtigsten** Use Cases mit **ein bis zwei Spezialfällen**. Nach **Cockburn, *Writing Effective Use Cases***. Keine Annahmen treffen; wo doch, **klar kennzeichnen** (Vor-/Nachbedingungen, Haupt- und Ausnahmeflüsse) und nachfragen.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-25",
   "text": "Ein **interaktiver Prototyp** zu den Use Cases, um das **UI-Gefühl** zu erleben. Review von Spezifikation und Prototyp durch den Auftraggeber.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-26",
   "text": "Nach Freigabe setzt der Agent **je Use Case in Eigenregie** um. Wird ein freigegebener Use Case geändert, werden Code, Tests usw. **spec-driven** aus den Anforderungen neu abgeleitet.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-27",
   "text": "Ein **Datenmodell** über alles mit den Entitäten und wichtigsten Attributen; es dient als **Glossar**. Weitere Begriffe werden zusätzlich erklärt.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-28",
   "text": "Die Spezifikation soll **nach aussen** gegeben werden können (z. B. Webseite oder Dokument), um sie mit **Lernenden** zu teilen.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-29",
   "text": "Das **Interview so ablegen, wie es geführt wurde**, damit klar ist, woher die Anforderungen kommen.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-30",
   "text": "Rollen: **Requirements Engineer** (Use Cases, Anforderungen) und **Requirements Manager** (Rückverfolgbarkeit Anforderungen → Use Cases → Datenmodell …). **Modellierung mit Mermaid**, als Skill oder Rolle. Weitere Rollen erst nach Freigabe, aber schon überlegen.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-31",
   "text": "Ein **arc42-Dokument** mit den wichtigsten **Entscheidungen und Rahmenbedingungen**, nachvollziehbar; getrennt vom Spezifikationsteil.",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-32",
   "text": "Ein **Styling** definieren, mit **Varianten für Icons und Farbwelt**.",
   "beitrag": "B-22"
  },
  {
   "id": "Q-INT-01-33",
   "text": "Den **Prozess verbessern**, wo sinnvoll (Vorschläge erwünscht).",
   "beitrag": "B-21"
  },
  {
   "id": "Q-INT-01-34",
   "text": "Beim Erfassen eines Vorhabens stört am meisten, **jeden Wert einzeln** eingeben und mit «Weiter» bestätigen zu müssen. Die **relevanten, notwendigen Angaben direkt** eingeben; die **optionalen** entweder **später** oder **weiter unten** (in Teilen). Nicht x-mal «Weiter» drücken.",
   "beitrag": "B-23"
  },
  {
   "id": "Q-INT-01-35",
   "text": "Auf der **Übersicht der Vorhaben** fehlt eine Art **Zustand** oder **Fortschritt** je Vorhaben. Bei mehreren Vorhaben wäre eine **kleine Übersicht** sinnvoll.",
   "beitrag": "B-23"
  },
  {
   "id": "Q-INT-01-36",
   "text": "Die Vorhaben sollen **sortiert** aufgeführt werden, z. B. nach Kritikalität oder **Termin**; die **Sortierung soll sich anpassen lassen**, etwa nach Name, nach den **nächsten Terminen** oder nach Kritikalität.",
   "beitrag": "B-23"
  },
  {
   "id": "Q-INT-01-37",
   "text": "**Weitere Verbesserungen** am Prototyp prüfen und vorschlagen.",
   "beitrag": "B-23"
  },
  {
   "id": "Q-INT-01-38",
   "text": "Daten aus anderen Apps, z. B. **Mails mit einer Erinnerung** oder **Aufgaben** (Tasks), sollen **in dieser App zusammengeführt** werden; eine **enge Kopplung** zu anderen Apps soll möglich sein.",
   "beitrag": "B-25"
  },
  {
   "id": "Q-INT-01-39",
   "text": "Die Referenzen im Prototyp sollen **anklickbar** sein (Sprung zur Anforderung bzw. zum Use Case) und am Desktop beim **Darüberfahren** zeigen, worauf sie verweisen.",
   "beitrag": "B-25"
  },
  {
   "id": "Q-INT-01-40",
   "text": "**Alpenglühen** ist «für den Moment» der **Favorit** unter den Styling-Varianten.",
   "beitrag": "B-27"
  },
  {
   "id": "Q-INT-01-41",
   "text": "Die Spec-Hinweise im Prototyp **stören** beim Ansehen der Oberfläche; sie sollen sich mit einem **Schalter ausblenden** lassen und sind nur für die fachliche Prüfung nötig.",
   "beitrag": "B-27"
  },
  {
   "id": "Q-INT-01-42",
   "text": "**Abbruch (A-10) stimmt:** Ein Vorhaben entsteht nur, wenn die Pflichtangaben gemacht sind; sonst wird es nicht erstellt.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-43",
   "text": "**Kritikalität:** Anfangswert ist **hoch**.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-44",
   "text": "Ein Vorhaben **läuft erst ab dem Startdatum** oder wenn es **manuell gestartet** wird.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-45",
   "text": "Use Cases ohne Oberflächenbegriffe wie «Erfassungsmaske»; nur **der Nutzer** und **das System**.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-46",
   "text": "**Leitfragen** zum Ziel können z. B. hinter einem **Info** angeboten werden, sind aber **nicht zwingend**.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-47",
   "text": "**Erster Durchstich** für UC-02: nur **Aufgaben und Termine**, je in **eigenen Abschnitten**; eine gemeinsame Darstellung soll später trotzdem möglich sein. Die **Frist** vorerst weglassen. Weitere Fälle schaut der Auftraggeber noch nicht an.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-48",
   "text": "Zwischen den Umsetzungsschritten sollen die **Daten der App aufwärts migriert** werden.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-49",
   "text": "Offene Fragen und Spezialfälle vorerst für beide Use Cases **ignorieren**.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-50",
   "text": "Jetzt die **App** bauen, keinen Prototyp mehr.",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-51",
   "text": "Frage: Gibt es neben der App eine **Web-Variante** o. ä., damit sich die App **ohne Mac testen** lässt?",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-52",
   "text": "**Freigabe des Ablaufs (Flow) von UC-01 und UC-02.**",
   "beitrag": "B-29"
  },
  {
   "id": "Q-INT-01-53",
   "text": "Die App wird (zumindest zu Beginn) **gratis** sein. Gefragt ist, wie sich **In-App-Käufe** anbieten liessen.",
   "beitrag": "B-32"
  },
  {
   "id": "Q-INT-01-54",
   "text": "Wunsch: Mails (mit Erinnerung) seit der letzten Suche nach **Stichworten** durchsuchen, z. B. über Siri, und gefundene Aufgaben mit dem Vorhaben **verknüpfen**. Wenn das nicht einfach geht: **vorerst weglassen**.",
   "beitrag": "B-34"
  },
  {
   "id": "Q-INT-01-55",
   "text": "Die echte App soll auf GitHub **automatisch gestartet und bedient** werden, auf dem **Mac** und auf **iOS**.",
   "beitrag": "B-35, B-36"
  },
  {
   "id": "Q-INT-01-56",
   "text": "Die **Aufgaben** eines Vorhabens erscheinen als **Liste**. Eine Aufgabe ist entweder eine **Erinnerung** (sie liegt in Apple Erinnerungen und wird **von dort gelesen**) oder ein **Eintrag nur im Vorhaben** mit Kästchen zum Abhaken.",
   "beitrag": "B-38"
  },
  {
   "id": "Q-INT-01-57",
   "text": "Aufgaben lassen sich **umwandeln**: eine Aufgabe des Vorhabens wird zur Erinnerung in der Erinnerungen-App, und **umgekehrt**, wobei die Erinnerung dann in Erinnerungen **gelöscht** wird. Das Ganze muss **sauber verknüpft** sein.",
   "beitrag": "B-38"
  },
  {
   "id": "Q-INT-01-58",
   "text": "Die beiden Arten von Aufgaben werden **unterschiedlich dargestellt**.",
   "beitrag": "B-38"
  },
  {
   "id": "Q-INT-01-59",
   "text": "Eine Aufgabe hat einen **Titel**, eine **Beschreibung**, ein **Fälligkeitsdatum** und eine **Priorität**, inspiriert von Apple Erinnerungen. Alles Weitere kann bei Bedarf in der **Erinnerungen-App** bearbeitet werden; dafür soll man aus Zielgerade **in die Erinnerungen-App wechseln** können (auf dem Mac sollte es gehen, auf iOS ist es die grosse Frage).",
   "beitrag": "B-38"
  },
  {
   "id": "Q-INT-01-60",
   "text": "**Vorschlag B-39 freigegeben** («Empfehlung so umsetzen»): eigene **Liste pro Vorhaben** in Apple Erinnerungen, Verknüpfung über Kennung und Rückverweis, Umwandeln ohne Datenverlust, unterschiedliche Darstellung, Bearbeiten der gemeinsamen Angaben in Zielgerade.",
   "beitrag": "B-39, B-40"
  },
  {
   "id": "Q-INT-01-61",
   "text": "Auch **bestehende Erinnerungen** sollen sich einem Vorhaben zuordnen lassen: nach Erinnerungen **suchen** und sie **verlinken**. Der Agent soll einen passenden Weg finden; das **kann auch im Anschluss** erfolgen.",
   "beitrag": "B-40"
  },
  {
   "id": "Q-INT-01-62",
   "text": "Frage: Kann die App **ohne Mac** getestet werden, am liebsten **remote im Browser**, und was kostet das (Apple-Gebühr von 99 USD, Testangebote)?",
   "beitrag": "B-31, B-37"
  },
  {
   "id": "Q-INT-01-63",
   "text": "**Freigabe von UC-02 v1.1 und UC-12.** Die **Integration** soll ebenfalls geprüft werden.",
   "beitrag": "B-42"
  },
  {
   "id": "Q-INT-01-64",
   "text": "Inkrement 2 auf dem eigenen Mac getestet: Die Verknüpfung mit Erinnerungen **funktioniert**.",
   "beitrag": "B-44"
  },
  {
   "id": "Q-INT-01-65",
   "text": "Bestehende Erinnerungen sollen sich auch **über das Plus** (Hinzufügen) **suchen und direkt einbinden** lassen, nicht nur neue Aufgaben anlegen.",
   "beitrag": "B-44"
  },
  {
   "id": "Q-INT-01-66",
   "text": "**Abbrechen ohne Rückfrage:** Wer die Erfassung abbricht, bricht ab; es braucht **keine Bestätigung** («Verwerfen») mehr. Ersetzt Q-INT-01-42, soweit dort die Rückfrage bestätigt wurde.",
   "beitrag": "B-44"
  },
  {
   "id": "Q-INT-01-67",
   "text": "**Freigabe von UC-01 v1.1 und UC-02 v1.2** (Abbrechen ohne Rückfrage). Der Stand soll in den Hauptzweig **main** übernommen werden; Korrekturen nach der Prüfung durch den Auftraggeber folgen in einem **neuen Branch**.",
   "beitrag": "B-46"
  },
  {
   "id": "Q-INT-01-68",
   "text": "Die nächste Iteration umfasst **weitere Use Cases** und vor allem **UI-Design und Bedienbarkeit**. Die neuen Use Cases sollen erfasst und **ausgeschmückt** werden.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-69",
   "text": "Eine Aufgabe («Erinnerung») muss sich **bearbeiten** lassen, sowohl als **lokale** Aufgabe als auch als verknüpfte **Erinnerung**.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-70",
   "text": "Eine Aufgabe muss sich **löschen** lassen. Eine **lokale** Aufgabe wird **ohne Bestätigung** gelöscht. Bei einer **verlinkten Erinnerung** fragt die App, ob **nur der Link** oder **auch die Erinnerung** gelöscht werden soll; **Abbrechen** muss möglich sein.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-71",
   "text": "**Bezeichnung**, **Ziel** und **Beschreibung** eines Vorhabens müssen sich **nachträglich ändern** lassen. Die Bezeichnung muss **eindeutig** sein, darf **nicht leer** sein und hat **mindestens 2 Zeichen**.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-72",
   "text": "Beim **Verlinken** einer Erinnerung sollen sich **ohne Suchbegriff alle Erinnerungen auflisten** lassen.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-73",
   "text": "Für das Bearbeiten von Aufgaben soll es **einen oder mehrere Prototypen** geben: im **Dialog**, **inline** oder als **Kombination** von beidem.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-74",
   "text": "Es braucht eine **Mac-, iPad- und iPhone-Variante** (allenfalls als eigenes Paket). Ist **genügend Platz** vorhanden, soll er **sinnvoll genutzt** werden, z. B. für eine bessere **Navigation über die Vorhaben hinweg**.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-75",
   "text": "Die Bedienung soll **geräteoptimiert** sein: **Touch** bzw. **Maus**; auf dem **iPad** wird teilweise auch die **Maus** verwendet.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-76",
   "text": "Der Agent schnürt ein **sinnvolles Paket** für die nächste Runde, baut es danach auf Basis von **main** (vorher zusammenführen) und beschreibt **mögliche weitere Pakete**.",
   "beitrag": "B-48"
  },
  {
   "id": "Q-INT-01-77",
   "text": "**Empfehlung umsetzen** (Freigabe Inkrement 3): Variante C zum Bearbeiten, UC-04 im Paket, Termine ebenfalls bearbeiten und entfernen; UC-01 v1.2, UC-04, UC-08, UC-12 v1.1, UC-13 und UC-14 freigegeben. Umsetzung auf dem bestehenden Pull Request.",
   "beitrag": "B-50"
  },
  {
   "id": "Q-INT-01-78",
   "text": "Der Requirements Engineer führt eine **CRUD-Matrix**: eine Achse die **Use Cases**, die andere die **Datenobjekte**; je Zelle, ob der Use Case das Datenobjekt anlegt, liest, ändert oder löscht. Sie wird **laufend aktuell gehalten**.",
   "beitrag": "B-52"
  },
  {
   "id": "Q-INT-01-79",
   "text": "**Später** (Backlog): eine eigene **Website auf GitHub Pages**, die Anforderungen und Rückverfolgbarkeit samt **interaktiven Prototypen** zeigt und so die Idee des Tracings vermittelt.",
   "beitrag": "B-52"
  },
  {
   "id": "Q-INT-01-80",
   "text": "**Später** (Backlog): **Kontakte** führen. Pflichtangabe wie im Apple-Kontaktformular mindestens **Vorname oder Spitzname**. Vorhabenübergreifende und andere wichtige Kontakte (auch bestehende) lassen sich **ins Adressbuch überführen** oder **von dort verlinken**. Analog zu den Erinnerungen, aber nicht gleich: **lokaler** Kontakt, **verlinkter globaler** Kontakt («nur schreibend mit Link») oder **Umwandeln lokal → global**, **nicht umgekehrt**.",
   "beitrag": "B-53"
  },
  {
   "id": "Q-INT-01-81",
   "text": "**Später** (Backlog): **Terminverwaltung**. Eingeplant werden **Blocker für Arbeiten** und **Termine** (z. B. Besuche, Telefonate), **abgeglichen mit dem Kalender**. Termine sind **lokal oder global** (im Kalender) möglich und lassen sich **umwandeln**, analog zu den Erinnerungen.",
   "beitrag": "B-55"
  },
  {
   "id": "Q-INT-01-82",
   "text": "Gesucht sind die **Möglichkeiten**, die Daten zwischen **Mac, iPad und iPhone abzugleichen**, bewertet auch danach, ob sie **ohne bezahltes Apple-Developer-Konto** funktionieren (App auf iPhone und iPad dann 7 Tage lauffähig; der Auftraggeber hält das für «mässig eingeschränkt»).",
   "beitrag": "B-57, B-59"
  },
  {
   "id": "Q-INT-01-83",
   "text": "Gesucht ist die beste Methode, die **jetzt ohne Abo** abgleicht und sich **später möglichst einfach** auf die offizielle Synchronisation von Apple überführen lässt.",
   "beitrag": "B-61"
  },
  {
   "id": "Q-INT-01-84",
   "text": "Der **Abgleich zwischen Geräten** ist das **nächste Paket**. Er wird im **Backlog** genau so beschrieben, wie besprochen. **Für welchen Weg, entscheidet der Auftraggeber später.**",
   "beitrag": "B-63"
  },
  {
   "id": "Q-INT-01-85",
   "text": "Als Nächstes braucht es die **Projekt-Website** mit Anforderungen, Spezifikation, Screens und Rückverfolgbarkeit. Zuerst **2–3 interaktive Prototypen**, aus denen der Auftraggeber auswählt.",
   "beitrag": "B-65"
  },
  {
   "id": "Q-INT-01-86",
   "text": "Gewählt wird eine **Kombination** nach Empfehlung des Agenten (Variante D): Gerüst «Handbuch», Use-Case-Seiten als Geschichte, Spurdiagramm pro Detailseite.",
   "beitrag": "B-67, B-69"
  },
  {
   "id": "Q-INT-01-87",
   "text": "Die Website ist **öffentlich auf GitHub Pages**, aber **ohne Interview-Protokoll**. Die Einstellungen am Repository sind gemacht.",
   "beitrag": "B-70"
  },
  {
   "id": "Q-INT-01-88",
   "text": "**Variante D** wird die Website. Das **Interview** darf **nicht öffentlich** werden, **alle Interviewtexte** sind zu **anonymisieren** (keine Namen). Danach wird die Website **veröffentlicht**.",
   "beitrag": "B-72"
  },
  {
   "id": "Q-INT-01-89",
   "text": "Das Interview liegt nur **sinngemäss und stark anonymisiert** vor, ohne konkrete Projekte, Personen, Orte und Organisationen (nur allgemeine Kategorien wie Lehrtätigkeit oder Bauvorhaben). Das gilt auch für **alle künftigen Aussagen**. Die **Rückverfolgbarkeit** bis zum Test bleibt erhalten. Das Repository bleibt **öffentlich**.",
   "beitrag": "B-74, B-76"
  }
 ],
 "crud": [
  [
   "UC",
   "Use Case",
   "DM-Vorhaben",
   "DM-Abschlusskriterium",
   "DM-Aufgabe",
   "DM-Frist",
   "DM-Termin",
   "DM-Arbeitsblock",
   "DM-Kontakt",
   "DM-Beteiligung",
   "DM-Dokumentverweis",
   "DM-Mailverweis",
   "DM-Projektordner"
  ],
  [
   "UC-01",
   "[Vorhaben aufsetzen](../20-use-cases/UC-01-vorhaben-aufsetzen.md)",
   "CR¹",
   "C",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-02",
   "[Eckpunkte erfassen](../20-use-cases/UC-02-eckpunkte-erfassen.md)",
   "RU²",
   "",
   "CR",
   "C³",
   "CR",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-03",
   "Arbeitszeit einplanen (vorläufig)",
   "R",
   "",
   "",
   "",
   "",
   "CR",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-04",
   "[Aufgabe erledigen](../20-use-cases/UC-04-aufgabe-erledigen.md)",
   "",
   "",
   "RU",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-05",
   "Kontakt zuordnen (vorläufig)",
   "R",
   "",
   "U",
   "",
   "U",
   "",
   "CRU",
   "CR",
   "",
   "",
   ""
  ],
  [
   "UC-06",
   "Dokument oder Mail verlinken (vorläufig)",
   "R",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   "CR",
   "CR",
   ""
  ],
  [
   "UC-07",
   "Projektordner verwalten (vorläufig)",
   "R",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   "CR"
  ],
  [
   "UC-08",
   "[Vorhaben einsehen, bearbeiten und starten](../20-use-cases/UC-08-vorhaben-bearbeiten.md)",
   "RU",
   "CRUD⁴",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-09",
   "Vorhaben abschliessen (vorläufig)",
   "RU",
   "RU",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-10",
   "Mit anderen Apps zusammenführen (vorläufig)",
   "R",
   "",
   "R",
   "R",
   "R",
   "R",
   "",
   "",
   "",
   "CR",
   ""
  ],
  [
   "UC-11",
   "Vorhaben überblicken (vorläufig)",
   "R",
   "R",
   "R",
   "R",
   "R",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-12",
   "[Aufgaben mit Erinnerungen verknüpfen](../20-use-cases/UC-12-aufgaben-mit-erinnerungen-verknuepfen.md)",
   "RU",
   "",
   "CRUD⁵",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-13",
   "[Aufgabe bearbeiten](../20-use-cases/UC-13-aufgabe-bearbeiten.md)",
   "",
   "",
   "RU",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-14",
   "[Aufgabe entfernen](../20-use-cases/UC-14-aufgabe-entfernen.md)",
   "U⁶",
   "",
   "CRD⁷",
   "",
   "",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "UC-15",
   "[Termin bearbeiten oder entfernen](../20-use-cases/UC-15-termin-bearbeiten-entfernen.md)",
   "",
   "",
   "",
   "",
   "CRUD⁷",
   "",
   "",
   "",
   "",
   "",
   ""
  ],
  [
   "**C** (Create)",
   "Der Use Case legt ein Exemplar des Datenobjekts an.",
   "UC-01 legt ein Vorhaben an."
  ],
  [
   "**R** (Read)",
   "Der Use Case liest oder zeigt das Datenobjekt an, auch um etwas zu prüfen.",
   "UC-02 zeigt das Vorhaben mit seinen Aufgaben."
  ],
  [
   "**U** (Update)",
   "Der Use Case ändert Angaben eines bestehenden Exemplars, auch Verknüpfungen und abgeleitete Stände.",
   "UC-04 setzt eine Aufgabe auf *erledigt*."
  ],
  [
   "**D** (Delete)",
   "Der Use Case löscht ein Exemplar oder entfernt es aus dem Vorhaben.",
   "UC-14 entfernt eine Aufgabe."
  ],
  [
   "UC",
   "Entität",
   "Befund"
  ]
 ],
 "adr": [
  {
   "id": "ADR-0001",
   "titel": "ADR-0001: Native App für iPhone, iPad und Mac",
   "status": "Entwurf · Entscheid im Gespräch getroffen (siehe Quellen), Dokument noch nicht freigegeben"
  },
  {
   "id": "ADR-0002",
   "titel": "ADR-0002: Entwicklung in drei Ebenen",
   "status": "Entwurf · Entscheid im Gespräch getroffen (siehe Quellen), Dokument noch nicht freigegeben"
  },
  {
   "id": "ADR-0003",
   "titel": "ADR-0003: Keine externe KI im Produkt",
   "status": "Entwurf · Entscheid im Gespräch getroffen (siehe Quellen), Dokument noch nicht freigegeben"
  },
  {
   "id": "ADR-0004",
   "titel": "ADR-0004: Name «Zielgerade»",
   "status": "Entwurf · Entscheid im Gespräch getroffen (siehe Quellen), Dokument noch nicht freigegeben"
  },
  {
   "id": "ADR-0005",
   "titel": "ADR-0005: Spec-driven nach Artefakten des Unified Process",
   "status": "Entwurf · Entscheid im Gespräch getroffen (B-21), Dokument noch nicht freigegeben"
  },
  {
   "id": "ADR-0006",
   "titel": "ADR-0006: Spezifikation als Doku-Website (MkDocs)",
   "status": "Entwurf · vorgeschlagen"
  },
  {
   "id": "ADR-0007",
   "titel": "ADR-0007: Datenhaltung ab Inkrement 1 – versioniertes JSON-Dokument mit Migration im Kern",
   "status": "Entwurf · vorgeschlagen (Umsetzungsentscheid des Agenten in der Rolle Architekt; der Auftraggeber kann ihn kippen)"
  },
  {
   "id": "ADR-0008",
   "titel": "ADR-0008: Verknüpfung von Aufgaben mit Apple Erinnerungen",
   "status": "Entwurf · vorgeschlagen (fachlicher Kern als Vorschlag B-39 vom Auftraggeber freigegeben, Q-INT-01-60; technische Einzelheiten sind ein Vorschlag des Agenten in der Rolle Architekt)"
  },
  {
   "id": "ADR-0009",
   "titel": "ADR-0009: Navigation und Bearbeiten je Gerät",
   "status": "Entwurf · vorgeschlagen (fachlich freigegeben mit Variante C, Q-INT-01-77; technische Einzelheiten sind ein Vorschlag des Agenten in der Rolle Architekt)"
  },
  {
   "id": "ADR-0010",
   "titel": "ADR-0010: Öffentliche Projekt-Website aus der Spezifikation (GitHub Pages)",
   "status": "Entwurf · vorgeschlagen (Variante D vom Auftraggeber gewählt, B-72)"
  }
 ],
 "datenmodell_mermaid": "classDiagram\n    direction LR\n\n    class Vorhaben {\n        Text bezeichnung\n        Text ziel ?\n        Text beschreibung ?\n        Datum startdatum ?\n        Datum geplantesEnde ?\n        Aufzählung kritikalitaet\n        Aufzählung status\n        Datum abgeschlossenAm ?\n        Kennung erinnerungsliste ?\n        Kennung geloesteErinnerungen ?\n    }\n    class Abschlusskriterium {\n        Text beschreibung\n        JaNein erfuellt\n    }\n    class Aufgabe {\n        Text bezeichnung\n        Text beschreibung ?\n        Datum faelligkeitsdatum ?\n        Aufzählung prioritaet\n        Aufzählung status\n        Aufzählung art\n        Kennung erinnerung ?\n    }\n    class Frist {\n        Text bezeichnung\n        Datum datum\n    }\n    class Termin {\n        Text bezeichnung\n        DatumZeit beginn\n        DatumZeit ende ?\n        Text ort ?\n        Link link ?\n    }\n    class Arbeitsblock {\n        DatumZeit beginn\n        DatumZeit ende\n    }\n    class Kontakt {\n        Text name\n        Aufzählung herkunft\n        Link adressbuchVerweis ?\n        Text kontaktangaben ?\n    }\n    class Beteiligung {\n        Text rolle ?\n    }\n    class Dokumentverweis {\n        Text bezeichnung\n        Link ort\n    }\n    class Mailverweis {\n        Text betreff\n        Text absender\n        DatumZeit datum\n        Link link\n    }\n    class Projektordner {\n        Aufzählung speicherort\n        Link pfad\n    }\n\n    Vorhaben \"1\" *-- \"0..*\" Abschlusskriterium : wird abgeschlossen, wenn\n    Vorhaben \"1\" *-- \"0..*\" Aufgabe : umfasst\n    Vorhaben \"1\" *-- \"0..*\" Frist : hat\n    Vorhaben \"1\" *-- \"0..*\" Termin : hat\n    Vorhaben \"1\" *-- \"0..*\" Arbeitsblock : eingeplant für\n    Vorhaben \"1\" *-- \"0..*\" Beteiligung\n    Beteiligung \"0..*\" --> \"1\" Kontakt\n    Aufgabe \"0..*\" --> \"0..*\" Kontakt : betrifft\n    Termin \"0..*\" --> \"0..*\" Kontakt : mit\n    Vorhaben \"1\" *-- \"0..*\" Dokumentverweis\n    Vorhaben \"1\" *-- \"0..*\" Mailverweis\n    Vorhaben \"1\" *-- \"0..1\" Projektordner\n"
};
