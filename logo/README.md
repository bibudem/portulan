# Marque de Portulan

Logo adopté le 2026-11-28. Il remplace la rose des vents, archivée hors de GitHub (`maintenance/archives/2026-12-01 logo/`).

## Le dessin

Un voilier dessiné au crayon, en une seule image :

- la grande voile, rouge;
- la petite voile, qui est aussi la pointe d'un crayon; le corps du crayon et sa gomme, rouge, en sont séparés par un petit espace;
- la ligne d'eau, tracée comme un trait de crayon irrégulier.

Sens : les notes de chacun (le crayon) tracent la route commune de l'équipe (le voilier qui navigue de conserve).

Le pictogramme est dessiné d'abord, sur la grille des icônes d'Obsidian (24 px). Le logo est ce pictogramme agrandi, accompagné du nom.

## Couleurs

| Rôle | Valeur |
| --- | --- |
| Encre | `#1B1B1B` |
| Papier (fond clair) | `#F4EFE4` |
| Accent (grande voile et gomme) | `#C8382A` |
| Encre sur fond sombre | `#F0F6FC` |

Le rouge ne paraît qu'à deux endroits : la grande voile et la gomme. Dans l'interface d'Obsidian, les couleurs restent celles de Primer.

## Typographie

Mona Sans (GitHub, licence SIL Open Font License 1.1, `police/OFL.txt`) : le nom en extra-gras (800), le sous-titre en normal (400). Dans les fichiers, le texte est converti en tracés : aucune police n'est requise pour les afficher.

## Fichiers

| Dossier | Contenu |
| --- | --- |
| `pictogramme/` | clair, sombre, une couleur (`currentColor`, et encre), Obsidian (couleur du texte; voile et gomme en `var(--portulan-accent, #C8382A)`) |
| `svg/` | logo clair, sombre, une couleur; nom seul clair et sombre; empilé clair et sombre; avatars 512 px; bannière 1280 × 640, claire et sombre (aperçu social des répertoires GitHub); bannières de l'accueil 1280 × 260, claire, sombre et transparente (page Hélios, dont Portulan ne choisit pas le fond) (1280 × 360 avant le recadrage du 2026-11-28, dans `maintenance/archives/2026-12-01 logo/`) |
| `png/` | bannières claire et sombre, bannières de l'accueil, avatars, logos clair et sombre (×4) |
| `produire_logo.py` | produit tous les fichiers SVG à partir de la géométrie du pictogramme |
| `police/` | Mona Sans (fichier variable `mona-sans-latin-normal.woff2`) et sa licence, lus par les schémas d'Hélios et les scripts de mise en page |

## Étapes de la recherche (2026-11-27 et 28)

1. Rose des vents réduite (planches 01 et 02) : écartée, trop proche d'une croix ou d'un viseur.
2. Cinq pistes (03) : B, « De conserve », deux voiles, retenue.
3. Traitements des voiles et nom en Mona Sans (04, 05) : voiles gonflées, extra-gras.
4. Ligne d'eau en trait de crayon (06, 09) : trait effilé, allongé, puis rendu irrégulier.
5. Fanion (07, 10, 11) puis pointe de crayon (12, 13) : écartés.
6. Voiles moins bombées (08) : « légèrement bombées », pour éviter l'effet de toit.
7. Crayon (14 à 19) : la petite voile devient la pointe du crayon (15); pointe effilée et détachée (16, R1); gomme détachée comme la référence fournie, pointe biseautée écartée (18); X1 retenue (19), gomme rouge.
8. Planche finale (20).

## Slogan (2026-11-28)

« Guidez vos notes, pilotez vos projets », à la place de « Suivi partagé des projets à partir des notes d'Obsidian ». Deux mises en page, selon le format :

| Mise en page | Formats | Fichiers |
| --- | --- | --- |
| A : slogan sous le nom, à sa largeur exacte | aperçu GitHub 1280 × 640, logo avec slogan, image de l'installateur (empilée) | `portulan-banniere(-sombre)`, `portulan-logo-clair`, `-sombre`, `-une-couleur` |
| C : nom, filet vertical, slogan sur deux lignes à droite | bannières de l'Accueil 1280 × 260, README de l'équipe | `portulan-banniere-accueil-clair`, `-sombre`, `portulan-logo-large-clair`, `-sombre` |

Versions sans fond (2026-11-28) : partout où le logo paraît dans une page dont Portulan ne choisit pas le fond (notes d'Obsidian, Hélios, README et profil GitHub), la bannière est sans fond, en encre foncée pour un fond clair, en encre claire pour un fond sombre (`*-transparente`, `*-transparente-sombre`), produite par `mise_en_page/sans_fond.py`. Les versions avec fond restent pour les images affichées seules : aperçu des répertoires sur les réseaux sociaux, avatars, panneau de l'installateur. Le blanc ne fait pas partie de la marque.

Le bloc est centré d'après sa boîte réelle. Production : `mise_en_page/produire_slogan.py`, puis `assembler.js` et `centrer.js` (Playwright); voir l'en-tête de `produire_slogan.py`. `produire_logo.py` produit encore les pictogrammes, les avatars et les logos sans slogan. Versions précédentes : `maintenance/archives/2026-12-01 logo/slogan « Suivi partagé des projets » (avant le 2026-11-28 soir)/` et `maintenance/archives/2026-12-01 logo/slogan « Guidez vos notes », première mise en page (2026-11-28)/`.
