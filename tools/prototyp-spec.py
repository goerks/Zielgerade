#!/usr/bin/env python3
"""Schreibt die Spezifikation als Nachschlagetabelle in den Prototyp.

Die Spec-Hinweise im Prototyp (z. B. «FA-VOR-01», «UC-01.4a») zeigen damit beim
Darüberfahren den Text und springen beim Anklicken an die Stelle in der
Spezifikation auf GitHub. Aufruf nach jeder Änderung an der Spezifikation:

    python3 tools/prototyp-spec.py [--branch main]

Der Block zwischen /* SPEC-START */ und /* SPEC-END */ in
docs/50-prototyp/prototyp.html wird ersetzt. Status: Entwurf (Werkzeug).
"""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
PROTO = DOCS / "50-prototyp" / "prototyp.html"
REPO = "https://github.com/goerks/Zielgerade/blob/{branch}/"


def slug(heading: str) -> str:
    """Anker so, wie GitHub ihn aus einer Überschrift bildet."""
    s = heading.strip().lower()
    s = re.sub(r"[^\w\- ]", "", s)
    return s.replace(" ", "-")


def clean(text: str) -> str:
    text = re.sub(r"\[(.*?)\]\(.*?\)", r"\1", text)
    text = text.replace("\\*", "*").replace("**", "").replace("<br>", " ")
    text = re.sub(r"(?<!\w)\*(?!\s)(.+?)(?<!\s)\*(?!\w)", r"\1", text)
    return re.sub(r"\s+", " ", text).strip()


def sections(path: Path):
    """Zeilen mit der jeweils aktuellen Überschrift (für den Anker)."""
    heading = ""
    for line in path.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^#{2,4} (.+)$", line)
        if m:
            heading = m.group(1)
        yield heading, line


def table_rows(path: Path):
    for heading, line in sections(path):
        if line.startswith("|") and not re.match(r"^\|\s*-", line):
            yield heading, [c.strip() for c in line.strip().strip("|").split("|")]


def collect(base: str) -> dict:
    spec: dict[str, dict] = {}

    def put(ident, kind, text, rel, heading="", status=""):
        spec[ident] = {"k": kind, "x": clean(text), "s": status, "u": base + rel + (f"#{slug(heading)}" if heading else "")}

    rel = "docs/10-anforderungen/anforderungen.md"
    for h, c in table_rows(DOCS / "10-anforderungen" / "anforderungen.md"):
        if re.fullmatch(r"(FA|NFA|RB)-[A-Z]{2,3}-\d{2}", c[0]) and len(c) >= 4:
            put(c[0], "Anforderung", c[1], rel, h, c[3])

    rel = "docs/10-anforderungen/annahmen-und-fragen.md"
    for h, c in table_rows(DOCS / "10-anforderungen" / "annahmen-und-fragen.md"):
        if re.fullmatch(r"A-\d{2}", c[0]):
            put(c[0], "Annahme", c[1], rel, h, c[4] if len(c) > 4 else "")
        elif re.fullmatch(r"F-\d{2}", c[0]):
            put(c[0], "Offene Frage", c[1], rel, h, c[3] if len(c) > 3 else "")

    rel = "docs/00-quellen/interview-verdichtet.md"
    for h, c in table_rows(DOCS / "00-quellen" / "interview-verdichtet.md"):
        if re.fullmatch(r"Q-INT-\d{2}-\d{2,3}", c[0]):
            put(c[0], f"Aussage aus dem Interview ({c[2]})", c[1], rel, h)

    rel = "docs/20-use-cases/index.md"
    for h, c in table_rows(DOCS / "20-use-cases" / "index.md"):
        if re.fullmatch(r"UC-\d{2}", c[0]):
            put(c[0], f"Use Case, {clean(c[3])}", c[1], rel, h, c[5])

    for path in sorted((DOCS / "20-use-cases").glob("UC-*.md")):
        uc, rel = path.name[:5], f"docs/20-use-cases/{path.name}"
        spec[uc]["u"] = base + rel
        for h, line in sections(path):
            if h.startswith("Hauptszenario") and (m := re.match(r"^(\d+)\. (.+)$", line)):
                put(f"{uc}.{m.group(1)}", f"{uc} Hauptszenario, Schritt {m.group(1)}", m.group(2), rel, h)
            elif h == "Erweiterungen":
                if m := re.match(r"^- \*\*(\\?\*?\w*)\. (.+?)\*\*", line):
                    step = m.group(1).replace("\\", "")
                    put(f"{uc}.{step}" if step[0] != "*" else f"{uc}{step}", f"{uc} Erweiterung {step}", m.group(2).rstrip(":"), rel, h)
                elif m := re.match(r"^\s+- (\\?\*?\w+)\. (.+)$", line):
                    step = m.group(1).replace("\\", "")
                    put(f"{uc}.{step}" if step[0] != "*" else f"{uc}{step}", f"{uc} Erweiterung, Schritt {step}", m.group(2), rel, h)
    return spec


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--branch", default="spec/uc01-uc02")
    args = ap.parse_args()
    spec = collect(REPO.format(branch=args.branch))
    html = PROTO.read_text(encoding="utf-8")
    block = "/* SPEC-START */\nconst SPEC = " + json.dumps(spec, ensure_ascii=False, indent=0) + ";\n/* SPEC-END */"
    new, n = re.subn(r"/\* SPEC-START \*/.*?/\* SPEC-END \*/", lambda _: block, html, flags=re.S)
    if n != 1:
        raise SystemExit("Marker /* SPEC-START */ … /* SPEC-END */ nicht gefunden")
    PROTO.write_text(new, encoding="utf-8")
    used = set(re.findall(r'h\(([^)]*)\)', html))
    ids = {i for grp in used for i in re.findall(r'"([^"]+)"', grp)}
    missing = sorted(i for i in ids if re.match(r"^(FA|NFA|RB|A|F|UC|Q-INT)-", i) and i not in spec)
    print(f"{len(spec)} Einträge geschrieben")
    if missing:
        # Der Prototyp bildet den Stand vor UC v1.0 ab; alte Schrittnummern bleiben ohne Verweis (kein Fehler).
        print(f"Hinweis: im Prototyp verwendet, in der aktuellen Spezifikation nicht mehr vorhanden: {', '.join(missing)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
