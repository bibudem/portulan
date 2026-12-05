---
type: réglages
responsable: Prénom Nom
suivi_actif: false
taches_actives: true
contacts_actif: false
idees_actif: false
menus_proprietes: true
journal_quotidien_au_demarrage: false
dev: false
dossier_developer:
github_proprietaire:
roles:
  - Améliorer
  - Analyser
  - Collaborer
  - Concevoir
  - Déployer
  - Développer
  - Explorer
  - Piloter
  - Rédiger
  - Soutenir
  - Veiller
types_idees:
dossier_onedrive:
adresse_onedrive:
things_actif: false
zotero_actif: false
archivage_actif: false
suppression_active: false
suppression_onedrive: false
suppression_zotero: false
portulan_visible: false
creation: 2026-10-13
---
## Propriétés
Les propriétés contiennent le nom du propriétaire du coffre et les réglages de Portulan. L'installateur les remplit : voir [Installateur](https://helios.bib.umontreal.ca/books/8-experience-numerique-en-recherche/page/portulan-pour-obsidian#bkmrk-installation-installateur).

Les réglages sont en cinq groupes, dans cet ordre dans les propriétés. Les réglages qui dépendent d'une case sont en retrait sous elle et ne paraissent que si elle est cochée. Une propriété que Portulan ne connaît pas est masquée.
### Identité
| Nom | Effet |
| --- | --- |
| Responsable (`responsable`) | Prénom et nom du propriétaire du coffre. Il est proposé en premier comme responsable à la création d'une note de projet, et il nomme le dossier du répertoire GitHub qui reçoit les fichiers de métadonnées de ses notes de projet |
### Fonctionnalités
| Nom | Effet |
| --- | --- |
| Suivi des projets (`suivi_actif`) | Case cochée : les métadonnées des notes de projet sont envoyées au répertoire GitHub. Case décochée : le script de suivi ne crée ni ne met à jour aucun fichier de métadonnées |
| Gestionnaire de tâches (`taches_actives`) | Case cochée ou absente : les nouvelles notes de projet ont un titre « Tâches » et les nouvelles notes du jour leurs listes de tâches (une fiche de contact n'en a jamais, 2026-11-27). Case décochée : aucune section de tâches, pour gérer ses tâches dans une autre application |
| Gestionnaire de contacts (`contacts_actif`) | Case cochée : les champs de personnes des fenêtres (participants, bibliothécaire disciplinaire, formateur, responsable) proposent les contacts à la saisie et acceptent un nom absent. Un nom est inscrit en lien, et un nom absent reçoit sa fiche dans « 5. Contacts », avec un courriel proposé à vérifier et un point jusqu'à son ouverture. Un nom sélectionné dans une note devient un contact par le clic droit. Le menu **Créer** offre **Contact** (personne, organisation). Case décochée ou absente : aucune fiche de contact; le dossier « 5. Contacts » est masqué dans l'explorateur, **Contact** n'est pas offert, et un champ de personnes prend un seul nom, en lien seulement s'il a une fiche |
| Organisateur d'idées (`idees_actif`) | Case cochée : l'icône **Idées** paraît dans le ruban, avec un menu : **Créer** une idée ou la **Liste** des idées. **Créer une idée** paraît aussi au clic droit sur un texte sélectionné et dans la palette (<kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>I</kbd>). L'idée devient une note de `3. Ressources/Idées` et paraît dans la liste et dans le tableau des idées. Une note d'idée affiche le bouton **Transformer en projet**, sous ses propriétés : le projet est créé, et l'idée passe à l'état Retenue, avec le lien vers le projet. Case décochée ou absente : aucune de ces entrées |
| Menus des propriétés (`menus_proprietes`) | Case cochée : un clic sur la valeur d'État, de Priorité, de Volet, de Secteur ou de Collaborateurs internes (note de projet), de Participants (duo, réunion interne), ou d'État, de Type ou de Projet/Dossier (idée), ouvre la liste des choix permis. Case décochée ou absente : la saisie d'Obsidian; la commande « Modifier une propriété » reste disponible |
| Note du jour au démarrage (`journal_quotidien_au_demarrage`) | Case cochée ou absente : la note du jour s'ouvre au démarrage d'Obsidian, et elle est créée au besoin. Case décochée : aucune note du jour n'est ouverte ni créée au démarrage |
| Développement (`dev`) | Sur Mac seulement; décochée par défaut, les installateurs ne l'offrent pas. Cocher la case ouvre la fenêtre « Configurer le développement », qui demande le dossier de développement et, au besoin, le compte GitHub; **Annuler** décoche la case. Case cochée : la fenêtre « Créer un projet », l'archivage, la réactivation et la suppression d'un projet traitent aussi son dossier de code et son répertoire GitHub, selon les deux réglages suivants, qui paraissent sous la case. Case décochée ou absente : aucune de ces fonctions |
| Dossier de développement (`dossier_developer`) | Chemin du dossier des projets de code sur le Mac. `~` désigne le dossier personnel. Rempli : la fenêtre « Créer un projet » offre la case de création du dossier de code. À l'archivage d'un projet, le dossier du projet va dans le sous-dossier `_archives`, si Git n'a aucun fichier non validé ni aucun commit non envoyé. Vide ou absent : aucun dossier n'est créé ni déplacé |
| Compte GitHub (`github_proprietaire`) | Compte ou organisation GitHub qui reçoit les nouveaux répertoires. Rempli : la case de création du dossier de code crée aussi un répertoire GitHub privé, et remplit la propriété `code` de la note. Vide ou absent : seul le dossier local est créé |
### Listes personnalisables
| Nom | Effet |
| --- | --- |
| Rôles de projet (`roles`) | Rôles proposés par le menu de la propriété `role` des notes de projet, dans l'ordre de la liste. Vide ou absente : aucun menu pour `role` |
| Types d'idées (`types_idees`) | Types proposés par le champ **Type** de la fenêtre « Créer une idée » et par le menu de la propriété `categorie` des notes d'idée. Un type inscrit dans la fenêtre, ou par **Nouveau type…** du menu, s'ajoute à la liste, en ordre alphabétique. Vide ou absente : aucun type proposé; un type peut quand même être inscrit |
### Intégrations
| Nom | Effet |
| --- | --- |
| OneDrive (`onedrive_actif`) | Cocher la case ouvre la fenêtre « Configurer OneDrive », qui demande le dossier OneDrive de cet ordinateur (proposé s'il est trouvé) et l'adresse web des Documents; **Annuler** décoche la case. Case cochée : les deux réglages suivants paraissent sous la case et prennent effet. Case décochée : aucun dossier OneDrive n'est créé, déplacé ni supprimé. Absente : ajoutée au démarrage, cochée si le dossier OneDrive est rempli |
| Dossier OneDrive sur cet ordinateur (`dossier_onedrive`) | Chemin du dossier OneDrive sur le poste, rempli par l'installateur sous Windows ou par la fenêtre « Configurer OneDrive ». Sur Mac, `~` désigne le dossier personnel. Rempli : la création d'un projet ou d'un dossier crée le dossier OneDrive du même nom, dans le bloc PARA correspondant. Vide ou absent : aucun dossier n'est créé |
| Adresse web des Documents OneDrive (`adresse_onedrive`) | Début de l'adresse web de OneDrive, jusqu'à `Documents`. Rempli : la propriété `dossiers_en_ligne` de la nouvelle note reçoit l'adresse du dossier créé. Le lien s'ouvre une fois le dossier envoyé par OneDrive, quelques secondes à quelques minutes après la création. Vide ou absent : `dossiers_en_ligne` reste vide |
| Things (`things_actif`) | Case cochée : la création d'un projet crée le projet Things du même nom, dans le domaine de son dossier, et remplit la propriété `taches` de la note; dans **Avancement**, l'échéance devient la date limite du projet Things, et chaque jalon une tâche datée. Case décochée ou absente : rien n'est créé dans Things |
| Zotero (`zotero_actif`) | Case cochée : la fenêtre « Créer un projet » offre la case de création de la collection Zotero, sous la collection « 1. Projets », et la propriété `zotero` de la note reçoit le lien de la collection. À l'archivage d'un projet, sa collection va sous la collection « 4. Archives ». Zotero 10 ou plus récent est requis. Sur macOS, Portulan ouvre Zotero s'il est fermé, et Zotero reste ouvert ensuite. Sous Windows, Zotero doit être ouvert. À la première écriture, Zotero demande une autorisation : sélectionnez **Toujours autoriser**. Case décochée ou absente : rien n'est créé ni déplacé dans Zotero |
### Clôture des projets
| Nom | Effet |
| --- | --- |
| Archivage (`archivage_actif`) | Case cochée : quand l'état d'une note de projet devient Terminé ou Annulé, une fenêtre propose l'archivage. Archiver : la note et son dossier OneDrive vont dans « 4. Archives », l'Avancement reçoit un jalon atteint, et le projet Things est marqué terminé ou annulé. Case décochée ou absente : rien n'est proposé. Un projet terminé ou annulé encore dans « 1. Projets » garde le bouton **Archiver le projet**, sous ses propriétés. Un projet de « 4. Archives » affiche le bouton **Réactiver le projet** : la note et ses espaces reviennent dans « 1. Projets », avec l'état choisi. |
| Suppression des espaces (`suppression_active`) | Case cochée : quand une note de projet de « 1. Projets » ou de « 4. Archives » est supprimée, une fenêtre propose de supprimer aussi ses espaces du Mac : projet Things et, en mode développeur, dossier de code et répertoire GitHub (le dossier OneDrive et la collection Zotero ont leurs propres cases, depuis le 2026-11-28). Aucune case n'est cochée au départ. Les dossiers vont à la corbeille du Mac, et le projet Things à la corbeille de Things. GitHub conserve un répertoire supprimé pendant 90 jours. Seul un répertoire du compte `github_proprietaire` est offert. La suppression d'un répertoire GitHub demande une autorisation, donnée une fois par poste dans le Terminal : `gh auth refresh -s delete_repo`. Rien n'est supprimé dans Teams. Case décochée ou absente : ces espaces ne sont pas offerts |
| Suppression OneDrive (`suppression_onedrive`) | Case cochée : la fenêtre de suppression d'une note de projet offre aussi son dossier OneDrive, qui va à la corbeille. Case décochée : il n'est pas offert. Absente : la valeur de `suppression_active` |
| Suppression Zotero (`suppression_zotero`) | Case cochée : la fenêtre de suppression d'une note de projet offre aussi sa collection Zotero (Zotero ouvert). Case décochée : elle n'est pas offerte. Absente : la valeur de `suppression_active` |
### Masqué dans la note
| Nom | Effet |
| --- | --- |
| Dossier Portulan visible (`portulan_visible`) | Masqué dans les propriétés de cette note : **Afficher Portulan** et **Masquer Portulan**, dans le menu de la version de la barre d'état, cochent ou décochent cette case. Case cochée : le dossier `Portulan` paraît dans l'explorateur de fichiers. Case décochée ou absente : il est masqué; ses notes s'ouvrent par le menu de la version et par les icônes **Consulter** et **Idées** du ruban et par l'icône **Journal**, en haut de l'explorateur |
## Réglages communs
Certains réglages sont communs à tous les utilisateurs : les volets, les secteurs, les états et les priorités des projets, l'équipe interne, dans l'ordre de la prise de notes, la gestionnaire des duos, les personnes hors rotation et les organisations associées aux adresses courriel. Ils sont dans la note [[Réglages communs]], dans le dossier `Commun`. Seule la personne-ressource les modifie, pour qu'ils restent les mêmes chez tous les utilisateurs.
## Synchronisation
Git exécute une synchronisation toutes les dix minutes. Pour lancer une synchronisation immédiate, sélectionnez l'icône **Synchroniser** du ruban de gauche, ou utilisez le raccourci <kbd>⌥ ⌘ S</kbd> (<kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>S</kbd> sous Windows). Portulan met alors à jour les fichiers de métadonnées de toutes les notes de projet, les envoie et récupère ceux des autres utilisateurs. Le résultat s'affiche dans une notification.
