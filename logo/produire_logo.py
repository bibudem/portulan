import uharfbuzz as hb
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.boundsPen import BoundsPen
import os
ENCRE, PAPIER, ROUGE, BLANC = "#1B1B1B", "#F4EFE4", "#C8382A", "#F0F6FC"

def tracer(ttf, txt, taille, x0=0, y0=0, track=0):
    font = TTFont(ttf); gs = font.getGlyphSet(); upm = font["head"].unitsPerEm; order = font.getGlyphOrder()
    blob = hb.Blob(open(ttf, 'rb').read()); hf = hb.Font(hb.Face(blob)); buf = hb.Buffer(); buf.add_str(txt); buf.guess_segment_properties()
    hb.shape(hf, buf, {"kern": True, "liga": True})
    sc = taille / upm; x = x0; d = ""; bp = BoundsPen(gs)
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        g = order[info.codepoint]; pen = SVGPathPen(gs)
        gs[g].draw(TransformPen(pen, (sc, 0, 0, -sc, x + pos.x_offset*sc, y0 - pos.y_offset*sc)))
        d += pen.getCommands(); x += pos.x_advance*sc + track
    return d, x - track - x0

import math
# Ligne d'eau en trait de crayon : effilée aux deux bouts, épaisseur et tracé légèrement irréguliers
EAU = "M1 21C3.5 20.4 5.5 20.6 8 20.2 10.5 19.8 12.5 20.1 15 19.8 17.5 19.5 20 19.6 23 20 20.5 20.5 18 20.6 15.5 20.9 13 21.2 11 21 8.5 21.3 6 21.6 3.5 21.6 1 21Z"
G = "M10.5 6.5q-4 5-6.5 11.5h6.5Z"
def picto(encre, accent, x=0, y=0, s=1, gomme=None):
    gomme = gomme or accent
    w, L, ecart, bande, lg, r, sw = 3.1, 6.4, 1.0, .75, 1.6, .7, .45
    ax, ay = 13.25, 18; a = math.radians(60); u = (math.cos(a), -math.sin(a)); n = (-math.sin(a), -math.cos(a))
    d = (w/2) / math.tan(math.radians(30)); M = (ax + d*u[0], ay + d*u[1])
    B1 = (M[0] + w/2*n[0], M[1] + w/2*n[1]); B2 = (M[0] - w/2*n[0], M[1] - w/2*n[1])
    P = lambda q, k: (q[0] + k*u[0], q[1] + k*u[1]); Nn = lambda q, k: (q[0] + k*n[0], q[1] + k*n[1])
    f = lambda q: f"{q[0]:.2f} {q[1]:.2f}"
    poly = lambda pts, c: f'<path d="M{"L".join(f(q) for q in pts)}Z" fill="{c}" stroke="{c}" stroke-width="{sw}"/>'
    g0 = ecart + L + bande; g1 = g0 + lg
    E1, E2, E3, E4 = P(B2, g0), P(B2, g1), P(B1, g1), P(B1, g0)
    return (f'<g transform="translate({x} {y}) scale({s})" stroke-linecap="round" stroke-linejoin="round">'
            f'<path d="{EAU}" fill="{encre}" stroke="{encre}" stroke-width=".8"/>'
            f'<path d="{G}" fill="{accent}" stroke="{accent}" stroke-width="2"/>'
            + poly([(ax, ay), B1, B2], encre)
            + poly([P(B1, ecart), P(B2, ecart), P(B2, ecart + L), P(B1, ecart + L)], encre)
            + f'<path d="M{f(E1)}L{f(P(E2, -r))}Q{f(E2)} {f(Nn(E2, r))}L{f(Nn(E3, -r))}Q{f(E3)} {f(P(E3, -r))}L{f(E4)}Z" fill="{gomme}" stroke="{gomme}" stroke-width="{sw}"/>'
            + '</g>')

def fichier(nom, vb, corps, fond=None):
    w, h = vb[2], vb[3]
    bg = f'<rect width="100%" height="100%" fill="{fond}"/>' if fond else ""
    open(nom, "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{" ".join(map(str,vb))}" width="{w}" height="{h}">{bg}{corps}</svg>\n')

os.makedirs("pictogramme", exist_ok=True); os.makedirs("logo", exist_ok=True); os.makedirs("png", exist_ok=True)
fichier("pictogramme/portulan-pictogramme-clair.svg", (0,0,24,24), picto(ENCRE, ROUGE))
fichier("pictogramme/portulan-pictogramme-sombre.svg", (0,0,24,24), picto(BLANC, ROUGE))
fichier("pictogramme/portulan-pictogramme-une-couleur.svg", (0,0,24,24), picto("currentColor", "currentColor"))
fichier("pictogramme/portulan-pictogramme-une-couleur-encre.svg", (0,0,24,24), picto(ENCRE, ENCRE))
# Pour Obsidian : couleur du texte, grande voile en accent (variable CSS, rouge par défaut)
open("pictogramme/portulan-pictogramme-obsidian.svg","w").write(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">' + picto("currentColor", "var(--portulan-accent, #C8382A)") + '</svg>\n')

# Logo horizontal : pictogramme 165, nom 100, sous-titre 30
M = TTFont("mona-800.ttf"); 
def logo(encre, accent, sous=True, fond=None, nom="x"):
    s = 165/24; ix = 0
    tx = 165 + 34
    d1, w1 = tracer("mona-800.ttf", "portulan", 100, tx, 108, track=-2)
    corps = picto(encre, accent, 0, 0, s) + f'<path d="{d1}" fill="{encre}"/>'
    w = tx + w1; h = 180 if sous else 165
    if sous:
        d2, w2 = tracer("mona-400.ttf", "Guidez vos notes, pilotez vos projets", 30, tx + 3, 163)
        corps += f'<path d="{d2}" fill="{encre}"/>'; w = max(w, tx + 3 + w2)
    pad = 0
    fichier(nom, (0, 0, round(w + 4), h), corps, fond)
    return round(w + 4), h
for suffixe, encre in (("clair", ENCRE), ("sombre", BLANC)):
    logo(encre, ROUGE, True, None, f"logo/portulan-logo-{suffixe}.svg")
    logo(encre, ROUGE, False, None, f"logo/portulan-logo-nom-seul-{suffixe}.svg")
logo(ENCRE, ENCRE, True, None, "logo/portulan-logo-une-couleur.svg")
# Empilé
def empile(encre, accent, nom):
    d1, w1 = tracer("mona-800.ttf", "portulan", 100, 0, 0, track=-2)
    W = max(w1, 220) + 40; s = 220/24
    corps = picto(encre, accent, (W-220)/2, 0, s)
    d1, w1 = tracer("mona-800.ttf", "portulan", 100, (W-w1)/2, 330, track=-2)
    corps += f'<path d="{d1}" fill="{encre}"/>'
    fichier(nom, (0, 0, round(W), 360), corps)
empile(ENCRE, ROUGE, "logo/portulan-logo-empile-clair.svg"); empile(BLANC, ROUGE, "logo/portulan-logo-empile-sombre.svg")
# Avatar 512 (fond papier et fond sombre), bannière 1280 x 640
fichier("logo/portulan-avatar.svg", (0,0,512,512), picto(ENCRE, ROUGE, 76, 64, 15), PAPIER)
fichier("logo/portulan-avatar-sombre.svg", (0,0,512,512), picto(BLANC, ROUGE, 76, 64, 15), "#0D1117")
d1, w1 = tracer("mona-800.ttf", "portulan", 150, 0, 0, track=-3)
s = 250/24; bloc = 250 + 50 + w1; x0 = (1280 - bloc)/2
dmot, _ = tracer("mona-800.ttf", "portulan", 150, x0 + 300, 330, track=-3)
dl1, _ = tracer("mona-400.ttf", "Guidez vos notes,", 40, x0 + 304, 400)
dl2, _ = tracer("mona-400.ttf", "pilotez vos projets", 40, x0 + 304, 452)
fichier("logo/portulan-banniere.svg", (0,0,1280,640),
        picto(ENCRE, ROUGE, x0, 190, s) + f'<path d="{dmot}" fill="{ENCRE}"/><path d="{dl1}" fill="{ENCRE}"/><path d="{dl2}" fill="{ENCRE}"/>', PAPIER)
# Même bannière sur fond sombre (2026-11-28) : aperçu social des répertoires GitHub.
fichier("logo/portulan-banniere-sombre.svg", (0,0,1280,640),
        picto(BLANC, ROUGE, x0, 190, s) + f'<path d="{dmot}" fill="{BLANC}"/><path d="{dl1}" fill="{BLANC}"/><path d="{dl2}" fill="{BLANC}"/>', "#0D1117")
print("ok")

# Slogan « Guidez vos notes, pilotez vos projets » (2026-11-28), à la place de « Suivi partagé des projets
# à partir des notes d’Obsidian », à la même place.
# Bannière de l'Accueil, sur fond sombre (2026-11-28) : format bas, pour le haut d'une note.
# Recadrée de 360 à 260 px de haut le même jour : environ 50 px de marge au-dessus et au-dessous
# du logo, au lieu de 100. L'ancienne version est dans archives/.
def banniere_accueil(nom, fond, encre, H=260):
    _, w1 = tracer("mona-800.ttf", "portulan", 120, 0, 0, track=-2.4)
    sous = "Guidez vos notes, pilotez vos projets"
    _, w2 = tracer("mona-400.ttf", sous, 26, 0, 0)
    bloc = 200 + 40 + max(w1, w2 + 4); x0 = (1280 - bloc)/2; y0 = (H - 200)/2 - 6
    dmot, _ = tracer("mona-800.ttf", "portulan", 120, x0 + 240, y0 + 112, track=-2.4)
    dsous, _ = tracer("mona-400.ttf", sous, 26, x0 + 244, y0 + 158)
    fichier(nom, (0, 0, 1280, H), picto(encre, ROUGE, x0, y0, 200/24) + f'<path d="{dmot}" fill="{encre}"/><path d="{dsous}" fill="{encre}" fill-opacity=".72"/>', fond)
banniere_accueil("logo/portulan-banniere-accueil-sombre.svg", "#0D1117", BLANC)
banniere_accueil("logo/portulan-banniere-accueil-clair.svg", PAPIER, ENCRE)
