#!/usr/bin/env python3
"""Spec-Explorer: Spezifikation mit Rückverfolgbarkeit und Mock-Screens als eine Webseite.

WEGWERF-PROTOTYP (Status: Entwurf). Zeigt, wie eine Doku-Website aussehen könnte,
die aus der Spezifikation erzeugt wird: jede Kennung mit Wortlaut und Status,
die Kette Quelle → Anforderung → Use Case → Datenmodell → Mock-Screen in beide
Richtungen, und Mock-Screens, deren Elemente auf die Spezifikation verweisen.

    python3 tools/spec-explorer.py [--branch main] [--out docs/50-prototyp/spec-explorer.html]

Eingaben: docs/ (wie tools/trace.py) und tools/spec-explorer/mocks.json.
Kennungen in den Mocks, die es in der Spezifikation nicht gibt, sind Fehler.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import re
import subprocess
from collections import defaultdict
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
HERE = ROOT / "tools" / "spec-explorer"
REPO = "https://github.com/goerks/Zielgerade/blob/{branch}/"

_ps = importlib.util.spec_from_file_location("ps", ROOT / "tools" / "prototyp-spec.py")
ps = importlib.util.module_from_spec(_ps)
_ps.loader.exec_module(ps)

REQ = re.compile(r"(?<![\w-])(?:FA|NFA|RB)-[A-Z]{2,3}-\d{2}(?![\w-])")
SRC = re.compile(r"(?<![\w-])Q-INT-\d{2}-\d{2}(?![\w-])")
ANN = re.compile(r"(?<![\w-])A-\d{2}(?![\w-])")
FRG = re.compile(r"(?<![\w-])F-\d{2}(?![\w-])")
DM = re.compile(r"(?<![\w-])DM-[A-ZÄÖÜ][A-Za-zäöüÄÖÜ]+(?![\w-])")
UC = re.compile(r"(?<![\w-])UC-\d{2}(?!\.\w|\*|[\w-])")
ANY = re.compile(r"(?<![\w-])(Q-INT-\d{2}-\d{2}|(?:FA|NFA|RB)-[A-Z]{2,3}-\d{2}|A-\d{2}|F-\d{2}|UC-\d{2}|"
                 r"DM-[A-ZÄÖÜ][A-Za-zäöüÄÖÜ]+|ADR-\d{4})(?![\w-])")


def kategorie(ident: str, kind: str) -> str:
    if ident.startswith("Q-INT"):
        return "Quelle"
    if REQ.fullmatch(ident):
        return "Anforderung"
    if ident.startswith("A-"):
        return "Annahme"
    if ident.startswith("F-"):
        return "Frage"
    if re.fullmatch(r"UC-\d{2}", ident):
        return "Use Case"
    if ident.startswith("UC-"):
        return "Schritt"
    return kind


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--branch", default="main")
    ap.add_argument("--out", default=str(DOCS / "50-prototyp" / "spec-explorer.html"))
    args = ap.parse_args()
    base = REPO.format(branch=args.branch)

    # --- Elemente: Wortlaut, Status, Link (gleiche Quelle wie die Spec-Hinweise im Prototyp)
    spec = ps.collect(base)
    items: dict[str, dict] = {}
    for ident, e in spec.items():
        kat = kategorie(ident, e["k"])
        item = {"k": kat, "x": e["x"], "s": ps.clean(e["s"]), "u": e["u"], "d": e["k"]}
        if kat == "Schritt":
            item["p"] = ident[:5]
        if kat == "Use Case":
            item["x"] = re.sub(r"\s*⚠️.*", "", item["x"])
        items[ident] = item

    edges: set[tuple[str, str]] = set()

    def link(a: str, b: str):
        if a != b and a in items and b in items:
            edges.add(tuple(sorted((a, b))))

    # Anforderung → Quelle/Annahme/Frage (Spalte «Quelle» und Text)
    for _, c in ps.table_rows(DOCS / "10-anforderungen" / "anforderungen.md"):
        if REQ.fullmatch(c[0]) and len(c) >= 4:
            for q in SRC.findall(c[2]) + ANN.findall(c[2]) + ANN.findall(c[1]) + FRG.findall(c[1]):
                link(c[0], q)

    # Annahmen und Fragen → «betrifft»
    for _, c in ps.table_rows(DOCS / "10-anforderungen" / "annahmen-und-fragen.md"):
        if re.fullmatch(r"[AF]-\d{2}", c[0]):
            for ref in ANY.findall(" ".join(c[2:4])):
                if not ref.startswith(("Q-INT", "A-", "F-")):
                    link(c[0], ref)

    # Use Cases: Übersicht (funktionale Anforderungen) und Abschnitt «Rückverfolgbarkeit»
    for _, c in ps.table_rows(DOCS / "20-use-cases" / "index.md"):
        if UC.fullmatch(c[0]):
            for r in REQ.findall(c[4]):
                link(c[0], r)
    for path in sorted((DOCS / "20-use-cases").glob("UC-*.md")):
        uc = path.name[:5]
        text = path.read_text(encoding="utf-8")
        sect = text.split("## Rückverfolgbarkeit", 1)[-1] if "## Rückverfolgbarkeit" in text else ""
        for ref in ANY.findall(sect):
            if not ref.startswith(("UC-", "ADR-")):
                link(uc, ref)
        for step, e in items.items():
            if e.get("p") == uc:
                link(step, uc)
                for ref in ANY.findall(spec[step]["x"]):
                    if not ref.startswith("UC-"):
                        link(step, ref)

    # Datenmodell: Entitäten mit Herkunft
    dm_text = (DOCS / "30-datenmodell" / "datenmodell.md").read_text(encoding="utf-8")
    for block in re.split(r"^### ", dm_text, flags=re.M)[1:]:
        name, body = block.split("\n", 1)
        name = name.strip()
        if not DM.fullmatch(name):
            continue
        first = next((p.strip() for p in body.split("\n\n") if p.strip() and not p.strip().startswith("|")), "")
        items[name] = {"k": "Entität", "x": ps.clean(first), "s": "", "d": "Entität im Datenmodell",
                       "u": base + "docs/30-datenmodell/datenmodell.md#" + name.lower()}
        for ref in set(REQ.findall(body)) | set(ANN.findall(body)) | set(FRG.findall(body)):
            link(name, ref)
        for ref in UC.findall(body):
            link(name, ref)

    # Mock-Screens
    mocks = json.loads((HERE / "mocks.json").read_text(encoding="utf-8"))["mocks"]
    fehler = []
    for m in mocks:
        items[m["id"]] = {"k": "Mock", "x": m["titel"], "s": "Entwurf", "d": "Mock-Screen (Wegwerf-Prototyp)", "u": ""}
        for uc in m["uc"]:
            link(m["id"], uc)
        for el in m["elemente"]:
            for ref in el["ids"]:
                if ref not in items:
                    fehler.append(f"{m['id']}: Kennung {ref} gibt es in der Spezifikation nicht")
                link(m["id"], ref)

    # Erwähnungen in allen Dokumenten (für «erwähnt in»)
    erw: dict[str, set] = defaultdict(set)
    seiten = {}
    for path in sorted(DOCS.rglob("*.md")):
        rel = path.relative_to(DOCS).as_posix()
        if rel.startswith("60-traceability"):
            continue
        txt = path.read_text(encoding="utf-8")
        t = re.search(r"^# (.+)$", txt, re.M)
        seiten[rel] = {"t": ps.clean(t.group(1)) if t else rel, "u": base + "docs/" + rel}
        for ref in set(ANY.findall(txt)):
            if ref in items:
                erw[ref].add(rel)

    # Trace-Prüfung übernehmen
    pruef = subprocess.run(["python3", str(ROOT / "tools" / "trace.py"), "--check"], capture_output=True, text=True)
    zeile = next((z for z in pruef.stdout.splitlines() if "Fehler," in z), "")

    try:
        commit = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
    except OSError:
        commit = ""

    data = {
        "items": items,
        "edges": sorted(edges),
        "mocks": mocks,
        "erw": {k: sorted(v) for k, v in erw.items()},
        "seiten": seiten,
        "meta": {"datum": date.today().isoformat(), "commit": commit, "pruefung": zeile, "prototyp": "prototyp.html"},
    }
    html = (HERE / "vorlage.html").read_text(encoding="utf-8")
    html = html.replace("/*DATA*/null", json.dumps(data, ensure_ascii=False, separators=(",", ":")))
    Path(args.out).write_text(html, encoding="utf-8")

    n = defaultdict(int)
    for e in items.values():
        n[e["k"]] += 1
    print(", ".join(f"{v} {k}" for k, v in sorted(n.items())), f"· {len(edges)} Verknüpfungen")
    print(f"Geschrieben: {Path(args.out).resolve().relative_to(ROOT)}")
    for f in fehler:
        print("Fehler  ", f)
    return 1 if fehler else 0


if __name__ == "__main__":
    raise SystemExit(main())
