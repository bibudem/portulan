---
description: "Migration des blocs-notes OneNote vers Obsidian avec le module Importer."
---
## Introduction
La migration de OneNote est facultative. Le module Importer, publié par Obsidian, effectue la conversion sans modifier OneNote ([Obsidian, « Import from Microsoft OneNote »](https://obsidian.md/help/import/onenote)). Importez tout dans un dossier d'attente, puis classez peu à peu. Il faut OneNote pour Windows, l'application de Microsoft 365 : l'application Mac et l'ancienne application Windows 10 ne conviennent pas.
## Exportation
Retirez d'abord le mot de passe des sections protégées : sinon, l'importation les ignore. Pour chaque bloc-notes :
1. Ouvrez le bloc-notes dans OneNote.
2. Sélectionnez **Fichier** → **Exporter**.
3. Choisissez **Bloc-notes**, puis le format **Bloc-notes OneNote (\*.onepkg)**.
4. Sélectionnez **Exporter**, puis choisissez l'emplacement.
## Importation
1. Ouvrez **Paramètres** → **Modules complémentaires** → **Parcourir**, puis installez et activez **Importer**.
2. Ouvrez Importer depuis la palette de commandes.
3. Dans **File format**, choisissez **Microsoft OneNote (.one, .onepkg)**, puis les fichiers `.onepkg`.
4. Dans **Output folder**, entrez `+ À classer/import OneNote`.
5. Sélectionnez **Import**, vérifiez l'aperçu, puis sélectionnez de nouveau **Import**.
6. Comparez trois ou quatre pages dans OneNote et dans Obsidian : texte, tableaux, images et sous-pages. Une section absente est souvent protégée par un mot de passe ou se trouve dans la corbeille de OneNote.
## Classement
Pendant la transition, gardez OneNote en lecture seule et n'y supprimez rien. Classez ensuite le contenu de `+ À classer/import OneNote` à votre rythme :
- projet en cours : `1. Projets`;
- responsabilité continue : `2. Dossiers`;
- documentation : `3. Ressources`;
- contenu terminé : `4. Archives/OneNote`.
