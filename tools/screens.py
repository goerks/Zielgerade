#!/usr/bin/env python3
"""Screens zur Spezifikation: Bildschirmfotos der UI-Tests und Stellen in den Prototypen.

Gemeinsame Grundlage für tools/trace.py (Prüfung) und tools/website.py (Website). Status: Entwurf (Werkzeug).

Bildschirmfotos (⚠️ A-49):
- Die UI-Tests in app/UITests rufen foto("<Name>") auf; die CI legt das Bild als
  <plattform>-<Name>_….png im Branch «ci-ergebnisse» ab (plattform: mac, ipad, ios = iPhone).
- Der Name beginnt mit der Kennung: UC12-1b-suche → UC-12, Schritt UC-12.1b; ADR0009-geruest → ADR-0009.
  Ein Schritt ist «Ziffern + Buchstaben» (1b, 5a) oder ein einzelner Buchstabe (a, d → *a, *d).
  Reine Ziffern (UC01-1-leer) sind nur die Reihenfolge der Fotos im Test, kein Schritt.
- Die Kennungen, die der Test in seinem Kommentar und seinen Prüfmeldungen nennt, gehören zum Foto
  (z. B. «Aufgabe ist nicht als Erinnerung gekennzeichnet (FA-AUF-08)»).

Prototyp-Stellen:
- docs/50-prototyp/prototyp.html: Spec-Hinweise h("FA-VOR-01", …)
- docs/50-prototyp/inkrement-3.html: UC-Marken uc('UC-08')
"""
from __future__ import annotations

import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
UITESTS = ROOT / "app" / "UITests"
PROTO = ROOT / "docs" / "50-prototyp"
REPO_BLOB = "https://github.com/goerks/Zielgerade/blob/main/"

ID = re.compile(r"(?<![\w-])((?:FA|NFA|RB)-[A-Z]{2,3}-\d{2}|UC-\d{2}(?:\.\d+[a-z]*\d*|\*[a-z]\d*)?|A-\d{2}|F-\d{2}|ADR-\d{4}|DM-[A-ZÄÖÜ][A-Za-zäöüÄÖÜ]+)(?![\w-])")
NAME = re.compile(r"^(UC)(\d{2})|^(ADR)(\d{4})")
GERAET = {"mac": "Mac", "ipad": "iPad", "ios": "iPhone"}

# Beschriftungen, die die Website schon vor der automatischen Zuordnung zeigte (bleiben erhalten)
BESCHRIFTUNG = {
    "ADR0009-geruest": "Navigationsgerüst",
    "UC08-inspektor": "Inspektor",
    "UC14-entfernt": "Aufgabe entfernt",
    "UC12-1b-suche": "Suche (Erinnerungen verknüpfen)",
    "UC04-erledigt": "Aufgabe erledigt",
}
# Ältere Fotos ohne Kennung im Namen (Skript vor den UI-Tests) werden nicht gezeigt: «iphone-2-detail»
# zeigte noch das alte Demo-Vorhaben (Commit 54c486f).
ALT: dict[str, tuple] = {}


def _umlaute(t: str) -> str:
    return t.replace("ae", "ä").replace("oe", "ö").replace("ue", "ü")


def zerlegen(name: str) -> dict | None:
    """«UC12-1b-suche» → Kennung, Schritt, Beschriftung. None, wenn der Name keine Kennung trägt."""
    m = re.match(r"^(UC|ADR)(\d+)(?:-(.*))?$", name)
    if not m:
        return None
    ref = f"{m.group(1)}-{m.group(2)}"
    rest = (m.group(3) or "").split("-") if m.group(3) else []
    schritt = None
    if rest and re.fullmatch(r"\d+[a-z]+\d*", rest[0]):
        schritt = f"{ref}.{rest.pop(0)}"
    elif rest and re.fullmatch(r"[a-z]", rest[0]) and len(rest) > 1:
        schritt = f"{ref}*{rest.pop(0)}"
    elif rest and re.fullmatch(r"\d+", rest[0]):
        rest.pop(0)  # Reihenfolge im Test, kein Schritt
    if rest and re.fullmatch(r"\d+", rest[-1]):
        rest.pop()  # zweites Foto desselben Schritts (…-1)
    text = _umlaute(" ".join(rest)).strip()
    cap = BESCHRIFTUNG.get(name) or (text[:1].upper() + text[1:] if text else ref)
    return {"ref": ref, "schritt": schritt, "cap": cap}


def fotos_aus_tests() -> list[dict]:
    """Alle foto("…")-Aufrufe der UI-Tests mit Test, Kennung, Schritt und genannten Kennungen."""
    out = []
    for datei in sorted(UITESTS.glob("*.swift")):
        zeilen = datei.read_text(encoding="utf-8").splitlines()
        i = 0
        while i < len(zeilen):
            m = re.match(r"\s*func (test\w+)\(", zeilen[i])
            if not m:
                i += 1
                continue
            # Kommentar über der Funktion
            k, kommentar = i - 1, []
            while k >= 0 and zeilen[k].strip().startswith("///"):
                kommentar.insert(0, zeilen[k].strip()[3:].strip())
                k -= 1
            # Rumpf bis zur nächsten Funktion
            j = i + 1
            while j < len(zeilen) and not re.match(r"\s*(func |///)", zeilen[j]):
                j += 1
            rumpf = "\n".join(zeilen[i:j])
            ids = sorted(set(ID.findall(" ".join(kommentar) + "\n" + rumpf)))
            for n, fm in enumerate(re.finditer(r'foto\("([^"]+)"', rumpf)):
                teile = zerlegen(fm.group(1))
                out.append({"name": fm.group(1), "test": m.group(1), "datei": datei.name,
                            "zeile": i + 1 + rumpf[:fm.start()].count("\n"), "kommentar": " ".join(kommentar),
                            "ids": ids, **(teile or {"ref": None, "schritt": None, "cap": fm.group(1)})})
            i = j
    return out


def _bildquellen(ordner: Path | None) -> list[Path]:
    """Ordner mit Fotos, neueste zuerst: neueste/, dann laeufe/<sha>/ nach Zeitpunkt im Branch."""
    if not ordner or not ordner.exists():
        return []
    basis = ordner.parent if ordner.name == "neueste" else ordner
    quellen = [basis / "neueste"] if (basis / "neueste").exists() else [ordner]
    laeufe = [p for p in (basis / "laeufe").glob("*") if p.is_dir()] if (basis / "laeufe").exists() else []

    def zeit(p: Path) -> int:
        try:
            r = subprocess.run(["git", "log", "-1", "--format=%ct", "--", f"laeufe/{p.name}"],
                               cwd=basis, capture_output=True, text=True, timeout=20)
            return int(r.stdout.strip() or 0)
        except (OSError, ValueError, subprocess.SubprocessError):
            return 0
    return quellen + sorted(laeufe, key=zeit, reverse=True)


def fotos_finden(ordner: Path | None, vorlage: Path) -> dict[str, Path]:
    """Zu jedem Fotonamen «<plattform>-<Name>» die neueste Datei (PNG aus der CI oder JPG aus der Vorlage)."""
    gefunden: dict[str, Path] = {}
    for q in _bildquellen(ordner):
        for p in sorted(q.rglob("*.png")):
            name = re.sub(r"_\d+_[0-9A-F-]{36}$", "", p.stem)
            gefunden.setdefault(name, p)
    for p in sorted(vorlage.glob("*.jpg")):
        gefunden.setdefault(p.stem, p)
    return gefunden


def screens(dateien: dict[str, Path], schritte: dict[str, str] | None = None) -> list[dict]:
    """Liste der Bildschirmfotos für die Website, je Gerät ein Eintrag; Zuordnung aus den UI-Tests."""
    tests = {}
    for f in fotos_aus_tests():
        tests.setdefault(f["name"], f)
    out = []
    for name in sorted(dateien):
        plattform, _, rest = name.partition("-")
        if plattform not in GERAET:
            continue
        if name in ALT:
            ref, schritt, cap = ALT[name]
            info = {"ref": ref, "schritt": schritt, "cap": cap, "ids": [], "test": "", "datei": "", "zeile": 0}
        elif rest in tests:
            info = tests[rest]
        else:
            continue  # Foto ohne Test (z. B. veraltet): nicht zeigen
        if not info.get("ref"):
            continue
        ids = set(info["ids"])
        sk = schritt_kennungen()
        for st in list(ids) + [info.get("schritt")]:
            if st and st in sk:  # Kennungen in der Zeile des Schritts
                ids |= set(sk[st])
            if st and schritte and st in schritte:
                ids |= set(ID.findall(schritte[st]))
        out.append({
            "f": name + ".jpg", "k": rest if name not in ALT else name, "dev": GERAET[plattform],
            "ref": info["ref"], "schritt": info.get("schritt"), "cap": info["cap"],
            "ids": sorted(i for i in ids if i != info["ref"]),
            "test": info.get("test", ""),
            "quelle": (REPO_BLOB + "app/UITests/" + info["datei"] + f"#L{info['zeile']}") if info.get("datei") else "",
        })
    return out


def schritt_kennungen() -> dict[str, list[str]]:
    """Kennungen in der ganzen Zeile jedes Use-Case-Schritts, auch in Klammern hinter dem Fettdruck.

    «- **1b. Der Nutzer will … verlinken** (FA-AUF-11, Q-INT-01-61):» → UC-12.1b: FA-AUF-11, Q-INT-01-61
    """
    out: dict[str, list[str]] = {}
    for pfad in sorted((ROOT / "docs" / "20-use-cases").glob("UC-*.md")):
        uc, abschnitt = pfad.name[:5], ""
        for zeile in pfad.read_text(encoding="utf-8").splitlines():
            m = re.match(r"^## (.+)$", zeile)
            if m:
                abschnitt = m.group(1)
                continue
            schritt = None
            if abschnitt.startswith("Hauptszenario") and (m := re.match(r"^(\d+)\. ", zeile)):
                schritt = f"{uc}.{m.group(1)}"
            elif abschnitt.startswith("Erweiterungen") and (m := re.match(r"^\s*- (?:\*\*)?(\\?\*?)(\w*)\. ", zeile)):
                stern = "*" in m.group(1)
                schritt = f"{uc}*{m.group(2)}" if stern else f"{uc}.{m.group(2)}"
            if schritt:
                ids = [i for i in ID.findall(zeile) if i != schritt]
                if ids:
                    out[schritt] = sorted(set(ids))
    return out


# ---------------------------------------------------------------- Prototypen
PROTOTYPEN = [
    {"key": "inkrement-3", "datei": "inkrement-3.html", "titel": "Prototyp Inkrement 3 (Bearbeiten und Bedienung)",
     "muster": re.compile(r"uc\('([^']+)'\)")},
    {"key": "prototyp", "datei": "prototyp.html", "titel": "Prototyp UC-01, UC-02, UC-11 (Runde 2–4)",
     "muster": re.compile(r"\bh\(((?:\s*\"[^\"]+\"\s*,?)+)\)")},
]
ANSICHT = {  # Funktionsname im Prototyp → verständlicher Ort
    "viewList": "Übersicht", "viewForm": "Erfassungsmaske Vorhaben", "viewDetail": "Vorhabenansicht",
    "viewOverlay": "Blatt / Rückfrage", "sidebarHTML": "Seitenleiste", "phoneListHTML": "Liste (iPhone)",
    "rowHTML": "Aufgabenzeile", "detailHTML": "Vorhabenansicht", "collectHTML": "Sammelansicht",
    "taskForm": "Aufgabe bearbeiten", "projForm": "Vorhaben bearbeiten", "inspectorHTML": "Inspektor",
    "linkBody": "Erinnerung verlinken", "sheetHTML": "Blatt", "menuHTML": "Kontextmenü",
}


def _text_davor(zeile: str, pos: int) -> str:
    s = zeile[:pos]
    while True:
        n = re.sub(r"\$\{[^{}]*\}", "", s)
        if n == s:
            break
        s = n
    s = re.sub(r"<[^>]*>", " ", s)
    s = re.sub(r".*[`'\"]", "", s)
    s = re.sub(r"[^\wäöüÄÖÜ …?«»().,:-]", " ", s)
    s = re.sub(r"\s+", " ", s).strip(" .,:-")
    if len(s) > 60:
        s = s[-60:].split(" ", 1)[-1]
    if re.search(r"[(){}=;$]|\w\.\w|,\w", s) or not re.search(r"[A-Za-zäöüÄÖÜ]{4}", s):
        return ""
    return s


def prototyp_stellen() -> list[dict]:
    """Jede Kennung an jeder Stelle der Prototypen: Prototyp, Ansicht, Beschriftung, Zeile, Link."""
    out = []
    for p in PROTOTYPEN:
        pfad = PROTO / p["datei"]
        if not pfad.exists():
            continue
        ansicht = ""
        for nr, zeile in enumerate(pfad.read_text(encoding="utf-8").splitlines(), 1):
            m = re.match(r"^function (\w+)\(", zeile)
            if m:
                ansicht = ANSICHT.get(m.group(1), "")
            for mm in p["muster"].finditer(zeile):
                ids = re.findall(r'"([^"]+)"', mm.group(1)) if p["key"] == "prototyp" else [mm.group(1)]
                label = _text_davor(zeile, mm.start())
                for i in ids:
                    out.append({"proto": p["key"], "id": i, "ansicht": ansicht, "label": label, "zeile": nr,
                                "url": f"{REPO_BLOB}docs/50-prototyp/{p['datei']}#L{nr}"})
    return out


if __name__ == "__main__":
    import json
    fs = fotos_aus_tests()
    print(len(fs), "Fotos in UI-Tests")
    for f in fs:
        print(f"  {f['name']:32} {f['ref'] or '-':9} {f['schritt'] or '':10} {f['cap'][:28]:28} {','.join(f['ids'])}")
    st = prototyp_stellen()
    print(len(st), "Prototyp-Stellen")
    for s in st[:400]:
        print(f"  {s['proto']:12} {s['id']:12} {s['ansicht']:22} {s['label']}")
