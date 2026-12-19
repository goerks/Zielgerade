#!/usr/bin/env python3
"""Sucht Kandidatennamen in den App-Store-Titeln (iPhone, iPad, Mac; CH, DE, AT, US).

Aufruf: python3 tools/appstore-namenscheck.py Name1 Name2 …
"""
import json, sys, urllib.request, urllib.parse, re
def norm(s): return re.sub(r'[^a-z0-9äöü]', '', s.lower())
for term in sys.argv[1:]:
    hits = {}
    for country in ["ch", "de", "at", "us"]:
        for entity in ["software", "iPadSoftware", "macSoftware"]:
            q = urllib.parse.urlencode({"term": term, "entity": entity, "country": country, "limit": 200})
            with urllib.request.urlopen("https://itunes.apple.com/search?" + q, timeout=30) as r:
                data = json.load(r)
            for app in data["results"]:
                name = app.get("trackName", "")
                if norm(term) in norm(name):
                    key = (name, app.get("artistName"))
                    hits.setdefault(key, set()).add(f"{country}/{entity}")
    print(f"\n{term.upper()}: {len(hits)} App(s) mit dem Namen im Titel")
    for (name, artist), where in sorted(hits.items()):
        print(f"  - {name}  |  {artist}  |  {', '.join(sorted(where))}")
