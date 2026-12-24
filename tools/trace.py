#!/usr/bin/env python3
"""Rückverfolgbarkeit prüfen und Matrix erzeugen.

Liest die Spezifikation unter docs/, prüft Kennungen und Verweise und schreibt
docs/60-traceability/index.md. Rückgabewert 1, wenn Fehler gefunden wurden.

Aufruf:  python3 tools/trace.py            (prüfen und Matrix schreiben)
         python3 tools/trace.py --check    (nur prüfen, nichts schreiben)
"""
from __future__ import annotations

import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
OUT = DOCS / "60-traceability" / "index.md"

F_INTERVIEW = DOCS / "00-quellen" / "interview-verdichtet.md"
F_PROTOKOLL = DOCS / "00-quellen" / "interview-anonymisiert.md"
F_ANF = DOCS / "10-anforderungen" / "anforderungen.md"
F_ANN = DOCS / "10-anforderungen" / "annahmen-und-fragen.md"
F_UC_INDEX = DOCS / "20-use-cases" / "index.md"
D_UC = DOCS / "20-use-cases"
F_DM = DOCS / "30-datenmodell" / "datenmodell.md"
F_CRUD = DOCS / "30-datenmodell" / "crud-matrix.md"
D_ADR = DOCS / "40-architektur" / "entscheidungen"

ID_PATTERNS = {
    "Quelle": r"Q-INT-\d{2}-\d{2,3}",
    "Beitrag": r"B-\d{2}",
    "Anforderung": r"(?:FA|NFA|RB)-[A-Z]{2,3}-\d{2}",
    "Annahme": r"A-\d{2}",
    "Frage": r"F-\d{2}",
    "Use Case": r"UC-\d{2}",
    "Entität": r"DM-[A-ZÄÖÜ][A-Za-zäöüÄÖÜ]+",
    "ADR": r"ADR-\d{4}",
}
ANY_ID = re.compile(r"(?<![\w-])(" + "|".join(ID_PATTERNS.values()) + r")(?![\w-])")
REQ = re.compile(r"(?<![\w-])(?:FA|NFA|RB)-[A-Z]{2,3}-\d{2}(?![\w-])")
FA = re.compile(r"(?<![\w-])FA-[A-Z]{2,3}-\d{2}(?![\w-])")
SRC = re.compile(r"(?<![\w-])(?:Q-INT-\d{2}-\d{2,3}|A-\d{2})(?![\w-])")
DM = re.compile(r"(?<![\w-])DM-[A-ZÄÖÜ][A-Za-zäöüÄÖÜ]+(?![\w-])")
UC = re.compile(r"(?<![\w-])UC-\d{2}(?![\w-])")


def kind_of(ident: str) -> str:
    for kind, pattern in ID_PATTERNS.items():
        if re.fullmatch(pattern, ident):
            return kind
    return "?"


def rows(path: Path):
    """Tabellenzeilen (ohne Kopf/Trenner) als Liste von Zellen."""
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("|") and not re.match(r"^\|\s*-", line):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            yield cells


def front_status(path: Path) -> str | None:
    m = re.search(r"^status:\s*(.+)$", path.read_text(encoding="utf-8"), re.M)
    return m.group(1).strip() if m else None


class Befunde:
    def __init__(self):  # noqa: D401
        self.items: list[tuple[str, str, str]] = []

    def add(self, level: str, where: str, text: str):
        self.items.append((level, where, text))

    def count(self, level: str) -> int:
        return sum(1 for item in self.items if item[0] == level)


def abschnitt(text: str, titel: str) -> str:
    """Text eines Abschnitts «## titel» bis zur nächsten Überschrift der Ebene 2."""
    m = re.search(r"^## " + re.escape(titel) + r"\s*$(.*?)(?=^## |\Z)", text, re.M | re.S)
    return m.group(1) if m else ""


def pruefe_crud(befunde: Befunde, use_cases: dict, entitaeten: dict) -> None:
    """CRUD-Matrix (Use Cases × Entitäten) gegen Übersicht, Datenmodell und Rückverfolgbarkeit prüfen."""
    where = F_CRUD.name
    if not F_CRUD.exists():
        befunde.add("Fehler", where, "CRUD-Matrix fehlt")
        return
    text = F_CRUD.read_text(encoding="utf-8")
    matrix = abschnitt(text, "Matrix")
    kopf: list[str] = []
    zeilen: dict[str, dict[str, str]] = {}
    for line in matrix.splitlines():
        if not line.startswith("|") or re.match(r"^\|\s*-", line):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if cells[0] == "UC":
            kopf = cells[2:]
        elif UC.fullmatch(cells[0]):
            if len(cells) != len(kopf) + 2:
                befunde.add("Fehler", where, f"{cells[0]}: {len(cells) - 2} Zellen, erwartet {len(kopf)}")
                continue
            zeilen[cells[0]] = dict(zip(kopf, cells[2:]))
    if not kopf:
        befunde.add("Fehler", where, "Matrix ohne Kopfzeile «| UC | Use Case | DM-… |»")
        return

    # (a) Vollständigkeit in beide Richtungen
    for uc_id in use_cases:
        if uc_id not in zeilen:
            befunde.add("Fehler", where, f"Use Case {uc_id} fehlt in der Matrix")
    for uc_id in zeilen:
        if uc_id not in use_cases:
            befunde.add("Fehler", where, f"Matrix enthält unbekannten Use Case {uc_id}")
    for dm in entitaeten:
        if dm not in kopf:
            befunde.add("Fehler", where, f"Entität {dm} fehlt in der Matrix")
    for dm in kopf:
        if dm not in entitaeten:
            befunde.add("Fehler", where, f"Matrix enthält unbekannte Entität {dm}")

    # (c) gültige Zeichen: nur C, R, U, D (Reihenfolge CRUD), Anmerkungsziffern ignoriert
    belegt: dict[str, set] = {}
    for uc_id, zellen in zeilen.items():
        belegt[uc_id] = set()
        for dm, zelle in zellen.items():
            wert = re.sub(r"[¹²³⁴⁵⁶⁷⁸⁹⁰]", "", zelle).strip()
            if wert and (not re.fullmatch(r"C?R?U?D?", wert)):
                befunde.add("Fehler", where, f"{uc_id} × {dm}: ungültiger Zelleninhalt «{zelle}» (erlaubt: C, R, U, D in dieser Reihenfolge)")
            if wert:
                belegt[uc_id].add(dm)

    # Bekannte Abweichungen (freigegebene Use Cases): Warnung statt Fehler
    bekannt: set[tuple[str, str]] = set()
    for line in abschnitt(text, "Bekannte Abweichungen").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if line.startswith("|") and UC.fullmatch(cells[0]) and len(cells) > 1:
            bekannt.add((cells[0], cells[1]))

    # (b) Übereinstimmung mit der Rückverfolgbarkeit der ausgearbeiteten Use Cases
    for uc_id, uc in use_cases.items():
        if not uc["datei"] or uc_id not in belegt:
            continue
        trace_dm = uc["trace"].get("Datenmodell", set())
        for dm in sorted(belegt[uc_id] ^ trace_dm):
            wo = "Matrix" if dm in belegt[uc_id] else "Rückverfolgbarkeit"
            msg = f"{dm} steht nur in der {wo}, nicht in der {'Rückverfolgbarkeit' if wo == 'Matrix' else 'Matrix'} von {uc_id}"
            if (uc_id, dm) in bekannt:
                befunde.add("Warnung", where, f"bekannte Abweichung: {msg}")
            else:
                befunde.add("Fehler", where, msg)


def pruefe_screens(befunde: Befunde, anforderungen: dict, use_cases: dict, fa_zu_uc: dict) -> dict:
    """Bildschirmfotos der UI-Tests und Prototyp-Stellen gegen die Spezifikation prüfen (tools/screens.py).

    Gibt je Anforderung die Screens zurück: direkt (Foto oder Prototyp-Stelle nennt die Anforderung oder einen
    Schritt, dessen Wortlaut sie nennt) und nur über den Use Case.
    """
    import importlib.util
    sys.path.insert(0, str(ROOT / "tools"))
    import screens as scr
    spec_ps = importlib.util.spec_from_file_location("ps", ROOT / "tools" / "prototyp-spec.py")
    ps = importlib.util.module_from_spec(spec_ps)
    spec_ps.loader.exec_module(ps)
    spec = ps.collect("")
    bekannt = set(spec) | set(anforderungen) | set(use_cases) | {"ADR-" + p.name[:4] for p in D_ADR.glob("[0-9]*.md")}
    texte = {k: v["x"] for k, v in spec.items() if re.match(r"UC-\d\d[.*]", k)}

    sk = scr.schritt_kennungen()

    def erweitert(ids):
        out = set(ids)
        for i in list(out):
            out |= set(REQ.findall(texte.get(i, ""))) | {x for x in sk.get(i, []) if REQ.fullmatch(x)}
        return out

    direkt: dict[str, set] = defaultdict(set)
    ueber_uc: dict[str, set] = defaultdict(set)
    uc_mit_screen: dict[str, set] = defaultdict(set)
    for f in scr.fotos_aus_tests():
        wo = f"app/UITests/{f['datei']}:{f['zeile']}"
        if not f["ref"]:
            befunde.add("Fehler", wo, f"Foto «{f['name']}» beginnt nicht mit einer Kennung (UCnn-… oder ADRnnnn-…, A-62)")
            continue
        for i in [f["ref"], f["schritt"]] + f["ids"]:
            if i and i not in bekannt:
                befunde.add("Fehler", wo, f"Foto «{f['name']}» bzw. Test {f['test']} nennt {i}, das es nicht gibt")
        name = "Foto " + f["name"]
        for a in erweitert(f["ids"] + [f["schritt"] or ""]):
            if a in anforderungen:
                direkt[a].add(name)
        uc_mit_screen[f["ref"]].add(name)
    unbekannt = defaultdict(set)
    for st in scr.prototyp_stellen():
        if st["id"] not in bekannt:
            unbekannt[st["proto"]].add(st["id"])
            continue
        name = f"Prototyp {st['proto']}"
        for a in erweitert([st["id"]]):
            if a in anforderungen:
                direkt[a].add(name)
        if st["id"].startswith("UC-"):
            uc_mit_screen[st["id"][:5]].add(name)
    for proto, ids in unbekannt.items():
        befunde.add("Warnung", f"Prototyp {proto}", "Spec-Hinweise auf Schritte, die es nicht mehr gibt: " + ", ".join(sorted(ids)))
    for a in anforderungen:
        for uc in fa_zu_uc.get(a, ()):
            ueber_uc[a] |= uc_mit_screen.get(uc, set())
        if a.startswith("FA-") and anforderungen[a]["status"].startswith("Freigegeben") and not direkt[a] and not ueber_uc[a]:
            befunde.add("Warnung", a, "freigegeben, aber weder Bildschirmfoto noch Prototyp-Stelle (auch nicht über den Use Case)")
    return {"direkt": direkt, "ueber_uc": ueber_uc}


def main() -> int:
    befunde = Befunde()
    defs: dict[str, list[str]] = defaultdict(list)  # id -> [Ort]

    # --- Definitionen sammeln ---------------------------------------------
    quellen: dict[str, str] = {}
    for cells in rows(F_INTERVIEW):
        if re.fullmatch(ID_PATTERNS["Quelle"], cells[0]):
            quellen[cells[0]] = cells[1]
            defs[cells[0]].append(F_INTERVIEW.name)
            for b in re.findall(ID_PATTERNS["Beitrag"], cells[2] if len(cells) > 2 else ""):
                pass

    beitraege = re.findall(r"^## (B-\d{2})", F_PROTOKOLL.read_text(encoding="utf-8"), re.M)
    for b in beitraege:
        defs[b].append(F_PROTOKOLL.name)

    anforderungen: dict[str, dict] = {}
    for cells in rows(F_ANF):
        if REQ.fullmatch(cells[0]) and len(cells) >= 4:
            anforderungen[cells[0]] = {"text": cells[1], "quellen": SRC.findall(cells[2]), "status": cells[3]}
            defs[cells[0]].append(F_ANF.name)

    annahmen: dict[str, dict] = {}
    fragen: dict[str, dict] = {}
    for cells in rows(F_ANN):
        if re.fullmatch(ID_PATTERNS["Annahme"], cells[0]):
            annahmen[cells[0]] = {"text": cells[1], "betrifft": cells[3], "status": cells[4]}
            defs[cells[0]].append(F_ANN.name)
        elif re.fullmatch(ID_PATTERNS["Frage"], cells[0]):
            fragen[cells[0]] = {"text": cells[1], "betrifft": cells[2], "status": cells[3]}
            defs[cells[0]].append(F_ANN.name)

    use_cases: dict[str, dict] = {}
    for cells in rows(F_UC_INDEX):
        if UC.fullmatch(cells[0]):
            title = re.sub(r"\[(.*?)\]\(.*?\)", r"\1", cells[1])
            use_cases[cells[0]] = {"titel": title, "ausarbeitung": cells[3], "fa_index": set(FA.findall(cells[4])),
                                   "status": cells[5], "datei": None, "trace": {}}
            defs[cells[0]].append(F_UC_INDEX.name)

    for path in sorted(D_UC.glob("UC-*.md")):
        ident = path.name[:5]
        if ident not in use_cases:
            befunde.add("Fehler", path.name, f"{ident} hat eine Datei, fehlt aber in der Übersicht")
            continue
        use_cases[ident]["datei"] = path
        text = path.read_text(encoding="utf-8")
        trace = {}
        section = text.split("## Rückverfolgbarkeit", 1)[-1] if "## Rückverfolgbarkeit" in text else ""
        for line in section.splitlines():
            m = re.match(r"^\|\s*(Quellen|Anforderungen|Datenmodell|Annahmen)\s*\|(.*)\|", line)
            if m:
                trace[m.group(1)] = set(ANY_ID.findall(m.group(2)))
        use_cases[ident]["trace"] = trace
        if not trace:
            befunde.add("Fehler", path.name, "Abschnitt «Rückverfolgbarkeit» fehlt oder ist leer")
        # Annahmen im Text müssen in der Rückverfolgbarkeit stehen
        im_text = set(re.findall(r"(?<![\w-])A-\d{2}(?![\w-])", text.split("## Rückverfolgbarkeit")[0]))
        fehlend = im_text - trace.get("Annahmen", set())
        if fehlend:
            befunde.add("Fehler", path.name, f"Annahmen im Text, aber nicht in der Rückverfolgbarkeit: {', '.join(sorted(fehlend))}")

    entitaeten: dict[str, set] = {}
    dm_text = F_DM.read_text(encoding="utf-8")
    for block in re.split(r"^### ", dm_text, flags=re.M)[1:]:
        name = block.split("\n", 1)[0].strip()
        if DM.fullmatch(name):
            entitaeten[name] = set(FA.findall(block)) | set(REQ.findall(block))
            defs[name].append(F_DM.name)

    for path in sorted(D_ADR.glob("[0-9][0-9][0-9][0-9]-*.md")):
        defs["ADR-" + path.name[:4]].append(path.name)

    # --- Prüfungen ------------------------------------------------------------
    for ident, orte in defs.items():
        if len(orte) > 1:
            befunde.add("Fehler", ident, f"mehrfach definiert: {', '.join(orte)}")

    # Alle Verweise in docs/ müssen definiert sein
    verwendet: dict[str, set] = defaultdict(set)
    for path in sorted(DOCS.rglob("*.md")):
        if path == OUT:
            continue
        rel = path.relative_to(DOCS).as_posix()
        for ident in ANY_ID.findall(path.read_text(encoding="utf-8")):
            verwendet[ident].add(rel)
            if ident not in defs:
                befunde.add("Fehler", rel, f"Verweis auf nicht definierte Kennung {ident}")

    # Anforderungen: Quelle vorhanden und gültig
    for ident, req in anforderungen.items():
        if not req["quellen"]:
            befunde.add("Fehler", ident, "keine Quelle und keine Annahme angegeben")
        for q in req["quellen"]:
            if q not in quellen and q not in annahmen:
                befunde.add("Fehler", ident, f"Quelle {q} existiert nicht")
        if "⚠️" in req["text"]:
            for a in re.findall(r"A-\d{2}", req["text"]):
                if a not in req["quellen"]:
                    befunde.add("Warnung", ident, f"Annahme {a} im Text, aber nicht in der Spalte Quelle")

    # Funktionale Anforderungen: durch Use Case abgedeckt
    fa_zu_uc: dict[str, set] = defaultdict(set)
    for uc_id, uc in use_cases.items():
        for fa in uc["fa_index"]:
            fa_zu_uc[fa].add(uc_id)
        if uc["datei"]:
            fa_datei = {x for x in uc["trace"].get("Anforderungen", set()) if x.startswith("FA-")}
            if fa_datei != uc["fa_index"]:
                diff = sorted(fa_datei ^ uc["fa_index"])
                befunde.add("Fehler", uc_id, f"Funktionale Anforderungen in Datei und Übersicht verschieden: {', '.join(diff)}")
            for dm in uc["trace"].get("Datenmodell", set()):
                if dm not in entitaeten:
                    befunde.add("Fehler", uc_id, f"Entität {dm} existiert nicht")
    for ident in anforderungen:
        if ident.startswith("FA-") and not fa_zu_uc.get(ident):
            befunde.add("Fehler", ident, "von keinem Use Case abgedeckt")

    # Entitäten: Herkunft und Verwendung
    for dm, reqs in entitaeten.items():
        if not reqs:
            befunde.add("Warnung", dm, "keine Anforderung als Herkunft angegeben")
        for r in reqs:
            if r not in anforderungen:
                befunde.add("Fehler", dm, f"Herkunft {r} existiert nicht")

    pruefe_crud(befunde, use_cases, entitaeten)

    # Annahmen und Fragen: verwendet?
    for a in annahmen:
        if verwendet.get(a, set()) <= {"10-anforderungen/annahmen-und-fragen.md"}:
            befunde.add("Warnung", a, "Annahme wird ausserhalb der Liste nirgends verwendet")
    quell_dateien = {"00-quellen/interview-verdichtet.md", "00-quellen/interview-anonymisiert.md"}
    for q in quellen:
        genutzt = any(q in r["quellen"] for r in anforderungen.values())
        andere = verwendet.get(q, set()) - quell_dateien
        if not genutzt and not andere:
            befunde.add("Warnung", q, "Aussage ist in keinem Artefakt aufgenommen")

    # Status-Konsistenz
    for path in sorted(DOCS.rglob("*.md")):
        if path == OUT or "entscheidungen" in path.parts:
            continue
        st = front_status(path)
        rel = path.relative_to(DOCS).as_posix()
        if st is None and not path.name.startswith(("README", "index")) and "protokoll" not in path.parts:
            befunde.add("Hinweis", rel, "kein Status im Dokumentkopf")
    for ident, req in anforderungen.items():
        if req["status"] not in ("Entwurf", "Freigegeben", "Verworfen") and not req["status"].startswith("Entwurf"):
            befunde.add("Fehler", ident, f"unbekannter Status «{req['status']}»")
        if req["status"] == "Freigegeben" and front_status(F_ANF) == "Entwurf":
            pass  # einzelne Freigaben in einem Entwurfsdokument sind erlaubt

    screens_info = pruefe_screens(befunde, anforderungen, use_cases, fa_zu_uc)

    # --- Datenschutz: keine Begriffe aus der Sperrliste (CLAUDE.md Regel 6) -------
    import sperrliste
    if sperrliste.begriffe():
        for datei in sperrliste.treffer_im_repository():
            befunde.add("Fehler", datei, "enthält einen Begriff aus der Sperrliste (Wert nicht ausgegeben)")
    else:
        befunde.add("Hinweis", "Sperrliste", "keine Sperrliste gesetzt (SPERRLISTE oder .sperrliste), Prüfung übersprungen")

    # --- Ausgabe ----------------------------------------------------------------
    for level, where, text in befunde.items:
        print(f"{level:8} {where:28} {text}")
    print(f"\n{befunde.count('Fehler')} Fehler, {befunde.count('Warnung')} Warnungen, {befunde.count('Hinweis')} Hinweise")
    print(f"{len(quellen)} Quellen, {len(anforderungen)} Anforderungen, {len(use_cases)} Use Cases, "
          f"{len(entitaeten)} Entitäten, {len(annahmen)} Annahmen, {len(fragen)} Fragen")

    if "--check" not in sys.argv:
        OUT.write_text(render(quellen, anforderungen, use_cases, entitaeten, annahmen, fragen, fa_zu_uc, verwendet, befunde, screens_info), encoding="utf-8")
        print(f"Matrix geschrieben: {OUT.relative_to(ROOT)}")
    return 1 if befunde.count("Fehler") else 0


def render(quellen, anforderungen, use_cases, entitaeten, annahmen, fragen, fa_zu_uc, verwendet, befunde, screens_info=None) -> str:
    def status_counts(items):
        counts = defaultdict(int)
        for item in items:
            counts[item["status"].split(" ")[0]] += 1
        return ", ".join(f"{v} {k}" for k, v in sorted(counts.items()))

    dm_zu_req: dict[str, set] = defaultdict(set)
    for dm, reqs in entitaeten.items():
        for r in reqs:
            dm_zu_req[r].add(dm)

    out = [
        "---", "status: Entwurf", "---", "",
        "# Rückverfolgbarkeit", "",
        "> **Erzeugt** von `tools/trace.py`. Nicht von Hand bearbeiten. Prüft Kennungen und Verweise der gesamten Spezifikation.",
        "",
        "Verwandt: [CRUD-Matrix Use Cases × Datenobjekte](../30-datenmodell/crud-matrix.md) (von Hand geführt, von `tools/trace.py` geprüft).",
        "",
        "## Stand", "",
        "| Artefakt | Anzahl | Status |", "|---|---|---|",
        f"| Quellen (Interview) | {len(quellen)} | – |",
        f"| Anforderungen | {len(anforderungen)} | {status_counts(anforderungen.values())} |",
        f"| Use Cases | {len(use_cases)} | {status_counts(use_cases.values())} |",
        f"| Entitäten | {len(entitaeten)} | – |",
        f"| Annahmen | {len(annahmen)} | {status_counts(annahmen.values())} |",
        f"| Offene Fragen | {len(fragen)} | {status_counts(fragen.values())} |",
        "",
        f"**Prüfung:** {befunde.count('Fehler')} Fehler · {befunde.count('Warnung')} Warnungen · {befunde.count('Hinweis')} Hinweise",
        "",
        "## Anforderung → Quelle → Use Case → Datenmodell", "",
        "| Anforderung | Status | Quelle / Annahme | Use Cases | Entitäten |", "|---|---|---|---|---|",
    ]
    for ident, req in anforderungen.items():
        ucs = ", ".join(sorted(fa_zu_uc.get(ident, set()) | {u for u, d in use_cases.items() if ident in d["trace"].get("Anforderungen", set())})) or "–"
        dms = ", ".join(sorted(dm_zu_req.get(ident, set()))) or "–"
        out.append(f"| {ident} | {req['status']} | {', '.join(req['quellen'])} | {ucs} | {dms} |")

    out += ["", "## Quelle → Anforderungen und weitere Artefakte", "", "| Quelle | Anforderungen | weitere Artefakte |", "|---|---|---|"]
    for q in quellen:
        reqs = [i for i, r in anforderungen.items() if q in r["quellen"]]
        andere = sorted(verwendet.get(q, set()) - {"00-quellen/interview-verdichtet.md", "00-quellen/interview-anonymisiert.md", "10-anforderungen/anforderungen.md"})
        out.append(f"| {q} | {', '.join(reqs) or '–'} | {', '.join(andere) or '–'} |")

    out += ["", "## Use Case → Anforderungen, Entitäten, Annahmen", "",
            "| Use Case | Ausarbeitung | Funktionale Anforderungen | Entitäten | Annahmen |", "|---|---|---|---|---|"]
    for uc_id, uc in use_cases.items():
        t = uc["trace"]
        out.append(f"| {uc_id} {uc['titel']} | {uc['ausarbeitung']} | {', '.join(sorted(uc['fa_index']))} | "
                   f"{', '.join(sorted(t.get('Datenmodell', set()))) or '–'} | {', '.join(sorted(t.get('Annahmen', set()))) or '–'} |")

    out += ["", "## Annahmen → Verwendung", "", "| Annahme | Status | Verwendet in |", "|---|---|---|"]
    for a, ann in annahmen.items():
        orte = sorted(verwendet.get(a, set()) - {"10-anforderungen/annahmen-und-fragen.md"})
        out.append(f"| {a} | {ann['status']} | {', '.join(orte) or '–'} |")

    if screens_info:
        d, u = screens_info["direkt"], screens_info["ueber_uc"]
        fa = [a for a in anforderungen if a.startswith("FA-")]
        frei = [a for a in fa if anforderungen[a]["status"].startswith("Freigegeben")]
        n = lambda ids, m: sum(1 for a in ids if m(a))  # noqa: E731
        out += ["", "## Anforderung → Screens (Bildschirmfotos der UI-Tests, Prototyp-Stellen)", "",
                "Erzeugt mit `tools/screens.py`. **Direkt:** das Foto bzw. die Prototyp-Stelle nennt die Anforderung oder einen "
                "Schritt, dessen Wortlaut sie nennt. **Über Use Case:** nur ein Use Case der Anforderung hat einen Screen.", "",
                "| | direkt | nur über Use Case | ohne Screen |", "|---|---|---|---|",
                f"| Freigegebene FA ({len(frei)}) | {n(frei, lambda a: d[a])} | {n(frei, lambda a: not d[a] and u[a])} | {n(frei, lambda a: not d[a] and not u[a])} |",
                f"| Alle FA ({len(fa)}) | {n(fa, lambda a: d[a])} | {n(fa, lambda a: not d[a] and u[a])} | {n(fa, lambda a: not d[a] and not u[a])} |",
                "", "| Anforderung | Status | direkt | über Use Case |", "|---|---|---|---|"]
        for a, req in anforderungen.items():
            out.append(f"| {a} | {req['status']} | {', '.join(sorted(d[a])) or '–'} | "
                       f"{len(u[a] - d[a]) and str(len(u[a] - d[a])) + ' Screens' or '–'} |")

    out += ["", "## Befunde der Prüfung", ""]
    if befunde.items:
        out += ["| Stufe | Ort | Befund |", "|---|---|---|"]
        out += [f"| {lvl} | {where} | {text} |" for lvl, where, text in befunde.items]
    else:
        out.append("Keine Befunde.")
    out.append("")
    return "\n".join(out)


if __name__ == "__main__":
    sys.exit(main())
