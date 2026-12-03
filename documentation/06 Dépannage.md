---
description: Problèmes connus, solutions et contact.
---
## Introduction
Redémarrez d'abord Obsidian : plusieurs réglages prennent effet seulement au lancement.
## Modules complémentaires
Vous pouvez ajouter d'autres modules complémentaires et changer le thème et les raccourcis. Trois modules font fonctionner Portulan : ne modifiez pas leurs réglages.
- Templater : exécute les modèles de note et le script de suivi, dont le menu **Créer**.
- Git : envoie et récupère les fichiers du dossier `Portulan/Commun`.
- Omnisearch : recherche dans le coffre, depuis l'Accueil, le champ en haut de l'explorateur de fichiers ou au clavier.

Dans le dossier `Portulan`, modifiez seulement la note `Réglages`. Le dossier est masqué dans l'explorateur de fichiers : ouvrez `Réglages` par le menu de la version, en bas à droite, ou sélectionnez **Afficher Portulan** dans ce menu.
## Note vide
Une note créée par le menu **Créer** reste vide, sans propriétés : Templater n'est pas activé. Effectuez l'étape 2 du [[01 Installation#Premier lancement|premier lancement]], puis créez la note de nouveau.
## Commandes absentes
L'icône **Créer** est absente du ruban, et les commandes de Templater et de Git sont introuvables : Obsidian est en mode restreint. Dans **Paramètres** → **Modules complémentaires**, désactivez le **mode restreint**.
## Projet absent
Un projet n'apparaît pas au tableau de suivi, dans votre coffre ou dans celui d'un autre utilisateur.
1. Vérifiez que la propriété `metadonnees_partagees` de la note est cochée.
2. Dans `Portulan/Réglages`, vérifiez que **Suivi des projets** (`suivi_actif`) est coché et que **Responsable** (`responsable`) contient votre nom.
3. Dans **Paramètres** → **Templater**, vérifiez que **Enable startup templates** est activé, puis redémarrez Obsidian.
4. Si seul un autre utilisateur ne voit pas le projet, sélectionnez l'icône **Synchroniser** du ruban de gauche, puis demandez-lui d'en faire autant.
5. Si le projet n'apparaît toujours pas, écrivez à la personne-ressource : voir [[#Contact]].
## Tableau périmé
Le tableau affiche d'anciennes valeurs pour l'un de vos projets : sélectionnez l'icône **Synchroniser** du ruban de gauche.
## Bouton absent
Un bouton paraît sous les propriétés seulement quand son action est possible : voir [[02 Création des notes#Repères de Portulan|Repères de Portulan]].
- **Ajouter au suivi** : la case **Suivi des projets** (`suivi_actif`) de `Portulan/Réglages` est cochée, et le projet n'est pas encore suivi. Pour une note hors du dossier des projets, lancez « Ajouter au suivi » dans la palette de commandes.
- **Archiver le projet** et **Réactiver le projet** : la case **Archivage** (`archivage_actif`) est cochée, sur ordinateur.
- **Transformer en projet** : la case **Organisateur d'idées** (`idees_actif`) de `Portulan/Réglages` est cochée, et l'idée n'est pas encore passée au projet.
## Entrée de menu revenue
Après une mise à jour d'Obsidian, une entrée que Portulan retire des menus peut réapparaître, ou les entrées de Portulan peuvent passer à la fin du menu. Rien n'est brisé : la correction vient avec une prochaine version de Portulan.
## Erreurs Git
| Message | Cause | Action |
| --- | --- | --- |
| « Git is not ready » | Le module ne trouve pas le répertoire | Redémarrez Obsidian. Sinon, voir [[#Contact]] |
| « Authentication failed » | La connexion à GitHub a expiré | Lancez **Git: Commit-and-sync** dans la palette de commandes, puis reconnectez-vous |
| « Cannot run git command » | Git est absent du poste | Voir [[#Contact]] |
| « Automatic merge failed » | Le même fichier a été modifié à deux endroits | Ne modifiez rien. Voir [[#Contact]] |
| « cannot lock ref » | Deux envois simultanés | Aucune : la synchronisation suivante règle le problème |
| « Hors ligne. La synchronisation reprendra d'elle-même. » | Aucun réseau | Aucune : elle reprend au retour du réseau |
## Doublons
- Un avis signale deux notes de projet du même nom, et le script ne modifie rien : renommez l'une des deux.
- Le tableau montre deux groupes pour un même état, par exemple `en cours` et `En cours` : corrigez l'état dans la note selon la liste des réglages communs : voir [[03 Suivi et partage#Valeurs communes|Valeurs communes]].
## Liens brisés
La note a été renommée hors d'Obsidian. Redonnez-lui son ancien nom dans l'Explorateur de fichiers, puis renommez-la dans Obsidian.
## Note supprimée
Le module Récupération de fichier conserve les versions antérieures de chaque note. Une note supprimée se trouve dans la corbeille de l'ordinateur.
## Contact
Écrivez à Hugo Bernier ([hugo.bernier@umontreal.ca](mailto:hugo.bernier@umontreal.ca)), bibliothécaire à l'expérience numérique en recherche. Précisez dans votre message :
- ce que vous avez fait;
- le résultat attendu;
- le résultat obtenu;
- le texte exact du message d'erreur.
## Déclaration de l'utilisation de l'IAg
L'équipe Recherche et communication savante a conçu et testé Portulan. Elle déclare avoir utilisé Claude Opus 5.5, d'Anthropic ([claude.ai](https://claude.ai/)), comme assistant pour rédiger le code des scripts, réviser la documentation et concevoir le logo.
## Licence
Sauf mention contraire, le contenu de cette documentation est mis à disposition selon les termes de la [Licence Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/deed.fr).
