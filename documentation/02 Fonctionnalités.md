---
description: Accueil, journal, recherche, création guidée des notes, interface (ruban, barre d'état, menus, onglets, boutons), réglages, classement PARA, nommage, menus des propriétés, avancement, documents, contacts, organisateur d'idées et tâches.
---
## Accueil
L'Accueil est la première page de Portulan (« Passerelle » avant la version 2026.12.1). Il s'ouvre au démarrage d'Obsidian, devant la note du jour, et dans tout nouvel onglet (<kbd>Ctrl</kbd>+<kbd>T</kbd>). Pour y revenir, appuyez sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>0</kbd>, ou ouvrez un nouvel onglet. Il offre :
- la recherche dans le coffre : voir [[#Recherche]];
- les cinq dernières notes ouvertes, avec leur type et leur date de modification.
## Recherche
Le module Omnisearch cherche dans le nom et le contenu des notes, et classe les résultats par pertinence. Il remplace la recherche d'Obsidian.
1. Dans l'Accueil, sélectionnez le champ de recherche. Dans la barre latérale, sélectionnez le champ **Rechercher**, en haut de l'explorateur de fichiers. Ailleurs, appuyez sur <kbd>Ctrl</kbd>+<kbd>Maj</kbd>+<kbd>O</kbd> ou <kbd>Ctrl</kbd>+<kbd>Maj</kbd>+<kbd>F</kbd>.
2. Tapez votre recherche : les résultats se déroulent sous le champ. « Aucun résultat » paraît si rien ne correspond.
3. Choisissez une note avec ↑ et ↓, puis appuyez sur <kbd>Entrée</kbd>. <kbd>Échap</kbd> ferme la recherche. Le **×** efface le texte cherché; dans un champ vide, il ferme la recherche.

<kbd>Ctrl</kbd>+<kbd>O</kbd> ouvre toujours le sélecteur rapide d'Obsidian, qui cherche dans le nom des notes seulement.
## Menu Créer
Créez vos notes à l'aide du menu **Créer** : l'icône du ruban qui montre un + dans un cercle. Chaque entrée ouvre une seule fenêtre, puis crée la note; **Annuler** n'en crée aucune. Une entrée apparaît seulement si son modèle existe dans le coffre.
| Entrée | Raccourci | Remarque |
| --- | --- | --- |
| Note du jour | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>1</kbd> | Ouvre celle d'aujourd'hui, comme l'icône du calendrier, en haut de l'explorateur de fichiers. Elle s'ouvre aussi au démarrage d'Obsidian, derrière l'Accueil, sauf si la case **Note du jour au démarrage** (`journal_quotidien_au_demarrage`) de `Portulan/Réglages` est décochée |
| Rencontre | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>2</kbd> | Sert aussi au duo et à la réunion interne, au moyen du champ « Particularité » : voir [[03 Suivi et partage#Notes partagées\|Notes partagées]] |
| Évènement | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>3</kbd> | |
| Projet | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>4</kbd> | Voir [[03 Suivi et partage#Créer un projet\|Créer un projet]] |
| Dossier | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>5</kbd> | Avec une note de projet ouverte, propose d'y ranger le projet |
| Ressource | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>6</kbd> | Avec une note de projet ouverte, le projet est prérempli |
| Contact | **Personne** : <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>7</kbd><br>**Organisation** : <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>8</kbd> | Sous-menu **Personne** ou **Organisation**. Avec une note de projet ouverte, propose d'ajouter la personne au projet, avec son rôle; avec une rencontre ouverte, aux participants |

La commande « Créer une note Portulan » ouvre le même menu. La palette de commandes, <kbd>Ctrl</kbd>+<kbd>P</kbd>, permet de trouver toute commande par son nom. Un clic droit sur un dossier → **Nouvelle note** ouvre la fenêtre du modèle de ce dossier. Dans les fenêtres, un champ obligatoire porte un astérisque rouge; les autres sont facultatifs. Les idées se créent par l'icône **Idées** du ruban : voir [[#Organisateur d'idées]].
## Interface
- **Explorateur de fichiers**, en haut : le champ **Rechercher** (voir [[#Recherche]]) et, à sa droite, trois icônes. La première, un calendrier, ouvre la note du jour, ou la crée. La deuxième, **Journal**, un parchemin, ouvre la page Journal : voir [[#Journal]]. La troisième, **Tout réduire**, replie tous les dossiers; elle devient **Tout développer**.
- **Ruban de gauche** : en haut, le logo de Portulan, en couleur (ce n'est pas un bouton); dessous, **Créer** (un + dans un cercle) ouvre le menu Créer; **Consulter** (un livre ouvert) ouvre les tableaux Projets, Projets communs et Échéances, et les pages Contacts et Archives (voir [[#Contacts et Archives]]); **Idées** (une ampoule), avec l'organisateur d'idées, ouvre un menu : **Créer** une idée ou la **Liste** des idées. L'icône **Synchroniser** est en bas du ruban : voir [[03 Suivi et partage#Synchronisation|Synchronisation]].
- **Tableau Projets** : les colonnes Nom, État, Échéance et Priorité, puis Demandeur ou Responsable selon la vue. L'état paraît comme dans le tableau de bord de la note, « En retard » compris; l'échéance se modifie dans le tableau; elle passe au jaune le jour même et au rouge une fois dépassée. La priorité paraît en chiffre, comme dans le tableau de bord, alignée à droite. Un clic sur le nom ouvre le projet; <kbd>Ctrl</kbd>-clic (<kbd>⌘</kbd>-clic sur Mac), dans un nouvel onglet. **Nouveau** ouvre la fenêtre Créer un projet. Pour déplacer une colonne, glissez son en-tête.
- **Explorateur** : `5. Contacts`, `4. Archives` et `Pièces jointes` n'y paraissent pas; leurs notes restent dans le coffre, accessibles par les pages Contacts et Archives, la recherche et les liens. `3. Ressources` y reste.
- **Tableau Projets communs** : la même présentation : Nom, État, Échéance et Priorité, puis les autres colonnes. Ses rangées sont les fiches des projets de chacun : celles des collègues se lisent seulement. Vos propres projets se modifient dans leur note, et leur fiche suit : un clic sur l'état, la priorité, le volet ou le secteur ouvre le menu, un clic sur l'échéance ouvre une fenêtre de date, et la case **Statistiques internes** se coche. Un clic sur le nom ouvre la note du projet, ou sa fiche pour le projet d'un collègue. **Nouveau** ouvre la fenêtre Créer un projet.
- **Dossiers verrouillés** : les dossiers de la structure ne se glissent pas dans l'explorateur, et un dossier déplacé ou renommé quand même revient à sa place, avec un avis : `0. Journal`, `1. Projets`, `2. Dossiers`, `3. Ressources` et `Idées`, `4. Archives`, `5. Contacts`, `Personnes` et `Organisations`, `À classer`, `Pièces jointes`, `Portulan` et ses dossiers, `Système`. Les notes, et les sous-dossiers que vous créez, restent libres.
- **Barre d'état**, en bas à droite : le pictogramme et le numéro de version ouvrent un menu : **Lisez-moi**, **Mises à jour** (le journal des modifications, avec en haut l'état de la mise à jour), **Réglages**, puis **Afficher le dossier** ou **Masquer le dossier**. Le dossier `Portulan` est masqué dans l'explorateur de fichiers, sauf si vous l'affichez; ce choix est gardé dans la case **Dossier Portulan visible** (`portulan_visible`) de `Portulan/Réglages`, masquée dans la note.
- **Titre des notes** : le pictogramme de Portulan précède le titre. Une note gérée par Portulan porte plutôt une bannière, en haut : « Fichier géré par Portulan. Ne pas modifier. », ou, pour la note `Réglages`, « Fichier utilisé par Portulan. Permet de modifier les réglages. ».
- **Menus** : chaque menu a un titre gris et un **×** qui le ferme; un espace, sans trait, sépare ses groupes d'entrées. Le titre nomme l'objet; les entrées disent seulement l'action, sans le répéter (par exemple **Modifier** sous « Échéance »). Au clic droit sur une note ou un dossier, le titre est son nom; dans le texte d'une note, « Texte sélectionné » ou le nom de la note; sur une adresse web, son domaine; dans les menus des propriétés, le nom de la propriété. Le clic droit sur une note, ou sur un lien vers elle, offre toujours **Supprimer**. Sur les éléments de Portulan, le clic droit ouvre un menu qui leur est propre : une ligne du Journal, des Idées ou des notes récentes de l'Accueil, ou un lien vers une note, offre le menu de la note; une ligne des listes Avancement et Documents, un lien ou une colonne du tableau de bord, ses propres choix (voir [[#Avancement]], [[#Documents]] et le tableau de bord, plus bas). Ailleurs, aucun menu ne s'ouvre, sauf **Copier** quand du texte est sélectionné.
- **Onglets** : une note déjà ouverte n'est pas ouverte une deuxième fois : son onglet revient devant. Les options du clic droit **Ouvrir dans un nouvel onglet**, **Ouvrir vers la droite** et **Ouvrir dans une nouvelle fenêtre** l'ouvrent quand même. Le **+**, à droite des onglets, crée une note rapide dans `À classer`.
- **Notifications** : elles restent affichées jusqu'à ce qu'on les ferme, par le **×**.
- **Tableau de bord**, sous le titre d'une note de projet : état, échéance, priorité, prochain jalon et attentes, puis les liens vers OneDrive, Teams, les autres adresses en ligne (Infonuagique), Things, Zotero et GitHub, et les actions **Avancement**, **Documents**, **Espaces** et **Propriétés**. Il est verrouillé : on le met à jour par **Avancement** (voir [[#Avancement]]). Seul l'état s'ouvre d'un clic, en liste de valeurs; de même, dans les autres notes, l'état d'une idée et l'évaluation d'une ressource. Tout est visible : une valeur longue va à la ligne, et toutes les attentes paraissent, une par ligne; après le prochain jalon, « +2 » compte les jalons suivants, qui sont dans la section Avancement de la note. L'état a le pictogramme et la couleur de GitHub : À commencer, gris; En cours, vert; En attente, jaune; Terminé, violet; Annulé, gris. L'échéance paraît en jaune le jour même et en rouge une fois dépassée, comme dans les tableaux. Le panneau des propriétés y est masqué; **Propriétés** l'affiche, et on peut alors modifier les propriétés. Quand l'échéance est passée et que le projet n'est ni terminé ni annulé, l'état affiché devient **En retard**, en rouge, suivi de l'état inscrit, en gris; En retard n'est jamais inscrit dans la note. Un lien vers plusieurs adresses offre un menu, au clic comme au clic droit. Au clic droit, un lien offre **Ouvrir**, **Ouvrir sur le Web** (lien Teams), **Copier l'adresse** et, pour OneDrive, Teams, Infonuagique et GitHub, **Espaces**; l'échéance, la priorité et l'attente offrent **Modifier**, qui ouvre **Avancement**; le prochain jalon offre le même menu que dans la liste Avancement de la note : **Terminer**, **Modifier**, qui ouvre **Avancement** sur ce jalon, et **Retirer**; l'état, le même menu qu'au clic.
- **Tableau de bord des autres notes** : la même disposition, sous le titre de toute note d'un type de Portulan, avec ses propriétés principales. Note du jour : la date, et **Créer une rencontre**, **Créer un évènement**. Rencontre et réunion interne : la date et les participants. Duo : la date, la personne et la date de partage. Évènement : la date, la catégorie et l'organisateur. Contact : le poste, l'unité, l'organisation, les liens Courriel et Teams, et **Modifier**. Organisation : l'adresse, et **Modifier**. Dossier : la date de création et le lien Things. Ressource : l'évaluation et la date de création. Idée : le type, l'état et le projet lié, et **Transformer en projet**. Note à classer : la date de création. Toutes ont **Propriétés**. Une liste montre toutes ses valeurs. Les participants, les personnes d'un duo et l'organisateur sont des liens vers leur fiche, s'ils en ont une : au survol, une bulle donne le poste et l'unité.
- **Boutons**, sous les propriétés, ou actions du tableau de bord : chaque action paraît seulement dans le type de note et au moment où elle est possible.

| Note | Boutons | Voir |
| --- | --- | --- |
| Projet en cours | **Avancement**, **Documents** et **Espaces** | [[#Avancement]], [[#Documents]], [[#Espaces]] |
| Projet terminé ou annulé, encore dans `1. Projets` | **Archiver le projet** | [[04 Automatisations#Clôture\|Clôture]] |
| Projet de `4. Archives` | **Réactiver le projet** | [[04 Automatisations#Reprise\|Reprise]] |
| Idée | **Transformer en projet** | [[#Organisateur d'idées]] |
| Fiche de contact ou d'organisation | **Modifier** | [[#Contacts]] |
| Note du jour | **Créer une rencontre** et **Créer un évènement** | [[#Journal]] |

Ces actions paraissent aussi au clic droit sur la note, aux mêmes conditions : dans l'explorateur, sur un lien, sur une ligne de liste ou sur une rangée de tableau, page Archives comprise.
## Réglages
Vos réglages sont les propriétés de la note `Portulan/Réglages`, que l'installateur remplit. Ouvrez-la par le menu de la version, dans la barre d'état : voir [[#Interface]]. Sélectionnez ⓘ, au bout d'un réglage, pour lire sa description. Un réglage qui dépend d'une case paraît en retrait sous elle, seulement si elle est cochée. Une propriété que Portulan ne connaît pas est masquée.
| Groupe | Réglage | Effet |
| --- | --- | --- |
| Identité | **Propriétaire** | Votre prénom et votre nom, proposés en premier comme responsable d'un nouveau projet. Ils nomment aussi votre dossier dans le répertoire commun |
| Fonctionnalités | **Suivi des projets** | Envoie les métadonnées de vos notes de projet au tableau de suivi : voir [[03 Suivi et partage]] |
| | **Gestionnaire de tâches** | Voir [[#Tâches]] |
| | **Gestionnaire de contacts** | Voir [[#Contacts]] |
| | **Organisateur d'idées** | Voir [[#Organisateur d'idées]] |
| | **Menus des propriétés** | Voir [[#Menus des propriétés]] |
| | **Note du jour au démarrage** | Ouvre la note du jour au démarrage d'Obsidian, et la crée au besoin |
| | **Développement** | Sur Mac, avec le **Dossier de développement** et le **Compte GitHub** : voir [[04 Automatisations#Fonctions de développement\|Fonctions de développement]] |
| Listes personnalisables | **Rôles de projet** | Rôles proposés par le menu du rôle des notes de projet, dans l'ordre de la liste |
| | **Types d'idées** | Voir [[#Organisateur d'idées]] |
| Intégrations | **OneDrive** | Voir [[04 Automatisations]] |
| | **Ouvrir Teams dans l'application** | Les liens Teams ouverts par Portulan, dans les documents et le tableau de bord, s'ouvrent dans l'application Teams plutôt que sur le Web. <kbd>Option</kbd>-clic (<kbd>Alt</kbd>-clic sous Windows) ouvre toujours le Web |
| | **Things**, **Zotero** | Voir [[04 Automatisations]] |
| Clôture des projets | **Archivage**, **Suppression des espaces**, **Suppression OneDrive**, **Suppression Zotero** | Voir [[04 Automatisations]] |
## Classement
Si le classement PARA est choisi à l'installation, le coffre suit cette méthode, qui range les notes selon l'action à faire, et non selon leur sujet ([Forte Labs, « The PARA Method »](https://fortelabs.com/blog/para/)). PARA est l'acronyme de « Projects », « Areas », « Resources » et « Archives »; « Areas » devient ici « dossiers ». Ne renommez pas les dossiers : les modèles en dépendent.
| Dossier | Contenu | Exemple |
| --- | --- | --- |
| `À classer` | Notes pas encore classées | |
| `0. Journal` | Notes du jour, rencontres et évènements. Masqué dans l'explorateur : la page Journal y mène | |
| `1. Projets` | Travail avec une fin prévue | `Rapport d'impact psychiatrie` |
| `2. Dossiers` | Responsabilité continue, sans fin prévue | `CoP droit d'auteur` |
| `3. Ressources` | Documentation et sujets d'intérêt. Le sous-dossier `Idées` est masqué dans l'explorateur : la liste des idées y mène | `Guide outils visualisation` |
| `4. Archives` | Terminé, annulé ou mis de côté | `Affiches guerre` |
| `5. Contacts` | Une fiche par personne, dans `Personnes`, et par organisation, dans `Organisations`; consultées par la page Contacts | |
| `Portulan` | Lisez-moi, réglages, tableaux, modèles et script de suivi. Masqué dans l'explorateur : le menu de la version, dans la barre d'état, l'affiche | |

Un projet vise un résultat et a une fin prévue, par exemple « passage de Circé à OJS 3.5 » : il apparaît dans le tableau de suivi. Un dossier est une responsabilité sans fin prévue, par exemple « CoP droit d'auteur » : il n'apparaît pas dans le tableau. En cas de doute, créez la note dans `À classer` et classez-la plus tard.
Une note créée par <kbd>Ctrl</kbd>+<kbd>N</kbd> ou par le **+** des onglets arrive dans `À classer`, avec sa date de création et le type « à classer ». Déposez-la ensuite dans `0. Journal`, `1. Projets`, `2. Dossiers`, `3. Ressources` ou `5. Contacts` : la fenêtre de création du type s'ouvre, préremplie avec son nom, et la note reçoit les propriétés et les sections du dossier. Son texte est conservé, sous les propriétés. Une note à classer n'offre ni le bouton **Ajouter une propriété** ni la commande du même nom : le modèle du dossier fixe ses propriétés au classement. Dans `0. Journal`, une fenêtre demande d'abord si la note devient une rencontre ou du contenu à ajouter au journal d'une date; dans le second cas, la note vidée est mise à la corbeille. **Annuler** la renvoie dans `À classer`.
## Journal
La page Journal réunit les notes du jour, les rencontres, les évènements, les duos et les réunions internes. Elle s'ouvre par l'icône **Journal**, un parchemin, à droite du champ **Rechercher**, en haut de l'explorateur de fichiers.
- Les années sont des onglets, avec leur nombre de notes. L'année en cours est sélectionnée à l'ouverture.
- Les mois sont des sections, du plus récent au plus ancien. Un mois de plus de huit notes en montre huit; **Afficher les autres notes** montre le reste.
- Chaque ligne montre le nom complet de la note, avec sa date `AAAA-MM-JJ`, et son type. Sélectionnez-la pour ouvrir la note; <kbd>Ctrl</kbd>+clic l'ouvre dans un nouvel onglet. Le clic droit offre les mêmes choix que sur un lien : nouvel onglet, vers la droite, nouvelle fenêtre, **Renommer** et **Supprimer**.

La page se met à jour dès qu'une note du journal est créée, renommée ou supprimée.
## Nommage
- Donnez un nom court, avec une majuscule initiale, sans tiret ni deux-points. Placez le mot principal d'abord, par exemple `Atelier de transcription` ou `Intégration Kerko`.
- Commencez le nom d'une rencontre ou d'un évènement par sa date, au format `AAAA-MM-JJ`.
- Ne donnez jamais le même nom à deux notes, même dans des dossiers différents.
- Renommez ou déplacez une note dans Obsidian seulement, par un clic droit → **Renommer**. Un renommage fait hors d'Obsidian brise les liens vers la note.
## Menus des propriétés
Dans le panneau des propriétés, un clic sur la valeur du type, de l'état, de la priorité, du volet, du secteur, des collaborateurs internes des participants, dans un duo ou une réunion interne, ou du type et du projet ou dossier, dans une idée, ouvre un menu, avec une coche devant la valeur actuelle. Dans les tableaux Projets et Projets communs, pour vos propres projets, un clic sur l'état, la priorité, le volet ou le secteur ouvre le même menu. Ce menu exige que la case **Menus des propriétés** (`menus_proprietes`) de `Portulan/Réglages` soit cochée, ce qu'elle est par défaut. Le rôle d'une note de projet a aussi son menu, avec la liste **Rôles de projet** (`roles`) des Réglages. La commande « Modifier une propriété » offre les mêmes choix. Le nom d'une personne qui a une fiche de contact devient un lien.
## Avancement
La section « Avancement » d'une note de projet liste les jalons à venir, triés par date, puis, repliés sous **Complétés**, ceux atteints : sélectionnez **Complétés** pour les afficher. Le prochain jalon est le premier à venir; le tableau de bord le montre, avec ses attentes. Dans la fenêtre, il est sous **Courant**, et les autres jalons à venir, sous **Suivants**.
1. Dans la note de projet, sélectionnez **Avancement**, dans le tableau de bord, ou un jalon de la liste. Vous pouvez aussi appuyer sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>A</kbd>, ou lancer « Avancement » dans la palette de commandes.
2. Modifiez au besoin l'état, l'échéance ou la priorité.
3. Pour planifier un jalon, inscrivez dans l'encadré **Ajouter** sa date, obligatoire, et son texte, sous **Jalon**.
4. Dans le même encadré, inscrivez au besoin sous **Attente** ce que vous attendez des autres pour le jalon **Courant**. Sous le jalon **Courant**, cochez chaque attente reçue.
5. Sélectionnez **Enregistrer**, ou appuyez sur <kbd>Entrée</kbd>. Pour ajouter un autre jalon, rouvrez la fenêtre. Quand le prochain jalon est franchi, sélectionnez plutôt **Terminer** : il reçoit une coche, avec ses attentes, et le jalon suivant devient le prochain.

La date de mise à jour devient celle du jour. Un projet passé à Terminé ou Annulé peut ensuite être archivé : voir [[04 Automatisations#Clôture|Clôture]]. L'archivage et la réactivation ajoutent un jalon atteint. Pour inscrire après coup un jalon atteint, appuyez sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>H</kbd>, ou lancez « Ajouter un jalon » dans la palette de commandes.

Pour corriger, rouvrir ou retirer un jalon, ouvrez **Avancement**, sélectionnez **···** au bout de sa ligne, puis **Modifier**, **Rouvrir** ou **Retirer**. Les jalons terminés sont sous **Complétés**. Une attente a le même menu : **Modifier** ou **Retirer**. **Modifier** place le jalon ou l'attente dans l'encadré du bas, sous « Modifier « … » », comme dans la fenêtre **Documents** : corrigez-le, puis sélectionnez **Mettre à jour**; **Annuler la modification** revient à **Ajouter**. Les changements s'appliquent à **Mettre à jour**. Les jalons restent dans la note : ils ne deviennent pas des tâches dans Things. Dans la note, la liste est verrouillée : ni un clic ni le clavier n'y changent le texte. Un lien `[[…]]` dans un jalon s'ouvre d'un clic.

Dans la note, le clic droit sur un jalon offre ces choix sans ouvrir la fenêtre : **Terminer**, pour le jalon courant, **Rouvrir**, pour un jalon complété, **Modifier**, qui ouvre **Avancement** sur ce jalon, et **Retirer**, en rouge. Le changement s'applique tout de suite; après **Retirer**, l'avis offre **Annuler**.

Au démarrage, la section « Historique » et le tableau « Avancement » des notes de projet deviennent cette liste, et la liste de liens de « Documents », celle des documents. Une section rédigée autrement, ou celle d'une note partagée, reste telle quelle.
## Documents
1. Dans la note de projet, sélectionnez **Documents**, dans le tableau de bord. Vous pouvez aussi appuyer sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>D</kbd>, ou lancer « Documents » dans la palette de commandes.
2. Dans l'encadré **Ajouter**, inscrivez le titre et l'adresse du document et, au besoin, sa description, puis sélectionnez **Ajouter**, ou **Enregistrer** si la note a déjà des documents.
3. Les documents de la note sont sous **Joint** (**Joints** à partir de deux). Pour en modifier un, sélectionnez **···** au bout de sa ligne, puis **Modifier** : ses champs prennent la place de l'encadré **Ajouter**, sous « Modifier « … » ». Corrigez-les, puis sélectionnez **Enregistrer**; **Annuler la modification** revient à **Ajouter**. Pour en retirer un, sélectionnez **···**, puis **Retirer**, et enfin **Enregistrer**. Pour changer leur ordre, glissez un document par sa poignée, au début de sa ligne, ou sélectionnez **···**, puis **Monter**, **Descendre** ou **Mettre en tête**; le nouvel ordre s'applique à **Enregistrer**.

Le document s'ajoute à la liste de la section « Documents » de la note, créée au besoin avant l'Avancement : son titre à gauche, sa description à droite. Un clic l'ouvre. Un document de votre OneDrive, synchronisé sur l'ordinateur, s'ouvre dans son application, par exemple Word ou draw.io, et ses modifications s'enregistrent dans OneDrive. Un lien Teams s'ouvre dans l'application Teams, selon le réglage **Ouvrir Teams dans l'application**. <kbd>Option</kbd>-clic (<kbd>Alt</kbd>-clic sous Windows) ouvre plutôt la version web. Les autres adresses s'ouvrent dans le navigateur. L'adresse peut aussi être celle d'un fichier de l'ordinateur, en `file://`. Le dossier OneDrive du projet est dans la propriété **Infonuagique** (`dossiers_en_ligne`).

Chaque document montre son type, dans la liste et dans la fenêtre **Documents** : un pictogramme au début de la ligne et une étiquette après le titre (Word, Excel, PowerPoint, PDF, Markdown, draw.io, Image, Dossier, Teams, GitHub, Vidéo, Page web…). Portulan le déduit de l'adresse : l'extension du fichier d'abord, sinon le service.

Sous les documents, le groupe « Ressources rattachées au projet » liste les notes de `3. Ressources` et les évènements dont la propriété **Projet** (`projet`) mène à ce projet, avec leur type. Il se met à jour de lui-même; on n'y glisse rien et on n'y retire rien : c'est la ressource qui choisit son projet. Un projet actif sans section « Documents » la reçoit quand une ressource s'y rattache.

Au clic droit sur un document de la liste, comme au menu **···** de la fenêtre **Documents** : **Ouvrir**, **Ouvrir sur le Web** (document de votre OneDrive ou lien Teams), **Copier l'adresse**, **Monter**, **Descendre** et **Mettre en tête**, qui s'appliquent tout de suite, **Modifier**, qui ouvre la fenêtre **Documents** sur ce document, et **Retirer**, en rouge, qui s'applique tout de suite; l'avis qui suit offre **Annuler**. Dans la liste aussi, une poignée paraît à gauche d'un document au survol : glissez-le à sa nouvelle place, et l'ordre s'enregistre tout de suite. <kbd>Échap</kbd> annule le déplacement.
## Espaces
La fenêtre « Espaces » réunit les adresses des espaces d'un projet : son dossier OneDrive, son équipe Teams et son répertoire GitHub. Le tableau de bord les présente ensuite sous leur nom.
1. Dans la note de projet, sélectionnez **Espaces**, dans le tableau de bord. Vous pouvez aussi lancer « Espaces » dans la palette de commandes.
2. Cochez les espaces voulus : **OneDrive**, **Teams** ou **GitHub**. Sous chacun, collez son adresse URL. Pour un dossier OneDrive ou un répertoire GitHub qui n'existe pas encore, choisissez plutôt de le créer, quand ces automatisations sont activées.
3. Sélectionnez **Enregistrer**.

Décocher un espace retire son lien de la note; rien n'est supprimé. Ce que l'archivage fait de chaque espace : voir [[04 Automatisations#Espaces ajoutés après la création]].
## Contacts
Avec le gestionnaire de contacts, case **Gestionnaire de contacts** (`contacts_actif`) de `Portulan/Réglages`, les champs de personnes des fenêtres proposent les fiches de `5. Contacts` pendant la saisie. Chaque nom choisi devient une pastille, et un nom absent s'ajoute par « Ajouter « … » ». Dans **Organisateur** (évènement) et **Demandeur** (projet), les organisations sont aussi proposées, et un nom absent s'ajoute par « Ajouter « … » comme personne » ou « … comme organisation ».
- Un nom sans fiche reçoit une fiche dans `5. Contacts`, marquée « À vérifier » jusqu'à ce que vous en cochiez la case. Une organisation va dans `Organisations`, sans courriel ni lien Teams.
- Une fiche de personne a un prénom et un nom (propriétés `prenom` et `nom`); la fenêtre **Créer une personne** les demande séparément, et la note se nomme « Prénom Nom ».
- Pour créer des fiches à partir d'une liste collée de Teams ou d'Outlook, sélectionnez la liste, puis appuyez sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>C</kbd>. Une fiche existante reçoit seulement le courriel qui lui manque.
- Pour importer des contacts, lancez « Importer des contacts (vCard) » dans la palette de commandes. Une fiche existante est seulement complétée.
- Pour remplir ou corriger une fiche, sélectionnez **Modifier**, dans son tableau de bord. La fenêtre présente le prénom, le nom, le poste, l'unité, l'organisation, le courriel et le téléphone d'une personne, ou l'adresse d'une organisation. Le lien Teams suit le courriel. Changer le prénom ou le nom renomme la note, et ses liens suivent.
- La section « Historique » d'une fiche commence par sa création; sa vérification ou son import s'y ajoutent.
- Placez le pointeur de la souris sur le nom d'une personne qui a une fiche, dans le texte d'une note, ses propriétés ou un tableau : après une demi-seconde, une bulle montre son poste et son unité. Au clavier, elle paraît quand le lien reçoit le focus.

Sans le gestionnaire de contacts, le nom d'une personne s'inscrit dans un champ libre.
## Contacts et Archives
Les pages Contacts et Archives s'ouvrent par **Consulter**, dans le ruban. Chacune présente un tableau, avec au-dessus une barre comme celle des tableaux Projets : à gauche, le nombre de résultats; à droite, le champ **Rechercher** et les boutons **Trier** et **Filtrer**, que suit le nombre de filtres actifs. La recherche ignore les accents et les majuscules.
- **Contacts** (avec le gestionnaire de contacts) : les personnes, en « Nom, Prénom », et les organisations; colonnes Nom (avec le pictogramme d'une personne ou d'une organisation), Poste, Unité, Organisation et Projets actifs : le premier projet, par ordre alphabétique, et « +N », qui ouvre un menu avec les autres. Le tableau est trié par nom de famille; **Trier** offre aussi **Prénom** (une organisation se classe sur son nom). **Filtrer** : **Type**, **Unité** et **Organisation**. La recherche porte aussi sur le courriel et la section « À retenir ». Au clic droit : **Écrire**, **Teams** et **Copier le courriel**. **Nouveau**, au bout de la barre, comme dans les tableaux Projets, ouvre la fenêtre **Créer une personne** ou **Créer une organisation**.
- **Archives** : les projets de `4. Archives`; colonnes Projet, État, Clôture (date de l'archivage) et Dossier (le dossier de `2. Dossiers` auquel le projet était rattaché), de la clôture la plus récente à la plus ancienne. **Filtrer** : **État**, **Année** et **Dossier**.
- Un clic sur un en-tête trie par cette colonne; un second clic inverse l'ordre. Un clic sur un nom ouvre la note; <kbd>Ctrl</kbd>-clic (<kbd>⌘</kbd>-clic sur Mac), dans un nouvel onglet. Chaque rangée tient sur une ligne, comme dans les tableaux Projets : un texte trop long finit par « … », et le pointeur posé dessus le montre en entier. **Trier** offre aussi chaque colonne, en ordre croissant ou décroissant. Quand une recherche ou un filtre est actif, **Effacer les filtres** les retire tous.
## Organisateur d'idées
L'organisateur d'idées garde vos idées dans `3. Ressources/Idées`, une note par idée. Il s'active par la case **Organisateur d'idées** (`idees_actif`) de `Portulan/Réglages`.
1. Sélectionnez l'icône **Idées** du ruban, puis **Créer**, ou appuyez sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>I</kbd>. Pour partir d'un texte, sélectionnez-le, puis faites un clic droit → **Créer une idée** : le texte préremplit l'intitulé.
2. Inscrivez l'intitulé, choisissez l'état et, au besoin, un type et une description, puis sélectionnez **Créer**. Le champ **Type** propose la liste **Types d'idées** (`types_idees`) des Réglages; un nouveau type s'y ajoute. La description s'agrandit vers le bas; <kbd>Maj</kbd>+<kbd>Entrée</kbd> passe à la ligne. La note d'idée est créée sans quitter la note ouverte.
3. Pour voir vos idées, sélectionnez l'icône **Idées** du ruban, une ampoule, puis **Liste**. La liste présente chaque idée, de la plus récemment modifiée à la plus ancienne, avec son type, son état et sa date de modification. Le clic droit sur une idée offre les mêmes choix que dans la page Journal. Le tableau des idées, `Idées.base`, avec le projet ou le dossier lié, s'ouvre par le sélecteur rapide (<kbd>Ctrl</kbd>+<kbd>O</kbd>). Pour lier une idée à un projet ou à un dossier, ou changer son type, ouvrez sa note et cliquez sur la valeur de **categorie** ou de **lien**, dans les propriétés.
4. Quand une idée devient un projet, ouvrez sa note, puis sélectionnez **Transformer en projet**, sous les propriétés. Le projet est créé avec le nom de l'idée, et l'idée reste, renommée « nom (idée) », à l'état Retenue, avec le lien vers le projet. Si vous donnez un autre nom au projet, l'idée garde le sien. Une idée abandonnée se supprime.
## Tâches
Avec le gestionnaire de tâches, case **Gestionnaire de tâches** (`taches_actives`) de `Portulan/Réglages`, les nouvelles notes de projet ont une section « Tâches » et les notes du jour, leurs listes de tâches, gérées par le module Tasks. La note `Échéances`, dans le menu **Consulter** du ruban, réunit vos projets actifs et vos tâches.
- <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>T</kbd> : modifier une tâche.
- <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>F</kbd> : marquer une tâche comme faite.

Décochez **Gestionnaire de tâches** (`taches_actives`) si vous gérez vos tâches dans une autre application.
