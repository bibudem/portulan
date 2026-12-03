<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/png/portulan-banniere-accueil-transparente-sombre.png">
  <img alt="Portulan : guidez vos notes, pilotez vos projets" src="logo/png/portulan-banniere-accueil-transparente.png">
</picture>

# Portulan pour Obsidian

Portulan est une configuration d'Obsidian : suivi et partage des projets, création guidée des notes et automatisation des flux de travail.

*Portulan est un projet développé à l'interne par l'équipe Recherche et communication savante (Direction de la recherche et des initiatives numériques) des Bibliothèques de l'Université de Montréal.*

La documentation des utilisateurs est dans `documentation/`, publiée dans la page Hélios « Portulan pour Obsidian ». Les données de suivi sont dans le répertoire commun, privé, de chaque équipe : elles ne figurent pas ici. Les règles de rédaction sont dans `guide-de-redaction.md`.

Portulan est générique : tout ce qui est propre à une équipe (listes de valeurs, libellés, conventions) vit dans sa configuration, dans son répertoire GitHub commun, et non dans `source/` ni dans la documentation d'Hélios.
## Installation

L'installateur Windows est joint à chaque [version](https://github.com/bibudem/portulan/releases) de ce répertoire. Le mode d'emploi est dans la page Hélios [Portulan pour Obsidian](https://helios.bib.umontreal.ca/books/8-experience-numerique-en-recherche/page/portulan-pour-obsidian).

Chaque version est immuable : une fois publiée, ni ses fichiers ni sa balise ne peuvent être modifiés. GitHub en produit une attestation, vérifiable avec [GitHub CLI](https://cli.github.com) :

```
gh release verify v‹version› --repo bibudem/portulan
gh release verify-asset v‹version› Portulan-‹version›.exe --repo bibudem/portulan
```
## Organisation
| Dossier | Contenu |
| --- | --- |
| `source/` | Source de Portulan : script de suivi, modèles, réglages, tableaux. Seulement les réglages dont Portulan a besoin |
| `outils/` | Production d'une version (`produire_tout.sh`), coffre d'essai (`installer_essai.sh`), installateur Windows (`inno/`), page Hélios |
| `documentation/` | Pages d'utilisation, publiées dans Hélios |
| `production/` | Produits de chaque version : configurations standard et minimale, paquet d'installation lu par la mise à jour sur Mac, installateur Windows compilé. Hors de GitHub : publiés dans les versions |
| `helios/`, `logo/` | Page Hélios produite, schémas, logo, police Mona Sans (`logo/police/`) |
| `documents/` | Documents internes du projet, hors de GitHub |
| `maintenance/` | Travail en cours et archives (anciens scripts, copies de sécurité), hors de GitHub |
## Structure du dossier Portulan (2026-11-28)
Dans `source/` et dans chaque coffre :
| Élément | Contenu |
| --- | --- |
| `Portulan/Lisez-moi.md` | Présentation de Portulan (« Accueil.md » avant le 2026-12-02), ouverte par le menu de la version, dans la barre d'état |
| `Portulan/Réglages.md` | Réglages de l'utilisateur, jamais remplacés par une mise à jour |
| `Portulan/Journal des modifications.md` | Changements de chaque version |
| `Portulan/Tableaux/` | `Projets.base`, `Projets communs.base`, `Échéances.md`, `Journal.md` et `Idées.md` (pages ouvertes par le ruban) |
| `Portulan/Machines/Modèles automatiques/Idée.md` | Note d'idée créée à la main dans `3. Ressources/Idées`; « Créer une idée » écrit la note elle-même |
| `Portulan/Modèles/` | Modèles insérés à la main (rencontre, évènement) |
| `Portulan/Machines/` | Script de suivi (`Script.md`), modèles automatiques, bannières, logos de l'Accueil, `Version.md`, clé privée. Caché dans l'explorateur |
| `Portulan/Commun/` | Copie du répertoire GitHub commun, `portulan-bibudem/commun-rcs` : `Membres/`, `Notes/`, `Projets/`, `Duos/`, `Réunions/`, `Réglages communs.md`. Absent de `source/` |

Contacts (2026-12-01) : `5. Contacts/Personnes` (fiches de contact, `type: contact`) et `5. Contacts/Organisations` (`type: organisation`, modèle automatique `Organisation.md` : `adresse`, `responsables`, `membres`). Le lien entre une personne et une organisation est inscrit dans l'organisation seulement. Menu **Créer** > **Contact** > **Personne** (⌥ ⌘ 7) ou **Organisation** (⌥ ⌘ 8).

Un coffre de l'ancienne structure (`Système/Portulan`, avant le 2026-11-28) est refusé par les scripts d'installation : sa migration est retirée depuis le 2026-11-29.
## Modifier Portulan
1. Modifiez `source/`.
2. Essayez dans un coffre d'essai, Obsidian fermé sur ce coffre : `outils/installer_essai.sh`.
3. Inscrivez le changement dans `source/Portulan/Journal des modifications.md`, sous « ## Prochaine version ». À la production, `produire_configuration.py` remplace ce titre par le numéro de la version.
4. Publiez la version : voir [Publier une version](#publier-une-version). La production s'arrête si `source/` contient une valeur propre à un poste.
## Publier une version

1. Produisez la version : `outils/produire_tout.sh`. Le script produit les configurations, les schémas et la page Hélios, puis copie le code de la page dans le presse-papiers.
2. Compilez l'installateur sous Windows : copiez le dossier du projet dans `Documents`, puis double-cliquez sur `outils\inno\compiler.cmd`. L'installateur `Portulan-‹version›.exe` apparaît dans le dossier `production` de la copie.
3. Publiez l'installateur dans ce répertoire : **Releases** → **Draft a new release**, balise `v‹version›`, titre « Portulan ‹version› », l'installateur en fichier joint, puis **Publish release**. La version est immuable : vérifiez le fichier avant de publier, puis vérifiez la version publiée avec `gh release verify`.
4. Si les schémas ont changé, copiez les images de `helios/github/` dans `.github/` du répertoire commun, puis envoyez-les.
5. Publiez la page Hélios : voir [Page Hélios](#page-hélios).
6. Annoncez la version aux utilisateurs, avec le résumé du journal des modifications.

La version suit le format `AAAA.M.CORRECTIF`, par exemple `2026.11.12` ([CalVer](https://calver.org)). Le correctif augmente à chaque production dans le mois et revient à 0 le mois suivant.

## Page Hélios

La documentation est une seule page, [Portulan pour Obsidian](https://helios.bib.umontreal.ca/books/8-experience-numerique-en-recherche/page/portulan-pour-obsidian), produite à partir de `documentation/`.

1. Une seule fois, installez le module Python `markdown` : `pip3 install markdown`.
2. Dans Hélios, ouvrez la page, sélectionnez **Éditer**, puis **Code source** (`<>`).
3. Remplacez tout le code par celui du presse-papiers, puis sélectionnez **Enregistrer la page**.

- Ne modifiez jamais la page dans Hélios : la publication suivante l'écrase.
- Ne la renommez pas : son adresse changerait, et les liens de l'Accueil, de l'installateur et des README se briseraient.
- La publication demande le droit de créer des images, car les images sont intégrées au code ([BookStack, « Prevented base64 extraction without permission »](https://gitea.soloconlinux.org.es/luisgulo/BookStack/commit/15d7161428832d2ebf12061f69fff780cdb10550)).

## Menus des propriétés

Les menus des propriétés reposent sur la structure du panneau des propriétés d'Obsidian, que son API publique ne documente pas. Après chaque mise à jour d'Obsidian, vérifiez-les :

1. Ouvrez une note de projet.
2. Sélectionnez la valeur de l'état. Le menu des états s'ouvre sous le champ, avec une coche devant la valeur actuelle. Appuyez sur Échap.
3. Sélectionnez le nom de la propriété État. Le menu d'Obsidian s'ouvre.

En cas d'échec, le menu ne s'ouvre plus, ou le message « les menus des propriétés ne reconnaissent plus le panneau d'Obsidian » apparaît. Les libellés français de `github-primer.css` disparaissent aussi. En attendant la correction, décochez `menus_proprietes` dans `Portulan/Réglages` : la saisie d'Obsidian revient, et la commande « Modifier une propriété » reste disponible.

Le code est dans le modèle de démarrage « Démarrage — modifier une propriété ». Il repère une propriété par les sélecteurs `.metadata-property[data-property-key]` et `.metadata-property-value`, puis ouvre le menu avec la classe `Menu` de l'API publique.
## Deuxième appareil
Tout utilisateur peut avoir un deuxième appareil synchronisé par Obsidian Sync. Pour Portulan, excluez `Portulan/Commun` de Sync sur chaque appareil, et copiez `.cle-privee.json` à la main : Sync ne copie pas les fichiers dont le nom commence par un point. Les étapes sont dans `documentation/01 Installation.md`, section « Deuxième appareil ».
### Réglages de Templater propres à l'appareil
Templater (2.27.0) garde trois réglages sur chaque appareil, hors d'Obsidian Sync, désactivés par défaut. Sans eux, les nouvelles notes restent vides et le script de Portulan ne démarre pas.
1. Ouvrez le coffre et laissez Obsidian Sync terminer : les réglages communs de Templater arrivent, dont le dossier exclu `Portulan`.
2. **Paramètres** → **Templater** : activez **Trigger Templater on new file creation**, puis **Enable startup templates**. Chaque fois, cochez **I understand the risks**, puis sélectionnez **Enable**.
3. Vérifiez que **Excluded folders** contient `Portulan` et que **Template folder location** est `Portulan/Modèles`. Si `Portulan` manque, ajoutez-le (**Add folder**) avant de continuer : sans lui, Templater exécute les modèles que Sync dépose et les met à la corbeille.
4. Redémarrez Obsidian.
## Modèles de notes
Les modèles de Portulan sont vides, à personnaliser (2026-11-27; minimalisme de Primer et de GitHub) :
- Ne mettez sous les propriétés que ce qui a une fonction : le bouton « Créer » de la note du jour, une bannière, et les tâches si `taches_actives` est coché (titre « Tâches » de la note de projet, listes de Tasks de la note du jour). Aucune puce, aucun titre, aucune phrase d'avance. « Notes », « Contenu », « Description » ou « En bref » ne disent rien : toute note contient des notes.
- Ne répétez pas une propriété dans le texte, par exemple la date.
- Placez le curseur sur la première ligne libre sous les propriétés, jamais dans les propriétés.
- N'écrivez que les propriétés remplies (fonction `sansVides` de `Script.md`); les autres s'ajoutent par « Ajouter une propriété ». Exception : `mois`, masquée et lue par le tableau de suivi. `metadonnees_partagees` est masquée.
- Tableaux des notes, d'après DataTable de Primer : pleine largeur du texte, police et taille du texte normal, alignés à gauche, en-tête semi-gras.
- Aucune section repliée à l'ouverture d'une note (2026-11-27).
- Propriétés compactes : libellés de 7 rem, rangées de 24 px, titre « Propriétés » masqué, « Ajouter une propriété » visible au survol; un filet fin sépare les propriétés du texte.
- Créez la section « Historique » au premier jalon seulement (projet archivé, fiche vérifiée), sous forme de tableau « Date | Jalon »; une ancienne liste y est convertie.
- Titres des notes avec les seuls styles de Primer, jamais sous la taille du texte : titre de la note et H1 en Title medium (20 px, semi-gras), H2 en Subtitle (20 px, normal), H3 à H6 en Title small (16 px, semi-gras); H1 et H2 avec leur filet, H6 en gris; le texte, 16 px (Body large, contenu Markdown), suit le réglage « Taille de police » d'Obsidian.
- Liens soulignés au survol seulement, comme sur GitHub, et en bleu partout : texte, tableaux, propriétés, chemin de l'en-tête (2026-12-03).
- Couleurs (2026-12-03) : le bleu est réservé aux liens. L'accent de l'interface est gris (contour du champ actif, case cochée, sélection, points « nouveau »); l'orange marque l'onglet actif et la note ouverte dans l'explorateur. Variables dans le bloc « Sans bleu » de `github-primer.css`.
- Affichez un avertissement par un bloc Portulan rendu en bannière (Banner de Primer), non par un encadré : un encadré placé en tête s'affiche en code quand le curseur y arrive.
- Une note qui a la bannière de Portulan n'a pas d'encadré qui redit son message (2026-11-29) : les fichiers de métadonnées n'ont plus d'encadré « Note ».
- Exceptions : les notes de réunion interne, de duo et les notes communes gardent leurs titres, qui servent au partage.

## Fenêtres de Portulan
Les fenêtres de Portulan ont le même style, la même organisation et la même taille. Le code des fenêtres est dans `source/Portulan/Machines/Script.md`. Les règles datent du 2026-11-26 et s'appuient sur [Primer, « Forms »](https://primer.style/product/ui-patterns/forms/).
### Taille et style
La taille et le style suivent ces règles :
- Donnez la même largeur à toutes les fenêtres : 600 px.
- Employez la même typographie dans toutes les fenêtres, d'après l'échelle de Primer, en rem (2026-11-27) :
  - titre de la fenêtre : Title medium, 1,25 rem, semi-gras;
  - titre de section : 0,875 rem, semi-gras, gris, sans ligne, comme le titre d'un menu (2026-12-03);
  - libellé : Body medium, 0,875 rem, semi-gras;
  - texte saisi, choix d'une liste, pastilles : Body medium, 0,875 rem, normal;
  - aide et messages : Caption, 0,75 rem.
- Définissez le style une seule fois, dans la feuille de style de `Script.md`. Aucune fenêtre n'a de style à elle.
### Titre et boutons
Le titre et les boutons suivent ces règles :
- Nommez une fenêtre de création « Créer un… » ou « Créer une… », non « Nouveau… ».
- Barre du titre sur le fond le plus foncé (bgColor-inset, celui de la barre des onglets), corps sur le fond des notes (bgColor-default), en thème sombre comme en thème clair; aucune ligne dans la fenêtre, sauf son contour (2026-12-03).
- Placez devant le titre le pictogramme de Portulan, avec un petit + pour une fenêtre « Créer… », « Ajouter… » ou « Importer… », en gris (fonction `dialogue`).
- Pictogrammes (2026-12-02) : ceux d'Iconoir 7.12.2 (iconoir.com, licence MIT), style simple et épuré, contours de 1,5; un seul par notion, objet `IC` de `Script.md` (ajoutés par `addIcon`, sous le nom `iconoir-…`) : Journal `open-book` (2026-12-03; `calendar` avant), rencontre `chat-lines`, duo `user-plus`, réunion interne `group`, note commune `share-android`, projet `ruler-combine`, dossier `folder`, ressource `bookmark`, évènement `presentation`, personne `user`, contact `user-circle`, organisation `building`, idée `light-bulb`, Idées › Créer `light-bulb-on`, liste `list`, jalon `triangle-flag`, à classer `mail-in`, Suivre `eye`, Lisez-moi `info-circle` (2026-12-03; `open-book` avant), Synchroniser `refresh-double`, fermer `xmark`. Créer : `page-edit` (2026-12-03); Créer › Projet `ruler-plus`, Créer › Note du jour `calendar-plus`; note du jour `calendar-check`; Suivre › Projets `ruler-combine`, Suivre › Échéances `timer`. Ruban : le logo de Portulan, en couleur et fixe (pas un bouton, `.portulan-ruban-logo`), en haut, 28 px; dessous, toutes les icônes en 20 px. Pour un nouveau pictogramme, prendre le SVG d'Iconoir (dossier `icons/regular` du paquet npm `iconoir`) et l'ajouter à l'objet `ICONOIR`.
- Nommez le bouton de création **Créer**.
- Ne placez aucune ligne au-dessus des boutons.
- Colorez en rouge la phrase d'introduction et le bouton d'une fenêtre qui supprime, comme la zone de danger de GitHub. Le titre reste de la couleur habituelle. Aucune case n'y est cochée au départ.
### Ordre des champs
Les champs suivent cet ordre :
1. Nom.
2. Date.
3. Classement : type, origine, catégorie, état, priorité, volet, secteur.
4. Liens : projet, dossier.
5. Contacts.
6. Options de création.

Le nom et la date restent en tête, même quand un autre champ décide des champs affichés. Exemple : « Particularité », dans « Créer une rencontre », est sous le nom et la date.
### Disposition
La disposition suit ces règles :
- Empilez les champs sur une seule colonne (2026-11-27). Primer : « Default to vertically stacked FormControls », et « Don't lay out forms that flow into columns just to reduce the vertical space used by the form ». La fenêtre défile au besoin. Exception (2026-12-01) : « Créer un projet » dispose chaque section sur deux colonnes (option de section `colonnes: 2`), sans section repliée.
- Placez le nom en tête, sur toute la largeur.
- Réunissez sous un titre de section les champs liés. Primer : « When there is a collection of closely related fields, they should be labeled and visually grouped together. » Une même sorte de champs porte le même titre dans toutes les fenêtres, même s'il n'y en a qu'un (cohérence, 2026-11-27) : les champs de personnes vont dans « Contacts ». Sections : « Créer un projet » : Suivi, Classement, Contacts, Intégrations; « Créer un évènement » : Classement, Contacts; « Créer une rencontre » : Liens, Contacts; « Créer une idée » : Suivi, Classement.
- Titre de section en gris, sans ligne (2026-12-03) : un espace de 12 px le sépare de la section précédente. Le titre de la fenêtre est plus grand que les titres de section.
- Donnez le même fond, la même bordure et les mêmes coins à tous les champs : listes déroulantes, textes, dates et listes de noms (Select et TextInput de Primer, 2026-11-27).
- Donnez toute la largeur à tous les champs (Primer : « fill the width of its parent »). Des largeurs variables ont été jugées peu jolies (2026-11-27).
- Laissez le même espace, 12 px, entre tous les champs (2026-11-27; 16 px auparavant).
- Ne mettez pas de case devant un champ de noms : un champ vide veut dire « aucun » (2026-11-27). Une case sert seulement à un oui ou non, comme « Statistiques internes », placée à la fin de la fenêtre, hors des sections, juste au-dessus des boutons. Dans « Créer un projet », la case **Inclure**, sous le titre « Statistiques », est dans la section Suivi (2026-12-01). Dans une section sur deux colonnes, une case est à la hauteur du champ voisin, et non de son libellé.
- Aucune section repliée dans les fenêtres (2026-12-02) : toutes les sections sont ouvertes, sans chevron. Les sections de personnes s'appellent « Contacts ». Un choix unique parmi peu d'options se fait par boutons ronds sur une ligne (« Particularité » de « Créer une rencontre »).
- Réunissez toutes les questions dans une seule fenêtre. Une fenêtre n'en ouvre pas une autre.
- Laissez à sa place un champ qui ne sert pas, et le griser. Un champ ne disparaît pas selon un choix fait plus bas.
### Listes déroulantes
Les listes déroulantes suivent ces règles :
- Présentez tout choix entre deux valeurs ou plus dans une liste déroulante, non par des boutons radio. Exception : un choix dont une option contient un calendrier.
- Présentez « Projet » et « Dossier » dans une liste déroulante, dans toutes les fenêtres.
- Placez « Oui » avant « Non ».
- Affichez « Choisir » au départ dans la liste d'un champ obligatoire.
- Affichez « Aucun » ou « Aucune » au départ dans la liste d'un champ facultatif. « Non précisée » et « Non définie » sont proscrits.
- N'écrivez pas « facultatif » dans un champ (2026-12-03) : un champ sans astérisque rouge est facultatif.
- Champs de personnes, module Contacts actif (réglage `contacts_actif`, 2026-11-27) : le champ « Rechercher ou ajouter » partout, sauf « Origine ». Chaque nom choisi est une pastille avec un ×, d'après TextInputWithTokens de Primer; les suggestions paraissent pendant la saisie; un nom absent s'ajoute par « Ajouter « … » ». Toutes les pastilles sont pareilles. Plusieurs noms, sauf « Responsable » (un seul). « Collaborateurs internes » a le même champ, avec les seuls noms de la liste **Équipe interne** de `Réglages communs.md`, sans ajout (2026-11-27). Liste collée (Teams, Outlook), puis ⌥ ⌘ C : « Nom <adresse> », adresses seules ou noms seuls, aperçu avec une case par personne; une fiche existante reçoit seulement le courriel qui lui manque. Import vCard : commande « Importer des contacts (vCard) »; une fiche existante est seulement complétée; une fiche importée porte une bannière verte de provenance, fermée par son ×. Chaque nom est inscrit en lien; un nom sans note reçoit une fiche dans `5. Contacts`, créée sans fenêtre, marquée d'un point jusqu'à son ouverture et d'un encadré « À vérifier » jusqu'à ce que sa case soit cochée.
- Champs de personnes, module Contacts inactif : n'offrez pas la liste de tous les contacts. Le nom d'une personne est inscrit dans un champ libre. Un nom qui a une note de contact est inscrit en lien.
### Cases
Les cases suivent ces règles :
- Regroupez les cases sous un titre de groupe.
- Placez une case par ligne.
- Centrez le libellé sur la case. Le libellé d'une case est plus petit que le titre du groupe.
- Placez l'aide en gris au bout de la ligne, non sous la case.
- Cachez un champ rarement rempli sous une case. Le champ apparaît quand la case est cochée.
### Libellés
Les libellés suivent ces règles :
- Employez un nom court, de trois mots au plus, sans question et sans répéter le titre de la fenêtre.
- Marquez un champ obligatoire d'un astérisque rouge. L'astérisque d'un champ grisé est retiré.
- Ajoutez une ligne d'aide seulement quand le libellé ne suffit pas.
- Employez « Nom » pour le champ du nom, et « Autre… » pour une valeur hors liste.
## Barre d'actions
Les boutons sous les propriétés d'une note (fonction `actionsDe` du script, depuis le 2026-11-29) : un bouton paraît seulement dans le type de note et au moment où son action est possible, en variante « Default » de Primer, et remplace l'entrée de menu de la même action. Les commandes de la palette et leurs raccourcis restent. Une note à bannière n'a pas de boutons. Exception (2026-12-01) : la note du jour a **Créer une rencontre** et **Créer un évènement**, à sa date. Les entrées du menu **Créer** restent : elles servent hors du journal.

## Interface (2026-12-01)
- **Ruban** : **Créer**, **Suivre** (« Explorer » avant le 2026-12-02) et **Idées** (si `idees_actif`) en haut, **Synchroniser** en bas. **Journal** (livre ouvert depuis le 2026-12-03) n'est plus dans le ruban depuis le 2026-12-03 : il est à droite du champ « Rechercher » de l'explorateur (`champsExplorateur`, classe `portulan-explorateur-journal`), précédé de l'icône de la note du jour (`portulan-explorateur-jour` : `calendar-plus`, puis `calendar-check` quand la note existe; fonction `majNoteDuJour`). Les pages Journal et Idées s'ouvrent en haut (`ouvrirEnHaut`). **Idées** ouvre un menu : **Créer**, **Liste** (page `Portulan/Tableaux/Idées.md`, bloc `portulan idées`, créée au besoin; exclue du menu **Suivre**). Ruban de 40 px; boutons de 28 px espacés de 10 px, icônes de 20 px, grises au repos, blanches au survol (2026-12-03). Le logo, 28 px, est aligné sur le champ « Rechercher » de l'explorateur, et **Créer**, sur la première ligne de l'arborescence (fonction `alignerRuban`). Le menu **Créer** n'a pas de filet : un espace sépare ses groupes. Les icônes viennent d'Iconoir (`addIcon`). Obsidian donne le nom d'une icône en classe CSS à son image : ce nom ne doit jamais être celui d'une classe de Portulan.
- **Accueil** (« Passerelle » avant le 2026-12-02; classes et fonctions `passerelle` gardées) : la vue « empty » d'Obsidian (« Nouvel onglet ») reçoit le contenu de Portulan. Il s'ouvre à chaque démarrage, devant la note du jour, et par ⌥ ⌘ 0. Comme les menus des propriétés, il repose sur la structure interne d'Obsidian (1.15.1) : vérifiez-la après chaque mise à jour d'Obsidian.
- **Idées** : page `Portulan/Tableaux/Idées.md`, bloc `portulan` qui contient la ligne `idées` (fonction `blocIdees`) : une ligne par idée, la plus récemment modifiée d'abord, sans sections.
- **Journal** : page `Portulan/Tableaux/Journal.md`, bloc `portulan` qui contient la ligne `journal` (fonction `blocJournal`). Années en onglets (UnderlineNav de Primer), mois en sections, huit notes par mois avant « Afficher les autres notes ». Le dossier `0. Journal` est masqué dans l'explorateur (`github-primer.css`).
- **Recherche** : Omnisearch (⇧ ⌘ O, ⇧ ⌘ F). Le module de base « Recherche » est désactivé (`core-plugins.json`); ⌘ O reste le sélecteur rapide. Depuis l'Accueil, la fenêtre d'Omnisearch se pose sur le champ de la page, sans fond assombri. Le champ « Rechercher » en haut de l'explorateur de fichiers fait de même, avec des résultats plus larges que la barre (560 px au plus, 2026-12-02).
- **Menus** : titre gris et **×** (fonctions `titreMenu` et `titreContexte`); « Create new note from template », de Templater, est retiré du clic droit.
- **Explorateur** : « À classer » (« + À classer » avant le 2026-12-03, renommé au démarrage) est placé en tête par `order`, dans `github-primer.css`; dossiers `0. Journal` et `3. Ressources/Idées` masqués (pages Journal et Idées, dont chaque ligne a le clic droit d'un lien : fonction `ligneFichier`); aucune ligne d'indentation; pastille orange, à la hauteur de la ligne, devant la note ouverte.
- **Onglets** : une note n'est ouverte qu'une fois (`openFile` de `WorkspaceLeaf`, remplacé par le script), sauf par les options du clic droit. Le **+** des onglets crée une note rapide dans `À classer`.

## Signaler un problème

Voir [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Sécurité

Voir [`SECURITY.md`](SECURITY.md).

## Licences

© 2026 Les bibliothèques de l'Université de Montréal

- **MIT** (fichier [`LICENSE`](LICENSE)) : le code, soit le script de suivi, les modèles, les tableaux, le style, les scripts d'installation et les outils de production.
- **[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.fr)** : la documentation (`README.md`, `DECLARATION-IA.md`, `SECURITY.md`, `guide-de-redaction.md`, `documentation/`, la page Hélios, l'Accueil et le Journal des modifications), le logo, les pictogrammes, les bannières, les schémas et les images de l'installateur. Ces fichiers font exception au fichier `LICENSE` : la mention « associated documentation files » de la licence MIT ne s'y applique pas.

Les composants tiers conservent leur propre licence, indiquée dans [`DECLARATION-IA.md`](DECLARATION-IA.md) : les modules et le thème d'Obsidian (texte de licence dans leur dossier), les sources du style (`source/.obsidian/snippets/LICENCES-TIERS.txt`) et la police Mona Sans (`logo/police/OFL.txt`). Ce document décrit aussi l'utilisation de l'intelligence artificielle générative.
