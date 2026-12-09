---
description: Automatisations à la création, à la clôture, à la reprise et à la suppression d'un projet : OneDrive, Zotero, archivage, réactivation et, sur Mac, Things et dossier de code.
---
## Introduction
Portulan relie une note de projet à ses espaces de travail : dossier OneDrive, collection Zotero et, sur Mac, projet Things et dossier de code. Chaque automatisation s'active dans la note `Portulan/Réglages`; l'installateur règle les principales. Une automatisation désactivée ne crée, ne déplace ni ne supprime rien.
| Moment | Automatisation | Réglage |
| --- | --- | --- |
| Création | Dossier OneDrive du projet | **OneDrive** (`onedrive_actif`), avec **Dossier OneDrive sur cet ordinateur** (`dossier_onedrive`) et **Adresse web des Documents OneDrive** (`adresse_onedrive`) pour le lien |
| Création | Collection Zotero du projet | **Zotero** (`zotero_actif`) |
| Création, sur Mac | Projet Things | **Things** (`things_actif`) |
| Création, sur Mac | Dossier de code et répertoire GitHub | **Développement** (`dev`) : voir [[#Fonctions de développement]] |
| Clôture | Archivage du projet et de ses espaces | **Archivage** (`archivage_actif`) |
| Reprise | Réactivation du projet et de ses espaces | **Archivage** (`archivage_actif`) |
| Suppression | Suppression des espaces du projet | **Suppression OneDrive** (`suppression_onedrive`), **Suppression Zotero** (`suppression_zotero`), et **Suppression des espaces** (`suppression_active`) sur Mac |
## Création
Dans la fenêtre « Créer un projet », la section **Intégrations** offre les automatisations activées.
- **Répertoire** : **OneDrive** crée le dossier du projet, du même nom, dans le dossier PARA correspondant de OneDrive. **Teams** et **Aucun** n'en créent aucun; l'adresse de l'équipe Teams s'ajoute ensuite par **Espaces**. Si le réglage **Adresse web des Documents OneDrive** (`adresse_onedrive`) est rempli, la propriété `dossiers_en_ligne` reçoit l'adresse web du dossier; le lien fonctionne une fois le dossier envoyé par OneDrive, quelques secondes à quelques minutes plus tard. Une note de dossier reçoit aussi son dossier OneDrive.
- **Zotero** : la case crée la collection du projet sous la collection « 1. Projets » et remplit la propriété `zotero`. Zotero 10 ou plus récent est requis. Sous Windows, Zotero doit être ouvert; sur Mac, Portulan l'ouvre au besoin.
- **Things**, sur Mac : le projet Things, du même nom, est créé dans le domaine de son dossier; la propriété `taches` y mène, et les notes du projet Things contiennent le lien vers la note de projet dans Obsidian. Ensuite, dans **Avancement**, l'échéance du projet devient la date limite du projet Things. Un jalon n'est pas une tâche : les jalons restent dans la section « Avancement » de la note, et Things contient seulement des tâches. Pour les projets Things créés avant Portulan 2026.12.12, lancez une fois « Ajouter le lien vers la note aux projets Things » dans la palette de commandes : le lien vers la note s'ajoute à la fin des notes de chaque projet Things qui ne l'a pas encore. Un projet Things terminé n'est pas touché. À la fin, un avis donne le nombre de projets mis à jour et les notes sans projet Things.
- **GitHub**, sur Mac, en mode développeur : la case crée le dossier de code du projet dans le **Dossier de développement** (`dossier_developer`) et, si le **Compte GitHub** (`github_proprietaire`) est rempli, un répertoire GitHub privé. Voir [[#Fonctions de développement]]. L'outil `gh` de GitHub doit être installé et connecté.
## Clôture
Quand l'état d'un projet passe à Terminé ou Annulé, la fenêtre « Archivage du projet » propose de l'archiver. **Plus tard** laisse la note en place, avec le bouton **Archiver le projet** sous ses propriétés. **Archiver** :
- déplace la note et son dossier OneDrive dans `4. Archives`; l'adresse de la propriété **Infonuagique** et les liens de la section « Documents » qui mènent au dossier suivent;
- déplace la collection Zotero sous la collection « 4. Archives »;
- sur Mac, marque le projet Things comme terminé ou annulé, et déplace le dossier de code dans `_archives`, s'il n'a aucun fichier non validé ni aucun commit non envoyé;
- avec la case **Archiver GitHub**, met le répertoire GitHub en lecture seule. Pour annuler : **Settings**, section « Danger Zone », **Unarchive this repository**;
- si le projet a une équipe Teams, rappelle de l'archiver dans Teams, dans la fenêtre puis dans un avis qui l'ouvre : Portulan n'agit pas dans Teams.

Le projet reste dans le tableau de suivi : voir [[03 Suivi et partage#Clôture|Clôture]].
## Reprise
Pour reprendre un projet archivé, ouvrez sa note, dans `4. Archives`, puis sélectionnez **Réactiver le projet**, sous ses propriétés. Choisissez son nouvel état, puis sélectionnez **Réactiver** :
- la note et son dossier OneDrive reviennent dans `1. Projets`, avec les adresses qui mènent au dossier, et l'Avancement reçoit un jalon atteint;
- la collection Zotero revient sous la collection « 1. Projets »;
- sur Mac, le dossier de code revient de `_archives`; le projet Things est à rouvrir dans Things;
- avec la case **Désarchiver GitHub**, le répertoire GitHub redevient modifiable.
## Suppression
Après la suppression d'une note de projet, la fenêtre « Suppression des espaces du projet » liste les espaces qui existent encore. Aucune case n'est cochée par défaut.
1. Cochez les espaces à supprimer.
2. Sélectionnez **Supprimer**. **Annuler** conserve tous les espaces.

- Les dossiers vont à la corbeille, et le projet Things à la corbeille de Things.
- La collection Zotero est supprimée, mais ses documents restent dans la bibliothèque.
- Rien n'est supprimé dans Teams.
- Sur Mac, en mode développeur, seul un répertoire GitHub du **Compte GitHub** (`github_proprietaire`) est offert. Sa suppression demande une autorisation, à donner une fois par poste dans le Terminal : `gh auth refresh -s delete_repo`. GitHub conserve un répertoire supprimé pendant 90 jours : **Settings**, **Repositories**, **Deleted repositories**.
- Si vous supprimez plusieurs notes à la fois, aucune fenêtre ne s'ouvre.
## Espaces ajoutés après la création
La fenêtre **Espaces** d'un projet (voir [[02 Fonctionnalités#Espaces]]) ajoute un espace oublié ou créé ailleurs. Ce que l'archivage, la réactivation et la suppression en font dépend de l'espace, non de la façon dont l'adresse a été ajoutée :
- **OneDrive** : ces automatisations cherchent le dossier `1. Projets/<nom de la note>`, ou `4. Archives/<nom de la note>`, dans le dossier OneDrive de cet ordinateur. Un dossier à cet endroit, au nom exact de la note, est traité; un dossier placé ailleurs, ou d'un autre nom, reste un lien. L'adresse suit le dossier seulement si c'est celle que Portulan calcule d'après l'**Adresse web des Documents OneDrive**; un lien de partage ne change pas.
- **GitHub**, sur Mac, en mode développeur : avec l'adresse du répertoire, l'archivage offre **Archiver GitHub**, la réactivation **Désarchiver GitHub**, et la suppression offre de le supprimer s'il appartient au **Compte GitHub**. Le dossier de code est retrouvé dans le **Dossier de développement** d'après le nom de la note ou celui du répertoire.
- **Teams** : Portulan n'agit pas dans Teams. L'archivage rappelle d'archiver l'équipe, avec un lien qui l'ouvre. Les liens Teams s'ouvrent dans l'application Teams, sauf si le réglage **Ouvrir Teams dans l'application** est décoché.
## Fonctions de développement
Sur Mac seulement. Les installateurs ne les offrent pas, et la case **Développement** (`dev`) de `Portulan/Réglages` est décochée par défaut. Tant qu'elle l'est, les réglages **Dossier de développement** et **Compte GitHub** sont masqués dans la note et n'ont aucun effet.

1. Dans `Portulan/Réglages`, sous « Fonctionnalités », cochez **Développement**. La fenêtre « Configurer le développement » s'ouvre.
2. Inscrivez le **Dossier de développement**, le dossier des projets de code, par exemple `~/Developer`.
3. Pour les répertoires GitHub, inscrivez le **Compte GitHub**, le compte ou l'organisation qui les reçoit. L'outil `gh` de GitHub doit être installé et connecté.
4. Sélectionnez **Activer**. **Annuler** décoche la case.

Avec le développement activé, la fenêtre « Créer un projet » offre la case **GitHub**; l'archivage déplace le dossier de code dans `_archives` et offre d'archiver le répertoire GitHub; la réactivation les ramène; la suppression d'un projet les offre aussi.
