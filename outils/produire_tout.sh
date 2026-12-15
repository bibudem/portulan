#!/bin/bash
# Produit une version de Portulan en une seule commande.
#
# Usage, dans le dossier outils :   ./produire_tout.sh
# La source est le dossier source/ du projet (2026-11-26). Aucun coffre n'est modifié; la vérification des noms lit
# les fiches de personnes du coffre réel (2026-12-10, voir verifier_noms dans produire_configuration.py).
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
#   5. manifeste signé (2026-12-06) : version et empreinte SHA-256 des deux configurations, signé par la clé de ce Mac
#      (Secure Enclave, signature/signer.swift). Publié avec la version, il permet la mise à jour depuis Obsidian.
#      La clé est vérifiée avant l'étape 1 (2026-12-15) : sans swift, ou avec une clé absente de CLES_SIGNATURE, rien
#      n'est produit, et le numéro de version reste libre. Avant, la vérification venait à l'étape 5, une fois le numéro
#      pris, prochaine-version.md vidé et le journal rempli.
#
# Le script n'envoie rien sur GitHub. À la fin, il rappelle les commandes Git à lancer.

set -e   # arrêter à la première erreur

ici="$(cd "$(dirname "$0")" && pwd)"
racine="$(dirname "$ici")"
if [ ! -d "$racine/source/.obsidian" ]; then
  echo "Source introuvable : $racine/source"
  exit 1
fi

# Garde-fou (2026-11-29) : sans changement inscrit, la production s'arrête avant de retirer les produits de la version
# précédente (une relance les avait effacés sans en produire de nouveaux). Depuis le 2026-12-06, les changements sont
# dans prochaine-version.md, sous « ## Changements », et non plus dans le journal.
prochaine="$racine/prochaine-version.md"
if ! sed -n '/^## Changements/,$p' "$prochaine" 2>/dev/null | grep -q "^- [^[:space:]]"; then
  echo "Aucun changement dans prochaine-version.md, sous « ## Changements » : rien de nouveau à produire."
  echo "Les produits de la version $(cat "$ici/derniere_version.txt") sont conservés dans production/."
  exit 1
fi

# Clé de signature de ce Mac (2026-12-15), vérifiée avant de produire quoi que ce soit.
if ! command -v swift >/dev/null; then
  echo "swift est absent (xcode-select --install) : la version ne pourrait pas être signée. Rien n'est produit."; exit 1
fi
publique="$(cd "$ici" && swift signature/signer.swift cle-publique)" || publique=""
if [ -z "$publique" ] || ! grep -qF "$publique" "$racine/source/Portulan/Machines/Script.md"; then
  echo "La clé de signature de ce Mac est absente, ou n'est pas dans CLES_SIGNATURE (source/Portulan/Machines/Script.md) : rien n'est produit."; exit 1
fi

echo "1/5  Configurations et paquet d'installation"
production="$racine/production"
mkdir -p "$production"
rm -rf "$production/portulan_configuration-standard" "$production/portulan_configuration-minimale"
rm -f "$production"/portulan_configuration-*.zip "$production"/portulan_script-installation_*.zip "$production"/manifeste.json "$production"/manifeste.json.sig
(cd "$ici" && python3 -B produire_configuration.py "$production/portulan_configuration-standard")

echo "2/5  Schémas"
if python3 -c "import playwright" 2>/dev/null; then
  (cd "$racine/helios/schemas" && python3 -B produire_schemas.py)
else
  echo "     Étape sautée : le module playwright est absent. Voir helios/schemas/produire_schemas.py."
fi

echo "3/5  Page Hélios"
(cd "$ici" && python3 -B produire_helios.py)

echo "4/5  Presse-papiers"
if command -v pbcopy >/dev/null; then
  pbcopy < "$racine/helios/portulan.html"
  echo "     Le code de la page est dans le presse-papiers. Dans Hélios : Code source, tout remplacer, enregistrer."
else
  echo "     pbcopy est absent : copier helios/portulan.html à la main."
fi

echo "5/5  Manifeste signé"
version="$(cat "$ici/derniere_version.txt")"
python3 - "$production" "$version" <<'PY'
import hashlib, json, os, sys
production, version = sys.argv[1], sys.argv[2]
paquets = {n: hashlib.sha256(open(os.path.join(production, n), "rb").read()).hexdigest()
           for n in ("portulan_configuration-standard.zip", "portulan_configuration-minimale.zip")}
with open(os.path.join(production, "manifeste.json"), "w", encoding="utf-8") as h:
    json.dump({"depot": "bibudem/portulan", "version": version, "paquets": paquets}, h, ensure_ascii=False, indent=2)
PY
(cd "$ici" && swift signature/signer.swift signer "$production/manifeste.json") > "$production/manifeste.json.sig"
echo "     production/manifeste.json et manifeste.json.sig : à joindre à la version."

echo
echo "Version produite : $version"
echo "Reste à faire, après vérification : git status, git add -A, git commit, git push."
echo "Après la publication : outils/verifier_publication.sh $version"
