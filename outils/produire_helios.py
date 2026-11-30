#!/usr/bin/env python3
"""Produit la page « Portulan » d'Hélios à partir de la documentation de Portulan.

Source : portulan_pour_obsidian/documentation (Accueil et les pages d'utilisation; dans le coffre de référence,
3. Ressources/Portulan-wiki, jusqu'au 2026-11-12). L'administration
est dans le README du répertoire GitHub commun, réservé aux utilisateurs (2026-11-11). Depuis le 2026-11-05, la documentation est une seule page, « Portulan pour Obsidian », dans le
chapitre « Ressources » du livre « 8 - Expérience numérique en recherche » d'Hélios (BookStack).

Sortie : portulan_pour_obsidian/helios/portulan.html (Portulan.html avant le 2026-11-29), le code HTML de la page. Dans l'éditeur d'Hélios, bouton
« Code source » (<>), tout remplacer par le contenu du fichier. La page commence par la bannière
de l'accueil, sur fond transparent (portulan_pour_obsidian/logo/png/portulan-banniere-accueil-transparente.png, 2026-11-28), à 760 px, en base64 : Hélios la convertit en image.

Structure : Introduction (h2, note « Accueil »), Utilisation (h2), une section h3
par page du wiki, puis À propos (h2 : déclaration de l'IAg, licence). Les titres reçoivent un
identifiant « bkmrk-… », que BookStack conserve (PageContent::setUniqueId) : les liens internes
pointent vers ces identifiants.

Usage, dans le dossier outils :  python3 -B produire_helios.py
Dépendance : le module Python « markdown » (pip3 install markdown).
"""
import base64, html, os, re, unicodedata
import markdown

# Pages en Markdown, à plat : « Accueil » donne l'introduction, les autres, la partie Utilisation (2026-11-12).
SOURCE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "documentation")
SORTIE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "helios")
# Bannière de l'accueil, sur fond transparent et à la largeur des images (2026-11-28, fond transparent, le blanc ne faisant pas partie de la marque; l'ancienne, recadrée, est dans logo/archives).
BANNIERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "logo", "png", "portulan-banniere-accueil-transparente.png")

LIVRE = "https://helios.bib.umontreal.ca/books/8-experience-numerique-en-recherche"
PAGE = LIVRE + "/page/portulan-pour-obsidian"   # une seule page, « Portulan pour Obsidian », dans le chapitre « Ressources » (2026-11-05)

# Encadrés d'Obsidian → encadrés de BookStack (info, success, warning, danger)
ENCADRES = {"note": "info", "info": "info", "tip": "success", "important": "warning",
            "warning": "warning", "caution": "danger", "danger": "danger"}

# Sections de l'accueil qui vont dans la description du chapitre; les autres ouvrent la page Utilisateur.
FIN = ("Déclaration de l'utilisation de l'IAg", "Licence")

nfc = lambda s: unicodedata.normalize("NFC", s)


def slug(s):
    s = unicodedata.normalize("NFKD", nfc(s)).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "-", s).strip("-")


def titre_page(nom):
    return re.sub(r"^[0-9]+ ", "", nom)


def ident(nom, section=None):
    return "bkmrk-" + slug(titre_page(nom)) + ("-" + slug(section) if section else "")


def image(m):
    """Image du wiki (« ![[nom.png]] ») : insérée en base64, comme la bannière; Hélios la convertit en image.
    Une image introuvable dans le wiki est retirée (2026-11-05 : diagramme d'architecture)."""
    nom = nfc(m.group(1).split("|")[0])
    for dossier, _, fichiers in os.walk(SOURCE):
        for f in fichiers:
            if nfc(f) == nom and f.lower().endswith(".png"):
                b64 = base64.b64encode(open(os.path.join(dossier, f), "rb").read()).decode()
                base = os.path.splitext(nom)[0]; alt = html.escape(base[:1].upper() + base[1:], quote=True)
                return f'<p><img src="data:image/png;base64,{b64}" alt="{alt}" width="760"></p>\n'
    return ""


def lire():
    pages = {}
    for dossier, _, fichiers in os.walk(SOURCE):
        for f in sorted(fichiers):
            if f.endswith(".md"):
                texte = open(os.path.join(dossier, f), encoding="utf-8").read()
                if texte.startswith("---\n"):
                    texte = texte.split("---\n", 2)[2]
                pages[nfc(f[:-3])] = ("accueil" if nfc(f[:-3]) == "Accueil" else "utilisateur", texte)
    return pages


def sections(texte):
    """[(titre de niveau 2 ou None, lignes)] dans l'ordre."""
    res, titre, lignes = [], None, []
    for l in texte.split("\n"):
        if l.startswith("## "):
            res.append((titre, lignes))
            titre, lignes = l[3:].strip(), []
        else:
            lignes.append(l)
    res.append((titre, lignes))
    return [(t, l) for t, l in res if t or any(x.strip() for x in l)]


class Convertisseur:
    def __init__(self, pages):
        self.pages = pages

    def lien(self, m, page, partie_courante=None):
        cible, _, etiquette = m.group(1).partition("|")
        p, _, section = cible.partition("#")
        p = nfc(p.strip()) or page
        if p not in self.pages:
            raise SystemExit(f"lien vers une page absente : [[{m.group(1)}]] dans {page}")
        if not etiquette:
            etiquette = section if section else titre_page(p)
        if self.pages[p][0] == "accueil":                  # l'accueil est devenu l'introduction de la page
            ancre = ident("Introduction", section) if section and section != "Introduction" else ident("Introduction")
        else:
            ancre = ident(p, section) if section and section != "Introduction" else ident(p)
        return f"[{etiquette}](#{ancre})"

    def liens(self, texte, page, partie):
        morceaux = re.split(r"(```.*?```|`[^`\n]*`)", texte, flags=re.S)
        return "".join(x if i % 2 else re.sub(r"\[\[([^\]]+)\]\]", lambda m: self.lien(m, page, partie), x)
                       for i, x in enumerate(morceaux))

    @staticmethod
    def html(md):
        h = markdown.markdown(md, extensions=["tables", "fenced_code", "sane_lists", "attr_list"])
        # Hélios coupe les mots en fin de ligne dans les cellules des tableaux : césure désactivée.
        return re.sub(r"<t([dh])>", r'<t\1 style="hyphens: manual; -webkit-hyphens: manual;">', h)

    def bloc(self, lignes, page, partie=None, decalage=1):
        """Lignes Markdown d'Obsidian → HTML : encadrés, titres décalés d'un niveau, espacement."""
        texte = "\n".join(lignes)
        texte = re.sub(r"```mermaid.*?```\n?", "", texte, flags=re.S)        # diagrammes : non rendus par BookStack
        texte = re.sub(r"!\[\[([^\]]+)\]\]\n?", image, texte)                 # images du wiki : en base64; les autres sont retirées
        texte = self.liens(texte, page, partie)
        sortie, i, L = [], 0, texte.split("\n")
        while i < len(L):
            l = L[i]
            m = re.match(r"> \[!(\w+)\]\s*(.*)$", l)
            if m:
                corps = []
                i += 1
                while i < len(L) and L[i].startswith(">"):
                    corps.append(L[i][1:].strip())
                    i += 1
                titre = m.group(2).strip().rstrip(".")
                interne = self.html("\n".join(corps)).replace("<p>", "").replace("</p>", "<br>").rstrip("<br>").strip()
                interne = re.sub(r"(<br>\s*)+$", "", interne)
                classe = ENCADRES.get(m.group(1).lower(), "info")
                sortie += ["", f'<p class="callout {classe}"><strong>{html.escape(titre)}.</strong> {interne}</p>', ""]
                continue
            h = re.match(r"(#{2,4}) (.+)$", l)
            if h:
                niveau = min(len(h.group(1)) + decalage, 6)     # décalage selon la place dans la page
                t = h.group(2).strip()
                sortie += ["", "#" * niveau + " " + t + " {#" + ident(page, t) + "}", ""]
                i += 1
                continue
            sortie.append(l.replace("\t", "    "))
            i += 1
        return self.html(espacer(sortie))


def genre(s):
    if s.strip() == "":
        return "vide"
    if s.startswith("|"):
        return "tableau"
    if re.match(r"\s*(- |\d+\. )", s):
        return "liste"
    if s.startswith("    "):
        return "retrait"
    if s.startswith(">"):
        return "citation"
    return "paragraphe"


def espacer(lignes):
    """Lignes vides entre blocs, que le Markdown exige et que le wiki d'Obsidian omet."""
    sortie, code = [], False
    for s in lignes:
        if s.startswith("```"):
            if not code:
                sortie.append("")
            sortie.append(s)
            code = not code
            if not code:
                sortie.append("")
            continue
        if not code and sortie and sortie[-1].strip():
            a, b = genre(sortie[-1]), genre(s)
            meme = (a == b and a in ("tableau", "liste", "citation")) or (a in ("liste", "retrait") and b in ("liste", "retrait"))
            if not meme:
                sortie.append("")
        sortie.append(s)
    return re.sub(r"\n{3,}", "\n\n", "\n".join(sortie)).strip() + "\n"


def produire():
    """Une seule page, « Portulan », dans le chapitre « Ressources » (choix de l'administrateur, 2026-11-05) :
    bannière, Introduction (h2, tirée de la note « Accueil »), Utilisation (h2), où chaque
    page du wiki devient un h3 et ses sections des h4, puis À propos (h2) : déclaration de l'IAg et licence."""
    pages = lire()
    c = Convertisseur(pages)
    os.makedirs(SORTIE, exist_ok=True)
    b64 = base64.b64encode(open(BANNIERE, "rb").read()).decode()
    morceaux = [f'<p><img src="data:image/png;base64,{b64}" alt="Portulan : guidez vos notes, pilotez vos projets" width="760"></p>']
    # Introduction : la note « Accueil » du wiki, ses sous-sections en h3.
    morceaux.append(f'<h2 id="{ident("Introduction")}">Introduction</h2>')
    for t, l in sections(pages["Accueil"][1]):
        morceaux.append(c.bloc(([] if t in (None, "Introduction") else ["### " + t]) + l, "Introduction", decalage=0))
    fin = []
    for partie, titre in (("utilisateur", "Utilisation"),):   # administration : README du répertoire GitHub (2026-11-11)
        morceaux.append(f'<h2 id="{ident(titre)}">{titre}</h2>')
        for nom in sorted(n for n, (p, _) in pages.items() if p == partie):
            morceaux.append(f'<h3 id="{ident(nom)}">{html.escape(titre_page(nom), quote=False)}</h3>')
            for t, l in sections(pages[nom][1]):
                if t in FIN:
                    if not any(t == x[0] for x in fin):
                        fin.append((t, l, nom))
                    continue
                morceaux.append(c.bloc((["## " + t] if t and t != "Introduction" else []) + l, nom, decalage=2))
    if fin:
        morceaux.append(f'<h2 id="{ident("À propos")}">À propos</h2>')
        for t, l, nom in fin:
            morceaux.append(c.bloc(["### " + t] + l, nom, decalage=0))
    with open(os.path.join(SORTIE, "portulan.html"), "w", encoding="utf-8") as h:
        h.write("\n".join(morceaux))
    print("Contenu Hélios produit :", os.path.abspath(os.path.join(SORTIE, "portulan.html")))


if __name__ == "__main__":
    produire()
