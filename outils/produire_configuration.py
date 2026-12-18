"""Produit la configuration de Portulan à partir du dossier source/ du projet.

Usage, dans le dossier outils :
    python3 -B produire_configuration.py "<dossier de sortie>" [version]
Exemple :
    python3 -B produire_configuration.py "../production/portulan_configuration-standard"
Toute la production, schémas et page Hélios compris : ./produire_tout.sh

Depuis le 2026-11-26, la source est source/, et aucun coffre n'est modifié. Seule la vérification des noms lit un
coffre : les fiches de personnes du coffre réel (2026-12-10, voir verifier_noms). source/ contient seulement
les réglages dont Portulan a besoin; le reste prend la valeur d'Obsidian.

Le dossier de sortie doit être absent ou vide. Le script :
 1. copie tout source/ (réglages .obsidian, modules, dossier Portulan : Lisez-moi, Réglages, Modèles, Tableaux, Machines), puis crée
    les dossiers vides;
 2. (majuscules de majuscules_configuration.py : étape retirée le 2026-11-29, elle n'avait plus d'effet sur source/);
 3. inscrit la version dans Portulan/Machines/Version.md, au format AAAA.M.CORRECTIF
    (calendrier, https://calver.org) : le correctif augmente de 1 à chaque production
    dans le même mois et revient à 0 au mois suivant, d'après derniere_version.txt;
    un 2e argument impose la version;
 4. le Lisez-moi (Portulan/Lisez-moi.md; Accueil.md du 2026-11-28 au 2026-12-02, LISEZ-MOI avant) vient de source/; seule la
    configuration minimale reçoit un Lisez-moi écrit ici (voir ecrire_accueil_minimal);
 5. vérifie la configuration (voir verifier) : fichiers JSON valides, chemins des réglages présents, aucune valeur
    propre à un poste dans Réglages.md, aucun fichier propre à un poste, modules annoncés et présents; aucun nom des
    contacts du coffre réel et aucun courriel, sauf celui de la personne-ressource (verifier_noms, verifier_courriels).
    Un problème arrête la production : il se corrige dans source/;
 6. crée l'archive « <dossier de sortie>.zip »;
 7. produit la configuration minimale, pour un coffre existant : « <dossier de sortie> » dont le suffixe -standard
    devient -minimale, et son archive (voir produire_allegee);
 8. crée « portulan_script-installation_<version>.zip », à côté du dossier de sortie (voir produire_paquet).

Depuis le 2026-11-29, la production va dans le dossier production/ du projet (produire_tout.sh), et le lanceur
« Portulan <version>.cmd » n'est plus produit : l'installateur Windows Portulan-<version>.exe le remplace."""
import datetime, json, os, re, shutil, sys, zipfile

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

DOSSIERS_VIDES = ["À classer", "0. Journal", "1. Projets", "2. Dossiers",
                  "3. Ressources", "3. Ressources/Idées", "4. Archives", "5. Contacts",
                  "5. Contacts/Personnes", "5. Contacts/Organisations"]   # majuscule initiale dans le coffre de référence aussi (2026-11-06)
# « 3. Ressources/Idées » (2026-11-29) : dossier du modèle automatique Idée.md, exigé par la vérification des chemins.
# « 5. Contacts/Personnes » et « 5. Contacts/Organisations » (2026-12-01) : fiches de personne et d'organisation; le
# modèle de dossier Organisation.md exige le second, comme les installateurs, qui créent les deux.
TABLEAU = "Portulan/Tableaux/Projets communs.base"   # tableau de suivi : « Projets suivis.base » jusqu'au 2026-11-25, puis
# « Projets RCS.base » à la racine, puis « Projets de l'équipe.base » jusqu'au 2026-11-28 (vocabulaire « commun »)

# Vérifications bloquantes (2026-11-26) : source/ ne doit contenir aucune valeur propre à un poste. Avant, l'outil
# remettait ces valeurs à zéro en silence; il s'arrête maintenant et nomme le problème, à corriger dans source/.
REGLAGES_DEFAUT = {
    "responsable": "Prénom Nom",
    "suivi_actif": "false", "things_actif": "false", "archivage_actif": "false",
    "suppression_active": "false", "suppression_onedrive": "false", "suppression_zotero": "false",
    "zotero_actif": "false", "menus_proprietes": "true", "contacts_actif": "false",   # menus : par défaut le 2026-11-28
    "dossier_onedrive": "", "adresse_onedrive": "", "dev": "false", "dossier_developer": "", "github_proprietaire": "",   # dev : mode développeur (2026-11-29)
    "teams_application": "true",   # liens Teams dans l'application (2026-12-07)
    "volet_defaut": "",   # volet choisi d'avance dans Créer un projet (2026-12-17)
}
INTERDITS = [  # (chemin relatif, motif)
    ("Portulan/Machines/.cle-privee.json", "clé privée d'un coffre"),
    ("Portulan/Commun", "copie Git du répertoire commun"),
    ("Système", "dossier de l'utilisateur (Portulan n'y dépose plus rien depuis le 2026-11-28)"),
    (".obsidian/workspace.json", "onglets ouverts d'un poste"),
    (".obsidian/workspace-mobile.json", "onglets ouverts d'un poste"),
]

# Aucun nom de personne (2026-11-30) : aucun nom ne doit paraître dans la configuration produite ni dans les scripts
# d'installation. Depuis le 2026-12-10 (choix A), les noms viennent du coffre réel, lu à chaque production : le prénom
# et le nom des fiches de « 5. Contacts/Personnes » (propriétés prenom et nom, chacune entière : « Thien Sa », et non
# « Sa », qui trouverait « Sa collection ») et chaque mot du responsable du coffre (Portulan/Réglages.md), plus ceux de
# maintenance/noms-exclus.txt s'il existe (hors de GitHub; obligatoire avant). Le coffre est seulement lu. Son chemin :
# variable d'environnement PORTULAN_COFFRE, sinon ~/Obsidian/Université de Montréal; introuvable, la production
# s'arrête. Exception : la ligne qui contient le courriel de la personne-ressource (toute adresse @umontreal.ca avant
# le 2026-12-10). « Pascal Script » est le langage d'Inno Setup, pas une personne.
NOMS_EXCLUS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "maintenance", "noms-exclus.txt")
COFFRE_REEL = os.path.expanduser(os.environ.get("PORTULAN_COFFRE", "~/Obsidian/Université de Montréal"))
COURRIEL_PERSONNE_RESSOURCE = "hugo.bernier@umontreal.ca"
CONTACT = re.compile(re.escape(COURRIEL_PERSONNE_RESSOURCE), re.I)
# Aucun courriel (2026-12-10) : au même endroit, seule l'adresse de la personne-ressource peut paraître, avec l'exemple
# générique du champ Courriel et les avis de droit d'auteur des licences tierces (LICENCES-TIERS.txt, que les licences
# obligent à garder). Une adresse se termine par un domaine de lettres : « octicons@19.43.0 » n'en est pas une.
COURRIEL = re.compile(r"[\w.%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}")
COURRIELS_PERMIS = {COURRIEL_PERSONNE_RESSOURCE, "prenom.nom@umontreal.ca"}
FICHIERS_DE_LICENCES = ("LICENCES-TIERS.txt",)
PAS_DES_NOMS = ["Pascal Script"]
EXTENSIONS_TEXTE = (".md", ".css", ".json", ".base", ".ps1", ".sh", ".iss", ".py", ".txt", ".js", ".cmd")

def proprietes(chemin):
    m = re.match(r"---\r?\n(.*?)\r?\n---", open(chemin, encoding="utf-8", errors="ignore").read(), re.S)
    return m.group(1) if m else ""

def valeur(entete, cle):
    m = re.search(r"^" + cle + r":[ \t]*(.*)$", entete, re.M)
    return m.group(1).strip().strip('"').strip("'").strip() if m else ""

def noms_a_exclure():
    """Noms du coffre réel et de maintenance/noms-exclus.txt; None si le coffre est introuvable."""
    personnes = os.path.join(COFFRE_REEL, "5. Contacts", "Personnes")
    if not os.path.isdir(personnes):
        return None
    noms = set()
    for f in os.listdir(personnes):
        if f.endswith(".md"):
            e = proprietes(os.path.join(personnes, f))
            noms |= {v for v in (valeur(e, "prenom"), valeur(e, "nom")) if len(v) > 1}
    reglages = os.path.join(COFFRE_REEL, "Portulan", "Réglages.md")
    if os.path.isfile(reglages):
        noms |= {m for m in valeur(proprietes(reglages), "responsable").split() if len(m) > 1}
    if os.path.isfile(NOMS_EXCLUS):
        noms |= {l.strip() for l in open(NOMS_EXCLUS, encoding="utf-8") if l.strip() and not l.startswith("#")}
    return noms

def verifier_noms(chemins):
    noms = noms_a_exclure()
    if noms is None:
        return [f"vérification des noms impossible : coffre réel introuvable ({COFFRE_REEL}); variable PORTULAN_COFFRE"]
    if not noms:
        return [f"vérification des noms impossible : aucun nom dans {COFFRE_REEL}/5. Contacts/Personnes"]
    print(f"Vérification des noms : {len(noms)} noms, d'après {COFFRE_REEL}.")
    motif = re.compile(r"(?<![\w-])(" + "|".join(map(re.escape, sorted(noms, key=len, reverse=True))) + r")(?![\w-])")
    problemes = []
    for base in chemins:
        if os.path.isfile(base):
            fichiers = [base]
        else:
            fichiers = [os.path.join(r, f) for r, ds, fs in os.walk(base) for f in fs if "plugins" not in r.split(os.sep)]
        for f in fichiers:
            if not f.endswith(EXTENSIONS_TEXTE):
                continue
            for i, ligne in enumerate(open(f, encoding="utf-8", errors="ignore"), 1):
                for x in PAS_DES_NOMS:
                    ligne = ligne.replace(x, "")
                m = motif.search(ligne)
                if m and not CONTACT.search(ligne):
                    problemes.append(f"nom de personne « {m.group(1)} » : {f}, ligne {i}")
    return problemes

def verifier_courriels(chemins):
    problemes = []
    for base in chemins:
        if os.path.isfile(base):
            fichiers = [base]
        else:
            fichiers = [os.path.join(r, f) for r, ds, fs in os.walk(base) for f in fs if "plugins" not in r.split(os.sep)]
        for f in fichiers:
            if not f.endswith(EXTENSIONS_TEXTE) or os.path.basename(f) in FICHIERS_DE_LICENCES:
                continue
            for i, ligne in enumerate(open(f, encoding="utf-8", errors="ignore"), 1):
                for m in COURRIEL.finditer(ligne):
                    if m.group(0).lower() not in COURRIELS_PERMIS:
                        problemes.append(f"courriel « {m.group(0)} » : {f}, ligne {i}")
    return problemes

def verifier_valeurs_du_poste(sortie):
    problemes = []
    # 1. Réglages.md : valeurs par défaut seulement (entête YAML, une clé par ligne).
    texte = open(os.path.join(sortie, "Portulan/Réglages.md"), encoding="utf-8").read()
    entete = texte.split("---")[1] if texte.startswith("---") else ""
    for cle, voulue in REGLAGES_DEFAUT.items():
        m = re.search(r"^" + cle + r":[ \t]*(.*)$", entete, flags=re.M)
        if m is None:
            problemes.append(f"Réglages.md : clé {cle} absente")
        elif m.group(1).strip() != voulue:
            attendu = f"« {voulue} »" if voulue else "une valeur vide"
            problemes.append(f"Réglages.md : {cle} vaut « {m.group(1).strip()} »; attendu : {attendu}")
    # 2. Fichiers et dossiers propres à un poste.
    for chemin, motif in INTERDITS:
        if os.path.exists(os.path.join(sortie, chemin)):
            problemes.append(f"fichier interdit : {chemin} ({motif})")
    # 3. Modules : chaque dossier de plugins est annoncé dans community-plugins.json, et l'inverse (liste d'autorisation).
    o = os.path.join(sortie, ".obsidian")
    annonces = set(json.load(open(os.path.join(o, "community-plugins.json"), encoding="utf-8")))
    dossier = os.path.join(o, "plugins")
    presents = {d for d in os.listdir(dossier) if os.path.isdir(os.path.join(dossier, d))} if os.path.isdir(dossier) else set()
    for m in sorted(presents - annonces):
        problemes.append(f"module absent de community-plugins.json : {m}")
    for m in sorted(annonces - presents):
        problemes.append(f"module annoncé mais absent de .obsidian/plugins : {m}")
    return problemes

def verifier(sortie):
    problemes = verifier_valeurs_du_poste(sortie)
    for r, ds, fs in os.walk(os.path.join(sortie, ".obsidian")):
        for f in fs:
            if f.endswith(".json") and ("/plugins/" not in r + "/" or f == "data.json"):
                try:
                    json.load(open(os.path.join(r, f), encoding="utf-8"))
                except ValueError as e:
                    problemes.append(f"JSON invalide : {os.path.relpath(os.path.join(r, f), sortie)} ({e})")
    o = os.path.join(sortie, ".obsidian")
    t = json.load(open(os.path.join(o, "plugins/templater-obsidian/data.json"), encoding="utf-8"))
    chemins = [t.get("templates_folder")]
    for x in t.get("folder_templates", []) + t.get("startup_templates", []) + t.get("enabled_templates_hotkeys", []):
        if isinstance(x, dict):
            chemins += [x.get("folder"), x.get("template")]
        else:
            chemins.append(x)
    n = json.load(open(os.path.join(o, "daily-notes.json"), encoding="utf-8"))
    chemins += [n.get("folder"), n.get("template")]
    if os.path.exists(os.path.join(o, "plugins/homepage/data.json")):
        h = json.load(open(os.path.join(o, "plugins/homepage/data.json"), encoding="utf-8"))
        chemins += [v.get("value") for v in h.get("homepages", {}).values()]
    for c in chemins:
        if c and not (os.path.exists(os.path.join(sortie, c)) or os.path.exists(os.path.join(sortie, c + ".md"))):
            problemes.append(f"chemin introuvable dans les réglages : {c}")
    for r, ds, fs in os.walk(sortie):
        for f in fs:
            if f.endswith(".md") and re.search(r"(?<![\w/.-])(système/|1\. projets|5\. contacts|0\. journal|6\. partagé)",
                                               open(os.path.join(r, f), encoding="utf-8").read()):
                problemes.append(f"chemin en minuscules restant : {os.path.relpath(os.path.join(r, f), sortie)}")
    return problemes

def archiver(sortie):
    archive = sortie.rstrip("/") + ".zip"
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as z:
        for r, ds, fs in os.walk(sortie):
            for d in ds:
                p = os.path.join(r, d)
                if not os.listdir(p):
                    z.write(p, os.path.relpath(p, sortie) + "/")
            for f in fs:
                if f != ".DS_Store":
                    z.write(os.path.join(r, f), os.path.relpath(os.path.join(r, f), sortie))
    return archive

COMMANDES = ()   # commandes de Portulan inscrites par le script de suivi, sous leur nom (2026-11-05)
inserer = lambda c: {"template": c, "insert_enabled": True, "create_enabled": False}

# Aucun raccourci de modèle (2026-11-05) : le menu + du ruban lance « Projet suivi » (2026-11-11).
HOTKEYS_ALLEGEE = [inserer(c) for c in COMMANDES]

def reduire_modele(chemin):
    """Modèle « Projet suivi » de la configuration minimale : seulement les propriétés du suivi,
    et un corps vide. Les propriétés de la configuration standard (dossier, objectif, participants,
    dossiers_en_ligne, code, taches, creation) et les sections du corps supposent des dossiers et des modules
    complémentaires absents d'un coffre existant. Le demandeur reste depuis le 2026-12-01 : il est obligatoire
    pour entrer au suivi, comme l'échéance."""
    s = open(chemin, encoding="utf-8").read()
    for ligne in ("                ligneDossier,\n", '                "objectif:",\n', '                "participants:",\n'):
        if s.count(ligne) != 1:
            sys.exit(f"Modèle minimal : ligne introuvable dans {chemin} : {ligne.strip()}")
        s = s.replace(ligne, "")
    fin = '                "dossiers_en_ligne:",\n                "code:",\n                "taches:",\n                \'creation: "\' + aujourdhui + \'"\'].join("\\n");'
    if s.count(fin) != 1:
        sys.exit(f"Modèle minimal : fin de l'entête introuvable dans {chemin}")
    s = s.replace(fin, '                ].join("\\n");')
    marque = "---\n<% entete %>\n---\n"
    if s.count(marque) != 1:
        sys.exit(f"Modèle minimal : entête introuvable dans {chemin}")
    s = s[:s.index(marque) + len(marque)]
    open(chemin, "w", encoding="utf-8").write(s)

def produire_allegee(complete, sortie):
    """Configuration minimale, pour un coffre existant : seulement ce qu'il faut au suivi.
    L'installateur, en mode « coffre existant », fusionne les réglages de Templater et de Git
    avec ceux du coffre au lieu de les remplacer."""
    os.makedirs(os.path.join(sortie, "Portulan/Machines"), exist_ok=True)
    os.makedirs(os.path.join(sortie, "Portulan/Tableaux"), exist_ok=True)
    for rel in ("Portulan/Réglages.md", "Portulan/Journal des modifications.md", "Portulan/Machines/Script.md",
                "Portulan/Machines/Version.md", "Portulan/Machines/portulan-banniere.svg",
                "Portulan/Machines/portulan-logo-clair.svg", "Portulan/Machines/portulan-logo-sombre.svg", TABLEAU):   # logos de la Passerelle (2026-12-01)
        shutil.copy2(os.path.join(complete, rel), os.path.join(sortie, rel))
    ecrire_accueil_minimal(sortie)
    # Le modèle Projet, rangé avec le script de suivi : dans un coffre existant, il se lance par la
    # commande « Templater: Create Portulan/Machines/Projet suivi » plutôt que par un dossier.
    shutil.copy2(os.path.join(complete, "Portulan/Machines/Modèles automatiques/Projet.md"),
                 os.path.join(sortie, "Portulan/Machines/Projet suivi.md"))
    reduire_modele(os.path.join(sortie, "Portulan/Machines/Projet suivi.md"))
    for module in ("templater-obsidian", "obsidian-git"):
        src = os.path.join(complete, ".obsidian/plugins", module)
        dst = os.path.join(sortie, "modules", module)
        os.makedirs(dst, exist_ok=True)
        for f in os.listdir(src):
            if f != "data.json":
                shutil.copy2(os.path.join(src, f), dst)
    # Réglages à utiliser seulement si le module est absent du coffre.
    t = json.load(open(os.path.join(complete, ".obsidian/plugins/templater-obsidian/data.json"), encoding="utf-8"))
    t.update({"templates_folder": "", "folder_templates": [], "file_templates": [],
              "ignore_folders_on_creation": [],
              "startup_templates": ["Portulan/Machines/Script.md"],
              "enabled_templates_hotkeys": HOTKEYS_ALLEGEE})
    json.dump(t, open(os.path.join(sortie, "modules/templater-obsidian/data.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=2)
    shutil.copy2(os.path.join(complete, ".obsidian/plugins/obsidian-git/data.json"),
                 os.path.join(sortie, "modules/obsidian-git/data.json"))
    print("Configuration minimale produite :", sortie)
    print("Archive :", archiver(sortie))

def produire_paquet(sortie, allegee, version):
    """« portulan_script-installation_<version>.zip » : les fichiers d'installation, lus par la mise à jour sur Mac
    (installer_portulan.sh). Depuis le 2026-11-29, sans le lanceur « installer Portulan.cmd » (archivé) :
        fichiers d'installation/  installation.ps1, configuration standard.zip, configuration minimale/"""
    ici = os.path.dirname(os.path.abspath(__file__))
    paquet = os.path.join(os.path.dirname(sortie.rstrip("/")), f"portulan_script-installation_{version}.zip")
    fichiers = "fichiers d'installation"
    with zipfile.ZipFile(paquet, "w", zipfile.ZIP_DEFLATED) as z:
        z.write(os.path.join(ici, "installation.ps1"), f"{fichiers}/installation.ps1")
        z.write(sortie.rstrip("/") + ".zip", f"{fichiers}/configuration standard.zip")
        for r, ds, fs in os.walk(allegee):
            for f in fs:
                if f != ".DS_Store":
                    p = os.path.join(r, f)
                    z.write(p, f"{fichiers}/configuration minimale/" + os.path.relpath(p, allegee))
    print("Paquet d'installation :", paquet)

# Documentation dans Hélios : une seule page, « Portulan pour Obsidian » (2026-11-05). Un seul lien, comme l'Accueil de
# source/ (2026-11-28) : les ancres de sections changent avec le plan de la documentation.
HELIOS = "https://helios.bib.umontreal.ca/books/8-experience-numerique-en-recherche/page/portulan-pour-obsidian"

def ecrire_accueil_minimal(sortie):
    """Portulan/Lisez-moi.md de la configuration minimale (coffre existant) : le Lisez-moi de source/ suppose les dossiers,
    les modèles et les tableaux de la configuration standard. Même ordre et mêmes formulations (2026-11-29 : exergue
    sous la bannière, ton neutre, sous-titres Confidentialité et Synchronisation)."""
    n = "\u00a0"   # espace insécable avant le deux-points (Guide de rédaction)
    texte = ("![[portulan-banniere.svg]]\n\n"
             "> Le portulan est une carte marine qui servait à repérer les ports et à orienter sa route. Portulan, c'est "
             "tenir le tracé des itinéraires de nos entreprises respectives afin de naviguer de conserve.\n\n"
             f"Portulan est une configuration d'Obsidian{n}: suivi et partage des projets, création guidée des notes et "
             "automatisation des flux de travail.\n\n"
             "*Portulan est un projet développé à l'interne par l'équipe Recherche et communication savante (Direction de la "
             "recherche et des initiatives numériques) des Bibliothèques de l'Université de Montréal.*\n\n"
             "Les notes, les dossiers et les réglages du coffre sont conservés. Tout ce qui vient de Portulan est dans le "
             "dossier `Portulan`.\n"
             "## Créer une note\n"
             f"- **Ruban de gauche**{n}: icône **Créer**, puis projet, réunion interne ou duo.\n"
             f"- **Clic droit sur une note de projet existante**{n}: **Ajouter au suivi**.\n"
             "## Tableau de suivi\n"
             "L'icône **Consulter** du ruban ouvre [[Projets communs.base|Projets communs]], le tableau de suivi des projets de "
             "tous les utilisateurs.\n"
             "## Fonctionnement\n"
             "Les notes restent dans le coffre de leur auteur. Le tableau de suivi reçoit seulement les propriétés de suivi "
             "des notes de projet. Un projet clos reste dans le tableau de suivi.\n\n"
             f"Trois types de notes partagent aussi leur contenu{n}:\n"
             "- la note de projet qui est partagée;\n"
             "- la note de duo;\n"
             "- la note de réunion interne.\n\n"
             "Chaque personne rédige son contenu. La note combine le contenu de chacun au sein de blocs, avec un libellé "
             "identifiant leurs auteurs.\n\n"
             "Un indicateur (un point), dans l'explorateur de fichiers, signale que des changements ont été apportés à la "
             "note.\n\n"
             "Le dossier `Commun` est géré automatiquement par Portulan et ne doit pas être modifié manuellement.\n"
             "### Confidentialité\n"
             "Le contenu des notes de projet partagées et des notes de duo est chiffré, afin de n'être lisible que par leurs "
             "destinataires.\n"
             "### Synchronisation\n"
             # Même texte que Réglages et le Lisez-moi de source/, avec l'icône du ruban (2026-12-06).
             "Git synchronise le dossier `Commun` toutes les dix minutes. Pour synchroniser tout de suite, sélectionnez "
             '<span class="portulan-icone-synchroniser"></span> **Synchroniser**, en bas du ruban, ou appuyez sur '
             "<kbd>⌥ ⌘ S</kbd> (<kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>S</kbd> sous Windows).\n"
             "## Réglages et aide\n"
             f"- [[Réglages]]{n}: les fonctionnalités activées.\n"
             f"- [[Journal des modifications]]{n}: les changements de chaque version.\n"
             f"- [Documentation]({HELIOS}){n}: le mode d'emploi complet, dans Hélios.\n")
    with open(os.path.join(sortie, "Portulan/Lisez-moi.md"), "w", encoding="utf-8") as h:
        h.write(texte)

def ecrire_version(sortie, version):
    """Portulan/Machines/Version.md : la version de la configuration, lue par le script
    d'installation pour une mise à jour. Remplacé à chaque mise à jour, contrairement à la
    note de réglages. La version identifie aussi l'archive remise aux utilisateurs."""
    with open(os.path.join(sortie, "Portulan/Machines/Version.md"), "w", encoding="utf-8") as h:
        # date : jour de la production (2026-11-29), affichée avec la version dans la barre d'état.
        h.write(f"---\ntype: version\nversion: {version}\ndate: {datetime.date.today().isoformat()}\n---\n"
                "Version de la configuration de Portulan. "
                "Ce fichier est remplacé à chaque mise à jour.\n")
    print("Version :", version)

# Journal des modifications (nommé « Nouveautés » le 2026-11-28, puis rétabli) : ouvert après chaque mise à jour.
# Depuis le 2026-12-06, les changements à venir sont dans prochaine-version.md, à la racine du projet, et non plus sous
# « ## Prochaine version » du journal : le journal ne contient que des versions publiées. À la production, la section
# « ## Changements » de ce fichier devient l'encadré déplié « > [!version]+ <version> (<date>) » du journal, dans le
# paquet et dans source/; l'encadré de la version précédente se replie, et le fichier est remis à zéro.
# Sans changement inscrit, la production s'arrête (les versions 2026.11.10 et 2026.11.11 étaient parties sans).
JOURNAL = "Portulan/Journal des modifications.md"
PROCHAINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "prochaine-version.md")
ENTETE_PROCHAINE = """# Prochaine version ({version})
Les changements de la prochaine version de Portulan, inscrits au fur et à mesure, regroupés par thème : une puce par thème, une phrase ou deux, pour les utilisateurs. Le numéro est celui que la production donnera ce mois-ci. À la production, `outils/produire_configuration.py` verse ces changements dans le journal des modifications de Portulan, sous le numéro et la date de la version, puis remet ce fichier à zéro.

## Changements
"""

def changements():
    """Les changements de prochaine-version.md : le texte sous « ## Changements », s'il contient au moins une puce."""
    try:
        texte = open(PROCHAINE, encoding="utf-8").read()
    except OSError:
        return ""
    m = re.search(r"^## Changements[ \t]*\n", texte, re.M)
    corps = texte[m.end():].strip("\n") if m else ""
    return corps if re.search(r"^- \S", corps, re.M) else ""

def verifier_journal(racine, version):
    """Arrête la production si le journal est absent, ou si prochaine-version.md n'a aucun changement et que le journal
    n'a pas déjà la version (relance de la même version)."""
    chemin = os.path.join(racine, JOURNAL)
    if not os.path.isfile(chemin):
        sys.exit(f"{JOURNAL} est absent de source/.")
    texte = open(chemin, encoding="utf-8").read()
    if not (changements() or re.search(r"^> \[!version\][+-]? " + re.escape(version) + r"( \(\d{4}-\d{2}-\d{2}\))?[ \t]*$", texte, re.M)):
        sys.exit("Aucun changement dans prochaine-version.md, sous « ## Changements ». Y inscrire ceux de cette version, puis relancer.")

def dater_journal(racine, version):
    """Verse les changements de prochaine-version.md dans le journal : encadré « > [!version]+ <version> (<date>) »,
    déplié, avant les encadrés des versions précédentes, qui se replient (« - »). Sans effet si la version y est déjà.
    La date suit le numéro depuis le 2026-11-29 : AAAA.M.CORRECTIF ressemble à une date sans en être une."""
    chemin = os.path.join(racine, JOURNAL)
    texte = open(chemin, encoding="utf-8").read()
    corps = changements()
    if not corps or re.search(r"^> \[!version\][+-]? " + re.escape(version) + r"[ (]", texte, re.M):
        return
    bloc = "\n".join(["> [!version]+ " + version + " (" + datetime.date.today().isoformat() + ")"]
                     + [("> " + l) if l.strip() else ">" for l in corps.split("\n")]) + "\n\n"
    m = re.search(r"^> \[!version\]", texte, re.M)
    debut = m.start() if m else len(texte.rstrip("\n")) + 1
    nouveau = texte[:debut] + bloc + re.sub(r"^> \[!version\]\+ ", "> [!version]- ", texte[debut:], flags=re.M)
    with open(chemin, "w", encoding="utf-8") as h:
        h.write(nouveau)
    print(f"{JOURNAL} : changements de prochaine-version.md versés sous « {version} » ({racine}).")

def remettre_prochaine():
    """prochaine-version.md remis à zéro, au numéro suivant (après l'écriture de derniere_version.txt)."""
    with open(PROCHAINE, "w", encoding="utf-8") as h:
        h.write(ENTETE_PROCHAINE.replace("{version}", prochaine_version()))
    print("prochaine-version.md : remis à zéro, pour", prochaine_version())

FICHIER_VERSION = os.path.join(os.path.dirname(os.path.abspath(__file__)), "derniere_version.txt")

def prochaine_version():
    """AAAA.M.CORRECTIF, sans zéro de tête : un numéro de version sémantique valide,
    qui s'ordonne sans ambiguïté."""
    auj = datetime.date.today()
    mois = f"{auj.year}.{auj.month}"
    try:
        derniere = open(FICHIER_VERSION, encoding="utf-8").read().strip()
    except OSError:
        derniere = ""
    m = re.fullmatch(r"(\d{4}\.\d{1,2})\.(\d+)", derniere)
    return f"{mois}.{int(m.group(2)) + 1}" if m and m.group(1) == mois else f"{mois}.0"

# Source de Portulan (2026-11-26) : le dossier source/ du projet, et non plus le coffre de référence.
SOURCE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source")

def main(sortie, version=None):
    version = version or prochaine_version()
    source, sortie = os.path.abspath(SOURCE), os.path.abspath(os.path.expanduser(sortie))
    if not os.path.isdir(source):
        sys.exit("Source introuvable : " + source)
    if os.path.exists(sortie) and os.listdir(sortie):
        sys.exit(f"Le dossier de sortie n'est pas vide : {sortie}")
    verifier_journal(source, version)
    # Tout source/ est copié tel quel : réglages, modules, dossier Portulan. Les dossiers vides de source/ (anciens
    # emplacements, comme Système avant le 2026-11-28) ne sont pas copiés.
    shutil.copytree(source, sortie, dirs_exist_ok=True, ignore=shutil.ignore_patterns(".DS_Store"))
    dater_journal(sortie, version)
    for r, ds, fs in sorted(os.walk(sortie), key=lambda x: -len(x[0])):
        if r != sortie and not os.listdir(r):
            os.rmdir(r)
    for d in DOSSIERS_VIDES:
        os.makedirs(os.path.join(sortie, d), exist_ok=True)
    ecrire_version(sortie, version)
    problemes = verifier(sortie)
    outils = os.path.dirname(os.path.abspath(__file__))
    controles = [sortie] + [os.path.join(outils, f) for f in ("installation.ps1", "installer_portulan.sh", "inno/portulan.iss")]
    problemes += verifier_noms(controles)
    problemes += verifier_courriels(controles)   # 2026-12-10
    for p in problemes:
        print("PROBLÈME :", p)
    if problemes:
        sys.exit("Configuration produite avec des problèmes; archive non créée.")
    print("Configuration produite :", sortie)
    print("Archive :", archiver(sortie))
    base = sortie.rstrip("/")
    allegee = (base[:-len("-standard")] + "-minimale") if base.endswith("-standard") else base + "-minimale"
    if os.path.exists(allegee) and os.listdir(allegee):
        sys.exit(f"Configuration minimale non produite : le dossier n'est pas vide ({allegee})")
    produire_allegee(sortie, allegee)
    produire_paquet(sortie, allegee, version)
    with open(FICHIER_VERSION, "w", encoding="utf-8") as h:
        h.write(version + "\n")
    dater_journal(source, version)
    remettre_prochaine()

if __name__ == "__main__":
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    main(*sys.argv[1:])
