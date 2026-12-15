#!/bin/bash
# Installe ou met à jour Portulan sur Mac (2026-11-26). Pendant du script Windows installation.ps1.
# Phase 1 : mise à jour d'un coffre où Portulan est déjà installé. Phase 2, à venir : nouveau coffre, coffre
# existant, deuxième appareil.
#
# Usage, dans le dossier outils :
#   ./installer_portulan.sh [--essai] [--source] [--ajouter] "/chemin/complet/du/coffre"
#     --essai    affiche ce qui serait fait, sans rien modifier
#     --source   lit source/ au lieu du dernier paquet produit (développement); Version.md reçoit
#                « <version>-dev » si source/ a changé depuis la dernière production
#     --ajouter  installe aussi les fichiers de l'utilisateur absents du coffre (tableaux) et les modules
#
# Les fichiers du dossier Portulan sont remplacés, sauf Réglages.md et les tableaux que l'utilisateur adapte (Projets,
# Échéances); les notes et les réglages d'Obsidian (.obsidian) sont conservés. Depuis le 2026-11-29, le texte de
# Réglages.md (sous les propriétés) est remplacé par celui de la version; ses propriétés sont conservées.
# Ancienne structure (Système/Portulan, avant le 2026-11-28) : la migration (migrer_structure.py) est retirée le
# 2026-11-29. Un tel coffre est refusé.
# Depuis le 2026-11-27 : le style de Portulan (.obsidian/snippets/github-primer.css) est aussi remplacé, et les
# raccourcis de Portulan absents du coffre sont ajoutés à hotkeys.json. Un raccourci du coffre n'est jamais modifié
# ni retiré; un raccourci de Portulan dont la touche sert déjà dans le coffre est sauté et signalé.
# Obsidian doit être fermé sur ce Mac et sur tout autre appareil qui synchronise ce coffre.

set -e   # arrêter à la première erreur

ici="$(cd "$(dirname "$0")" && pwd)"
racine="$(dirname "$ici")"

# --- Arguments ----------------------------------------------------------------
essai=0; depuis_source=0; ajouter=0; coffre=""
while [ $# -gt 0 ]; do
  case "$1" in
    --essai) essai=1 ;;
    --source) depuis_source=1 ;;
    --ajouter) ajouter=1 ;;
    -*) echo "Option inconnue : $1. Options : --essai, --source, --ajouter."; exit 1 ;;
    *) if [ -n "$coffre" ]; then echo "Un seul coffre à la fois."; exit 1; fi; coffre="$1" ;;
  esac
  shift
done
if [ -z "$coffre" ]; then
  echo "Donner le chemin complet du coffre, par exemple : ./installer_portulan.sh --essai \"$HOME/Obsidian/Université de Montréal\""; exit 1
fi
coffre="${coffre%/}"
case "$coffre" in
  /*) ;;
  *) echo "Donner le chemin complet du coffre (qui commence par /)."; exit 1 ;;
esac
nom="$(basename "$coffre")"

# --- Garde-fous ---------------------------------------------------------------
if [ ! -d "$coffre/.obsidian" ]; then
  echo "Ce dossier n'est pas un coffre d'Obsidian : $coffre"; exit 1
fi
# Portulan installé : la copie du répertoire GitHub commun est reliée à portulan-bibudem/commun-rcs (même test que Windows;
# portulan-rcs/portulan, tracepart, suivi-rcs, rcs-udem : anciens noms). Dossier Portulan/Commun depuis le 2026-11-28.
config_git="$coffre/Portulan/Commun/.git/config"
if [ ! -f "$config_git" ] || ! grep -Eq '(rcs-udem|portulan-rcs|portulan-bibudem)/(commun-[a-z0-9-]+|commun|portulan|tracepart|suivi-rcs)(\.git)?/?[[:space:]]*$' "$config_git"; then
  echo "Portulan n'est pas installé dans ce coffre (aucune copie du répertoire GitHub commun dans Portulan/Commun)."
  echo "Phase 1 : seule la mise à jour est offerte sur Mac."; exit 1
fi
# Témoin d'ouverture écrit par Portulan : présent et récent, Obsidian est ouvert sur ce coffre. Âge illisible : refus.
temoin="$(dirname "$coffre")/.obsidian-ouvert_$nom.txt"
if [ -f "$temoin" ]; then
  age=$(python3 -c 'import os, sys, time; print(int(time.time() - os.path.getmtime(sys.argv[1])))' "$temoin" 2>/dev/null || echo "")
  case "$age" in ''|*[!0-9]*) echo "Refusé : âge du témoin illisible ($temoin)."; exit 1 ;; esac
  if [ "$age" -lt 90 ]; then echo "Refusé : Obsidian est ouvert sur « $nom » sur ce Mac. Le fermer, puis relancer."; exit 1; fi
fi
complete=0
[ -f "$coffre/Portulan/Machines/Modèles automatiques/Projet.md" ] && complete=1
if [ -d "$coffre/Système/Portulan" ]; then
  echo "Ce coffre a l'ancienne structure (Système/Portulan, avant le 2026-11-28). Sa migration n'est plus offerte."; exit 1
fi

# --- Source de la mise à jour -------------------------------------------------
tmp=""
nettoyer() { if [ -n "$tmp" ]; then rm -rf "$tmp"; fi; }   # « if » : un « && » faux donnerait le code de sortie 1
trap nettoyer EXIT
if [ $depuis_source -eq 1 ]; then
  if [ $complete -eq 0 ]; then
    echo "--source sert seulement à un coffre de configuration standard. Pour un coffre existant, utiliser le paquet."; exit 1
  fi
  if [ -n "$(cd "$racine" && GIT_OPTIONAL_LOCKS=0 git status --porcelain -- source)" ]; then
    echo "Refusé : source/ a des changements non enregistrés dans Git. Faire le commit d'abord."; exit 1
  fi
  base="$racine/source"
  version="$(cat "$ici/derniere_version.txt")"
  production=$(cd "$racine" && git log -1 --format=%H -- outils/derniere_version.txt)
  apres=$(cd "$racine" && git rev-list --count "$production..HEAD" -- source)
  [ "$apres" -gt 0 ] && version="$version-dev"
  origine="source/ ($apres commit(s) depuis la dernière production)"
else
  # Dossier production/ depuis le 2026-11-29 (racine du projet avant).
  paquet=$(ls -1 "$racine"/production/portulan_script-installation_*.zip "$racine"/portulan_script-installation_*.zip 2>/dev/null | sort -V | tail -1)
  if [ -z "$paquet" ]; then echo "Aucun paquet produit dans $racine/production. Lancer produire_tout.sh, ou utiliser --source."; exit 1; fi
  tmp="$(mktemp -d)"
  python3 - "$paquet" "$tmp" <<'PY'
import sys, zipfile, os
z = zipfile.ZipFile(sys.argv[1]); z.extractall(sys.argv[2])
std = os.path.join(sys.argv[2], "fichiers d'installation", "configuration standard.zip")
zipfile.ZipFile(std).extractall(os.path.join(sys.argv[2], "standard"))
PY
  if [ $complete -eq 1 ]; then base="$tmp/standard"; else base="$tmp/fichiers d'installation/configuration minimale"; fi
  version=$(sed -n 's/^version: *//p' "$base/Portulan/Machines/Version.md" | head -1)
  origine="$(basename "$paquet")"
fi

# Version : jamais une version plus ancienne, ni la même, par-dessus celle du coffre. « -dev » compte comme plus
# récent que la version sans suffixe. Exemple évité : le paquet 2026.11.9 remettrait l'ancien modèle « Billets
# quotidiens » dans un coffre déjà passé au « Journal quotidien ».
actuelle=$(sed -n 's/^version: *//p' "$coffre/Portulan/Machines/Version.md" "$coffre/Système/Portulan/Version.md" 2>/dev/null | head -1)
if [ -n "$actuelle" ] && [ "$actuelle" != "$version" ] && \
   python3 -c 'import sys
cle = lambda v: (tuple(int(x) for x in v.split("-")[0].split(".")), "-dev" in v)
sys.exit(0 if cle(sys.argv[1]) <= cle(sys.argv[2]) else 1)' "$version" "$actuelle"; then
  echo "Refusé : le coffre a la version $actuelle, plus récente que $version. Produire une nouvelle version, ou utiliser --source."; exit 1
fi
if [ "$actuelle" = "$version" ] && [ $depuis_source -eq 0 ]; then
  echo "Refusé : le coffre a déjà la version $version. Rien à mettre à jour depuis ce paquet."; exit 1
fi

# --- Inventaire des actions -----------------------------------------------------
# Une ligne par action, « type<TAB>chemin relatif », dans un fichier temporaire : l'aperçu (--essai) et l'écriture
# lisent la même liste.
[ -n "$tmp" ] || tmp="$(mktemp -d)"
actions="$tmp/actions.txt"
# Fichiers à l'usage de l'utilisateur, dans Portulan : jamais remplacés (installés seulement s'ils manquent, avec --ajouter).
a_l_utilisateur() {
  case "$1" in "Portulan/Réglages.md"|"Portulan/Machines/Version.md"|"Portulan/Tableaux/"*) return 0 ;; *) return 1 ;; esac
}
inventaire() {
: > "$actions"
while IFS= read -r f; do
  rel="Portulan/${f#"$base/Portulan/"}"
  case "$rel" in "Portulan/Réglages.md"|"Portulan/Machines/Version.md") continue ;; esac
  if a_l_utilisateur "$rel"; then
    if [ ! -f "$coffre/$rel" ]; then printf 'absent\t%s\n' "$rel" >> "$actions"
    elif ! cmp -s "$f" "$coffre/$rel"; then printf 'conservé\t%s\n' "$rel" >> "$actions"; fi
    continue
  fi
  if [ ! -f "$coffre/$rel" ]; then printf 'nouveau\t%s\n' "$rel" >> "$actions"
  elif ! cmp -s "$f" "$coffre/$rel"; then printf 'remplacé\t%s\n' "$rel" >> "$actions"; fi
done < <(find "$base/Portulan" -type f ! -name ".DS_Store" | sort)
style=".obsidian/snippets/github-primer.css"
if [ -f "$base/$style" ]; then
  if [ ! -f "$coffre/$style" ]; then printf 'nouveau\t%s\n' "$style" >> "$actions"
  elif ! cmp -s "$base/$style" "$coffre/$style"; then printf 'remplacé\t%s\n' "$style" >> "$actions"; fi
fi
# Raccourcis de Portulan absents du coffre : calculés une fois, pour l'aperçu et pour l'écriture.
raccourcis="$tmp/raccourcis.json"
python3 - "$base/.obsidian/hotkeys.json" "$coffre/.obsidian/hotkeys.json" "$raccourcis" "$coffre/.obsidian/plugins" <<'PY'
import json, os, sys
def lire(p):
    try: return json.load(open(p, encoding="utf-8"))
    except (OSError, ValueError): return {}
portulan, coffre = lire(sys.argv[1]), lire(sys.argv[2])
def cles(liste): return {(tuple(sorted(h.get("modifiers", []))), str(h.get("key", "")).upper()) for h in liste or []}
prises = set().union(*[cles(v) for v in coffre.values()]) if coffre else set()
ajouts, sautes = {}, []
for commande, touches in portulan.items():
    if commande in coffre: continue          # présent dans le coffre, même vide : choix de l'utilisateur
    module = commande.split(":")[0] if ":" in commande else ""
    if module and not os.path.isdir(os.path.join(sys.argv[4], module)): continue   # module absent du coffre (ex. Tasks)
    if cles(touches) & prises: sautes.append(commande); continue
    ajouts[commande] = touches
json.dump({"ajouts": ajouts, "sautes": sautes}, open(sys.argv[3], "w", encoding="utf-8"), ensure_ascii=False)
PY
for m in "$base"/.obsidian/plugins/*/; do
  [ -d "$m" ] || continue; m=$(basename "$m")
  [ -d "$coffre/.obsidian/plugins/$m" ] || printf 'module\t%s\n' "$m" >> "$actions"
done
# Anciens fichiers de Portulan, remplacés sous un autre nom : mis à la Corbeille, jamais supprimés.
for f in "Système/Modèles automatiques/Billets quotidiens.md" "Système/Portulan/Resynchroniser.md" \
         "Système/Portulan/Ajouter au suivi.md" "Système/Portulan/Réunion d'équipe.md" \
         "Portulan/Nouveautés.md"; do   # Nouveautés : redevenu Journal des modifications (2026-11-28)
  [ -f "$coffre/$f" ] && [ ! -f "$base/$f" ] && printf 'ancien\t%s\n' "$f" >> "$actions"
done
return 0   # le dernier test peut être faux : sans ce retour, « set -e » arrêterait le script
}
inventaire

# --- Aperçu ----------------------------------------------------------------------
echo "Coffre : $coffre ($([ $complete -eq 1 ] && echo "configuration standard" || echo "coffre existant"))"
echo "Source : $origine"
echo "Version inscrite : $version (actuelle : ${actuelle:-aucune})"
echo
while IFS="$(printf '\t')" read -r type rel; do
  case "$type" in
    nouveau)  echo "  nouveau      : $rel" ;;
    remplacé) echo "  remplacé     : $rel" ;;
    absent)   echo "  absent       : $rel$([ $ajouter -eq 1 ] && echo " → installé (--ajouter)" || echo " → non installé (--ajouter pour l'installer)")" ;;
    module)   echo "  module absent: $rel$([ $ajouter -eq 1 ] && echo " → installé et activé (--ajouter)" || echo " → non installé (--ajouter pour l'installer)")" ;;
    conservé) echo "  différent    : $rel → conservé (fichier à l'usage de l'utilisateur)" ;;
    ancien)   echo "  ancien       : $rel → mis à la Corbeille" ;;
  esac
done < "$actions"
python3 - "$raccourcis" <<'PY'
import json, sys
r = json.load(open(sys.argv[1], encoding="utf-8"))
def touche(h): return " ".join({"Mod": "⌘", "Alt": "⌥", "Shift": "⇧", "Ctrl": "⌃"}.get(m, m) for m in h.get("modifiers", [])) + " " + str(h.get("key", ""))
for c, t in r["ajouts"].items(): print(f"  raccourci    : {c} ({', '.join(touche(h) for h in t)}) → ajouté")
for c in r["sautes"]: print(f"  raccourci    : {c} → sauté (touche déjà utilisée dans le coffre)")
PY
echo "  Version.md, type texte de « version » et anciennes commandes de Templater : mis à jour."
echo "  Réglages.md : propriétés conservées, texte remplacé par celui de la version."
echo "  Module Git : branche masquée dans la barre d'état, entrées retirées du clic droit."
echo "  Composeur de notes désactivé."
echo
if [ $essai -eq 1 ]; then echo "--essai : rien n'a été modifié."; exit 0; fi

# --- Confirmation ------------------------------------------------------------------
# Le témoin d'ouverture d'un autre appareil n'est pas visible d'ici : la question remplace la vérification.
printf "Obsidian est-il fermé sur tout autre appareil qui synchronise ce coffre (ou n'y en a-t-il aucun) ? (o/N) "
read -r reponse
case "$reponse" in o|O|oui|Oui|OUI) ;; *) echo "Mise à jour annulée. Rien n'a été modifié."; exit 1 ;; esac

# --- Copie de sauvegarde, avant toute écriture ----------------------------------------
sauvegardes="$HOME/Documents/Sauvegardes Obsidian"
if [ ! -d "$sauvegardes" ]; then echo "Dossier des copies de sauvegarde introuvable : $sauvegardes. Rien n'a été modifié."; exit 1; fi
copie="$sauvegardes/Portulan_avant-mise-a-jour_${nom}_$(date +%Y-%m-%d_%Hh%M%S).zip"
# Nom libre exigé : deux mises à jour dans la même seconde écraseraient sinon la première copie.
debut="${copie%.zip}"; n=2; while [ -e "$copie" ]; do copie="${debut}_$n.zip"; n=$((n+1)); done
python3 - "$coffre" "$copie" "$actions" <<'PY'
import os, sys, zipfile
coffre, copie, actions = sys.argv[1:4]
fichiers = ["Portulan/Machines/Version.md", "Système/Portulan/Version.md", "Portulan/Réglages.md", ".obsidian/types.json", ".obsidian/plugins/templater-obsidian/data.json",
            ".obsidian/community-plugins.json", ".obsidian/hotkeys.json"]
for ligne in open(actions, encoding="utf-8"):
    type_, rel = ligne.rstrip("\n").split("\t", 1)
    if type_ in ("remplacé", "ancien"):
        fichiers.append(rel)
with zipfile.ZipFile(copie, "x", zipfile.ZIP_DEFLATED) as z:   # « x » : jamais d'écrasement
    n = 0
    for rel in fichiers:
        if os.path.isfile(os.path.join(coffre, rel)):
            z.write(os.path.join(coffre, rel), rel); n += 1
print(f"Copie de sauvegarde : {os.path.basename(copie)} ({n} fichiers)")
PY


# --- Écriture ------------------------------------------------------------------------
corbeille="$HOME/.Trash"
while IFS="$(printf '\t')" read -r type rel; do
  case "$type" in
    nouveau|remplacé) mkdir -p "$(dirname "$coffre/$rel")"; cp "$base/$rel" "$coffre/$rel" ;;
    absent) if [ $ajouter -eq 1 ]; then cp "$base/$rel" "$coffre/$rel"; fi ;;
    module) if [ $ajouter -eq 1 ]; then cp -R "$base/.obsidian/plugins/$rel" "$coffre/.obsidian/plugins/$rel"; fi ;;
    ancien) mv "$coffre/$rel" "$corbeille/$(basename "$rel" .md) $(date +%Y-%m-%d_%Hh%M%S).md" ;;
  esac
done < "$actions"
# Date de la version (2026-11-29) : celle du paquet; avec --source, le jour de la mise à jour.
date_version=$(sed -n 's/^date: *//p' "$base/Portulan/Machines/Version.md" 2>/dev/null | head -1)
[ -n "$date_version" ] || date_version=$(date +%Y-%m-%d)
printf -- "---\ntype: version\nversion: %s\ndate: %s\n---\nVersion de la configuration de Portulan. Ce fichier est remplacé à chaque mise à jour.\n" \
  "$version" "$date_version" > "$coffre/Portulan/Machines/Version.md"
# Réglages.md (2026-11-29) : les propriétés sont celles du coffre; le texte, sous les propriétés, vient de la version
# (le bouton Synchroniser y était encore, par exemple).
python3 - "$base/Portulan/Réglages.md" "$coffre/Portulan/Réglages.md" <<'PY'
import re, sys
source, cible = sys.argv[1], sys.argv[2]
entete = re.compile(r"\A---\n.*?\n---\n", re.S)
try:
    s, c = open(source, encoding="utf-8").read(), open(cible, encoding="utf-8").read()
except OSError:
    sys.exit(0)
ms, mc = entete.match(s), entete.match(c)
if ms and mc and c[mc.end():] != s[ms.end():]:
    open(cible, "w", encoding="utf-8").write(c[:mc.end()] + s[ms.end():])
    print("Réglages.md : texte mis à jour, propriétés conservées.")
PY
# Réglages d'Obsidian : seulement les deux corrections de la mise à jour Windows, et l'activation des modules ajoutés.
python3 - "$coffre" "$actions" "$ajouter" "$raccourcis" <<'PY'
import json, os, sys
coffre, actions, ajouter = sys.argv[1], sys.argv[2], sys.argv[3] == "1"
raccourcis = json.load(open(sys.argv[4], encoding="utf-8"))
o = os.path.join(coffre, ".obsidian")
def lire(chemin, defaut):
    try: return json.load(open(chemin, encoding="utf-8"))
    except (OSError, ValueError): return defaut
def ecrire(chemin, d):
    json.dump(d, open(chemin, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
# 1. « version » en texte (sinon Obsidian peut prendre 2026.11.9 pour une date).
t = lire(os.path.join(o, "types.json"), {"types": {}})
if t.setdefault("types", {}).get("version") != "text":
    t["types"]["version"] = "text"; ecrire(os.path.join(o, "types.json"), t)
# 2. Anciennes commandes de Portulan retirées de Templater (mêmes chemins que Windows, configuration standard).
retirees = {"Système/Portulan/Mettre à jour Portulan.md", "Système/Portulan/Resynchroniser.md", "Système/Portulan/Ajouter au suivi.md",
            "Système/Portulan/Réunion d'équipe.md", "Système/Portulan/Projet suivi.md", "Système/Modèles/Rencontre.md",
            "Système/Insérer/Entrée d'historique.md", "Système/Insérer/Dossier partagé.md"}
p = os.path.join(o, "plugins/templater-obsidian/data.json")
d = lire(p, None)
if d is not None:
    avant = d.get("enabled_templates_hotkeys", [])
    apres = [x for x in avant if x and (x if isinstance(x, str) else x.get("template")) not in retirees]
    if apres != avant:
        d["enabled_templates_hotkeys"] = apres; ecrire(p, d); print("Anciennes commandes de Portulan retirées de Templater.")
    # Dossier Portulan ignoré par Templater à la création des fichiers (2026-11-30) : un modèle déposé par Obsidian Sync
    # sur un deuxième appareil était exécuté sur place (« Trigger Templater on new file creation »).
    # Templater 2.27.0 attend des objets {"folder": ...} et écarte au chargement toute entrée sans « folder » :
    # une entrée en texte (posée par la première version de ce correctif) est remplacée.
    avant = d.get("ignore_folders_on_creation") or []
    ignores = [x for x in avant if isinstance(x, dict) and x.get("folder")]
    if not any(x["folder"] == "Portulan" for x in ignores):
        ignores.append({"folder": "Portulan"})
    if ignores != avant:
        d["ignore_folders_on_creation"] = ignores; ecrire(p, d); print("Templater : le dossier Portulan est ignoré à la création des fichiers.")
    # Dossier des modèles de Templater (2026-11-30) : « Portulan/Modèles », comme la configuration standard. Une autre
    # valeur sous « Portulan » (« Portulan », « Portulan/Commun ») proposait les scripts et les données comme modèles, et
    # Templater ignore toute nouvelle note dont le chemin contient ce texte. Une valeur hors de Portulan est gardée.
    dossier = (d.get("templates_folder") or "").strip("/")
    if (dossier == "Portulan" or dossier.startswith("Portulan/")) and dossier != "Portulan/Modèles" \
            and os.path.isdir(os.path.join(coffre, "Portulan", "Modèles")):
        d["templates_folder"] = "Portulan/Modèles"; ecrire(p, d); print("Templater : dossier des modèles réglé sur Portulan/Modèles.")
# 2 b. Branche Git (« main ») masquée dans la barre d'état (2026-11-29) : réglage showBranchStatusBar
#      du module Git. La configuration de Portulan le désactive déjà dans un nouveau coffre.
#      Depuis le 2026-11-29 (menus contextuels) : aussi showFileMenu (entrées Stage, Unstage et
#      Add to .gitignore du clic droit), et le module principal Composeur de notes (« Fusionner », « Extraire ») désactivé.
p = os.path.join(o, "plugins/obsidian-git/data.json")
g = lire(p, None)
if g is not None and g.get("showBranchStatusBar", True) is not False:
    g["showBranchStatusBar"] = False; ecrire(p, g); print("Module Git : branche masquée dans la barre d'état.")
if g is not None and g.get("showFileMenu", True) is not False:
    g["showFileMenu"] = False; ecrire(p, g); print("Module Git : entrées retirées du clic droit.")
p = os.path.join(o, "core-plugins.json")
c = lire(p, None)
if isinstance(c, dict) and c.get("note-composer", True) is not False:
    c["note-composer"] = False; ecrire(p, c); print("Composeur de notes désactivé : « Fusionner » et « Extraire » quittent les menus.")
# Recherche d'Obsidian remplacée par Omnisearch (2026-12-01), seulement si Omnisearch est dans le coffre.
if isinstance(c, dict) and os.path.isfile(os.path.join(o, "plugins/omnisearch/main.js")) and c.get("global-search", True) is not False:
    c["global-search"] = False; ecrire(p, c); print("Recherche d'Obsidian désactivée : Omnisearch la remplace (⇧ ⌘ O, ⇧ ⌘ F).")
# 3. Raccourcis de Portulan absents du coffre : ajoutés (2026-11-27). Rien n'est modifié ni retiré.
if raccourcis["ajouts"]:
    h = lire(os.path.join(o, "hotkeys.json"), {})
    h.update(raccourcis["ajouts"]); ecrire(os.path.join(o, "hotkeys.json"), h)
    print("Raccourcis ajoutés : " + ", ".join(raccourcis["ajouts"]))
# 4. Modules ajoutés par --ajouter : activés.
if ajouter:
    modules = [l.rstrip("\n").split("\t", 1)[1] for l in open(actions, encoding="utf-8") if l.startswith("module\t")]
    if modules:
        c = lire(os.path.join(o, "community-plugins.json"), [])
        c += [m for m in modules if m not in c]; ecrire(os.path.join(o, "community-plugins.json"), c)
PY
echo
echo "Mise à jour terminée : version $version. Ouvrir Obsidian sur ce coffre, sur un seul appareil d'abord."
