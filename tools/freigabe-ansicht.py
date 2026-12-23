#!/usr/bin/env python3
"""Erzeugt eine eigenständige Review-Seite für die Freigabe von Use Cases.

    python3 tools/freigabe-ansicht.py UC-01 UC-02 --out /pfad/freigabe.html

Je Use Case: der vollständige Text, dazu alles, was mit der Freigabe bestätigt
wird (Anforderungen, Annahmen) und die offenen Fragen, jeweils mit Wortlaut.
Kennungen im Text zeigen ihren Wortlaut beim Darüberfahren bzw. Antippen.
Status: Entwurf (Werkzeug).
"""
from __future__ import annotations

import argparse
import html
import importlib.util
import re
from datetime import date
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"

spec_mod = importlib.util.spec_from_file_location("ps", ROOT / "tools" / "prototyp-spec.py")
ps = importlib.util.module_from_spec(spec_mod)
spec_mod.loader.exec_module(ps)

ID_RE = re.compile(r"(?<![\w-])((?:FA|NFA|RB)-[A-Z]{2,3}-\d{2}|A-\d{2}|F-\d{2}|Q-INT-\d{2}-\d{2,3}|UC-\d{2}(?:\.[0-9]+[a-z]?\d*|\*a\d?)?)(?![\w-])")


def link_ids(fragment: str, spec: dict) -> str:
    """Kennungen im HTML (nur ausserhalb von Tags) mit Vorschau versehen."""
    parts = re.split(r"(<[^>]+>)", fragment)
    for i, part in enumerate(parts):
        if part.startswith("<"):
            continue
        def repl(m):
            ident = m.group(1)
            d = spec.get(ident)
            if not d:
                return ident
            cls = "a" if ident.startswith("A-") else "f" if ident.startswith("F-") else ""
            tip = html.escape(f"{d['k']}{' · ' + d['s'] if d['s'] else ''}: {d['x']}", quote=True)
            return f'<a class="id {cls}" href="{d["u"]}" target="_blank" rel="noopener" data-tip="{tip}">{ident}</a>'
        parts[i] = ID_RE.sub(repl, part)
    return "".join(parts)


def item(ident: str, spec: dict) -> str:
    d = spec.get(ident, {"x": "(nicht gefunden)", "s": "", "u": "#", "k": ""})
    cls = "a" if ident.startswith("A-") else "f" if ident.startswith("F-") else ""
    return (f'<li><a class="id {cls}" href="{d["u"]}" target="_blank" rel="noopener">{ident}</a> '
            f'{link_ids(html.escape(d["x"]), spec)}</li>')


def uc_section(uc: str, spec: dict, base: str) -> tuple[str, str]:
    path = next((DOCS / "20-use-cases").glob(f"{uc}-*.md"))
    text = path.read_text(encoding="utf-8")
    version = re.search(r"^version:\s*(.+)$", text, re.M).group(1)
    body = re.sub(r"^---.*?---\s*", "", text, flags=re.S)
    title = re.search(r"^# (.+)$", body, re.M).group(1)
    body = re.sub(r"^# .+$", "", body, count=1, flags=re.M)
    trace = body.split("## Rückverfolgbarkeit")[-1]
    rows = {m.group(1): ID_RE.findall(m.group(2)) for m in re.finditer(r"^\|\s*(\w+)\s*\|(.*)\|", trace, re.M)}
    fragen = sorted(set(re.findall(r"(?<![\w-])F-\d{2}(?![\w-])", body)))
    body = re.sub(r"\]\((?!https?:)([^)]+)\)", lambda m: "](" + base + "docs/20-use-cases/" + m.group(1) + ")", body)
    rendered = markdown.markdown(body, extensions=["tables", "sane_lists"])
    rendered = link_ids(rendered, spec)
    anchor = uc.lower()
    confirm = f"""
    <div class="confirm">
      <h3>Mit der Freigabe von {uc} bestätigen Sie</h3>
      <details open><summary>Anforderungen ({len(rows.get('Anforderungen', []))})</summary><ul>{''.join(item(i, spec) for i in rows.get('Anforderungen', []))}</ul></details>
      <details open><summary>Annahmen ({len(rows.get('Annahmen', []))}) – gelten danach als bestätigt</summary><ul>{''.join(item(i, spec) for i in rows.get('Annahmen', []))}</ul></details>
      <details open><summary>Offene Fragen in diesem Use Case ({len(fragen)})</summary>
        <p class="note">Eine Freigabe akzeptiert den heutigen Vorschlag; die Frage bleibt für spätere Änderungen offen.</p>
        <ul>{''.join(item(i, spec) for i in fragen)}</ul></details>
      <p class="how">Freigeben: im Chat schreiben <b>«{uc} freigegeben»</b>, oder <b>«{uc} freigegeben mit …»</b> bzw. Korrekturen nennen.</p>
    </div>"""
    nav = f'<a href="#{anchor}">{html.escape(title)}</a>'
    section = f"""<section id="{anchor}"><div class="uchead"><h2>{html.escape(title)}</h2>
      <span class="badge">Entwurf · Version {html.escape(version)}</span>
      <a class="gh" href="{spec[uc]['u']}" target="_blank" rel="noopener">auf GitHub ↗</a></div>
      <article>{rendered}</article>{confirm}</section>"""
    return nav, section


CSS = """
:root { --bg:#fbf5f0; --surface:#fff; --surface-2:#f6ebe3; --text:#2a1d24; --text-2:#76616a; --line:#efe1d7; --accent:#d9542b; --accent-2:#8e3b8a; }
* { box-sizing: border-box; }
body { margin:0; background:var(--bg); color:var(--text); font:16px/1.55 -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif; -webkit-font-smoothing:antialiased; }
header { background:linear-gradient(135deg,#f39a4a,#d9542b 45%,#8e3b8a); color:#fff; padding:28px 20px 22px; }
header .wrap, main { max-width:880px; margin:0 auto; }
header h1 { margin:0 0 6px; font-size:28px; letter-spacing:-.01em; }
header p { margin:0; opacity:.95; }
nav.toc { display:flex; gap:10px; flex-wrap:wrap; margin-top:14px; }
nav.toc a { color:#fff; background:rgba(255,255,255,.18); border-radius:999px; padding:5px 12px; text-decoration:none; font-weight:600; font-size:14px; }
main { padding:8px 16px 60px; }
.intro { background:var(--surface); border-radius:14px; padding:14px 18px; margin:18px 0; border:1px solid var(--line); }
.intro ol { margin:6px 0 0; padding-left:20px; }
section { margin-top:28px; }
.uchead { display:flex; align-items:baseline; gap:12px; flex-wrap:wrap; border-bottom:2px solid var(--accent); padding-bottom:6px; }
.uchead h2 { margin:0; font-size:24px; }
.badge { background:#fff4d6; color:#8a5a00; border:1px solid #f1cf73; border-radius:6px; font-size:12px; font-weight:700; padding:2px 8px; }
.gh { margin-left:auto; color:var(--accent); font-weight:600; font-size:14px; text-decoration:none; }
article h2 { font-size:18px; margin:26px 0 8px; color:var(--accent-2); }
article blockquote { margin:12px 0; padding:8px 14px; background:var(--surface-2); border-radius:10px; color:var(--text-2); }
article blockquote p { margin:0; }
article table { border-collapse:collapse; width:100%; background:var(--surface); border-radius:10px; overflow:hidden; font-size:15px; }
article th, article td { text-align:left; padding:8px 10px; border-bottom:1px solid var(--line); vertical-align:top; }
article th { background:var(--surface-2); }
article thead:has(th:empty + th:empty) { display:none; }
article ol > li, article ul > li { margin:4px 0; }
article li > ul { margin-top:2px; }
a.id { font:600 12px/1 ui-monospace, "SF Mono", Menlo, monospace; color:#6d28d9; background:#f3e8ff; border:1px solid #d8b4fe; border-radius:5px; padding:2px 5px; text-decoration:none; white-space:nowrap; position:relative; }
a.id.a { color:#9a5b00; background:#fff4d6; border-color:#f1cf73; }
a.id.f { color:#075985; background:#e0f2fe; border-color:#7dd3fc; }
.tip { position:fixed; z-index:10; max-width:360px; background:#2a1d24; color:#fff; border-radius:10px; padding:10px 12px; font-size:13px; line-height:1.45; box-shadow:0 10px 30px rgba(0,0,0,.3); }
.tip a { color:#ffd2b8; font-weight:600; }
.confirm { margin-top:22px; background:var(--surface); border:2px solid var(--accent); border-radius:14px; padding:6px 18px 14px; }
.confirm h3 { margin:12px 0 4px; }
.confirm summary { font-weight:700; cursor:pointer; margin-top:10px; }
.confirm ul { padding-left:0; list-style:none; margin:6px 0; }
.confirm li { padding:6px 0; border-bottom:1px solid var(--line); font-size:15px; }
.confirm li:last-child { border-bottom:0; }
.note { color:var(--text-2); font-size:14px; margin:4px 0; }
.how { background:var(--surface-2); border-radius:10px; padding:10px 12px; margin:14px 0 0; }
footer { color:var(--text-2); font-size:13px; text-align:center; margin-top:40px; }
"""

JS = """
const tip = document.createElement('div'); tip.className = 'tip'; tip.hidden = true; document.body.append(tip);
const hover = matchMedia('(hover: hover)').matches;
function show(a, withLink) {
  if (!a.dataset.tip) return;
  tip.innerHTML = '';
  const b = document.createElement('b'); b.textContent = a.textContent + ' · '; tip.append(b, document.createTextNode(a.dataset.tip));
  if (withLink) { const l = document.createElement('a'); l.href = a.href; l.target = '_blank'; l.rel = 'noopener'; l.textContent = ' Öffnen ↗'; tip.append(document.createElement('br'), l); }
  tip.hidden = false;
  const r = a.getBoundingClientRect();
  tip.style.left = Math.max(8, Math.min(innerWidth - tip.offsetWidth - 8, r.left)) + 'px';
  tip.style.top = (r.bottom + tip.offsetHeight + 12 < innerHeight ? r.bottom + 6 : r.top - tip.offsetHeight - 6) + 'px';
}
document.addEventListener('mouseover', e => { const a = e.target.closest('a.id'); if (a && hover) show(a); });
document.addEventListener('mouseout', e => { if (hover && e.target.closest('a.id')) tip.hidden = true; });
document.addEventListener('click', e => {
  const a = e.target.closest('a.id');
  if (a && !hover && a.dataset.tip) { e.preventDefault(); show(a, true); return; }
  if (!e.target.closest('.tip')) tip.hidden = true;
});
addEventListener('scroll', () => { tip.hidden = true; }, { passive: true });
"""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("ucs", nargs="+")
    ap.add_argument("--branch", default="spec/uc01-uc02")
    ap.add_argument("--out", required=True)
    args = ap.parse_args()
    base = ps.REPO.format(branch=args.branch)
    spec = ps.collect(base)
    navs, sections = zip(*(uc_section(uc, spec, base) for uc in args.ucs))
    page = f"""<!DOCTYPE html>
<html lang="de-CH"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Zielgerade – Freigabe {', '.join(args.ucs)} (Entwurf)</title>
<meta name="claude:search" content="Review-Ansicht der Use Cases {', '.join(args.ucs)} der App Zielgerade zur Freigabe durch den Auftraggeber: vollständiger Use-Case-Text nach Cockburn, dazu die Anforderungen und Annahmen, die mit der Freigabe bestätigt werden, und die offenen Fragen. Spezifikation, Requirements Engineering, Use Case Review.">
<style>{CSS}</style></head><body>
<header><div class="wrap"><h1>Freigabe: {', '.join(args.ucs)}</h1>
<p>Zielgerade · Spezifikation zur Prüfung · Stand {date.today().strftime('%d.%m.%Y')} · alles im Status <b>Entwurf</b></p>
<nav class="toc">{''.join(navs)}</nav></div></header>
<main>
<div class="intro"><b>So prüfen Sie</b><ol>
<li>Use Case lesen: Hauptszenario, dann die Erweiterungen (Spezial- und Fehlerfälle).</li>
<li>Kennungen wie <a class="id">FA-VOR-01</a>, <a class="id a">A-09</a> oder <a class="id f">F-15</a> zeigen beim Darüberfahren (iPhone: Antippen) ihren Wortlaut; Anklicken öffnet die Stelle auf GitHub. Gelb = Annahme, Blau = offene Frage.</li>
<li>Im Kasten am Ende jedes Use Case steht, was Sie mit der Freigabe bestätigen.</li>
<li>Dann im Chat freigeben oder korrigieren. Erst danach beginnt die Umsetzung.</li></ol></div>
{''.join(sections)}
<footer>Erzeugt mit tools/freigabe-ansicht.py aus dem Repository-Stand. Massgebend ist die Spezifikation im Repository.</footer>
</main><script>{JS}</script></body></html>"""
    Path(args.out).write_text(page, encoding="utf-8")
    print(f"Geschrieben: {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
