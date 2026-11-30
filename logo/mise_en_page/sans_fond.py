#!/usr/bin/env python3
"""Bannières sans fond (2026-11-28) : pour toute page dont Portulan ne choisit pas le fond
(Obsidian, Hélios, GitHub), le logo se pose sur le fond de la page au lieu de former une carte de couleur.
Les versions avec fond restent pour les images affichées seules (aperçu des répertoires sur les réseaux sociaux).

Usage, dans le dossier logo, après produire_slogan.py, assembler.js et centrer.js :
    python3 -B mise_en_page/sans_fond.py

Le script retire le rectangle de fond des quatre bannières et écrit, dans svg/ :
    portulan-banniere-accueil-transparente.svg         (C, encre foncée, pour un fond clair)
    portulan-banniere-accueil-transparente-sombre.svg  (C, encre claire, pour un fond sombre)
    portulan-banniere-transparente.svg                 (A, encre foncée)
    portulan-banniere-transparente-sombre.svg          (A, encre claire)
Avec le module Python « playwright », il en produit aussi les PNG, à deux fois leur taille, dans png/."""
import os, re, sys
ICI = os.path.dirname(os.path.abspath(__file__)); LOGO = os.path.dirname(ICI)
PAIRES = {"portulan-banniere-accueil-clair": "portulan-banniere-accueil-transparente",
          "portulan-banniere-accueil-sombre": "portulan-banniere-accueil-transparente-sombre",
          "portulan-banniere": "portulan-banniere-transparente",
          "portulan-banniere-sombre": "portulan-banniere-transparente-sombre"}
FOND = re.compile(r'<rect width="100%" height="100%" fill="#[0-9A-Fa-f]{6}"/>')
for source, cible in PAIRES.items():
    t = open(os.path.join(LOGO, "svg", source + ".svg"), encoding="utf-8").read()
    if len(FOND.findall(t)) != 1:
        sys.exit(f"Fond introuvable ou ambigu dans svg/{source}.svg")
    open(os.path.join(LOGO, "svg", cible + ".svg"), "w", encoding="utf-8").write(FOND.sub("", t, count=1))
    print("svg/" + cible + ".svg")
try:
    from playwright.sync_api import sync_playwright
except ImportError:
    sys.exit("PNG non produits : le module playwright est absent.")
with sync_playwright() as p:
    b = p.chromium.launch()
    for cible in PAIRES.values():
        svg = os.path.join(LOGO, "svg", cible + ".svg")
        w, h = map(float, re.search(r'viewBox="0 0 ([\d.]+) ([\d.]+)"', open(svg, encoding="utf-8").read()).groups())
        pg = b.new_page(viewport={"width": int(w), "height": int(h)}, device_scale_factor=2)
        pg.goto("file://" + svg); pg.wait_for_timeout(300)
        pg.screenshot(path=os.path.join(LOGO, "png", cible + ".png"), omit_background=True); pg.close()
        print("png/" + cible + ".png")
    b.close()
