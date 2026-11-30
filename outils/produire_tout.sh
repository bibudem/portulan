#!/bin/bash
# Produit une version de Portulan en une seule commande.
#
# Usage, dans le dossier outils :   ./produire_tout.sh
# La source est le dossier source/ du projet (2026-11-26). Aucun coffre n'est lu ni modifié.
#
# Étapes :
#   1. configurations standard et minimale et paquet d'installation, à partir de source/
#      (produire_configuration.py), dans le dossier production/ (racine du projet avant le 2026-11-29).
#      Les produits de la version précédente sont retirés d'abord : ils restent dans l'historique Git.
#      Chaque exécution donne un nouveau numéro de version.
#   2. schémas : images et fichier draw.io (helios/schemas/produire_schemas.py). L'étape est sautée
#      si le module Python « playwright » est absent.
#   3. page Hélios (produire_helios.py).
#   4. copie du code de la page dans le presse-papiers, pour le coller dans Hélios.
#
# Le script n'envoie rien sur GitHub. À la fin, il rappelle les commandes Git à lancer.

set -e   # arrêter à la première erreur

ici="$(cd "$(dirname "$0")" && pwd)"
racine="$(dirname "$ici")"
if [ ! -d "$racine/source/.obsidian" ]; then
  echo "Source introuvable : $racine/source"
  exit 1
fi

# Garde-fou (2026-11-29) : sans « ## Prochaine version » dans le journal, la production s'arrête avant de retirer les
# produits de la version précédente (une relance les avait effacés sans en produire de nouveaux).
journal="$racine/source/Portulan/Journal des modifications.md"
if ! grep -q "^## Prochaine version[[:space:]]*$" "$journal"; then
  echo "Aucune section « ## Prochaine version » dans source/Portulan/Journal des modifications.md : rien de nouveau à produire."
  echo "Les produits de la version $(cat "$ici/derniere_version.txt") sont conservés dans production/."
  exit 1
fi

echo "1/4  Configurations et paquet d'installation"
production="$racine/production"
mkdir -p "$production"
rm -rf "$production/portulan_configuration-standard" "$production/portulan_configuration-minimale"
rm -f "$production"/portulan_configuration-*.zip "$production"/portulan_script-installation_*.zip
(cd "$ici" && python3 -B produire_configuration.py "$production/portulan_configuration-standard")

echo "2/4  Schémas"
if python3 -c "import playwright" 2>/dev/null; then
  (cd "$racine/helios/schemas" && python3 -B produire_schemas.py)
else
  echo "     Étape sautée : le module playwright est absent. Voir helios/schemas/produire_schemas.py."
fi

echo "3/4  Page Hélios"
(cd "$ici" && python3 -B produire_helios.py)

echo "4/4  Presse-papiers"
if command -v pbcopy >/dev/null; then
  pbcopy < "$racine/helios/portulan.html"
  echo "     Le code de la page est dans le presse-papiers. Dans Hélios : Code source, tout remplacer, enregistrer."
else
  echo "     pbcopy est absent : copier helios/portulan.html à la main."
fi

echo
echo "Version produite : $(cat "$ici/derniere_version.txt")"
echo "Reste à faire, après vérification : git status, git add -A, git commit, git push."
