Les changements de Portulan, de la version la plus récente à la plus ancienne. Cette note apparaît une fois après chaque mise à jour.
## 2026.12.3 (2026-12-05)
- notes de projet : un tableau de bord sous le titre : état, échéance, priorité, prochain jalon et attente, sur une ligne, puis les liens (Infonuagique, Things, Zotero, code) et les actions **Avancement**, **Documents** et **Propriétés**. Le panneau des propriétés est masqué; **Propriétés** l'affiche.
- notes de projet : la section « Historique » devient « Avancement », la liste des jalons atteints (coche) et à venir, présentée comme la page Journal. Elle est convertie au démarrage.
- notes de projet : **Avancement** (⌥ ⌘ A) ouvre une seule fenêtre : état, échéance, priorité et jalons. On y planifie les jalons, datés, on note sous le prochain ce qu'on attend des autres, et **Terminer** le coche, avec ses attentes. Le tableau de bord est verrouillé; au survol, le texte coupé s'affiche en entier.
- notes de projet : **Documents** (⌥ ⌘ D) ajoute un document, avec sa description au besoin, à la liste de la section « Documents », créée au besoin. Un clic l'ouvre. À l'archivage et à la réactivation, les liens qui mènent au dossier OneDrive du projet suivent le dossier.
- Things, sur Mac : l'échéance d'un projet devient la date limite du projet Things, et chaque jalon une tâche datée, marquée faite quand le jalon est atteint.
- notes de projet : les boutons **Ajouter au suivi** et **Ajouter un jalon** sont retirés; leurs commandes restent dans la palette (« Ajouter un jalon » : ⌥ ⌘ H).
- notes de projet : l'état a le pictogramme et la couleur de GitHub (Primer); les listes Avancement et Documents prennent les pictogrammes de GitHub; dans Avancement, un jalon atteint est violet et le prochain, vert.
- titres : ceux de GitHub (Primer) : le titre de la note en 32 px, avec un filet, les sections (##) en 24 px, avec un filet, puis 20, 16, 14 et 13,6 px; tous semi-gras. Le titre est sans pictogramme et en minuscules, comme les titres de sections, comme les noms de l'explorateur, les onglets et l'en-tête. Les numéros des dossiers sont masqués (« projets » pour « 1. Projets »); leur ordre ne change pas.
- toutes les notes d'un type de Portulan ont maintenant le tableau de bord des projets, sous le titre : leurs propriétés principales, leurs liens et leurs actions, puis **Propriétés**, qui affiche le panneau des propriétés. Le tableau de bord est verrouillé; on modifie dans le panneau.
- page Journal : chaque ligne montre le nom complet de la note, avec sa date `AAAA-MM-JJ`, puis son type; les mois sont en minuscules.
- noms des notes : une réunion interne s'appelle « AAAA-MM-JJ ‹nom de l'équipe› » (nouvelle propriété `nom_equipe` des Réglages communs), et un duo « AAAA-MM-JJ ‹Prénom› ». Le type n'est plus répété dans le nom : la page Journal l'affiche. Les notes existantes sont renommées au démarrage, et les liens suivent.
- recherche : le **×** du champ efface le texte cherché; dans un champ vide, il ferme la recherche.
- la propriété « documents » devient **Infonuagique** (`dossiers_en_ligne`). Elle est renommée au démarrage dans toutes les notes et dans le tableau Projets.

## 2026.12.2 (2026-12-03)
- ruban : **Suivre** devient **Consulter**.
- explorateur : à gauche du livre ouvert de Journal, une icône ouvre la note du jour, ou la crée si elle n'existe pas encore : un calendrier avec un + tant qu'elle n'existe pas, avec un crochet ensuite.
- Journal et Idées : la page s'ouvre en haut, et non plus à la dernière position de défilement.
- pictogrammes : **Créer**, une page avec un crayon; **Consulter**, un œil; dans son menu, Projets est une règle et Échéances un chronomètre; dans le menu **Créer**, Projet est une règle avec un + et Note du jour un calendrier avec un +. La note du jour est un calendrier avec un crochet. Journal est un livre ouvert; Lisez-moi, un i dans un cercle; **Idées › Créer**, une ampoule allumée.

## 2026.12.1 (2026-12-03)
- fenêtres et menus : tout le texte en 14 px, comme le reste de l'interface : titres, sections, libellés, champs, boutons, clic droit et menus du ruban.
- ruban : le logo est aligné sur le champ de recherche de l'explorateur, et les boutons commencent à la hauteur de la première ligne des dossiers.
- interface sans filets : plus de traits sous les onglets, à droite du ruban, au-dessus du nom du coffre ni autour de la barre d'état. Seul reste le trait entre l'explorateur et la note.
- explorateur : le dossier « + À classer » devient « À classer », toujours en tête de l'explorateur. Au premier démarrage, il est renommé avec ses liens; le dossier des nouvelles notes et son modèle suivent.
- explorateur : plus de lignes verticales sous un dossier ouvert.
- recherche : plus de points de suspension dans les champs « Rechercher » et « Rechercher dans le coffre ». L'indice est en gris; la loupe, le texte tapé et les résultats restent dans la couleur du texte.
- fenêtres : plus de filets, sauf le contour. Les titres de section sont en gris, comme le titre d'un menu; les noms des champs restent dans la couleur du texte.
- ruban : plus d'espace entre les icônes. L'icône de projet est une pièce de casse-tête.
- couleurs : la pastille de la note ouverte, dans l'explorateur, est orange comme le trait de l'onglet actif.
- sans bleu : l'accent bleu devient gris partout, en thème sombre comme en thème clair : texte « Ajouter… » des listes, contour du champ actif, case cochée, sélection du texte, jour choisi du calendrier. Tous les liens restent bleus, où qu'ils soient : notes, tableaux, propriétés, chemin au-dessus de la note; la coloration du code aussi.
- nouveau coffre : les icônes **Suivre** et **Idées** du ruban ne sont plus masquées au premier démarrage.
- explorateur : la pastille orange de la note ouverte a la hauteur de la ligne, même sur deux lignes.
- menu **Créer** : **Idée** en sort (elle se crée par le menu **Idées** du ruban); un espace remplace le filet entre les groupes.
- idées : la fenêtre devient « Créer une idée », sans texte d'introduction, avec les sections Suivi (État) et Classement (Type).
- fenêtres : plus de « facultatif » dans les champs : un champ sans astérisque rouge est facultatif.
- fenêtres : la barre du titre prend le fond le plus foncé, celui de la barre des onglets, et le corps celui des notes. En thème clair, même principe : barre gris pâle, corps blanc.
- idées : l'icône **Idées** du ruban ouvre un menu : **Créer** une idée ou la **Liste** des idées. La liste, semblable à la page Journal mais sans sections, montre chaque idée avec son type, son état et sa date de modification, de la plus récente à la plus ancienne.
- idées : le dossier « 3. Ressources/Idées » est masqué dans l'explorateur; la liste des idées y mène.
- pages Journal et Idées : le clic droit sur une ligne offre les choix d'un lien (nouvel onglet, vers la droite, nouvelle fenêtre, **Renommer**, **Supprimer**); ⌘ clic ou le clic du milieu ouvre la note dans un nouvel onglet.
- Journal : l'icône du calendrier quitte le ruban; elle est à droite du champ « Rechercher », en haut de l'explorateur de fichiers.
- Accueil : la Passerelle devient l'Accueil; ses boutons sont retirés. Il s'ouvre toujours au démarrage, dans un nouvel onglet et par ⌥ ⌘ 0. L'ancienne note Accueil devient Lisez-moi, dans le menu de la version.
- ruban : de haut en bas, **Créer**, **Suivre** (« Explorer » avant) et **Idées** (une ampoule, avec l'organisateur d'idées). Le menu **Suivre** n'offre plus Idées ni Journal.
- pictogrammes : ceux d'Iconoir, simples et épurés, un seul par notion et partout le même : calendrier pour la note du jour et le Journal (réservé), bulle de conversation pour une rencontre, boussole pour Suivre, livre ouvert pour Lisez-moi. Dans le ruban, le logo de Portulan, en couleur, est en haut, fixe : ce n'est pas un bouton. Dessous, toutes les icônes ont la même taille; **Créer** est une page avec un +.
- Journal : nouvelle page Journal, ouverte par l'icône en forme de calendrier, en haut de l'explorateur. Les années sont des onglets et les mois des sections; chaque ligne montre le type et la date de la note. Le dossier « 0. Journal » est masqué dans l'explorateur. 
- explorateur de fichiers : seule l'icône **Tout replier** reste en haut.
- « Journal quotidien » devient « Note du jour » partout : menu **Créer**, fenêtres, Réglages, documentation.
- contacts : la case **Gestionnaire de contacts** règle tout. Décochée, le dossier « 5. Contacts » est masqué et le menu **Créer** n'offre pas **Contact**.
- police : Mona Sans, la police du logo, partout : interface, notes, fenêtres, menus, infobulles. Elle est incluse dans Portulan et s'affiche même où elle n'est pas installée. Le code garde une police à chasse fixe.
- texte de l'interface : 14 px partout, y compris l'Accueil, la recherche, les aides des fenêtres et les infobulles.
- explorateur de fichiers : la rangée d'icônes du haut est plus basse.
- recherche : un seul clic suffit pour passer du champ de la barre latérale à celui de l'Accueil, et l'inverse.
- Réglages : une seule colonne, en groupes titrés : Identité, Fonctionnalités, Listes personnalisables, Intégrations, Clôture des projets. Les réglages qui dépendent d'une case sont en retrait sous elle et ne paraissent que si elle est cochée. Une propriété que Portulan ne connaît pas est masquée.
- OneDrive : nouvelle case **OneDrive**. La cocher ouvre la fenêtre « Configurer OneDrive », qui demande le dossier OneDrive de l'ordinateur (proposé s'il est trouvé) et l'adresse web des Documents. Un coffre dont le dossier OneDrive est déjà rempli reçoit la case cochée.
- développement : **Mode développeur** devient **Développement**, dans « Fonctionnalités ». La case ouvre la fenêtre « Configurer le développement ».
- ruban : 40 px de large; icônes de 20 px, dans des boutons de 28 px.
- « Créer une rencontre » : « Particularité » se choisit par trois boutons ronds sur une ligne : Aucune, Duo, Réunion interne.
- fenêtres : aucune section ne se replie; la section « Personnes » devient « Contacts ».
- idées : le tableau présente l'idée, son type, son état, sa date de modification, puis le projet ou dossier lié (« Projet/Dossier », au bout). La colonne Idée est plus large.
- idées : une idée peut avoir un type, facultatif. La fenêtre « Créer une idée » propose les types de la liste `types_idees` des Réglages et accepte un nouveau type, qui s'y ajoute. Dans une note d'idée, un clic sur le type (`categorie`) ou sur le projet ou dossier (`lien`) ouvre la liste des choix.
- clic droit : **Supprimer** paraît dans le menu de toute note, par exemple au clic droit sur un lien dans une note ou dans un tableau.
- fenêtres : la description d'une idée, le jalon et l'adresse d'une organisation s'agrandissent vers le bas avec le texte; <kbd>Maj</kbd>+<kbd>Entrée</kbd> passe à la ligne. Les messages sont à l'infinitif (« Inscrire le demandeur. ») et disparaissent dès que le champ est rempli, y compris un champ de noms ou une liste.
- recherche : un champ **Rechercher** en haut de l'explorateur de fichiers ouvre Omnisearch; les résultats se déroulent sous le champ, plus larges que la barre latérale. « Aucun résultat » et la préparation de la recherche s'affichent maintenant.
- recherche : les résultats d'Omnisearch paraissent de nouveau sous le champ. Depuis la version 2026.12.0, une règle d'affichage les masquait avant qu'ils soient chargés, et aucune recherche ne montrait de résultat.
## 2026.12.0 (2026-12-02)
- Passerelle : la page « Nouvel onglet » devient la Passerelle : logo, recherche, boutons **Journal**, **Projet** et **Explorer**, notes récentes. Elle s'ouvre à chaque démarrage, devant le journal du jour. L'icône **Passerelle** du ruban (un gouvernail) et ⌥ ⌘ 0 y ramènent.
- recherche : le module Omnisearch (1.32.0) remplace la recherche d'Obsidian, retirée de la barre latérale. Il cherche dans le nom et le contenu des notes, classés par pertinence. Dans la Passerelle, les résultats se déroulent sous son champ; ailleurs : ⇧ ⌘ O ou ⇧ ⌘ F.
- onglets : une note déjà ouverte n'est plus ouverte une deuxième fois : son onglet revient devant. Les options du clic droit **Ouvrir dans un nouvel onglet**, **Ouvrir vers la droite** et **Ouvrir dans une nouvelle fenêtre** l'ouvrent quand même. Le bouton **+** des onglets crée une note rapide dans « + À classer ».
- ruban : 48 px de large, icônes de 28 px, plus d'espace entre elles; **Synchroniser** en 20 px, en bas. **Tableaux** devient **Explorer**, avec une longue-vue sur une carte. Au survol, la voile et la gomme de **Créer** deviennent rouges, comme dans le logo.
- menus : le menu de la version et le clic droit sur un fichier ou un dossier ont un titre gris, comme les menus **Créer** et **Explorer**; un **×** gris ferme chaque menu. « Create new note from template » est retiré du clic droit.
- pictogrammes : un soleil levant pour le journal quotidien, un phare pour l'accueil.
- contacts : `5. Contacts` a deux sous-dossiers, `Personnes` et `Organisations`. Le menu **Créer** > **Contact** propose **Personne** (⌥ ⌘ 7) et **Organisation** (⌥ ⌘ 8). Une organisation a une adresse, des responsables et des membres.
- « Créer un projet » : deux colonnes, aucune section repliée. L'échéance et le demandeur sont obligatoires. « Statistiques » > **Inclure** est dans Suivi. « Espaces » devient « Intégrations ». Le bibliothécaire disciplinaire et les collaborateurs internes s'ajoutent dans la note, dans leur propriété.
- journal quotidien : les boutons **Créer une rencontre** et **Créer un évènement** apparaissent sous les propriétés, avec la date du journal. « Notes de la journée » devient « Activités de la journée »; un évènement y paraît à la date de sa séance. À l'ouverture, le haut de la note reste visible, et le bloc des activités ne s'affiche plus en code.
- rencontre et évènement : le menu Créer crée la note dans son dossier, sous son nom. La rencontre ne devient plus le journal quotidien et n'est plus mise à la corbeille. L'évènement n'ouvre plus la fenêtre « Créer une ressource ».
- propriétés : `documents` devient une liste; un projet ou un dossier peut avoir plusieurs documents, et l'archivage met à jour le seul lien du dossier OneDrive. Un **×** vide le courriel et le lien Teams d'une fiche de contact, et le code et les tâches d'un projet.
- deux appareils : la fiche d'un projet est envoyée dès sa modification. La récupération n'est plus refusée quand l'autre appareil envoie la même fiche.
- installation : la dernière page de l'installateur présente les trois étapes du premier lancement sous des titres, en paragraphes aérés.
- dates vides des fenêtres : « AAAA-MM-JJ ».
## 2026.11.47 (2026-11-30)
- installation : la note Démarrage est retirée. Les étapes du premier lancement sont à la dernière page de l'installateur; les paramètres qu'ouvre Obsidian après la fenêtre de confiance servent à l'étape de Templater.
## 2026.11.46 (2026-11-30)
- démarrage : le tableau des projets ne s'ouvre plus dans un onglet épinglé; l'icône Tableaux du ruban l'ouvre.
- notes de projet : un espace sépare les boutons du texte de la note.
- premier démarrage : la note Démarrage est retirée quand Templater applique les modèles aux nouvelles notes.
- Templater : le dossier des modèles est Portulan/Modèles.
- deuxième appareil : Templater n'exécute plus un fichier qui arrive dans le dossier Portulan; un modèle copié par Obsidian Sync reste un modèle.
## 2026.11.45 (2026-11-30)
- tâches : quand le gestionnaire de tâches est désactivé dans les Réglages, le journal quotidien et la note de projet n'ont plus de sections de tâches, même sur un appareil où Portulan n'a pas encore démarré.
## 2026.11.44 (2026-11-30)
- premier démarrage : les paramètres d'Obsidian, ouverts dans une fenêtre à part après « Faire confiance à l'auteur et activer les modules », se referment pour laisser lire la note Démarrage.
## 2026.11.43 (2026-11-30)
- installateur Windows : la fenêtre « Connect to GitHub » passe devant l'installateur; sinon, l'installateur indique de la chercher dans la barre des tâches.
## 2026.11.42 (2026-11-30)
- premier démarrage : après « Faire confiance à l'auteur et activer les modules », les paramètres d'Obsidian se referment et la note Démarrage reste lisible.
- installation : l'installateur se télécharge du répertoire GitHub public `bibudem/portulan`, sans compte GitHub.
- modules et thème : leur texte de licence les accompagne.
- code : les commentaires ne nomment plus personne; la production le vérifie.
- installateur Windows : la barre s'anime pendant l'installation, et une précision dit ce qui se passe (installation de Git ou d'Obsidian, connexion à GitHub). La dernière page montre les étapes de démarrage; Obsidian s'ouvre au clic sur **Terminer**.
- Réglages : la bannière dit « Permet de modifier les réglages. »
## 2026.11.41 (2026-11-30)
- installateurs Windows et Mac : les migrations des anciens noms (`Portulan/Équipe`, « Listes communes », « Mes projets », « Mes échéances ») sont retirées.
## 2026.11.40 (2026-11-30)
- ruban : sur un nouveau poste, les icônes **Tableaux** et **Synchroniser** ne sont plus masquées au premier démarrage.
- installation : l'installateur se télécharge du répertoire GitHub `portulan-bibudem/installateur`, en version immuable.
- installateur Windows : plus de captures; les options prennent toute la largeur des pages.
- installateur Windows : Obsidian s'ouvre à la fin de l'installation sans le message de Windows « Obtenir une application pour ouvrir ce lien ».
## 2026.11.39 (2026-11-30)
- documentation : relue et resserrée (notes partagées, équipe interne, avis hors ligne).
## 2026.11.38 (2026-11-30)
- propriétés : **Participants** est toujours la dernière propriété, sur les deux colonnes; les pastilles ont la police des autres valeurs.
- duos et réunions internes : un clic sur **Participants** ouvre le menu des personnes de l'équipe interne, comme **Collab. internes** dans un projet.
- propriétés : chaque valeur d'une propriété en liste est une pastille à bordure, la même forme que l'étiquette de nom du texte reçu (les étiquettes gardent leur style).
- propriétés : le même ordre dans toutes les notes et tous les modèles : le type, la date, les propriétés propres à la note, puis les personnes et le classement (colonne de droite), et enfin la création et la mise à jour. Une note de projet se remet en ordre à sa prochaine modification.
- notes partagées : « ‹Prénom Nom› ne dispose pas encore d'un accès » remplace « la recevra après sa mise à jour de Portulan ».
- réglages communs : une seule liste de personnes, **Équipe interne** (`equipe_interne`), dans l'ordre de la prise de notes; **Hors rotation** (`hors_rotation`) nomme celles qui ne prennent pas les notes. Elles remplacent `collaborateurs_rcs` et `prise_de_notes` des réglages communs.
- duos : « Collègue » devient **Participant**; la propriété `participants` remplace `collegue`.
- réunions internes : propriété **Participants**, qui reprend l'équipe interne; plus de « Autres points » dans le tour de table.
- duos et réunions internes : Portulan remplit les propriétés; leurs valeurs se modifient, mais on ne peut pas ajouter de propriété. Ligne d'état de la réunion : « Partagée avec tous les utilisateurs, la section « Notes » en est exclue. Prise de notes par ‹Prénom Nom›. »; celle du duo dit que la note est chiffrée.
- notes : plus de puces vides ni de « + »; une ligne vide sous chaque titre.
- notifications : un même message ne s'affiche jamais deux fois en même temps; l'avis hors ligne de Git est en français.
- duos et réunions internes : à droite de chaque titre de section, un repère dit à qui va son texte (« Partagé avec ‹Prénom› », « Partagé », « Rédigé par ‹Prénom› », « Privé »).
- notes partagées : le texte reçu n'est plus dans un encadré; une étiquette à son prénom le précède.
- duos : trois sections dans les deux notes, toutes partagées : « Agenda » (anciennement « Agenda et notes »), « Projets en cours » et « Notes ». Chez la gestionnaire, « Projets en cours » n'a qu'une puce vide.
- réunions internes : les propriétés (Type, Date) s'affichent, comme dans les autres notes.
- duos et réunions internes : les listes reçues, dans leur encadré, s'alignent sur celles de la note.
- propriétés : **Ajouter une propriété**, caché hors du survol, ne garde plus sa place; la zone des propriétés est plus courte.
- correctifs : **Ajouter une propriété** est de nouveau masqué dans Réglages et dans une note à classer, et a la taille de **Ajouter un jalon** (28 px, texte de 12 px); Journal : « Du contenu à ajouter au journal d'une date ».
- classement : une note à classer déposée dans le Journal devient, au choix, une rencontre ou du texte ajouté au journal d'une date.
- notifications : pas de lien « Ouvrir » quand la note est déjà ouverte, par exemple après le classement d'une note.
- classement : deux lignes vides séparent la barre d'actions du texte gardé.
- classement : une note à classer n'offre ni le bouton **Ajouter une propriété** ni la commande d'Obsidian « Ajouter une propriété de fichier ».
- classement : une note « à classer » déposée dans Projets, Dossiers, Ressources ou Contacts ouvre la fenêtre de création du type et prend la mise en forme du dossier; son texte est gardé. Annuler la renvoie dans « + À classer ».
- propriétés : libellés « Stats internes » et « Collab. internes », qui ne sont plus coupés.
- « Nouvelle note » : la note, rangée dans « + À classer », reçoit la date de création et le type « à classer » (nouveau modèle automatique).
- notes : une ligne de moins entre la barre d'actions et le premier titre; **Ajouter une propriété** prend le style du bouton **Ajouter un jalon**.
- notifications d'Obsidian et des modules : pictogramme, message et X, comme celles de Portulan, et affichées jusqu'à ce qu'on les ferme. Git n'affiche rien pendant la synchronisation automatique, sauf les erreurs. Plus de notification après un choix dans un menu de propriété.
- notifications d'Obsidian et des modules : la disposition de celles de Portulan, avec le X; elles disparaissent toujours d'elles-mêmes.
- notifications : toutes celles de Portulan ont le même style (pictogramme, X) et restent affichées jusqu'à ce qu'on les ferme, y compris celles des modèles (création d'un projet, rappel Things, renommage impossible, menus des propriétés). Passage d'une idée au projet : « Idée « Retenue », projet créé et liés. »
- notifications : un X les ferme; l'ajout d'une idée ou d'un contact affiche « Idée ajoutée : « nom ». Ouvrir », avec le lien vers la note, et la notification reste jusqu'à ce qu'on la ferme.
- idées : le tableau des idées affiche le nom sans « (idée) ».
- idées : **Transformer en projet** accepte le nom de l'idée; l'idée est renommée « nom (idée) », et ses liens suivent.
- Réglages : la bannière dit « Il sert à modifier les réglages. »; colonne « Nom » dans les tableaux de la note.
- Réglages : Type et Création masqués dans la note; les rôles de projet s'alignent côte à côte sous leur libellé; colonne des libellés élargie.
- Réglages : nouvelle case **Mode développeur** (`dev`), décochée par défaut et absente des installateurs. Les fonctions de développement (dossier de code et répertoire GitHub) n'agissent qu'avec elle; **Dossier de développement** et **Compte GitHub** sont masqués tant qu'elle est décochée. Section « Fonctions de développement » dans la note Réglages et dans la documentation.
- documentation : chaque réglage est nommé par son libellé, suivi de sa clé; ajout de **Journal quotidien au démarrage**, **Rôle de projet** et **Dossier Portulan visible**. « Gestionnaire de contacts » partout, y compris dans l'installateur Windows.
- documentation et installateur Windows : la fonction des idées s'appelle « organisateur d'idées »; dans Portulan, les entrées gardent leur nom court (**Idée**, **Idées**, **Ajouter une idée**).
- Réglages : libellés en français par-dessus les noms des propriétés (par exemple « Organisateur d'idées » pour `idees_actif`), repris dans le tableau de la note; le bouton **Ajouter une propriété** et la case du dossier Portulan sont masqués dans la note.
- menus : mesures de Primer (entrées de 32 px, coins de 6 px, marge de 8 px); le titre des menus **Créer** et **Tableaux** s'aligne sur les icônes.
- tableaux : « Mes projets » devient « Projets », « Mes échéances » redevient « Échéances »; les installateurs renomment les tableaux du coffre. Dans le menu **Tableaux**, une icône de personnes pour **Projets communs**.
- ruban : les menus **Créer** et **Tableaux** ont un titre, le libellé de leur icône.
- fenêtres : celles d'Obsidian prennent le titre des fenêtres de Portulan (1,25 rem); texte à 14 px partout, comme Primer; l'introduction de la fenêtre de Portulan qui supprime n'est plus en rouge.
- fenêtre de suppression : le nom du fichier passe dans le titre (« Supprimer « nom » »), la question disparaît, « Ne plus demander »; le bouton **Supprimer** prend la variante Danger de Primer (texte rouge, fond rouge au survol), comme le bouton des fenêtres de Portulan qui suppriment.
- ruban : le pictogramme de l'icône **Créer** grandit (85 %, sans déformation; le + est plus petit); **Synchroniser** reste en bas du ruban même après l'ajout d'une icône par un module.
- installateurs : dans un nouveau coffre, le ruban ne garde que les icônes de Portulan (**Créer**, **Tableaux**, **Synchroniser**); les icônes d'Obsidian et des modules sont masquées.
## 2026.11.37 (2026-11-29)
- documentation : les idées, les repères de Portulan (ruban, barre d'état, boutons sous les propriétés), la reprise d'un projet archivé, le dossier `Portulan` masqué et deux entrées de dépannage (bouton absent, entrée de menu revenue).
## 2026.11.36 (2026-11-29)
- notes de projet : un projet de « 4. Archives » affiche le bouton **Réactiver le projet** (avec `archivage_actif`) : la note, le dossier OneDrive, le dossier de code et la collection Zotero reviennent dans « 1. Projets », avec l'état choisi; le répertoire GitHub peut être désarchivé.
- notes de projet : le bouton **Créer la collection Zotero** est retiré (il paraissait sur tous les projets sans collection); la commande de la palette reste.
- idées : **Ajouter une idée** paraît au clic droit seulement sur un texte sélectionné; sans sélection, **Créer** → **Idée** et <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>I</kbd> restent.
## 2026.11.35 (2026-11-29)
- notes de projet : boutons sous les propriétés, comme **Transformer en projet** pour une idée. **Ajouter au suivi** (projet pas encore suivi), **Ajouter un jalon**, **Créer la collection Zotero** (sans collection, avec `zotero_actif`); un projet terminé ou annulé n'affiche que **Archiver le projet** (avec `archivage_actif`). **Ajouter au suivi** et **Ajouter un jalon** quittent le clic droit et le menu **⋯**; **Ajouter au suivi** devient aussi une commande de la palette.
- installateur Windows : case **Idées** dans la page **Modules**, décochée par défaut; elle coche `idees_actif` dans les Réglages.
## 2026.11.34 (2026-11-29)
- idées : **Ajouter une idée** crée directement la note d'idée (intitulé, état, description facultative), visible dans le tableau des idées; la section « À trier » et la note Idées disparaissent; **Tableaux** → **Idées** ouvre la base des idées.
- idées : le bouton **Transformer en projet** prend la taille moyenne de Primer (32 px), à la largeur de son libellé.
## 2026.11.33 (2026-11-29)
- idées : **Transformer en projet** devient un bouton de la note d'idée, sous ses propriétés; l'entrée **Passer au projet** quitte les menus.
## 2026.11.32 (2026-11-29)
- ruban : l'icône **Créer** montre le pictogramme de Portulan et un grand + à droite; le ruban s'élargit (56 px, icônes de 24 px).
- idées : une note d'idée a les sections **Description** et **Modalités**, son titre est l'intitulé de l'idée; un clic sur son état ouvre la liste des états (avec `menus_proprietes`); la note **Idées** affiche les idées en tableau.
## 2026.11.31 (2026-11-29)
- explorateur : le dossier `Portulan` est masqué. Le menu de la version, dans la barre d'état, l'affiche ou le masque (**Afficher Portulan**, **Masquer Portulan**; case `portulan_visible` des Réglages).
## 2026.11.30 (2026-11-29)
- ruban : nouvelle icône **Tableaux**, sous **Créer**. Son menu ouvre les tableaux de Portulan et, avec la case `idees_actif`, la note **Idées**.
## 2026.11.29 (2026-11-29)
- ruban : l'icône **Synchroniser** passe en bas du ruban.
## 2026.11.28 (2026-11-29)
- marque : le pictogramme de Portulan paraît devant le titre de toutes les notes, sauf celles qui ont la bannière de Portulan.
## 2026.11.27 (2026-11-29)
- idées : case `idees_actif` des Réglages. **Ajouter une idée** (clic droit dans le texte, **Créer** → **Idée**, <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>I</kbd>) inscrit l'idée, datée, dans « À trier » de `3. Ressources/Idées/Idées.md`; sur une ligne de « À trier », elle crée la note d'idée. **Passer au projet** crée le projet à partir d'une note d'idée, qui reste, à l'état Retenue.
## 2026.11.26 (2026-11-29)
- barre d'état : le pictogramme à côté de la version prend les couleurs de la marque;
- menus : les menus d'Obsidian remplacent les menus natifs de macOS (réglage « Menus natifs » désactivé), pour que les entrées de Portulan montrent leur pictogramme;
- menus contextuels : les entrées de Portulan forment le premier groupe du menu. **Ajouter un jalon** s'ajoute au clic droit et au menu **⋯** d'une note de projet; la commande ne vaut plus que pour une note de projet. Entrées retirées : **Lier avec l'onglet...**, **Ajouter des propriétés de fichier**, **Ouvrir la vue liée**, **Ouvrir avec l'application par défaut**, celles de Linter et celles du module Git. Le composeur de notes (**Fusionner**, **Extraire**) est désactivé, aussi dans un coffre mis à jour.
## 2026.11.25 (2026-11-29)
- réglages : la section « Listes de valeurs » devient « Réglages communs » et nomme tout ce que cette note contient.
## 2026.11.24 (2026-11-29)
- marque : le pictogramme de Portulan précède le titre des notes créées par Portulan (projets, rencontres, évènements, dossiers, ressources, contacts, notes de réunion et de duo, notes communes) et des journaux quotidiens;
- titre des notes : sans filet dessous.
## 2026.11.23 (2026-11-29)
- ruban : l'icône **Créer** montre le pictogramme de Portulan entier, sans le petit +.
## 2026.11.22 (2026-11-29)
- propriétés : deux colonnes seulement quand la place le permet; dans un panneau latéral, une seule colonne, et les valeurs restent visibles.
## 2026.11.21 (2026-11-29)
- fenêtres : le pictogramme de Portulan remplace l'icône du type dans le titre; une fenêtre qui crée ou ajoute prend le pictogramme avec un petit +, comme l'icône **Créer** du ruban;
- clic droit : **Ajouter au suivi** et **Créer un contact** portent le pictogramme avec un petit +.
## 2026.11.20 (2026-11-29)
- journal des modifications : la date de chaque version suit son numéro, entre parenthèses (le numéro n'est pas une date : AAAA.M.CORRECTIF);
- ruban : l'icône **Créer** montre le pictogramme de Portulan et un petit +; elle remplace l'icône **+**. L'icône de l'Accueil est retirée du ruban : l'Accueil s'ouvre par le menu de la version, dans la barre d'état;
- barre d'état : la branche Git (« main ») est masquée, aussi dans un coffre mis à jour.
## 2026.11.19 (2026-11-29)
- propriétés : dans un encadré, comme les blocs de GitHub; le filet reste propre aux titres;
- bannière : « Fichier géré par Portulan. Ne pas modifier. » en tête du Journal des modifications, de Mes échéances, de Réglages communs et des fichiers de métadonnées, avec le pictogramme aux couleurs de la marque. Réglages : « Fichier utilisé par Portulan. Vous pouvez modifier les propriétés. » Elle remplace le pictogramme devant le titre;
- fichiers de métadonnées : plus d'encadré « Note »; la bannière donne le lien vers la note source;
- notifications : le pictogramme de Portulan remplace le préfixe « Portulan : »;
- Démarrage : la note est retirée au démarrage d'Obsidian, une fois les réglages de Templater faits, et l'Accueil s'ouvre.
## 2026.11.18 (2026-11-29)
- ruban : l'icône **Synchroniser** est sous l'icône **+**.
## 2026.11.17 (2026-11-29)
- synchronisation : icône **Synchroniser** dans le ruban, sous celle de Portulan, et commande « Synchroniser » (<kbd>⌥ ⌘ S</kbd>); le résultat s'affiche dans une notification. Le bouton de la note `Réglages` est retiré;
- marque : le pictogramme de Portulan précède le titre des notes Réglages, Journal des modifications, Mes échéances, Démarrage et Réglages communs;
- noms : la note « Échéances » devient « Mes échéances », renommée à la mise à jour;
- accueil : exergue sous la bannière; sections « Créer une note », « Suivre les projets », « Fonctionnement » (avec « Confidentialité » et « Synchronisation ») et « Réglages et aide », au ton neutre;
- réglages : « propriétaire du coffre » au lieu de « utilisateur »; les listes de valeurs viennent de la note `Réglages communs`;
- fichiers de métadonnées : ils s'ouvrent en mode lecture; un seul responsable s'inscrit en texte, ce qui retire le triangle d'avertissement de « Responsable »;
- barre d'état : seuls restent l'état de Git et la version de Portulan;
- modules : Dataview est retiré, aucun bloc ne s'en servant;
- installateur Windows : page d'accueil, page Coffre à boutons radio, nouveaux libellés des automatisations, bouton **Terminer**, journal « Portulan - journal d'installation.log »; Obsidian est lancé directement si l'adresse `obsidian://` ne l'ouvre pas;
- vocabulaire : « sélectionnez » remplace « cliquez ».
## 2026.11.16 (2026-11-28)
- propriétés : le type s'affiche avec une majuscule initiale; libellés « Statistiques internes » et « Collaborateurs internes » dans le panneau des propriétés;
- vocabulaire « commun » : le dossier `Portulan/Équipe` devient `Portulan/Commun`, renommé à la mise à jour; le tableau « Projets de l'équipe » devient « Projets communs »; le champ « Équipe interne » devient « Collaborateurs internes »; les notes d'équipe deviennent des notes communes;
- répertoire GitHub : `portulan-bibudem/commun-rcs` (`portulan-rcs/portulan` avant); l'installateur met à jour l'adresse de la copie;
- accueil : nouvelles sections « Créer une note », « Suivre vos projets », « Fonctionnement » et « Réglages et aide »;
## 2026.11.15 (2026-11-28)
- noms : la note « Listes communes » du dossier Équipe devient « Réglages communs », la configuration de l'équipe;
- priorités : les libellés viennent de la liste `priorites` de Listes communes, propre à chaque équipe; sans elle, les chiffres 1 à 6;
- propriété « Type » : un menu, comme les autres propriétés, avec les types qu'un utilisateur peut choisir (Projet, Dossier, Ressource de travail, Référence, Contact, Rencontre, Évènement);
- états : « Si le temps le permet » devient « À titre optionnel », et « En continu » est retiré : selon PARA, une responsabilité sans fin est un dossier; la vue « Kanban par statut » devient « Kanban par état »;
- priorités : libellés plus courts (« 1 — Échéance externe », « 2 — Échéance interne », « 3 — Peut attendre 1 et 2 », « 4 — Au cours de l'année », « 5 — Sans échéance », « 6 — À explorer »); la priorité est obligatoire à la création d'un projet, et le menu de la propriété n'offre plus « Non définie »;
- volets et secteurs : noms complets au lieu des abréviations (par exemple « Expérience numérique en recherche », « Faculté de droit »); les fiches portent le nom complet, même si la note garde l'abréviation;
- accueil : noms officiels de l'équipe et de la direction, « Recherche et communication savante » et « Direction de la recherche et des initiatives numériques »;
## 2026.11.14 (2026-11-28)
- bannière de l'accueil et de la note Démarrage : sans fond, elle prend celui de la note, en mode clair comme sombre;
## 2026.11.13 (2026-11-28)
- journal des modifications : le titre n'est plus répété sous le nom de la note;
- noms : « Équipe RCS » devient « Équipe interne », « Collaborateurs RCS » devient « Collaborateurs internes », « Statistiques RCS » devient « Statistiques internes », « Réunion RCS » devient « Réunion interne » (notes `AAAA-MM-JJ réunion interne`, propriété `type: réunion interne`). Les propriétés `collaborateurs_rcs` et `stats_rcs` gardent leur nom;
- fenêtres : « Archiver le projet? » devient « Archivage du projet », « Supprimer les espaces du projet? » devient « Suppression des espaces du projet »; messages à l'impératif.
## 2026.11.12 (2026-11-28)
- noms : « Nouveautés » redevient « Journal des modifications »;
- journal des modifications : lien en tête de l'accueil, sous la présentation; un clic sur la version, dans la barre d'état, ouvre un menu : « Journal des modifications » ou « Réglages »;
- réglages : la note `Réglages` d'une nouvelle installation n'a plus les propriétés `created` et `updated`;
- menus des propriétés : cochés par défaut dans une nouvelle installation (`menus_proprietes`);
- suppression d'un projet : deux nouvelles cases, `suppression_onedrive` et `suppression_zotero`, décident si le dossier OneDrive et la collection Zotero sont offerts dans la fenêtre de suppression; `suppression_active` garde Things, le dossier de code et GitHub. Sans ces deux cases, `suppression_active` s'applique comme avant.
## 2026.11.11 (2026-11-28)
- apparence : mode clair. Le style de Portulan suit maintenant les deux modes d'Obsidian, « Dark default » et « Light default » de Primer, comme github.com. L'accueil affiche sa bannière sur fond sombre en mode sombre, sur fond papier en mode clair, en SVG, nette à toute largeur;
- accueil : s'ouvre en mode lecture, comme Échéances;
- aide-mémoire des raccourcis : ramené devant, dans la barre de droite, à chaque démarrage;
- structure : Portulan est réuni dans le dossier `Portulan`, à la racine du coffre : `Accueil`, `Réglages`, `Nouveautés`, `Tableaux` (Mes projets, Projets de l'équipe, Échéances), `Modèles`, `Machines` (script de suivi et modèles automatiques, caché dans l'explorateur) et `Équipe` (copie du répertoire GitHub, autrefois `Système/Portulan/Partage`). La mise à jour range un coffre existant dans cette structure et corrige ses liens;
- noms : « LISEZ-MOI » devient « Accueil », « Journal des modifications » devient « Nouveautés », « Projets » devient « Mes projets », « Projets RCS » devient « Projets de l'équipe », « Listes » devient « Listes communes »;
- répertoire GitHub de l'équipe : les dossiers des utilisateurs sont rangés dans `Membres`, les notes communes dans `Notes`;
- marque : nouveau logo, un voilier dessiné au crayon. L'icône de Portulan, dans le ruban, ouvre l'accueil; la version, dans la barre d'état, ouvre les réglages; le dossier `Portulan` porte l'icône dans l'explorateur. Bannière de l'accueil sur fond sombre;
- modèles vides : une nouvelle note n'a que ses propriétés, plus le bouton « Créer » du journal, une bannière ou les tâches (si `taches_actives` est coché). Les titres « Notes », « Contenu », « Description », « En bref » et « Ressources », les puces d'avance et les phrases « Séance suivie le … » et « Rencontre du … » sont retirés. Le curseur va à la première ligne libre. Les notes de réunion RCS, de duo et les notes communes ne changent pas;
- « Créer un projet » et « Ajouter au suivi » : « Statistiques RCS » est une case à cocher; les sections « Classement » et « Espaces » sont repliées à l'ouverture, avec un résumé de leurs valeurs; un clic sur le titre les ouvre;
- fenêtres : espacement resserré; toutes les sections ont un titre repliable; « Bibliothécaire disciplinaire » et « Équipe RCS » sont des champs de noms sans case à cocher;
- sections : plus aucune section n'est repliée à l'ouverture d'une note (Historique, Terminées, Tâches, sections d'Échéances); celles qui l'étaient sont dépliées;
- tableaux : pleine largeur du texte, police du texte, alignés à gauche;
- propriétés : une nouvelle note n'a que ses propriétés remplies; les autres s'ajoutent par « Ajouter une propriété ». « Ajouter au suivi » retire une propriété laissée vide. Affichage compact (libellés plus étroits), titre « Propriétés » masqué, filet fin sous les propriétés;
- historique : commande « Ajouter un jalon » (⌥ ⌘ H) : une fenêtre demande le jalon et sa date, puis la rangée prend sa place dans le tableau. La section « Historique » n'est plus créée d'avance. Elle apparaît au premier jalon (projet archivé, fiche vérifiée), en tableau « Date | Jalon »;
- titres des notes plus petits, à l'échelle de Primer : titre de la note 20 px, H2 16 px, H3 14 px;
- apparence : les liens ne sont soulignés qu'au survol, comme sur GitHub;
- apparence : titres des notes avec les styles de Primer, jamais plus petits que le texte : titre de la note et H1 20 px semi-gras, H2 20 px normal, H3 à H6 16 px semi-gras; filets sous H1 et H2;
- apparence : la note courante de l'explorateur et la section courante des Paramètres sont marquées par une pastille bleue arrondie, comme l'arbre des fichiers de GitHub, au lieu d'une barre droite;
- contacts : l'organisation d'une fiche créée depuis une adresse vient de la table commune « organisations_par_domaine » de Listes communes (universités du U15, UQAM, Concordia); un domaine couvre ses sous-domaines;
- contacts : ⌥ ⌘ C (ou clic droit) sur une liste de personnes copiée de Teams ou d'Outlook (« Nom <adresse> », adresses seules ou noms seuls) : une fenêtre montre les personnes reconnues, une case pour chacune; la sélection devient la liste des liens. Le vrai courriel est repris quand il est donné;
- contacts : commande « Importer des contacts (vCard) ». Un aperçu compte les nouveaux contacts, les fiches existantes à compléter et les contacts ignorés. Une fiche existante n'est jamais remplacée : seules ses propriétés vides sont remplies. Une fiche importée porte une bannière verte de provenance; son × la ferme et inscrit la provenance dans l'historique. Nouvelle propriété `telephone`;
- fiche de contact : plus de section « Tâches », même quand `taches_actives` est coché;
- bannières : une ressource d'une autre source affiche une bannière d'avertissement, masquée quand `evaluation` vaut `Vérifié`. Une fiche de contact créée par Portulan affiche la bannière « À vérifier »; le × la ferme et note la vérification dans l'historique;
- terme : « journal quotidien » remplace « billet quotidien ». Le modèle `Billets quotidiens` devient `Journal quotidien`, et la clé de réglage `billet_quotidien_au_demarrage` devient `journal_quotidien_au_demarrage`;
- dossier : « + À classer » remplace « + Inbox ». Une nouvelle note sans contexte y est créée;
- ruban : au premier démarrage, seuls l'icône de Portulan (accueil) et le menu **+** restent visibles; le sélecteur rapide reste au clavier (⌘ O). Le graphe, Canvas et le module « Modèles » d'Obsidian sont désactivés;
- installation sur un deuxième appareil : le script reconnaît un coffre déjà configuré par un autre appareil et copie seulement le répertoire GitHub. Voir « Deuxième appareil » dans la page Installation pour la clé privée et l'exclusion de `Portulan/Équipe` de la synchronisation.
## 2026.11.9 (2026-11-26)
- suppression : supprimer une note de projet ouvre la fenêtre « Supprimer les espaces du projet? », si la case `suppression_active` de la note `Système/Portulan/Réglages` est cochée. Les espaces cochés sont supprimés : dossier OneDrive, projet Things, dossier de code, répertoire GitHub et collection Zotero. Aucune case n'est cochée au départ;
- création d'un projet : l'avis « création du projet en cours » reste affiché pendant la création des espaces;
- case **GitHub** de « Créer un projet » : le fichier `.gitignore` est validé sous le message « Création du projet », puis envoyé;
- commande « Créer la collection Zotero », dans la palette de commandes : pour une note de projet existante;
- témoin d'ouverture : un fichier, à côté du dossier du coffre, existe tant qu'Obsidian est ouvert sur le poste;
- menu **+** : le premier groupe a les notes datées, **Billet quotidien**, **Rencontre** et **Évènement**. Le second groupe a les notes classées, **Projet**, **Dossier**, **Ressource** et **Contact**. Le raccourci est affiché à droite de l'entrée;
- Zotero : sur macOS, Portulan ouvre Zotero s'il est fermé, avant de créer, de déplacer ou de supprimer une collection.
## 2026.11.8 (2026-11-26)
- menu **+** : deux groupes. Le premier a **Billet quotidien**, **Rencontre**, **Évènement** et **Projet**. Le second a **Ressource**, **Contact** et **Dossier**. « Note commune », « Réunion RCS » et « Duo » ne sont plus des entrées du menu. Chaque entrée a sa commande dans la palette de commandes, nommée comme sa fenêtre, par exemple « Créer une rencontre »;
- fenêtres de création : le titre commence par « Créer », et le bouton est **Créer**. Toutes les fenêtres ont la même disposition. Un choix est fait dans une liste déroulante. Un champ obligatoire a un astérisque rouge;
- « Créer une rencontre » : une seule fenêtre pour la rencontre, le duo et la réunion RCS, selon le champ « Particularité ». Un champ qui ne sert pas est grisé. Les rencontres déjà commencées sont nommées sous la date;
- « Créer un projet » : listes « Dossier », « Statistiques RCS », « Répertoire » et « Responsable »; groupes « Correspondances » (Zotero, GitHub) et « Collaboration » (Bibliothécaire disciplinaire, Équipe RCS). « Statistiques RCS » est obligatoire;
- « Créer un contact » : poste, unité, organisation et courriel. Le courriel est proposé d'après le nom. Il doit être vérifié avant la création;
- création liée : avec une note de projet ou de rencontre ouverte, les fenêtres de contact, de ressource et de dossier proposent de lier la nouvelle note;
- propriétés : `repertoire` devient `documents`, et `genre` devient `categorie`. Nouvelles propriétés : `code`, `taches` et `zotero`;
- création d'une note de projet : selon les réglages de la note `Système/Portulan/Réglages`, Portulan crée aussi le dossier OneDrive, le projet Things, le dossier de code avec son répertoire GitHub privé, et la collection Zotero. Un réglage vide désactive sa fonction;
- archivage : passer l'état d'un projet à Terminé ou Annulé ouvre la fenêtre « Archiver le projet? ». La note, le dossier OneDrive, le dossier de code et la collection Zotero vont dans leurs archives. Le projet Things est marqué terminé ou annulé. La case **Archiver GitHub** met le répertoire GitHub en lecture seule;
- menus des propriétés : un clic sur la valeur d'une propriété à choix fermés ouvre un menu sous le champ;
- tableau de suivi : `Projets suivis.base` devient `Projets RCS.base`;
- terme : « billet quotidien » remplace « note quotidienne ». La clé de réglage `note_quotidienne_au_demarrage` devient `billet_quotidien_au_demarrage`.
## 2026.11.7 (2026-11-15)
- libellés : **Billet quotidien** dans le menu **+**, « Billet quotidien » pour la fenêtre de date, **Tous les utilisateurs** dans la fenêtre « Note d'équipe », « Partagée avec tous les utilisateurs » dans la ligne d'état et « Notes de la journée » en haut du billet quotidien;
- commande **Modifier une propriété**, dans la palette de commandes : dans une note de projet, elle affiche la propriété avec sa valeur actuelle, puis les choix permis pour l'état, la priorité, le dossier, le volet et le secteur;
- note `LISEZ-MOI` et page Hélios « Portulan pour Obsidian » révisées : mêmes termes partout, phrases et listes uniformisées;
- script d'installation : messages révisés, et étapes affichées dans le Bloc-notes identiques à celles de la page Installation;
- modèles de note de projet, de contact et de ressource : seulement les sections qui servent dès la création (« Notes » et « En bref », « Historique », « Contenu »). Les autres sections s'ajoutent au besoin.
## 2026.11.6 (2026-11-12)
- tâches dans une autre application : décocher la case `taches_actives` dans la note `Système/Portulan/Réglages`. Les nouvelles notes de projet, de contact et du jour n'ont alors plus de sections de tâches, et « Échéances » ne s'ouvre plus au démarrage. Case absente ou cochée : rien ne change.
## 2026.11.5 (2026-11-11)
- menu **+** du ruban : un seul point de création pour tout ce qui se crée comme note, en trois groupes. Journal : billet quotidien, évènement. Réunions : rencontre, équipe RCS, duo. Travail : projet, dossier, ressource, note d'équipe, contact. La commande « Créer une note Portulan » ouvre le même menu. Les icônes « Nouveau projet », « Duo » et « Réunion RCS » sont retirées;
- fenêtres de création : une seule fenêtre par type de note, au même gabarit, au lieu des questions posées une à une. Les libellés sont courts : « Nom », « Date ». La même fenêtre s'ouvre par clic droit sur un dossier → **Nouvelle note**. Les longues listes, comme les projets et les contacts, ont un champ de filtre;
- « Ajouter au suivi » : par clic droit sur une note, dans tout coffre, avec la fenêtre d'un nouveau projet, préremplie;
- réunion RCS : chacun écrit dans sa note « AAAA-MM-JJ réunion RCS », dans ses rencontres, sous « Points d'information » et « Tour de table ». Le texte des autres apparaît sous le vôtre, section par section, avec leur prénom, comme dans un duo. La section « Notes » reste privée. La note principale n'est plus créée;
- compte rendu : la personne désignée par la rotation de la prise de notes, `prise_de_notes` dans la note Listes, écrit sous « Compte rendu ». Son texte apparaît chez tous;
- réunion RCS et duo : une seule fenêtre pour la date. Les rencontres à venir déjà commencées d'abord, avec la personne qui prend les notes pour la réunion RCS, puis « Autre date »;
- notes d'équipe : choix « Note d'équipe » du menu **+**. Une note d'équipe va dans `3. Ressources/Équipe RCS`. À sa création, son auteur choisit qui la modifie : toute l'équipe, chacun écrivant sa contribution, ou son auteur seulement, les autres la lisant sans la modifier;
- ligne d'état : la même dans toute note partagée, sous les propriétés, par exemple « Partagée avec Marie Tremblay ». Elle remplace les encadrés et les bandeaux. Elle ne s'efface pas au clavier, comme la ligne « Notes du jour : … » du billet quotidien, qui remplace le bouton **Créer**;
- fichiers de métadonnées : renommés « ‹projet› (fiche).md », pour que le nom d'un projet reste unique. Les fichiers de métadonnées et les modèles ne paraissent plus dans les suggestions de liens ni dans le sélecteur rapide;
- tableaux : « Réunions RCS » et « Duos » sont retirés, ainsi que la vue « Par statut » du tableau de suivi;
- rencontres, duos et réunions RCS : rangés avec les billets quotidiens, dans le dossier du billet quotidien de leur date, par exemple `0. Journal/2026/2026-11`. Leurs noms commencent par la date : tout se suit dans l'ordre. Les rencontres déjà créées restent où elles sont;
- nouveau coffre : l'icône du billet quotidien est masquée dans le ruban. « Billet quotidien » est dans le menu **+**.
## 2026.11.4 (2026-11-08)
- billet quotidien : bouton **Créer** en haut du billet, pour une rencontre, un évènement, un duo ou la réunion RCS. Les notes créées dans la journée s'affichent à droite du bouton;
- duos et réunion RCS : Portulan demande la date de la rencontre. Le menu présente les rencontres à venir déjà commencées, puis « Autre date… », qui ouvre un calendrier. Les dates passées ne sont jamais offertes. Une partie peut ainsi être préparée d'avance, et tout le monde se retrouve sous la même date;
- duos : chacun écrit dans sa note de duo. Elle est envoyée d'elle-même à l'autre personne, chiffrée, et chaque modification suit. Son texte s'affiche dans vos sections, sous le vôtre, dans un encadré à son nom, non modifiable;
- notes de projet qui ont des collaborateurs RCS : même partage, automatique, entre tous les membres du projet. Seule la personne responsable modifie les propriétés. Ce qui doit rester privé va ailleurs, par exemple dans le billet quotidien;
- prénoms : les membres de l'équipe RCS sont nommés par leur prénom dans les noms de notes de duo et de parties de réunion, les titres de section des réunions, l'en-tête des encadrés reçus et les avis. Le nom complet reste dans les menus, les propriétés, le tableau de suivi, la ligne « Partagée avec … » et l'encadré d'une copie de projet. Deux membres qui ont le même prénom gardent leur nom complet;
- un seul responsable par projet : `responsable` n'accepte plus qu'un nom. Les autres membres de l'équipe vont dans `collaborateurs_rcs`, en lien vers leur fiche de contact s'ils en ont une;
- nouvelle propriété `bibliothecaire_disciplinaire` : le ou les bibliothécaires disciplinaires qui collaborent au projet, en lien vers leur fiche de contact. Demandée à la création d'une note de projet; leur nom paraît au tableau de suivi, colonne « Bibl. disciplinaire »;
- tableau de suivi : une échéance dépassée s'affiche en rouge, avec « en retard », et celle du jour en jaune, avec « aujourd'hui ». Le total « Filled » sous les vues est retiré;
- tableau de suivi : les douze colonnes des mois passent dans une vue à part, « Mois actifs ». La vue principale tient ainsi dans la fenêtre, avec une colonne « Échéance »;
- tableau de suivi : le commentaire, rare, est signalé par une icône; le survol de l'icône l'affiche en entier;
- point bleu : dans l'explorateur de fichiers, une note qui a reçu du nouveau; dans la note, l'encadré qui a changé depuis votre dernière visite;
- réunion RCS : deux choix, « Tour de table » et « Point d'information », chacun dans un fichier à votre nom. La note principale est créée et remplie par le coffre de la personne gestionnaire. Chaque réunion a aussi sa note dans vos rencontres, « AAAA-MM-JJ réunion RCS », à côté de vos duos : elle réunit les parties de chaque personne, porte le point bleu quand la partie d'une autre personne arrive et reçoit vos notes, dans la section « Notes »;
- propriétés des notes de projet et de duo : dans un ordre fixe, les dates en haut et les personnes en bas. Dans un nouveau coffre, sur deux colonnes;
- nouvelle case `metadonnees_partagees` : elle remplace l'étiquette `projet-suivi`. Une note qui porte l'étiquette est convertie à son ouverture;
- nouvelles notes : la date de création s'appelle `creation`;
- « évènement » remplace « formation » : formation, atelier, conférence, journée d'études ou présentation;
- ruban : nouvelle icône « Nouveau projet ». Dans un coffre existant, aussi « Duo » et « Réunion RCS »;
- note Réglages : bouton **Synchroniser**, qui envoie vos notes de projet sans attendre les dix minutes;
- palette de commandes : les commandes de Portulan sont retirées. Dans un coffre existant, seule « Ajouter au suivi » demeure;
- nouveau coffre : « Ajouter au suivi » par clic droit sur une note de `1. Projets`;
- nouveau coffre : dossiers, modèles et titres avec majuscule initiale (`0. Journal`, `1. Projets`…);
- nouveau coffre : le billet quotidien s'ouvre au démarrage, par-dessus « Échéances ». Sa section « Tâches complétées » est repliée;
- nouveau coffre : le journal et les rencontres sont classés par année et par mois;
- nouveau coffre : propriétés affichées avec des libellés en français (« Échéance », « Priorité »…), sans icônes; les clés ne changent pas;
- nouveau coffre : modèle Projet avec « Tâches » en tête; liens du projet dans « Ressources », sous « Documents du projet »; seul `repertoire` reste en propriété;
- nouveau coffre : section « Historique » repliée à l'ouverture de chaque note; tâches sans boutons de modification ni de report;
- projets en cours : seuls les projets à l'état « En cours » sont listés dans le tour de table et les duos.
## 2026.11.3 (2026-11-01)
- projets partagés : nouvelle propriété `collaborateurs_rcs`, choisie à la création de la note. Chaque collaborateur reçoit une copie de la note de projet dans son coffre. Seul le propriétaire en modifie les propriétés;
- tableau de suivi : nouvelle colonne « Collaborateurs RCS »;
- tableau de suivi : cliquer sur un projet ouvre sa note de projet;
- nouveau tableau « Réunions d'équipe », à la racine du coffre;
- installation : un coffre dans OneDrive est accepté.
## 2026.11.2 (2026-11-01)
- nouvelle commande « Ajouter au suivi » : elle fait entrer dans le suivi une note de projet créée avant l'installation;
- configuration standard : choix de l'apparence d'Obsidian à l'installation, claire, sombre ou selon le réglage de Windows;
- note LISEZ-MOI revue;
- commandes de Portulan offertes en « Insert » seulement dans la palette de commandes;
- ce journal, ouvert après chaque mise à jour.
## 2026.11.1 (2026-11-01)
- première version publiée.
