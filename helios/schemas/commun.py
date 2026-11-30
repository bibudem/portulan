# Petit moteur de schémas : boîtes HTML positionnées, flèches SVG par-dessus.
# Couleurs de Portulan (2026-11-28, logo/README.md) : encre, papier et rouge de la grande voile.
# Deux thèmes : « clair » pour Hélios, sur fond blanc (2026-11-30; papier avant); « sombre » pour GitHub, sur le fond sombre de GitHub.
# Trois sortes de boîtes, d'après la légende : Portulan (rouge), GitHub (contour seul), Obsidian et l'utilisateur (neutre).
# Police : Mona Sans, celle du logo (logo/police; logo/recherche/2026-11-28/police avant le 2026-11-29).
import html as H, os, re as _re, xml.sax.saxutils as _x

ICI = os.path.dirname(os.path.abspath(__file__))
POLICE = os.path.join(ICI, "..", "..", "logo", "police", "mona-sans-latin-normal.woff2")

THEMES = {
    "clair": dict(fond="#FFFFFF", zone="#FFFFFF", zone_bord="#D6CCBA", texte="#1B1B1B", doux="#5F584D", pale="#8F877A",
                  neutre="#EEE7D9", neutre_bord="#D6CCBA", github="#FFFFFF", github_bord="#9C9384",
                  portulan="#E6DCC9", portulan_bord="#C8382A", fleche="#3D3933", bouton="#1B1B1B", bouton_texte="#F4EFE4"),
    "sombre": dict(fond="#0D1117", zone="#0D1117", zone_bord="#30363D", texte="#F0F6FC", doux="#9198A1", pale="#6E7681",
                   neutre="#161B22", neutre_bord="#30363D", github="#0D1117", github_bord="#656C76",
                   portulan="#1C2129", portulan_bord="#D2453A", fleche="#9198A1", bouton="#F0F6FC", bouton_texte="#0D1117"),
}
THEME = "clair"   # choisi par produire_schemas.py avant chaque rendu

def css(t):
    return f"""
@font-face{{font-family:'Mona Sans';src:url('file://{POLICE}') format('woff2');font-weight:200 900;font-stretch:75% 125%}}
*{{box-sizing:border-box;margin:0}}
body{{font-family:'Mona Sans',sans-serif;color:{t['texte']};background:{t['fond']}}}
#t{{position:relative;background:{t['fond']}}}
.b{{position:absolute;border:1px solid {t['neutre_bord']};border-radius:8px;background:{t['neutre']};padding:10px 14px;font-size:14px;line-height:1.4}}
.b h4{{font-size:14.5px;font-weight:650;margin-bottom:4px}}
.b p{{color:{t['doux']};font-size:13px}}
.b code{{font-family:inherit;font-weight:600;color:{t['texte']}}}
.p{{background:{t['portulan']};border-left:5px solid {t['portulan_bord']};padding-left:12px}}
.g{{background:{t['github']};border-color:{t['github_bord']}}}
.zone{{position:absolute;border:1.5px solid {t['zone_bord']};border-radius:12px;background:{t['zone']}}}
.zone>.titre{{position:absolute;left:18px;top:14px;font-size:18px;font-weight:750}}
.zone>.sous{{position:absolute;left:18px;top:40px;font-size:13px;color:{t['doux']}}}
.btn{{display:inline-block;background:{t['bouton']};color:{t['bouton_texte']};border-radius:5px;padding:0 7px;font-size:12.5px;font-weight:650;margin:0 2px 0 0;white-space:nowrap}}
.l{{position:absolute;font-size:12.5px;font-weight:500;color:{t['texte']};background:{t['zone']};padding:1px 6px;border-radius:4px;white-space:nowrap;z-index:3}}
.n{{position:absolute;font-size:13px;color:{t['doux']};line-height:1.5}}
.n b{{color:{t['texte']};font-weight:600}}
.pale{{color:{t['pale']}}}
.leg{{position:absolute;font-size:12.5px;color:{t['doux']};display:flex;gap:20px;align-items:center}}
.leg span{{display:inline-flex;align-items:center;gap:7px}}
.leg i{{display:inline-block;width:14px;height:14px;border-radius:3px;border:1px solid {t['neutre_bord']};background:{t['neutre']}}}
.leg i.p{{background:{t['portulan']};border-left:4px solid {t['portulan_bord']}}}
.leg i.g{{background:{t['github']};border-color:{t['github_bord']}}}
"""

def typo(t):
    """Typographie québécoise : espace insécable avant le deux-points et à l'intérieur des guillemets."""
    return t.replace(" :", "&nbsp;:").replace("« ", "«&nbsp;").replace(" »", "&nbsp;»")

class Schema:
    def __init__(s, w, h): s.w, s.h, s.el, s.fl, s.dx = w, h, [], [], []
    def zone(s, x, y, w, h, titre, sous=""):
        s.el.append(f'<div class="zone" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px"><div class="titre">{titre}</div><div class="sous">{typo(sous)}</div></div>')
        s.dx.append(("v", x, y, w, h, f'<b style="font-size:17px">{titre}</b><br><span style="color:#5F584D">{sous}</span>',
                     "rounded=1;arcSize=2;whiteSpace=wrap;html=1;fillColor=#FFFFFF;strokeColor=#D6CCBA;strokeWidth=1.5;verticalAlign=top;align=left;spacingLeft=14;spacingTop=6;fontSize=13;fontFamily=Mona Sans;"))
    def boite(s, x, y, w, h, titre, texte="", cls=""):
        s.el.append(f'<div class="b {cls}" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px"><h4>{typo(titre)}</h4><p>{typo(texte)}</p></div>')
        fill, stroke = {"p": ("#E6DCC9", "#C8382A"), "g": ("#FFFFFF", "#9C9384")}.get(cls, ("#EEE7D9", "#D6CCBA"))
        s.dx.append(("v", x, y, w, h, f'<b>{titre}</b>' + (f'<br><span style="color:#5F584D">{_html(texte)}</span>' if texte else ""),
                     f"rounded=1;arcSize=6;whiteSpace=wrap;html=1;fillColor={fill};strokeColor={stroke};align=left;verticalAlign=top;spacingLeft=12;spacingTop=4;spacingRight=8;fontSize=13;fontFamily=Mona Sans;"))
        return (x, y, w, h)
    def texte(s, x, y, t):
        s.el.append(f'<div class="l" style="left:{x}px;top:{y}px">{typo(t)}</div>')
        s.dx.append(("v", x, y, max(60, len(_re.sub("<[^>]+>", "", t)) * 7.5), 22, t,
                     "text;html=1;align=left;verticalAlign=top;fontFamily=Mona Sans;fontSize=12;labelBackgroundColor=#FBF8F1;"))
    def notes(s, x, y, w, lignes):
        s.el.append(f'<div class="n" style="left:{x}px;top:{y}px;width:{w}px">' + "<br>".join(typo(l) for l in lignes) + "</div>")
        s.dx.append(("v", x, y, w, 26 * len(lignes), "<br>".join(lignes), "text;html=1;align=left;verticalAlign=top;fontSize=12;fontColor=#5F584D;fontFamily=Mona Sans;"))
    def legende(s, x, y):
        s.el.append(f'<div class="leg" style="left:{x}px;top:{y}px"><span><i class="p"></i>Portulan</span>'
                    '<span><i class="g"></i>GitHub</span><span><i></i>Obsidian et l&#39;utilisateur</span></div>')
        s.dx.append(("v", x, y, 420, 22, "■ Portulan   □ GitHub   ■ Obsidian et l'utilisateur", "text;html=1;align=left;verticalAlign=top;fontSize=12;fontColor=#5F584D;fontFamily=Mona Sans;"))
    def fleche(s, x1, y1, x2, y2, deux=False, pointille=False, coude=None):
        d = f"M{x1},{y1} " + " ".join(f"L{a},{b}" for a, b in (coude or [])) + f" L{x2},{y2}"
        s.fl.append(f'<path d="{d}" fill="none" stroke="var(--f)" stroke-width="1.6" {"stroke-dasharray=\'5 4\'" if pointille else ""} marker-end="url(#m)" {"marker-start=\'url(#m2)\'" if deux else ""}/>')
        s.dx.append(("e", x1, y1, x2, y2, coude or [], "endArrow=block;endFill=1;html=1;strokeColor=#3D3933;strokeWidth=1.5;rounded=0;"
                     + ("startArrow=block;startFill=1;" if deux else "") + ("dashed=1;" if pointille else "")))
    def html(s, theme=None):
        t = THEMES[theme or THEME]
        svg = (f'<svg width="{s.w}" height="{s.h}" style="position:absolute;left:0;top:0;pointer-events:none;z-index:2;--f:{t["fleche"]}">'
               f'<defs><marker id="m" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0,0 L10,5 L0,10 z" fill="{t["fleche"]}"/></marker>'
               f'<marker id="m2" viewBox="0 0 10 10" refX="1" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M10,0 L0,5 L10,10 z" fill="{t["fleche"]}"/></marker></defs>'
               + "".join(s.fl) + "</svg>")
        etiquettes = [e for e in s.el if 'class="l"' in e]; autres = [e for e in s.el if 'class="l"' not in e]
        return (f'<!doctype html><meta charset="utf-8"><style>{css(t)}</style>'
                f'<div id="t" style="width:{s.w}px;height:{s.h}px">' + "".join(autres) + svg + "".join(etiquettes) + "</div>")

def rendre(s, nom):
    """Rend le schéma dans le thème courant : <nom>.png."""
    open(nom + ".html", "w", encoding="utf-8").write(s.html())
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b = p.chromium.launch(); pg = b.new_page(device_scale_factor=2, viewport={"width": s.w, "height": s.h})
        pg.goto("file://" + os.path.abspath(nom + ".html")); pg.wait_for_timeout(400)
        pg.locator("#t").screenshot(path=nom + ".png"); b.close()

# --- Export draw.io (éditable, thème clair) --------------------------------------
_BTN = "background:#1B1B1B;color:#F4EFE4;border-radius:4px;padding:1px 6px;font-size:12px"
def _html(t): return _re.sub(r'<span class="btn">', f'<span style="{_BTN}">', t)
def drawio_page(s, nom, ident):
    cells = ['<mxCell id="0"/>', '<mxCell id="1" parent="0"/>']
    for i, e in enumerate(s.dx, start=2):
        if e[0] == "v":
            _, x, y, w, h, val, style = e
            cells.append(f'<mxCell id="{ident}-{i}" value={_x.quoteattr(val)} style="{style}" vertex="1" parent="1">'
                         f'<mxGeometry x="{x}" y="{y}" width="{w}" height="{h}" as="geometry"/></mxCell>')
        else:
            _, x1, y1, x2, y2, coude, style = e
            pts = "".join(f'<mxPoint x="{a}" y="{b}"/>' for a, b in coude)
            cells.append(f'<mxCell id="{ident}-{i}" style="{style}" edge="1" parent="1"><mxGeometry relative="1" as="geometry">'
                         f'<mxPoint x="{x1}" y="{y1}" as="sourcePoint"/><mxPoint x="{x2}" y="{y2}" as="targetPoint"/>'
                         + (f'<Array as="points">{pts}</Array>' if pts else "") + '</mxGeometry></mxCell>')
    return (f'<diagram id="{ident}" name={_x.quoteattr(nom)}><mxGraphModel dx="{s.w}" dy="{s.h}" grid="1" gridSize="10" '
            f'page="1" pageWidth="{s.w}" pageHeight="{s.h}" background="#F4EFE4"><root>' + "".join(cells) + "</root></mxGraphModel></diagram>")
