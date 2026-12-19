#!/usr/bin/env python3
"""Prüft Kandidatennamen gegen App-Store-Titel (iPhone/iPad und Mac; CH, DE, US).

Aufruf: python3 -I tools/appstore-namenscheck.py Name1 Name2 …
"""
import json, sys, urllib.request, urllib.parse, re, concurrent.futures as cf
def norm(s): return re.sub(r'[^a-z0-9äöü]', '', s.lower())
def check(term):
    hits = set()
    for country in ["ch", "de", "us"]:
        for entity in ["software", "macSoftware"]:
            q = urllib.parse.urlencode({"term": term, "entity": entity, "country": country, "limit": 200})
            try:
                with urllib.request.urlopen("https://itunes.apple.com/search?" + q, timeout=30) as r:
                    data = json.load(r)
            except Exception as e:
                return term, None
            for app in data["results"]:
                n = app.get("trackName", "")
                if norm(term) in norm(n): hits.add(n)
    return term, sorted(hits)
terms = sys.argv[1:]
with cf.ThreadPoolExecutor(6) as ex:
    for term, hits in ex.map(check, terms):
        if hits is None: print(f"{term:16} FEHLER")
        else: print(f"{term:16} {'FREI' if not hits else str(len(hits))+' belegt'}  {'; '.join(hits[:4])}")
