#!/usr/bin/env python3
"""Produit les schémas de Portulan : les images, claires et foncées, et le fichier draw.io.

Usage, dans le dossier helios/schemas :  python3 -B produire_schemas.py

Deux thèmes aux couleurs de Portulan (2026-11-28) :
 - clair, pour Hélios : l'image des notes partagées va dans documentation/, sous le nom que la documentation cite;
 - foncé, pour GitHub : les deux images vont dans helios/github/, sous les noms que cite le README du répertoire
   commun. Copiez-les à la main dans Portulan/Commun/.github : aucun outil du projet n'écrit dans ce répertoire.
Le fichier helios/schemas-de-portulan.drawio (« Schémas de Portulan.drawio » avant le 2026-11-29) reçoit la version claire de chaque schéma.
Les fichiers de travail (.html et .png) sont retirés du dossier helios/schemas.

Dépendance : le module Python « playwright » et son navigateur.
    pip3 install playwright
    playwright install chromium
"""
import importlib, os, re, shutil, sys

sys.dont_write_bytecode = True
ICI = os.path.dirname(os.path.abspath(__file__))
os.chdir(ICI)
sys.path.insert(0, ICI)
try:
    import playwright  # noqa: F401
except ImportError:
    sys.exit("Le module playwright est absent. Installer : pip3 install playwright, puis : playwright install chromium")
import commun

# Chaque schéma appelle commun.rendre(schéma, nom) à la fin de son fichier. La fonction est
# enveloppée ici pour conserver le schéma : le fichier draw.io est produit à partir de lui.
SCHEMAS = {}
_rendre = commun.rendre
def rendre(s, nom):
    _rendre(s, nom)
    SCHEMAS[nom] = s
commun.rendre = rendre

PAGES = {"architecture": "Architecture", "notes-partagees": "Notes partagées"}
DRAWIO = os.path.join(ICI, "..", "schemas-de-portulan.drawio")
IMAGE_DOC = os.path.join(ICI, "..", "..", "documentation", "notes partagées dans Portulan.png")
GITHUB = os.path.join(ICI, "..", "github")
NOMS_GITHUB = {"architecture": "architecture-de-portulan.png", "notes-partagees": "notes-partagees-dans-portulan.png"}

def dessiner(theme):
    """Dessine les deux schémas dans un thème (l'importation dessine; un rechargement redessine)."""
    commun.THEME = theme
    for m in ("architecture", "notes_partagees"):
        if m in sys.modules: importlib.reload(sys.modules[m])
        else: importlib.import_module(m)

def main():
    dessiner("sombre")
    os.makedirs(GITHUB, exist_ok=True)
    for ident, nom in NOMS_GITHUB.items():
        shutil.copyfile(os.path.join(ICI, ident + ".png"), os.path.join(GITHUB, nom))
    print("Images pour GitHub :", os.path.abspath(GITHUB))
    dessiner("clair")
    shutil.copyfile(os.path.join(ICI, "notes-partagees.png"), IMAGE_DOC)
    print("Image de la documentation :", os.path.abspath(IMAGE_DOC))
    contenu = open(DRAWIO, encoding="utf-8").read()
    for ident, s in SCHEMAS.items():
        m = re.search(r'<diagram id="' + re.escape(ident) + r'".*?</diagram>', contenu, re.S)
        if not m:
            sys.exit(f"Page « {ident} » introuvable dans {DRAWIO}")
        contenu = contenu[:m.start()] + commun.drawio_page(s, PAGES[ident], ident) + contenu[m.end():]
    open(DRAWIO, "w", encoding="utf-8").write(contenu)
    print("Fichier draw.io :", os.path.abspath(DRAWIO))
    for ident in SCHEMAS:
        for ext in (".html", ".png"):
            f = os.path.join(ICI, ident + ext)
            if os.path.exists(f):
                os.remove(f)

if __name__ == "__main__":
    main()
