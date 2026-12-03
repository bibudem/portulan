#!/bin/bash
# Remplit un coffre d'essai de Portulan à partir de source/ (2026-11-26).
#
# Usage, dans le dossier outils :
#   ./installer_essai.sh                     met à jour ~/Coffres d'essai/Essai Portulan
#   ./installer_essai.sh --neuf              repart d'un coffre vide (l'ancien va dans la Corbeille)
#   ./installer_essai.sh [--neuf] "/chemin"  autre coffre d'essai, par exemple « Essai Portulan Relay »
#
# Mise à jour : source/ est copié par-dessus le coffre. Restent : le Réglages.md du coffre d'essai, s'il existe,
# les notes d'essai, workspace.json, la clé privée et Portulan/Commun. Un fichier retiré de source/ reste dans le coffre :
# --neuf sert à repartir à zéro.
# Aucune copie de portulan-bibudem/commun-rcs n'est faite dans Portulan/Commun : un coffre d'essai ne doit pas envoyer de fiches
# au répertoire commun.
# derniere_version.txt n'est pas modifié : Version.md reçoit « <dernière version>-essai ».

set -e   # arrêter à la première erreur

ici="$(cd "$(dirname "$0")" && pwd)"
racine="$(dirname "$ici")"
source_portulan="$racine/source"

neuf=0
case "$1" in
  --neuf) neuf=1; shift ;;
  -*) echo "Option inconnue : $1. Seule option : --neuf."; exit 1 ;;
esac
defaut="$HOME/Coffres d'essai/Essai Portulan"   # à part : une apostrophe dans ${1:-…} trouble bash
coffre="${1:-$defaut}"
coffre="${coffre%/}"
# Chemin absolu exigé : une faute comme « neuf » créerait sinon un coffre dans le dossier courant.
case "$coffre" in
  /*) ;;
  *) echo "Donner le chemin complet du coffre d'essai, par exemple « $HOME/Coffres d'essai/Essai Portulan Relay »."; exit 1 ;;
esac
nom="$(basename "$coffre")"
parent="$(dirname "$coffre")"

# --- Garde-fous ---------------------------------------------------------------
if [ ! -d "$source_portulan/.obsidian" ]; then
  echo "Source introuvable : $source_portulan"; exit 1
fi
case "$coffre" in
  "$HOME/Obsidian"|"$HOME/Obsidian/"*) echo "Refusé : $coffre est dans ~/Obsidian, le dossier des coffres réels."; exit 1 ;;
esac
if [ ! -d "$parent" ]; then
  echo "Dossier parent introuvable : $parent"; exit 1
fi
# Témoin d'ouverture écrit par Portulan (Miroir.md) : présent et récent, le coffre est ouvert dans Obsidian.
temoin="$parent/.obsidian-ouvert_$nom.txt"
# Âge du témoin calculé par Python, le même sur macOS et ailleurs (stat n'a pas les mêmes options partout).
# Âge illisible : refus, par prudence.
if [ -f "$temoin" ]; then
  age=$(python3 -c 'import os, sys, time; print(int(time.time() - os.path.getmtime(sys.argv[1])))' "$temoin" 2>/dev/null || echo "")
  case "$age" in
    ''|*[!0-9]*) echo "Refusé : âge du témoin illisible ($temoin)."; exit 1 ;;
  esac
  if [ "$age" -lt 90 ]; then
    echo "Refusé : Obsidian est ouvert sur « $nom ». Le fermer, puis relancer."; exit 1
  fi
fi

# --- Coffre neuf : l'ancien va dans la Corbeille, sous un nom daté ------------
if [ $neuf -eq 1 ] && [ -e "$coffre" ]; then
  corbeille="$HOME/.Trash/$nom $(date +%Y-%m-%d_%Hh%M%S)"
  mv "$coffre" "$corbeille"
  echo "Ancien coffre d'essai déplacé dans la Corbeille : $(basename "$corbeille")"
fi
mkdir -p "$coffre"

# Ancienne structure (Système/Portulan) : migration retirée le 2026-11-29. Un tel coffre d'essai se refait avec --neuf.
if [ -d "$coffre/Système/Portulan" ]; then
  echo "Ce coffre d'essai a l'ancienne structure (Système/Portulan). Relancer avec --neuf."; exit 1
fi

# --- Copie de source/ ---------------------------------------------------------
# Les anciens emplacements vides de source/ (Système) ne sont pas copiés.
reglages="Portulan/Réglages.md"
if [ -f "$coffre/$reglages" ]; then
  rsync -a --exclude ".DS_Store" --exclude "/Système" --exclude "/$reglages" "$source_portulan/" "$coffre/"
  echo "Réglages.md du coffre d'essai conservé."
else
  rsync -a --exclude ".DS_Store" --exclude "/Système" "$source_portulan/" "$coffre/"
fi
for d in "À classer" "0. Journal" "1. Projets" "2. Dossiers" "3. Ressources" "4. Archives" "5. Contacts/Personnes" "5. Contacts/Organisations"; do
  mkdir -p "$coffre/$d"
done
# Ruban minimal (2026-11-29), comme l'installateur Windows dans un nouveau coffre : les icônes
# d'Obsidian et des modules sont masquées, en français et en anglais. Coffre sans workspace.json seulement (neuf) :
# la disposition s'ouvre sur le Lisez-moi. Un coffre d'essai déjà ouvert garde son ruban.
if [ ! -f "$coffre/.obsidian/workspace.json" ]; then
  python3 - "$coffre/.obsidian/workspace.json" <<'PY'
import json, sys
masques = ["switcher:Ouvrir le sélecteur rapide", "switcher:Open quick switcher",
           "daily-notes:Ouvrir la note quotidienne", "daily-notes:Open today's daily note",
           "command-palette:Ouvrir la palette de commandes", "command-palette:Open command palette",
           "bases:Créer une nouvelle base", "bases:Create new base",
           "templater-obsidian:Templater", "obsidian-git:Open Git source control"]
feuille = {"id": "e55a1c0de0000003", "type": "leaf", "state": {"type": "markdown",
           "state": {"file": "Portulan/Lisez-moi.md", "mode": "preview", "source": False}, "icon": "lucide-file", "title": "Lisez-moi"}}
explorateur = {"id": "e55a1c0de0000006", "type": "leaf", "state": {"type": "file-explorer",
               "state": {"sortOrder": "alphabetical", "autoReveal": False}, "icon": "lucide-folder-closed", "title": "Explorateur de fichiers"}}
plan = {"main": {"id": "e55a1c0de0000001", "type": "split", "direction": "vertical",
                 "children": [{"id": "e55a1c0de0000002", "type": "tabs", "children": [feuille]}]},
        "left": {"id": "e55a1c0de0000004", "type": "split", "direction": "horizontal", "width": 300,
                 "children": [{"id": "e55a1c0de0000005", "type": "tabs", "children": [explorateur]}]},
        "left-ribbon": {"hiddenItems": {m: True for m in masques}},
        "active": "e55a1c0de0000003", "lastOpenFiles": []}
open(sys.argv[1], "w", encoding="utf-8").write(json.dumps(plan, ensure_ascii=False, indent=2) + "\n")
PY
  echo "Ruban : icônes d'Obsidian et des modules masquées."
fi
version="$(cat "$ici/derniere_version.txt")-essai"
printf -- "---\ntype: version\nversion: %s\n---\nVersion de la configuration de Portulan. Ce fichier est remplacé à chaque mise à jour.\n" \
  "$version" > "$coffre/Portulan/Machines/Version.md"

echo
echo "Coffre d'essai prêt : $coffre (version $version)"
echo "Suite dans Obsidian, à la première ouverture de ce coffre :"
echo "  1. Ouvrir le dossier comme coffre, puis faire confiance à l'auteur et activer les modules."
echo "  2. Paramètres → Templater : activer « Trigger Templater on new file creation » et « Enable startup templates »."
echo "  3. Quitter et relancer Obsidian."
