---
description: "Suivi et partage des projets : tableau de suivi, propriétés des projets, notes partagées, synchronisation et données partagées."
---
## Introduction
La note de projet est la source du suivi. Ses propriétés alimentent le tableau de suivi, `Projets communs`, qui réunit les projets de tous les utilisateurs. Les fiches de vos collègues s'y lisent seulement; vos propres projets s'y modifient, et c'est leur note qui change : voir [[#Tableau]].
### Principe
Chaque utilisateur écrit ses notes dans son propre coffre Obsidian.
1. Il crée une note de projet dans la fenêtre « Créer un projet ».
2. Le script de suivi copie les propriétés partagées de la note dans un fichier de métadonnées.
3. Git envoie ce fichier au répertoire GitHub commun, privé, et récupère ceux des autres utilisateurs.
4. Le tableau de suivi, `Projets communs`, affiche les projets de tous les utilisateurs.

Les notes partagées passent par le même répertoire : notes de projet, notes de duo et notes de réunion interne. Le script insère le texte reçu dans la note de chaque destinataire.
### Rôles
| Rôle | Responsabilités |
| --- | --- |
| Utilisateur | Écrit ses notes de projet, de duo et de réunion interne |
| Responsable | Crée la note de projet. Seul à en modifier les propriétés |
| Collaborateur interne | Reçoit une copie de la note de projet et y ajoute son texte |
| Gestionnaire | Participe à chaque duo |
| Preneur de notes | Écrit le compte rendu de la réunion interne, à tour de rôle |
| Personne-ressource | Assure la maintenance de Portulan, soutient les utilisateurs et gère l'organisation GitHub : voir [[06 Dépannage#Contact\|Contact]] |
## Créer un projet
1. Sélectionnez **Créer** → **Projet**.
2. Inscrivez le nom, puis remplissez les sections :
	- **Suivi** : état, priorité et échéance, obligatoires, puis **Inclure**, sous « Statistiques », si le projet compte dans les statistiques;
	- **Classement** : volet, choisi d'avance d'après le réglage **Volet**, secteur et dossier;
	- **Contacts** : responsable et demandeur (obligatoire), avec votre nom en premier dans chaque liste;
	- **Intégrations** : dossier OneDrive, collection Zotero ou dossier de code, selon vos réglages : voir [[04 Automatisations]].
3. Sélectionnez **Créer**. La note est créée dans le dossier des projets, et le script crée son fichier de métadonnées dans `Portulan/Commun/Membres/‹Prénom Nom›`.

Pour partager un projet, inscrivez ensuite vos collègues dans la propriété **Collaborateurs internes** de la note : voir [[#Collaboration]].

Une idée devient un projet par le bouton **Transformer en projet** de sa note : voir [[02 Fonctionnalités#Organisateur d'idées|Organisateur d'idées]].
## Propriétés
La colonne « Partagé » indique les propriétés envoyées au tableau de suivi.
| Propriété | Contenu | Partagé |
| --- | --- | --- |
| nom de la note | Nom du projet | Oui |
| `etat` | Une valeur de la liste des états : voir [[#Valeurs communes]] | Oui |
| `priorite` | De 1 à 6, obligatoire : voir [[#Valeurs communes]] | Oui |
| `echeance` | Date `AAAA-MM-JJ` | Oui |
| `commentaire` | Texte libre, lu par tous : voir [[#Règles]] | Oui |
| `volet`, `secteur` | Une valeur des réglages communs, ou aucune | Oui |
| `stats_rcs` | Statistiques internes : case cochée, le projet compte dans les statistiques | Oui |
| `responsable` | Un seul nom | Oui |
| `collaborateurs_rcs` | Collaborateurs internes : utilisateurs qui reçoivent la note | Oui |
| `bibliothecaire_disciplinaire` | Un nom, ou aucun | Oui |
| `mois` | Mois actifs : voir [[#Mois actifs]] | Oui |
| `source` | Chemin de la note, ajouté par le script | Oui |
| `dossier` | Une note de `2. Dossiers` | Non |
| `objectif` | Texte libre | Non |
| `dossiers_en_ligne`, `zotero`, `code`, `taches` | Liens vers les espaces du projet, remplis à la création | Non |
| `metadonnees_partagees` | Case cochée : le projet apparaît au tableau de suivi | Non |

Pour mettre à jour l'état, l'échéance, la priorité et les jalons, sélectionnez **Avancement**, dans le tableau de bord de la note : voir [[02 Fonctionnalités#Avancement|Avancement]]. Pour modifier une autre propriété, utilisez son menu : voir [[02 Fonctionnalités#Menus des propriétés|Menus des propriétés]].
### Valeurs communes
Les états, les libellés des priorités, les volets et les secteurs sont propres à chaque équipe. Ils se trouvent dans la note `Portulan/Commun/Réglages communs`, et leur sens, dans le README du répertoire GitHub commun. Toute note de projet a une priorité, de 1 à 6.

La même note nomme les personnes : **Équipe interne** (`equipe_interne`), dans l'ordre de la prise de notes, **Gestionnaire** (`gestionnaire`) et **Hors rotation** (`hors_rotation`). Collaborateurs internes et participants sont choisis dans l'équipe interne.
### Mois actifs
Le tableau compte une colonne par mois de l'année de suivi. Le script coche le mois courant à chaque modification d'une note à l'état En cours. Une case cochée le demeure, même si l'état change. Pour cocher un autre mois, ajoutez-le à la propriété `mois`, au format `AAAA-MM`.
## Clôture
Pour clore un projet, passez son état à Terminé ou Annulé. L'archivage, s'il est activé, est décrit dans [[04 Automatisations#Clôture|Automatisations]] : si vous le remettez à plus tard, le bouton **Archiver le projet** reste sous les propriétés de la note, et dans son menu, au clic droit. Pour reprendre un projet archivé, voir [[04 Automatisations#Reprise|Reprise]].

Le projet reste dans le tableau. La vue principale, nommée d'après l'année de suivi, le montre seulement si sa note a été modifiée pendant cette année; les vues « Par responsable », « Par volet », « Par secteur » et « Kanban par état » montrent tous les projets clos.
## Suppression
Supprimer une note de projet met son fichier de métadonnées à la corbeille : le projet disparaît du tableau. La suppression de ses espaces est décrite dans [[04 Automatisations#Suppression|Automatisations]].
## Effets sur le fichier de métadonnées
| Action sur la note | Effet |
| --- | --- |
| Modifier une propriété | Fichier mis à jour |
| Modifier le texte seulement | Aucun |
| Renommer la note | Fichier renommé |
| Déplacer la note dans `4. Archives` | Aucun |
| Réactiver le projet | Fichier mis à jour : nouvel état |
| Décocher `metadonnees_partagees` ou supprimer la note | Fichier mis à la corbeille : le projet disparaît du tableau |
## Règles
- Corrigez la note de projet, jamais le fichier de métadonnées ni le tableau : la mise à jour suivante effacerait la correction.
- Donnez un nom unique à chaque projet. Pour deux notes du même nom, le script avertit et ne modifie rien.
- N'inscrivez rien de confidentiel dans `commentaire` : tous les utilisateurs le lisent, et il reste dans l'historique de GitHub.
- N'inscrivez rien de privé dans une note partagée. Gardez vos réflexions dans une note privée ou dans la section « Notes » de la note de réunion.
- Ne modifiez rien dans `Portulan/Commun`.
- N'ajoutez pas `Portulan` aux « Fichiers exclus » d'Obsidian : le tableau n'afficherait plus aucun projet.
## Notes partagées
![[notes partagées dans Portulan.png]]

Trois types de notes sont partagés : la note de projet, la note de duo et la note de réunion interne. Dans les trois cas :
- chaque modification est envoyée quelques secondes plus tard, sans intervention de votre part;
- le texte des autres apparaît dans vos sections, sous le vôtre, précédé d'une étiquette à leur prénom. Il n'est pas modifiable;
- un point, dans l'explorateur de fichiers, signale le nouveau texte, jusqu'à l'ouverture de la note;
- une ligne d'état, sous les propriétés, indique avec qui la note est partagée et qui n'a pas encore d'accès.

Dans un duo ou une réunion, un repère à droite de chaque titre indique où va la section. Les propriétés se modifient, **Participants** par son menu, mais on n'en ajoute pas.
### Collaboration
Les collaborateurs s'inscrivent dans la propriété **Collaborateurs internes** de la note, ou dans la fenêtre « Ajouter au suivi ». Une note de projet qui a des collaborateurs internes est partagée avec eux, propriétés et texte compris, chiffrée pour eux seuls. Chaque collaborateur en reçoit une copie à la synchronisation suivante. Le projet apparaît une seule fois dans le tableau.
- Seul le responsable modifie les propriétés. Dans la copie, une modification locale des propriétés serait remplacée. La ligne d'état nomme le responsable.
- Si le collaborateur a déjà une note du même nom, un avis lui demande de la renommer.
### Duos
Un duo est une rencontre entre la personne gestionnaire, nommée dans les réglages communs, et un participant, choisi dans l'équipe interne. Chacun écrit sa note, envoyée à l'autre, chiffrée pour eux seuls.
1. Sélectionnez **Créer** → **Rencontre**.
2. Dans « Particularité », choisissez Duo.
3. Choisissez la date. Une date passée est refusée. Gestionnaire seulement : choisissez le participant.
4. Sélectionnez **Créer**, puis écrivez sous « Agenda ».

La note `AAAA-MM-JJ ‹Prénom›` est rangée avec la note du jour de sa date; sans note du jour, dans le dossier `Rencontres`. Elle a trois sections, toutes partagées : « Agenda », « Projets en cours » et « Notes ». Dans la note du participant, « Projets en cours » a un titre par projet en cours; dans celle de la gestionnaire, la section est vide. Changer le participant envoie la note à la nouvelle personne.
### Réunion interne
Chaque utilisateur écrit dans sa propre note de réunion. Ses sections partagées sont lisibles par tous, en clair.
1. Sélectionnez **Créer** → **Rencontre**.
2. Dans « Particularité », choisissez Réunion interne.
3. Choisissez la date. Les réunions à venir déjà commencées sont proposées en premier : la même date rouvre la note, qui peut donc être préparée d'avance.
4. Sélectionnez **Créer**.

La note `AAAA-MM-JJ ‹nom de l'équipe›` est rangée comme une note de duo. Le nom de l'équipe est la propriété `nom_equipe` des Réglages communs, par exemple « RCS »; sans elle, la note s'appelle `AAAA-MM-JJ équipe`. Sa propriété **Participants** (`participants`) reprend l'équipe interne; tous les utilisateurs reçoivent toutefois la note. Le jour de la réunion, son lien apparaît aussi dans « Activités de la journée », dans la note du jour.
| Section | Partage | Contenu |
| --- | --- | --- |
| Points d'information | Partagée | Vos annonces |
| Tour de table | Partagée | Un titre par projet en cours |
| Compte rendu | Partagée | Celui du preneur de notes seulement |
| Notes | Privée | Vos notes personnelles |

Le preneur de notes change à chaque date, dans l'ordre de **Équipe interne**, sauf **Hors rotation**. La ligne d'état et le repère du compte rendu le nomment.
## Synchronisation
Le module Git envoie vos fichiers au démarrage d'Obsidian, puis toutes les dix minutes, et récupère ceux des autres chaque minute. Chaque envoi contient votre nom et votre courriel.

Pour lancer une synchronisation immédiate, sélectionnez l'icône **Synchroniser**, en bas du ruban de gauche, ou utilisez le raccourci <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>S</kbd> (<kbd>⌥ ⌘ S</kbd> sur Mac). Portulan met alors à jour les fichiers de métadonnées de toutes vos notes de projet, les envoie et récupère ceux des autres. Le résultat s'affiche dans une notification. Synchronisez après un changement fait hors d'Obsidian, par exemple dans l'Explorateur de fichiers.
## Notes existantes
Une note de projet créée avant l'installation n'apparaît pas dans le tableau.
1. Ouvrez la note, puis lancez « Ajouter au suivi » dans la palette de commandes (<kbd>Ctrl</kbd>+<kbd>P</kbd>).
2. Vérifiez les valeurs, préremplies avec celles de la note, puis sélectionnez **Ajouter au suivi**.
3. Refaites ces étapes pour chaque note de projet, puis sélectionnez l'icône **Synchroniser** du ruban de gauche.
## Tableau
Le tableau de suivi, `Projets communs`, s'ouvre par l'icône **Consulter** du ruban.
- Sélectionnez le nom de la vue, en haut à gauche, pour afficher la liste des vues.
- Un clic sur un projet ouvre sa note, si elle est dans votre coffre; sinon, son fichier de métadonnées.
- L'état paraît comme dans le tableau de bord de la note. L'échéance du jour paraît en jaune. Une échéance dépassée paraît en rouge, et l'état devient « En retard ».
- Pour vos propres projets, un clic sur l'état, la priorité, le volet ou le secteur ouvre leur menu, un clic sur l'échéance ouvre une fenêtre de date, et la case **Statistiques internes** se coche : la note du projet change, puis sa fiche. Les rangées de vos collègues se lisent seulement.
- **Nouveau** ouvre la fenêtre Créer un projet.
- Une icône signale un commentaire : survolez-la pour le lire.
- Le bouton **Résultats** exporte les données en CSV.
- Un tri ou un filtre ne s'applique qu'à votre coffre.

| Vue | Contenu |
| --- | --- |
| Tableau ‹année› | Vue principale : projet, statistiques, priorité, personnes, volet, secteur, état, échéance et commentaire |
| Mois actifs | Une colonne par mois de l'année de suivi, et nombre de mois actifs |
| Par responsable, Par volet, Par secteur | Projets regroupés, avec leur nombre |
| Actifs ce mois-ci | Projets dont le mois courant est coché |
| Priorités 1 et 2 à venir | Priorités 1 et 2 ni terminées ni annulées, triées par échéance |
| Statistiques internes | Projets comptés dans les statistiques |
| Mises à jour récentes | Les trente projets modifiés le plus récemment |
| Kanban par état | Une colonne par état |
## Données partagées
Seul le dossier `Portulan/Commun` est envoyé au répertoire GitHub. Le reste du coffre n'est jamais envoyé. Le répertoire est hébergé par GitHub, hors de l'Université, et tous les utilisateurs y ont accès en lecture. Il contient :
- les propriétés partagées des notes de projet : voir la colonne « Partagé » des [[#Propriétés|propriétés]];
- le nom et le courriel de chaque utilisateur, inscrits dans chacun de ses envois;
- la clé publique de chaque utilisateur;
- le texte des notes de réunion interne, sauf leur section « Notes », en clair;
- le texte des notes de projet partagées et des notes de duo, chiffré pour leurs seuls destinataires (AES-256 et RSA-2048).
