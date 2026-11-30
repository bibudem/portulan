"""Logo et bannières avec le slogan « Guidez vos notes, pilotez vos projets » (2026-11-28).

Deux mises en page, selon le format :
- A (formats compacts : aperçu GitHub 1280 × 640, logo avec slogan) : pictogramme, nom; slogan dessous, à la largeur
  d'encre exacte du nom, aligné sur son bord gauche, sous le jambage du « p »;
- C (formats larges et bas : bannières de l'Accueil 1280 × 260, README de l'équipe) : pictogramme, nom, filet
  vertical, slogan sur deux lignes à droite.
Le bloc est centré d'après sa boîte réelle, mesurée dans un navigateur (assembler.js, centrer.js, Playwright).

Usage, dans ce dossier, avec mona-400.ttf et mona-800.ttf (instances 400 et 800 du fichier variable
police/mona-sans-latin-normal.woff2, par fontTools.varLib.instancer) :
    python3 produire_slogan.py && node assembler.js . && node centrer.js .
Les fichiers vont dans var/; les copier ensuite dans svg/ sous leurs noms (voir README.md).
"""
import json, os
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "produire_logo.py"), encoding="utf-8").read()
exec(src[:src.index('os.makedirs("pictogramme"')])
S = "Guidez vos notes, pilotez vos projets"; L1, L2 = "Guidez vos notes,", "pilotez vos projets"
FOND = {"sombre": "#0D1117", "clair": PAPIER}; ENC = {"sombre": BLANC, "clair": ENCRE}
def partsA(enc, P, M, accent=None):
    s = P/24; x = P + 0.2*P; base = 0.56*P
    dm, _ = tracer("mona-800.ttf", "portulan", M, x, base, track=-M/50); ds, _ = tracer("mona-400.ttf", S, 26, 0, 0)
    return {"picto": picto(enc, accent or ROUGE, 0, 0, s), "mot": dm, "slogan": ds, "enc": enc, "base": base, "ecart": 0.10*M}
def contenuC(enc, P=170, M=110, T=30):
    s = P/24; x = P + 0.2*P; dm, wn = tracer("mona-800.ttf", "portulan", M, x, 0.64*P, track=-M/50); xr = x + wn + 0.28*P
    da, _ = tracer("mona-400.ttf", L1, T, xr + 0.28*P, 0.46*P); db, _ = tracer("mona-400.ttf", L2, T, xr + 0.28*P, 0.46*P + T*1.3)
    return (picto(enc, ROUGE, 0, 0, s) + f'<path d="{dm}" fill="{enc}"/><rect x="{xr}" y="{0.18*P}" width="2" height="{0.62*P}" fill="{enc}" fill-opacity=".35"/>'
            f'<path d="{da}" fill="{enc}" fill-opacity=".72"/><path d="{db}" fill="{enc}" fill-opacity=".72"/>')
# [nom, largeur, hauteur (0 : boîte serrée), fond, contenu, part de la hauteur occupée]
jobs = [["C-accueil-sombre", 1280, 260, FOND["sombre"], contenuC(BLANC), 0.62],
        ["C-accueil-clair", 1280, 260, FOND["clair"], contenuC(ENCRE), 0.62],
        ["A-social-sombre", 1280, 640, FOND["sombre"], partsA(BLANC, 250, 150), 0.55],
        ["A-social-clair", 1280, 640, FOND["clair"], partsA(ENCRE, 250, 150), 0.55],
        ["A-logo-clair", 0, 0, None, partsA(ENCRE, 165, 100), 0],
        ["A-logo-sombre", 0, 0, None, partsA(BLANC, 165, 100), 0],
        ["A-logo-une-couleur", 0, 0, None, partsA(ENCRE, 165, 100, ENCRE), 0],
        ["C-logo-clair", 0, 0, None, contenuC(ENCRE, 165, 100, 28), 0],
        ["C-logo-sombre", 0, 0, None, contenuC(BLANC, 165, 100, 28), 0]]
os.makedirs("var", exist_ok=True); json.dump(jobs, open("var/jobs.json", "w")); print(len(jobs), "travaux dans var/jobs.json")
