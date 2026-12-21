"""Sperrliste für Datenschutz (CLAUDE.md Regel 6, Q-INT-01-89).

Die Begriffe (Namen, Konten, konkrete Projekte des Auftraggebers) stehen bewusst NICHT im Repository,
denn die Liste würde sie selbst verraten. Sie kommen aus
  1. der Umgebungsvariable SPERRLISTE oder WEBSITE_SPERRLISTE (kommagetrennt, in GitHub als Secret), oder
  2. der lokalen Datei .sperrliste im Wurzelordner (ein Begriff je Zeile; von Git ignoriert).
"""
from __future__ import annotations

import os
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATEI = ROOT / ".sperrliste"


def begriffe() -> list[str]:
    roh = os.environ.get("SPERRLISTE") or os.environ.get("WEBSITE_SPERRLISTE") or ""
    liste = [b.strip() for b in roh.split(",")]
    if DATEI.exists():
        liste += [z.strip() for z in DATEI.read_text(encoding="utf-8").splitlines() if not z.startswith("#")]
    return sorted({b for b in liste if b})


def treffer_im_text(text: str, liste: list[str] | None = None) -> int:
    """Anzahl der Sperrbegriffe, die im Text vorkommen (gross/klein egal, ganze Wörter)."""
    liste = begriffe() if liste is None else liste
    return sum(1 for b in liste if re.search(r"(?<!\w)" + re.escape(b) + r"(?!\w)", text, re.I))


def treffer_im_repository() -> list[str]:
    """Dateien im Repository (von Git verwaltet), die einen Sperrbegriff enthalten. Begriffe werden nicht ausgegeben."""
    liste = begriffe()
    if not liste:
        return []
    try:
        dateien = subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.split()
    except (OSError, subprocess.CalledProcessError):
        return []
    funde = []
    for d in dateien:
        p = ROOT / d
        try:
            t = p.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        if treffer_im_text(t, liste):
            funde.append(d)
    return funde
