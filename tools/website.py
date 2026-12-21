#!/usr/bin/env python3
"""Öffentliche Projekt-Website erzeugen (BL-01, Variante D, Q-INT-01-86 bis Q-INT-01-88).

Liest die Spezifikation unter docs/ und schreibt eine statische Website nach <ziel>/:
index.html (Vorlage website/index.html), daten.js (aus der Spezifikation) und bilder/.

Screens (tools/screens.py): Bildschirmfotos werden über die UI-Tests der Spezifikation zugeordnet
(Kennung im Fotonamen, Kennungen im Test; ⚠️ A-49), Stellen in den Prototypen über ihre Spec-Hinweise.

Datenschutz (Q-INT-01-87, Q-INT-01-88, A-48):
- Ein wortgetreues Interview gibt es nicht mehr; das sinngemässe, anonymisierte Interview
  (docs/00-quellen/interview-anonymisiert.md, Beiträge B-nn) wird nicht gelesen, B-nn erscheinen nur als Text.
- Die Website darf keine E-Mail-Adressen und keine Begriffe aus der Sperrliste enthalten
  (tools/sperrliste.py: Secret WEBSITE_SPERRLISTE oder lokale Datei .sperrliste),
  damit die Begriffe selbst nicht im öffentlichen Repository stehen.

Aufruf:  python3 tools/website.py <ziel> [--bilder <ordner>]
         --bilder: Ordner mit neueren Bildschirmfotos (z. B. ci-ergebnisse/neueste). Gesucht wird in neueste/
         und danach in laeufe/<sha>/ (jüngster Lauf zuerst); fehlt ein Bild dort, wird das aus website/bilder/
         genommen.
         --vorlage-auffrischen: zusätzlich website/bilder/ mit den gefundenen Fotos ergänzen (lokal, von Hand).
"""
from __future__ import annotations

import datetime
import importlib.util
import json
import os
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "docs"
VORLAGE = ROOT / "website"

sys.path.insert(0, str(ROOT / "tools"))
import screens as SCR  # noqa: E402

_ps = importlib.util.spec_from_file_location("ps", ROOT / "tools" / "prototyp-spec.py")
PS = importlib.util.module_from_spec(_ps)
_ps.loader.exec_module(PS)


def schritte() -> dict[str, str]:
    """Wortlaut jedes Use-Case-Schritts (UC-12.1b → Text), wie in den Spec-Hinweisen der Prototypen."""
    return {k: v["x"] for k, v in PS.collect("").items() if re.match(r"UC-\d\d[.*]", k)}


def zeilen(pfad: Path):
    out = []
    for l in pfad.read_text(encoding="utf-8").splitlines():
        if l.startswith("|") and not re.match(r"^\|\s*-", l):
            out.append([c.strip() for c in l.strip().strip("|").split("|")])
    return out


def ohne_links(t: str) -> str:
    """Markdown-Links als reiner Text."""
    return re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", t)


def daten(scr: list[dict] | None = None) -> dict:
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
    scr = scr or []
    texte = schritte()
    stellen = SCR.prototyp_stellen()
    tests = sorted({f["test"] for f in SCR.fotos_aus_tests()})
    genannt = {x["schritt"] for x in scr} | {i for x in scr for i in x["ids"]} | {s["id"] for s in stellen}
    return {"projekt": "Zielgerade", "stand": datetime.date.today().isoformat(),
            "screens": scr, "stellen": stellen, "uitests": len(tests),
            "prototypen": [{"key": p["key"], "titel": p["titel"], "datei": p["datei"],
                            "url": SCR.REPO_BLOB + "docs/50-prototyp/" + p["datei"]} for p in SCR.PROTOTYPEN],
            "schritte": {k: v for k, v in texte.items() if k in genannt},
            "schrittIds": SCR.schritt_kennungen(),
            "anforderungen": list(anf.values()), "usecases": ucs, "annahmen": ann, "fragen": fra,
            "quellen": quellen, "crud": crud, "adr": adr,
            "datenmodell_mermaid": mer.group(1) if mer else ""}


def pruefen(text: str) -> list[str]:
    """Datenschutzprüfung der fertigen Website (Q-INT-01-87, Q-INT-01-88)."""
    fehler = []
    # 1. Keine E-Mail-Adressen.
    for m in re.findall(r"[\w.+-]+@[\w-]+\.[\w.]+", text):
        fehler.append(f"E-Mail-Adresse gefunden: {m}")
    # 2. Keine Begriffe aus der Sperrliste (Namen, Konten, konkrete Projekte), die nur als Secret vorliegt.
    import sperrliste
    if sperrliste.treffer_im_text(text):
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

    dateien = SCR.fotos_finden(bilder_quelle, VORLAGE / "bilder")
    scr = SCR.screens(dateien, schritte())
    js = "window.ZIELGERADE = " + json.dumps(daten(scr), ensure_ascii=False, indent=1) + ";\n"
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
    auffrischen = "--vorlage-auffrischen" in sys.argv
    for eintrag in scr:
        quelle, ziel_bild = dateien[eintrag["f"][:-4]], ziel / "bilder" / eintrag["f"]
        if quelle.suffix == ".png":
            try:
                from PIL import Image
                im = Image.open(quelle).convert("RGB")
                im.thumbnail((900, 900))
                im.save(ziel_bild, quality=80)
                neu += 1
                if auffrischen:
                    shutil.copy(ziel_bild, VORLAGE / "bilder" / eintrag["f"])
                continue
            except Exception as e:  # noqa: BLE001
                print(f"Hinweis: {quelle} nicht verwendbar ({e}), nehme Vorlage")
                quelle = VORLAGE / "bilder" / eintrag["f"]
        if quelle.exists():
            shutil.copy(quelle, ziel_bild)
        else:
            print(f"Hinweis: kein Bild für {eintrag['f']}")
    print(f"Website erzeugt in {ziel}: {len(scr)} Bilder ({neu} aus der CI), "
          f"{len(SCR.prototyp_stellen())} Prototyp-Stellen, Datenschutzprüfung bestanden.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
