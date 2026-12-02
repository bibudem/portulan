---
description: Passerelle, recherche, création guidée des notes, repères de Portulan (ruban, barre d'état, menus, onglets, boutons), classement PARA, nommage, menus des propriétés, jalons, contacts, organisateur d'idées et tâches.
---
## Passerelle
La Passerelle est la page d'accueil de Portulan. Elle s'ouvre au démarrage d'Obsidian, devant le journal du jour, et dans tout nouvel onglet (<kbd>Ctrl</kbd>+<kbd>T</kbd>). Pour y revenir, sélectionnez l'icône **Passerelle** du ruban, le gouvernail, ou appuyez sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>0</kbd>. Elle offre :
- la recherche dans le coffre : voir [[#Recherche]];
- les boutons **Journal**, **Projet** et **Explorer**;
- les cinq dernières notes ouvertes, avec leur type et leur date de modification.
## Recherche
Le module Omnisearch cherche dans le nom et le contenu des notes, et classe les résultats par pertinence. Il remplace la recherche d'Obsidian.
1. Dans la Passerelle, sélectionnez le champ de recherche. Ailleurs, appuyez sur <kbd>Ctrl</kbd>+<kbd>Maj</kbd>+<kbd>O</kbd> ou <kbd>Ctrl</kbd>+<kbd>Maj</kbd>+<kbd>F</kbd>.
2. Tapez votre recherche : les résultats se déroulent sous le champ.
3. Choisissez une note avec ↑ et ↓, puis appuyez sur <kbd>Entrée</kbd>. <kbd>Échap</kbd> ou le **×** ferme la recherche.

<kbd>Ctrl</kbd>+<kbd>O</kbd> ouvre toujours le sélecteur rapide d'Obsidian, qui cherche dans le nom des notes seulement.
## Menu Créer
Créez vos notes à l'aide du menu **Créer** : l'icône du ruban qui montre le pictogramme de Portulan et un +. Chaque entrée ouvre une seule fenêtre, puis crée la note; **Annuler** n'en crée aucune. Une entrée apparaît seulement si son modèle existe dans le coffre.
| Entrée | Raccourci | Remarque |
| --- | --- | --- |
| Journal quotidien | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>1</kbd> | Ouvre celui d'aujourd'hui. Il s'ouvre aussi au démarrage d'Obsidian, derrière la Passerelle, sauf si la case **Journal quotidien au démarrage** (`journal_quotidien_au_demarrage`) de `Portulan/Réglages` est décochée |
| Rencontre | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>2</kbd> | Sert aussi au duo et à la réunion interne, au moyen du champ « Particularité » : voir [[03 Suivi et partage#Notes partagées\|Notes partagées]] |
| Évènement | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>3</kbd> | |
| Projet | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>4</kbd> | Voir [[03 Suivi et partage#Créer un projet\|Créer un projet]] |
| Dossier | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>5</kbd> | Avec une note de projet ouverte, propose d'y ranger le projet |
| Ressource | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>6</kbd> | Avec une note de projet ouverte, le projet est prérempli |
| Contact | **Personne** : <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>7</kbd><br>**Organisation** : <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>8</kbd> | Sous-menu **Personne** ou **Organisation**. Avec une note de projet ouverte, propose d'ajouter la personne au projet, avec son rôle; avec une rencontre ouverte, aux participants |
| Idée | <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>I</kbd> | Avec l'organisateur d'idées : voir [[#Organisateur d'idées]] |

La commande « Créer une note Portulan » ouvre le même menu. La palette de commandes, <kbd>Ctrl</kbd>+<kbd>P</kbd>, permet de trouver toute commande par son nom. Un clic droit sur un dossier → **Nouvelle note** ouvre la fenêtre du modèle de ce dossier. Dans les fenêtres, un champ obligatoire porte un astérisque rouge.
## Repères de Portulan
- **Ruban de gauche** : l'icône **Créer** (le pictogramme de Portulan et un +) ouvre le menu Créer; l'icône **Explorer** (une longue-vue sur une carte) ouvre Projets, Projets communs, Échéances et, avec l'organisateur d'idées, Idées; l'icône **Passerelle** (un gouvernail) ramène la Passerelle. L'icône **Synchroniser** est en bas du ruban : voir [[03 Suivi et partage#Synchronisation|Synchronisation]].
- **Barre d'état**, en bas à droite : le pictogramme et le numéro de version ouvrent un menu : **Accueil**, **Journal des modifications**, **Réglages**, puis **Afficher Portulan** ou **Masquer Portulan**. Le dossier `Portulan` est masqué dans l'explorateur de fichiers, sauf si vous l'affichez; ce choix est gardé dans la case **Dossier Portulan visible** (`portulan_visible`) de `Portulan/Réglages`, masquée dans la note.
- **Titre des notes** : le pictogramme de Portulan précède le titre. Une note gérée par Portulan porte plutôt une bannière, en haut : « Fichier géré par Portulan. Ne pas modifier. », ou, pour la note `Réglages`, « Fichier utilisé par Portulan. Permet de modifier les réglages. ».
- **Menus** : chaque menu a un titre gris et un **×** qui le ferme. Au clic droit sur une note ou un dossier, le titre est son nom.
- **Onglets** : une note déjà ouverte n'est pas ouverte une deuxième fois : son onglet revient devant. Les options du clic droit **Ouvrir dans un nouvel onglet**, **Ouvrir vers la droite** et **Ouvrir dans une nouvelle fenêtre** l'ouvrent quand même. Le **+**, à droite des onglets, crée une note rapide dans `+ À classer`.
- **Notifications** : elles restent affichées jusqu'à ce qu'on les ferme, par le **×**.
- **Boutons**, sous les propriétés : chaque bouton paraît seulement dans le type de note et au moment où son action est possible.

| Note | Boutons | Voir |
| --- | --- | --- |
| Projet en cours | **Ajouter au suivi**, tant que le projet n'est pas suivi; **Ajouter un jalon** | [[03 Suivi et partage#Notes existantes\|Notes existantes]], [[#Jalons]] |
| Projet terminé ou annulé, encore dans `1. Projets` | **Archiver le projet** | [[04 Automatisations#Clôture\|Clôture]] |
| Projet de `4. Archives` | **Réactiver le projet** | [[04 Automatisations#Reprise\|Reprise]] |
| Idée | **Transformer en projet** | [[#Organisateur d'idées]] |
## Classement
Si le classement PARA est choisi à l'installation, le coffre suit cette méthode, qui range les notes selon l'action à faire, et non selon leur sujet ([Forte Labs, « The PARA Method »](https://fortelabs.com/blog/para/)). PARA est l'acronyme de « Projects », « Areas », « Resources » et « Archives »; « Areas » devient ici « dossiers ». Ne renommez pas les dossiers : les modèles en dépendent.
| Dossier | Contenu | Exemple |
| --- | --- | --- |
| `+ À classer` | Notes pas encore classées | |
| `0. Journal` | Journaux quotidiens et rencontres | |
| `1. Projets` | Travail avec une fin prévue | `Rapport d'impact psychiatrie` |
| `2. Dossiers` | Responsabilité continue, sans fin prévue | `CoP droit d'auteur` |
| `3. Ressources` | Documentation et sujets d'intérêt | `Guide outils visualisation` |
| `4. Archives` | Terminé, annulé ou mis de côté | `Affiches guerre` |
| `5. Contacts` | Une fiche par personne, dans `Personnes`, et par organisation, dans `Organisations` | |
| `Portulan` | Accueil, réglages, tableaux, modèles et script de suivi. Masqué dans l'explorateur : le menu de la version, dans la barre d'état, l'affiche | |

Un projet vise un résultat et a une fin prévue, par exemple « passage de Circé à OJS 3.5 » : il apparaît dans le tableau de suivi. Un dossier est une responsabilité sans fin prévue, par exemple « CoP droit d'auteur » : il n'apparaît pas dans le tableau. En cas de doute, créez la note dans `+ À classer` et classez-la plus tard.
Une note créée par **Nouvelle note** ou par le **+** des onglets arrive dans `+ À classer`, avec sa date de création et le type « à classer ». Déposez-la ensuite dans `0. Journal`, `1. Projets`, `2. Dossiers`, `3. Ressources` ou `5. Contacts` : la fenêtre de création du type s'ouvre, préremplie avec son nom, et la note reçoit les propriétés et les sections du dossier. Son texte est conservé, sous les propriétés. Une note à classer n'offre ni le bouton **Ajouter une propriété** ni la commande du même nom : le modèle du dossier fixe ses propriétés au classement. Dans `0. Journal`, une fenêtre demande d'abord si la note devient une rencontre ou du contenu à ajouter au journal d'une date; dans le second cas, la note vidée est mise à la corbeille. **Annuler** la renvoie dans `+ À classer`.
## Nommage
- Donnez un nom court, avec une majuscule initiale, sans tiret ni deux-points. Placez le mot principal d'abord, par exemple `Atelier de transcription` ou `Intégration Kerko`.
- Commencez le nom d'une rencontre par sa date, au format `AAAA-MM-JJ`.
- Ne donnez jamais le même nom à deux notes, même dans des dossiers différents.
- Renommez ou déplacez une note dans Obsidian seulement, par un clic droit → **Renommer**. Un renommage fait hors d'Obsidian brise les liens vers la note.
## Menus des propriétés
Dans le panneau des propriétés, un clic sur la valeur du type, de l'état, de la priorité, du volet, du secteur, des collaborateurs internes ou, dans un duo ou une réunion interne, des participants ouvre un menu, avec une coche devant la valeur actuelle. Ce menu exige que la case **Menus des propriétés** (`menus_proprietes`) de `Portulan/Réglages` soit cochée, ce qu'elle est par défaut. Le rôle d'une note de projet a aussi son menu, avec la liste **Rôle de projet** (`roles`) des Réglages. La commande « Modifier une propriété » offre les mêmes choix. Le nom d'une personne qui a une fiche de contact devient un lien.
## Jalons
La section « Historique » d'une note de projet est un tableau « Date | Jalon ». Elle est créée au premier jalon.
1. Dans la note de projet, sélectionnez **Ajouter un jalon**, sous les propriétés. Vous pouvez aussi appuyer sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>H</kbd>, ou lancer « Ajouter un jalon » dans la palette de commandes.
2. Inscrivez le jalon, par exemple « Rencontre de lancement ». Changez la date au besoin.
3. Sélectionnez **Ajouter**.

La rangée s'insère selon l'ordre chronologique. L'archivage d'un projet ajoute aussi un jalon. Pour corriger une rangée, modifiez-la dans le tableau.
## Contacts
Avec le gestionnaire de contacts, case **Gestionnaire de contacts** (`contacts_actif`) de `Portulan/Réglages`, les champs de personnes des fenêtres proposent les fiches de `5. Contacts` pendant la saisie. Chaque nom choisi devient une pastille, et un nom absent s'ajoute par « Ajouter « … » ».
- Un nom sans fiche reçoit une fiche dans `5. Contacts`, marquée « À vérifier » jusqu'à ce que vous en cochiez la case.
- Pour créer des fiches à partir d'une liste collée de Teams ou d'Outlook, sélectionnez la liste, puis appuyez sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>C</kbd>. Une fiche existante reçoit seulement le courriel qui lui manque.
- Pour importer des contacts, lancez « Importer des contacts (vCard) » dans la palette de commandes. Une fiche existante est seulement complétée.

Sans le gestionnaire de contacts, le nom d'une personne s'inscrit dans un champ libre.
## Organisateur d'idées
L'organisateur d'idées garde vos idées dans `3. Ressources/Idées`, une note par idée. Il s'active par la case **Organisateur d'idées** (`idees_actif`) de `Portulan/Réglages`.
1. Sélectionnez **Créer** → **Idée**, ou appuyez sur <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>I</kbd>. Pour partir d'un texte, sélectionnez-le, puis faites un clic droit → **Ajouter une idée** : le texte préremplit l'intitulé.
2. Inscrivez l'intitulé, choisissez l'état et, au besoin, une description, puis sélectionnez **Ajouter**. La note d'idée est créée sans quitter la note ouverte.
3. Pour voir vos idées, sélectionnez l'icône **Explorer** du ruban, puis **Idées**.
4. Quand une idée devient un projet, ouvrez sa note, puis sélectionnez **Transformer en projet**, sous les propriétés. Le projet est créé avec le nom de l'idée, et l'idée reste, renommée « nom (idée) », à l'état Retenue, avec le lien vers le projet. Si vous donnez un autre nom au projet, l'idée garde le sien. Une idée abandonnée se supprime.
## Tâches
Avec le gestionnaire de tâches, case **Gestionnaire de tâches** (`taches_actives`) de `Portulan/Réglages`, les nouvelles notes de projet ont une section « Tâches » et les journaux quotidiens, leurs listes de tâches, gérées par le module Tasks. La note `Échéances`, dans `Portulan/Tableaux`, réunit vos projets actifs et vos tâches.
- <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>T</kbd> : modifier une tâche.
- <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>F</kbd> : marquer une tâche comme faite.

Décochez **Gestionnaire de tâches** (`taches_actives`) si vous gérez vos tâches dans une autre application.
