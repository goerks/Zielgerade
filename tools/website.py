#!/usr/bin/env python3
"""Öffentliche Projekt-Website erzeugen (BL-01, Variante D, Q-INT-01-86 bis Q-INT-01-88).

Liest die Spezifikation unter docs/ und schreibt eine statische Website nach <ziel>/:
index.html (Vorlage website/index.html), daten.js (aus der Spezifikation) und bilder/.

Datenschutz (Q-INT-01-87, Q-INT-01-88, A-48):
- Das wortgetreue Interview-Protokoll (docs/00-quellen/interview-protokoll.md) wird NICHT gelesen
  und darf nicht in der Website stehen. Die Prüfung am Ende bricht ab, wenn ein Zitat daraus auftaucht.
- Die Website darf keine E-Mail-Adressen und keine Begriffe aus der Sperrliste enthalten.
  Die Sperrliste (Namen, Konten) kommt aus der Umgebungsvariable WEBSITE_SPERRLISTE
  (kommagetrennt, z. B. als Actions-Secret), damit die Namen selbst nicht im öffentlichen Repository stehen.

Aufruf:  python3 tools/website.py <ziel> [--bilder <ordner>]
         --bilder: Ordner mit neueren Bildschirmfotos (z. B. ci-ergebnisse/neueste); fehlt ein Bild dort,
         wird das aus website/bilder/ genommen.
"""
from __future__ import annotations

import datetime
import json
import os
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "docs"
VORLAGE = ROOT / "website"
PROTOKOLL = D / "00-quellen" / "interview-protokoll.md"

# Bilder, die die Website zeigt (Dateiname ohne Endung). Quelle: UI-Tests in app/UITests (Name des Fotos).
BILDER = [
    "mac-ADR0009-geruest", "mac-UC08-inspektor", "mac-UC14-entfernt",
    "ios-ADR0009-geruest", "ios-UC04-erledigt",
    "ipad-ADR0009-geruest", "ipad-UC12-1b-suche",
    "iphone-2-detail",
]


def zeilen(pfad: Path):
    out = []
    for l in pfad.read_text(encoding="utf-8").splitlines():
        if l.startswith("|") and not re.match(r"^\|\s*-", l):
            out.append([c.strip() for c in l.strip().strip("|").split("|")])
    return out


def ohne_links(t: str) -> str:
    """Markdown-Links als reiner Text; Links auf das Protokoll verschwinden ganz."""
    t = re.sub(r"\[([^\]]+)\]\([^)]*interview-protokoll[^)]*\)", r"\1", t)
    return re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", t)


def daten() -> dict:
    anf = {}
    for r in zeilen(D / "10-anforderungen/anforderungen.md"):
        if re.match(r"(FA|NFA|RB)-", r[0]):
            anf[r[0]] = {"id": r[0], "text": ohne_links(r[1]), "quelle": r[2], "status": r[3]}
    for r in zeilen(D / "60-traceability/index.md"):
        if r[0] in anf and len(r) == 5:
            anf[r[0]].update(
                usecases=[x.strip() for x in r[3].split(",") if x.strip().startswith("UC")],
                entitaeten=[x.strip() for x in r[4].split(",") if x.strip().startswith("DM")],
            )
    ucs = []
    for r in zeilen(D / "20-use-cases/index.md"):
        if re.match(r"UC-\d\d$", r[0]) and len(r) >= 6:
            m = re.search(r"\(([^)]+\.md)\)", r[1])
            uc = {"id": r[0], "titel": ohne_links(r[1]), "ebene": r[2], "ausarbeitung": r[3],
                  "deckt": [x.strip() for x in r[4].split(",") if x.strip()], "status": r[5]}
            if m and (D / "20-use-cases" / m.group(1)).exists():
                t = (D / "20-use-cases" / m.group(1)).read_text(encoding="utf-8")
                uc["markdown"] = ohne_links(re.sub(r"^---.*?---\n", "", t, flags=re.S))
            ucs.append(uc)
    ann, fra = [], []
    for r in zeilen(D / "10-anforderungen/annahmen-und-fragen.md"):
        if re.match(r"A-\d\d$", r[0]) and len(r) >= 5:
            ann.append({"id": r[0], "text": ohne_links(r[1]), "begruendung": ohne_links(r[2]), "betrifft": r[3], "status": r[4]})
        elif re.match(r"F-\d\d$", r[0]):
            fra.append({"id": r[0], "text": ohne_links(r[1]), "rest": [ohne_links(x) for x in r[2:]]})
    # Verdichtete, anonymisierte Aussagen (A-48); die Beitragsnummer B-nn bleibt nur als Text.
    quellen = [{"id": r[0], "text": ohne_links(r[1]), "beitrag": r[-1]}
               for r in zeilen(D / "00-quellen/interview-verdichtet.md") if re.match(r"Q-INT-", r[0])]
    crud = [r for r in zeilen(D / "30-datenmodell/crud-matrix.md")
            if r and (r[0].startswith("UC") or "Use Case" in r[0] or r[0].startswith("**"))]
    adr = []
    for f in sorted((D / "40-architektur/entscheidungen").glob("0*.md")):
        t = f.read_text(encoding="utf-8")
        m = re.search(r"^# (.+)$", t, re.M)
        s = re.search(r"\*\*Status:\*\*\s*(.+)", t)
        adr.append({"id": "ADR-" + f.name[:4], "titel": m.group(1) if m else f.stem, "status": s.group(1).strip() if s else ""})
    mer = re.search(r"```mermaid\n(.*?)```", (D / "30-datenmodell/datenmodell.md").read_text(encoding="utf-8"), re.S)
    return {"projekt": "Zielgerade", "stand": datetime.date.today().isoformat(),
            "anforderungen": list(anf.values()), "usecases": ucs, "annahmen": ann, "fragen": fra,
            "quellen": quellen, "crud": crud, "adr": adr,
            "datenmodell_mermaid": mer.group(1) if mer else ""}


def pruefen(text: str) -> list[str]:
    """Datenschutzprüfung der fertigen Website (Q-INT-01-87, Q-INT-01-88)."""
    fehler = []
    # 1. Kein Zitat aus dem wortgetreuen Protokoll (Beiträge des Auftraggebers stehen dort als «> …»).
    if PROTOKOLL.exists():
        for l in PROTOKOLL.read_text(encoding="utf-8").splitlines():
            if l.startswith("> ") and len(l) > 40:
                stueck = l[2:].strip()[:60]
                if len(stueck) >= 40 and stueck in text:
                    fehler.append(f"Zitat aus dem Interview-Protokoll gefunden: «{stueck}…»")
    # 2. Keine E-Mail-Adressen.
    for m in re.findall(r"[\w.+-]+@[\w-]+\.[\w.]+", text):
        fehler.append(f"E-Mail-Adresse gefunden: {m}")
    # 3. Keine Begriffe aus der Sperrliste (Namen, Konten), die nur als Secret vorliegt.
    for begriff in [b.strip() for b in os.environ.get("WEBSITE_SPERRLISTE", "").split(",") if b.strip()]:
        if re.search(re.escape(begriff), text, re.I):
            fehler.append("Begriff aus der Sperrliste gefunden (Wert nicht ausgegeben)")
    return fehler


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    ziel = Path(sys.argv[1])
    bilder_quelle = Path(sys.argv[sys.argv.index("--bilder") + 1]) if "--bilder" in sys.argv else None
    if ziel.exists():
        shutil.rmtree(ziel)
    (ziel / "bilder").mkdir(parents=True)

    js = "window.ZIELGERADE = " + json.dumps(daten(), ensure_ascii=False, indent=1) + ";\n"
    html = (VORLAGE / "index.html").read_text(encoding="utf-8")
    fehler = pruefen(js + html)
    if fehler:
        for f in fehler:
            print("FEHLER:", f)
        print("Website NICHT erzeugt.")
        return 1
    (ziel / "daten.js").write_text(js, encoding="utf-8")
    (ziel / "index.html").write_text(html, encoding="utf-8")
    (ziel / ".nojekyll").write_text("", encoding="utf-8")

    neu = 0
    for name in BILDER:
        kandidat = None
        if bilder_quelle and bilder_quelle.exists():
            treffer = sorted(bilder_quelle.rglob(f"{name}_*.png")) + sorted(bilder_quelle.rglob(f"{name}.png"))
            kandidat = treffer[0] if treffer else None
        if kandidat:
            try:
                from PIL import Image
                im = Image.open(kandidat).convert("RGB")
                im.thumbnail((900, 900))
                im.save(ziel / "bilder" / f"{name}.jpg", quality=80)
                neu += 1
                continue
            except Exception as e:  # noqa: BLE001
                print(f"Hinweis: {kandidat} nicht verwendbar ({e}), nehme Vorlage")
        shutil.copy(VORLAGE / "bilder" / f"{name}.jpg", ziel / "bilder" / f"{name}.jpg")
    print(f"Website erzeugt in {ziel}: {len(BILDER)} Bilder ({neu} aus der CI), Datenschutzprüfung bestanden.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
