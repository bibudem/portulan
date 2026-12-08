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
| `outils/` | Production d'une version (`produire_tout.sh`), signature des versions (`signature/`), coffre d'essai (`installer_essai.sh`), installateur Windows (`inno/`), page Hélios |
| `documentation/` | Pages d'utilisation, publiées dans Hélios |
| `production/` | Produits de chaque version : configurations standard et minimale, paquet d'installation lu par la mise à jour sur Mac, installateur Windows compilé. Hors de GitHub : publiés dans les versions |
| `helios/`, `logo/` | Page Hélios produite, schémas, logo, police Mona Sans (`logo/police/`) |
| `documents/` | Documents internes du projet, hors de GitHub |
| `maintenance/` | Travail en cours et archives (anciens scripts, copies de sécurité), hors de GitHub |
## Structure du dossier Portulan (2026-11-28)
Dans `source/` et dans chaque coffre :
| Élément | Contenu |
| --- | --- |
| `Portulan/Lisez-moi.md` | Présentation de Portulan (« Accueil.md » avant le 2026-12-02), ouverte par le menu de la version, dans la barre d'état |
| `Portulan/Réglages.md` | Réglages de l'utilisateur, jamais remplacés par une mise à jour |
| `Portulan/Journal des modifications.md` | Changements de chaque version |
| `Portulan/Tableaux/` | `Projets.base`, `Projets communs.base`, `Échéances.md`, `Journal.md` et `Idées.md` (pages ouvertes par le ruban) |
| `Portulan/Machines/Modèles automatiques/Idée.md` | Note d'idée créée à la main dans `3. Ressources/Idées`; « Créer une idée » écrit la note elle-même |
| `Portulan/Modèles/` | Modèles insérés à la main (rencontre, évènement) |
| `Portulan/Machines/` | Script de suivi (`Script.md`), modèles automatiques, bannières, logos de l'Accueil, `Version.md`, clé privée. Caché dans l'explorateur |
| `Portulan/Commun/` | Copie du répertoire GitHub commun, `portulan-bibudem/commun-rcs` : `Membres/`, `Notes/`, `Projets/`, `Duos/`, `Réunions/`, `Réglages communs.md`. Absent de `source/` |

Contacts (2026-12-01) : `5. Contacts/Personnes` (fiches de contact, `type: contact`) et `5. Contacts/Organisations` (`type: organisation`, modèle automatique `Organisation.md` : `adresse`, `responsables`, `membres`). Le lien entre une personne et une organisation est inscrit dans l'organisation seulement. Menu **Créer** > **Contact** > **Personne** (⌥ ⌘ 7) ou **Organisation** (⌥ ⌘ 8).

Un coffre de l'ancienne structure (`Système/Portulan`, avant le 2026-11-28) est refusé par les scripts d'installation : sa migration est retirée depuis le 2026-11-29.
## Modifier Portulan
1. Modifiez `source/`.
2. Essayez dans un coffre d'essai, Obsidian fermé sur ce coffre : `outils/installer_essai.sh`.
3. Inscrivez le changement dans [`prochaine-version.md`](prochaine-version.md), sous « ## Changements » : une puce par thème, pour les utilisateurs. À la production, `produire_configuration.py` les verse dans le journal des modifications, sous le numéro et la date de la version, puis remet le fichier à zéro.
4. Publiez la version : voir [Publier une version](#publier-une-version). La production s'arrête si `source/` contient une valeur propre à un poste.
## Publier une version

1. Produisez la version : `outils/produire_tout.sh`. Le script produit les configurations, les schémas et la page Hélios, copie le code de la page dans le presse-papiers, puis signe le manifeste de la version avec la clé de ce Mac : voir [Signature des versions](#signature-des-versions).
2. Compilez l'installateur sous Windows : copiez le dossier du projet dans `Documents`, puis double-cliquez sur `outils\inno\compiler.cmd`. L'installateur `Portulan-‹version›.exe` apparaît dans le dossier `production` de la copie.
3. Publiez la version dans ce répertoire, avec ses cinq fichiers : l'installateur, les deux configurations et le manifeste signé, qui permettent la mise à jour depuis Obsidian. La version est immuable : tous les fichiers sont joints à la création. Vérifiez-les avant de publier, puis vérifiez la version publiée avec `gh release verify`.
   ```
   gh release create v‹version› production/Portulan-‹version›.exe production/portulan_configuration-standard.zip production/portulan_configuration-minimale.zip production/manifeste.json production/manifeste.json.sig --repo bibudem/portulan --title "Portulan ‹version›" --notes-file production/notes-‹version›.md
   ```
4. Si les schémas ont changé, copiez les images de `helios/github/` dans `.github/` du répertoire commun, puis envoyez-les.
5. Publiez la page Hélios : voir [Page Hélios](#page-hélios).
6. Annoncez la version aux utilisateurs, avec le résumé du journal des modifications.

La version suit le format `AAAA.M.CORRECTIF`, par exemple `2026.11.12` ([CalVer](https://calver.org)). Le correctif augmente à chaque production dans le mois et revient à 0 le mois suivant.

## Signature des versions
Depuis la version 2026.12.4, Portulan se met à jour depuis Obsidian, sur ordinateur (`chercherMiseAJour`, `installerMiseAJour` de `Script.md`) : annonce au démarrage, encadré en haut du journal des modifications (bloc `portulan` « mise à jour », `blocMiseAJour`), entrée **Installer la version ‹v›** du menu de la version. Avant d'installer, il vérifie la signature du manifeste de la version (`manifeste.json` : version et empreinte SHA-256 de chaque configuration), puis l'empreinte du paquet téléchargé, contre le manifeste et contre celle que GitHub publie. Un compte GitHub volé ne suffit donc pas à faire installer une version. Une version sans manifeste signé valide n'est ni annoncée ni offerte (vérification dès la recherche, `m.signee`).

- **Clés** : une par Mac, créée dans sa Secure Enclave, dont elle ne sort jamais (CryptoKit, ECDSA P-256). Clé principale sur le Mac mini, clé de secours sur le deuxième Mac. Le fichier `~/Library/Application Support/Portulan/cle-signature.bin` n'en contient qu'une forme chiffrée, inutilisable sur un autre Mac.
- **Créer la clé d'un Mac** : les outils de développement d'Apple sont requis (`xcode-select --install`). Dans `outils`, `swift signature/signer.swift creer-cle` affiche la clé publique. Ajoutez-la à `CLES_SIGNATURE`, dans `source/Portulan/Machines/Script.md`.
- **Signer** : `produire_tout.sh` signe le manifeste, et s'arrête si la clé de ce Mac est absente ou n'est pas dans `CLES_SIGNATURE`.
- **Clé perdue ou Mac remplacé** : retirez sa clé publique de `CLES_SIGNATURE`, ajoutez la nouvelle, puis publiez la version signée par l'autre clé. Elle s'installe depuis Obsidian, et les versions suivantes reconnaissent la nouvelle clé.
- **Règles de la mise à jour** : celles des installateurs. Le dossier `Portulan` est remplacé, sauf les propriétés de `Réglages.md`, `Projets.base`, `Échéances.md` et `Commun`; le style est remplacé; les raccourcis et les types de propriétés absents sont ajoutés; `Version.md` est écrit en dernier. Une copie des fichiers remplacés va d'abord dans `~/Documents/Sauvegardes Obsidian`. Les modules complémentaires, Git et l'identité GitHub restent l'affaire de l'installateur.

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

4. Dans le tableau Projets, sélectionnez une priorité (colonne Priorité). Le même menu s'ouvre sous la cellule. Les cellules des tableaux Bases sont reconnues par `.bases-td[data-property="note.‹clé›"]`, et la note par le lien de la cellule `file.name` de la rangée, ou `formula.projet` dans Projets communs (2026-12-06).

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
- Propriétés compactes : libellés de 7 rem, rangées de 24 px, titre « Propriétés » masqué, « Ajouter une propriété » visible au survol, en action texte, comme Avancement (2026-12-06); un filet fin sépare les propriétés du texte.
- Section « Historique » : tableau « Date | Jalon »; une ancienne liste y est convertie. Une fiche de contact ou d'organisation la reçoit à sa création, avec la rangée « Fiche créée » (`S.historiqueCree` : modèles Contact et Organisation, création rapide, import vCard; 2026-12-07); les autres notes, au premier jalon. Dans ces fiches, le tableau prend le style des tableaux Bases (classe `portulan-vue-contact`, posée par `bannieresGerees`). Une note de projet a plutôt la section « Avancement » (2026-12-04).
- Titres des notes (2026-12-05) : ceux de Primer pour le Markdown (@primer/css, `markdown/headings.scss`; les mêmes que github-markdown-css), en em du texte : titre de la note comme le H1 (32 px, semi-gras, avec son filet), H2 24 px avec son filet, H3 20 px, H4 16 px, H5 14 px, H6 13,6 px en gris; tous semi-gras. Les sections des notes restent en H2, comme le demande le guide de rédaction de GitHub Docs (« the headers must start with an H2 level header »). Affichés tels qu'écrits (minuscules du 2026-12-05 retirées le 2026-12-07). Numéros des dossiers masqués, ordre gardé : `nomSansNumero`, `data-portulan-nom`. Le texte, 16 px (Body large, contenu Markdown), suit le réglage « Taille de police » d'Obsidian.
- Liens soulignés au survol seulement, comme sur GitHub, et en bleu partout : texte, tableaux, propriétés, chemin de l'en-tête (2026-12-03).
- Couleurs (2026-12-03) : le bleu est réservé aux liens et, depuis le 2026-12-06, au contour du focus, au clavier comme dans un champ actif (`--gh-focus-outlineColor`, repris par `--background-modifier-border-focus` d'Obsidian et par les champs des fenêtres de Portulan), comme dans Primer. L'accent de l'interface est gris (case cochée, sélection, points « nouveau »); l'orange marque l'onglet actif et la note ouverte dans l'explorateur. Variables dans le bloc « Sans bleu » de `github-primer.css`.
- Affichez un avertissement par un bloc Portulan rendu en bannière (Banner de Primer), non par un encadré : un encadré placé en tête s'affiche en code quand le curseur y arrive.
- Une note qui a la bannière de Portulan n'a pas d'encadré qui redit son message (2026-11-29) : les fichiers de métadonnées n'ont plus d'encadré « Note ».
- Exceptions : les notes de réunion interne, de duo et les notes communes gardent leurs titres, qui servent au partage.

## Fenêtres de Portulan
Les fenêtres de Portulan ont le même style, la même organisation et la même taille. Le code des fenêtres est dans `source/Portulan/Machines/Script.md`. Les règles datent du 2026-11-26 et s'appuient sur [Primer, « Forms »](https://primer.style/product/ui-patterns/forms/).
### Taille et style
La taille et le style suivent ces règles :
- Donnez la même largeur à toutes les fenêtres : 600 px.
- Employez une seule taille de texte, 14 px, dans toutes les fenêtres, comme dans le reste de l'interface (2026-12-02) : titre de la fenêtre, titres de section et libellés en semi-gras; titres de section en gris, comme le titre d'un menu (2026-12-03); texte saisi, choix, pastilles, aides et messages en normal.
- Définissez le style des fenêtres dans la feuille de style de `Script.md` et dans `github-primer.css`. Aucune fenêtre n'a de style à elle.
### Titre et boutons
Le titre et les boutons suivent ces règles :
- Nommez une fenêtre de création « Créer un… » ou « Créer une… », non « Nouveau… ».
- Barre du titre sur le fond le plus foncé (bgColor-inset, celui de la barre des onglets), corps sur le fond des notes (bgColor-default), en thème sombre comme en thème clair; aucune ligne dans la fenêtre, sauf son contour (2026-12-03).
- Placez devant le titre le pictogramme de Portulan, avec un petit + pour une fenêtre « Créer… », « Ajouter… » ou « Importer… », en gris (fonction `dialogue`).
- Pictogrammes (2026-12-02) : ceux d'Iconoir 7.12.2 (iconoir.com, licence MIT), style simple et épuré, contours de 1,5; un seul par notion, objet `IC` de `Script.md` (ajoutés par `addIcon`, sous le nom `iconoir-…`) : Journal `open-book` (2026-12-03; `calendar` avant), rencontre `chat-lines`, duo `user-plus`, réunion interne `group`, note commune `share-android`, projet `ruler-combine`, dossier `folder`, ressource `bookmark`, évènement `presentation`, personne `user`, contact `user-circle`, organisation `building`, idée `light-bulb`, Idées › Créer `light-bulb-on`, liste `list`, jalon `triangle-flag`, à classer `mail-in`, Consulter `eye`, Lisez-moi `info-circle` (2026-12-03; `open-book` avant), Synchroniser `refresh-double`, fermer `xmark`. Créer : `page-edit` (2026-12-03); Créer › Projet `ruler-plus`, Créer › Note du jour `calendar-plus`; note du jour `calendar-check`; Consulter › Projets `ruler-combine`, Consulter › Échéances `timer`. Ruban : le logo de Portulan, en couleur et fixe (pas un bouton, `.portulan-ruban-logo`), en haut, 28 px; dessous, toutes les icônes en 20 px. Pour un nouveau pictogramme, prendre le SVG d'Iconoir (dossier `icons/regular` du paquet npm `iconoir`) et l'ajouter à l'objet `ICONOIR`.
- Pictogrammes des notes (2026-12-05) : ceux d'Octicons 19.15.1 (Primer, licence MIT), objet `OCTICONS` de `Script.md` (`octicon-…`). État du tableau de bord, d'après StateLabel de Primer : À commencer `issue-draft` gris, En cours `issue-opened` vert (`fgColor-success`), En attente `clock` jaune (`fgColor-attention`), Terminé `issue-closed` violet (`fgColor-done`), Annulé `skip` gris. Avancement, mêmes couleurs : `issue-closed` violet (atteint), `issue-opened` vert (prochain jalon), `circle` gris (suivants); Documents : `file`, gris.
- Nommez le bouton de création **Créer**.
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
- Empilez les champs sur une seule colonne (2026-11-27). Primer : « Default to vertically stacked FormControls », et « Don't lay out forms that flow into columns just to reduce the vertical space used by the form ». La fenêtre défile au besoin. Exception (2026-12-01) : « Créer un projet » dispose chaque section sur deux colonnes (option de section `colonnes: 2`).
- Placez le nom en tête, sur toute la largeur.
- Réunissez sous un titre de section les champs liés. Primer : « When there is a collection of closely related fields, they should be labeled and visually grouped together. » Une même sorte de champs porte le même titre dans toutes les fenêtres, même s'il n'y en a qu'un (cohérence, 2026-11-27) : les champs de personnes vont dans « Contacts ». Sections : « Créer un projet » : Suivi, Classement, Contacts, Intégrations; « Créer un évènement » : Classement, Contacts; « Créer une rencontre » : Liens, Contacts; « Créer une idée » : Suivi, Classement.
- Séparez une section de la précédente par un espace de 12 px, sans ligne (2026-12-03).
- Donnez le même fond, la même bordure et les mêmes coins à tous les champs : listes déroulantes, textes, dates et listes de noms (Select et TextInput de Primer, 2026-11-27).
- Donnez toute la largeur à tous les champs (Primer : « fill the width of its parent »). Des largeurs variables ont été jugées peu jolies (2026-11-27).
- Laissez le même espace, 12 px, entre tous les champs (2026-11-27; 16 px auparavant).
- Ne mettez pas de case devant un champ de noms : un champ vide veut dire « aucun » (2026-11-27). Une case sert seulement à un oui ou non, comme « Statistiques internes », placée à la fin de la fenêtre, hors des sections, juste au-dessus des boutons. Dans « Créer un projet », la case **Inclure**, sous le titre « Statistiques », est dans la section Suivi (2026-12-01). Dans une section sur deux colonnes, une case est à la hauteur du champ voisin, et non de son libellé.
- Ne repliez aucune section (2026-12-02) : toutes les sections sont ouvertes, sans chevron.
- Réunissez toutes les questions dans une seule fenêtre. Une fenêtre n'en ouvre pas une autre.
- Laissez à sa place un champ qui ne sert pas, et le griser. Un champ ne disparaît pas selon un choix fait plus bas.
### Listes déroulantes
Les listes déroulantes suivent ces règles :
- Présentez tout choix entre deux valeurs ou plus dans une liste déroulante, non par des boutons radio. Exceptions : un choix dont une option contient un calendrier; un choix unique parmi trois options au plus, par des boutons ronds sur une ligne (« Particularité » de « Créer une rencontre », 2026-12-02).
- Présentez « Projet » et « Dossier » dans une liste déroulante, dans toutes les fenêtres.
- Placez « Oui » avant « Non ».
- Affichez « Choisir » au départ dans la liste d'un champ obligatoire.
- Affichez « Aucun » ou « Aucune » au départ dans la liste d'un champ facultatif. « Non précisée » et « Non définie » sont proscrits. Au tableau de bord, une valeur vide s'accorde avec son libellé : « Aucun » pour Poste, Participants, Avec, Organisateur, Partage, Type, État et Projet, « Aucune » pour les autres (`videDe`, 2026-12-07).
- Texte gris « Adresse URL » dans tout champ qui demande une adresse web (Documents, Espaces, Créer une ressource, Configurer OneDrive; 2026-12-07); le message d'erreur dit « adresse URL ».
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
Les boutons sous les propriétés d'une note (fonction `actionsDe` du script, depuis le 2026-11-29) : un bouton paraît seulement dans le type de note et au moment où son action est possible, en variante « Default » de Primer, et remplace l'entrée de menu de la même action. Un bouton sert seulement à une action fréquente (2026-12-04) : une action rare, comme « Ajouter au suivi », reste une commande de la palette. Les commandes de la palette et leurs raccourcis restent. Une note à bannière n'a pas de boutons. Exception (2026-12-01) : la note du jour a **Créer une rencontre** et **Créer un évènement**, à sa date. Les entrées du menu **Créer** restent : elles servent hors du journal.

## Interface (2026-12-01)
- **Ruban** (2026-12-03) : en haut, le logo de Portulan, fixe (`.portulan-ruban-logo`, 28 px), aligné sur le champ « Rechercher » de l'explorateur; dessous, **Créer**, aligné sur la première ligne de l'arborescence (fonction `alignerRuban`), **Consulter** (« Suivre » le 2026-12-02, « Explorer » avant) et **Idées** (si `idees_actif`); **Synchroniser** en bas. Ruban de 40 px; boutons de 28 px espacés de 10 px; icônes d'Iconoir de 20 px (`addIcon`), grises au repos, blanches au survol. **Idées** ouvre un menu : **Créer**, **Liste**. Le menu **Créer** n'a pas de filet : un espace sépare ses groupes. Obsidian donne le nom d'une icône en classe CSS à son image : ce nom ne doit jamais être celui d'une classe de Portulan.
- **Tableau de bord** (2026-12-04, maquettes A2c et B) : sous le titre d'une note de projet (fonction `tableauDeBord`), cinq colonnes séparées par un filet vertical (État, Échéance, Priorité, Jalons, Attente), puis les liens et les actions en texte (Avancement, Documents, Propriétés). Affiché seulement. Colonnes verrouillées (2026-12-05) : sans clic, sauf État (projet, idée) et Évaluation (ressource), qui ouvrent leur menu (`colonne(…, cle)` → `window.__portulanModifierUne`, 2026-12-06); au survol, la liste entière des jalons à venir ou des attentes, si la valeur est coupée ou suivie de « +N ». Le panneau des propriétés y est masqué (`portulan-tdb-actif`); **Propriétés** l'affiche. Toute la typographie à 14 px, en poids normal. État « En retard » (2026-12-06) : affiché seulement, à la place de l'état inscrit, quand l'échéance est passée et que l'état n'est ni Terminé ni Annulé (pictogramme `alert`, `fgColor-danger`). Libellés au singulier pour un ou aucun élément : « Jalon » ou « Jalons », « Attente » ou « Attentes » (2026-12-06). Échéance en jaune le jour même et en rouge une fois dépassée, sauf pour un projet Terminé ou Annulé (`portulan-tdb-attention`, `portulan-tdb-danger`; 2026-12-06), comme dans les tableaux. Liens nommés d'après leur service (2026-12-07, `serviceEnLigne`) : OneDrive, Teams (propriété `teams` et adresses Teams de `dossiers_en_ligne`, `teamsDe`), Infonuagique (autres adresses), Things, Zotero, GitHub, Code (code hébergé ailleurs). Action **Espaces** (`S.espaces`, aussi dans la palette) : une case par espace, OneDrive (première adresse OneDrive de `dossiers_en_ligne`; les autres restent), Teams (`teams`) et GitHub (`code`); cochée, elle montre le champ de son adresse URL (Primer, Forms : champ montré selon une case cochée); pour un espace qui manque, quand l'automatisation est active, deux options : créer le dossier ou lier un espace existant; décocher retire le lien; aucune aide grise (2026-12-07); un dossier OneDrive trouvé à sa place est coché, avec l'adresse calculée. Archivage : une ligne de la fenêtre et un avis (**Ouvrir Teams**) rappellent d'archiver l'équipe Teams.
- **Tableau de bord des autres notes** (2026-12-05) : même fonction `tableauDeBord`, avec la configuration de `tdbDe` (colonnes, liens) pour chaque type : note du jour, rencontre, duo, réunion interne, évènement, contact, organisation, dossier, ressource de travail, idée (état avec le pictogramme de Primer : À explorer `issue-draft`, En réflexion `clock`, Retenue `issue-closed`, Abandonnée `skip`), note à classer. Une liste montre sa première valeur et « +N ». Le panneau des propriétés reste modifiable : seul le tableau de bord est verrouillé. Fiche de contact ou d'organisation (2026-12-07) : action **Modifier** (`S.modifierFiche`), fenêtre préremplie des propriétés de base (personne : poste, unité, organisation, courriel, téléphone; organisation : adresse); une valeur inchangée reste telle quelle, une valeur vidée retire la propriété, le lien Teams suit le courriel, propriétés remises dans l'ordre des modèles. Colonnes de personnes (Participants, Avec, Organisateur; `colGens`) : la première personne est un lien vers sa fiche (`ficheContact`), qui porte la bulle « Poste, Unité » des liens; la bulle de la colonne garde la liste des noms. Primer : une bulle seulement sur un élément interactif (Tooltip).
- **Poste au survol** (2026-12-07) : un lien vers une fiche de contact montre, après 500 ms, une bulle « Poste, Unité » (`.portulan-bulle`), dans le texte, en lecture comme en édition, les propriétés et les tableaux Bases. Sources : l'évènement `hover-link` d'Obsidian (celui de l'aperçu des pages, `HoverLinkSource` dans l'API), qui donne la cible exacte; à défaut, le survol de `.internal-link`, `.cm-hmd-internal-link` et `.multi-select-pill-content`, résolu par le texte. Au focus du clavier (`:focus-visible`), la bulle paraît sans attendre; elle porte `role="tooltip"` et le lien `aria-describedby`, comme le Tooltip de Primer (« appear on mouse hover or keyboard focus »). La bulle part au départ du pointeur ou du focus, au clic, au clavier et au défilement (`window.__portulanBulleNom` retire les écouteurs).
- **Avancement et Documents** (2026-12-04, maquette B; blocs le 2026-12-05) : dans une note de projet, chaque section contient un bloc `portulan` (« avancement », « documents ») dessiné en liste comme la page Journal (`blocAvancement`, `blocDocuments`). Avancement : une ligne par jalon, « ✓ » s'il est atteint, date `AAAA-MM-JJ` et texte, triée par date (`lireAvancement`, `avecAvancement`, `jalonProjet`); le prochain jalon est le premier sans ✓; ses attentes : propriétés `attentes` et `attentes_recues`, non partagées. Documents : « [Titre](adresse) — description ». L'Historique « Date | Jalon », le tableau d'Avancement et la liste de liens de Documents sont convertis au démarrage, sauf rédigés à la main ou dans une note partagée; les fiches de contact gardent leur Historique. Modifier, rouvrir, retirer (2026-12-06) : menu « ··· » de chaque ligne dans les fenêtres Avancement et Documents (`cleJalon`, `cleDoc` : appliqué à l'enregistrement). Documents, Modifier (2026-12-07, option A) : le document se charge dans l'encadré du bas, titré « Modifier « … » », champs en pleine largeur, description en zone de texte; étiquette « En modification » sur sa ligne (`portulan-documents-en-cours`, `portulan-etiquette`), menus des autres lignes inactifs; « Annuler la modification » revient à Ajouter; un seul enregistrement (Primer, Saving et Dialog). Le ✓ sur la ligne est retiré. Liens `[[…]]` et `[…](…)` cliquables dans les listes (`texteAvecLiens`), titre et description des documents compris (2026-12-07). Document de son OneDrive (2026-12-07, `fichierLocal`, `ouvrirDocument`) : quand l'adresse commence comme `adresse_onedrive` (lettre du lien ignorée : « :f: », « :w: »…) et que le fichier est dans `dossier_onedrive`, un clic l'ouvre dans son application (`shell.openPath` d'Electron); sinon, dans le navigateur. Option-clic (Alt) : la version web. Adresse `file://` acceptée par la fenêtre Documents, ouverte de même. Blocs verrouillés dans la note (`protegerBlocs`), sans cadre au survol. Fenêtre Avancement (2026-12-06) : titres « Courant », « Suivant(s) », puis « Complété(s) », replié, sous un filet (`portulan-jalons-titre`). Fenêtre Documents : encadrés « Joint(s) » et « Ajouter » (section `encadre: true`). Dates en chiffres de largeur égale (`tabular-nums`) dans les listes et la fenêtre Avancement, pas au tableau de bord. Toutes les dates affichées sont en `AAAA-MM-JJ` (2026-12-06), comme dans les noms des notes et les tableaux Bases. Jalons atteints repliés au bas de la liste sous « Complétés (n) » (2026-12-06, `.portulan-bloc-bascule`), comme la fenêtre; l'état déplié est gardé par note jusqu'au redémarrage.
- **Liens Teams dans l'application** (2026-12-07, choix B) : un lien profond Teams (`https://teams.microsoft.com/l/…`) ouvert par Portulan (bloc Documents, liens du tableau de bord et des descriptions, avis d'archivage) passe par `msteams://` et `shell.openExternal` d'Electron (fonction `ouvrirLien`; `ouvrirAdresse` en est l'alias). Réglage `teams_application` (« Ouvrir Teams dans l'application », Intégrations) : absent = coché, ajouté coché par `rangerReglages`; décoché, le Web. Option-clic (Alt) : le Web. Si l'ouverture échoue : le Web. Les liens du texte des notes et la propriété `teams` restent à Obsidian, donc au Web. Microsoft Learn, « Deep links » : `msteams://` ouvre l'application de bureau sans l'écran de choix; seuls les liens en `teams.microsoft.com/l/` sont des liens profonds.
- **Accueil** (« Passerelle » avant le 2026-12-02; classes et fonctions `passerelle` gardées) : la vue « empty » d'Obsidian (« Nouvel onglet ») reçoit le contenu de Portulan. Il s'ouvre à chaque démarrage, devant la note du jour, et par ⌥ ⌘ 0. Comme les menus des propriétés, il repose sur la structure interne d'Obsidian (1.15.1) : vérifiez-la après chaque mise à jour d'Obsidian.
- **Idées** : page `Portulan/Tableaux/Idées.md`, bloc `portulan` qui contient la ligne `idées` (fonction `blocIdees`) : une ligne par idée, la plus récemment modifiée d'abord, sans sections; exclue du menu **Consulter**.
- **Journal** : page `Portulan/Tableaux/Journal.md`, bloc `portulan` qui contient la ligne `journal` (fonction `blocJournal`). Années en onglets (UnderlineNav de Primer), mois en sections (tels qu'écrits, 2026-12-07), nom complet des notes avec la date `AAAA-MM-JJ` et type à droite (2026-12-05), huit notes par mois avant « Afficher les autres notes ». Les pages Journal et Idées s'ouvrent en haut (`ouvrirEnHaut`).
- **Noms des réunions et des duos** (2026-12-05) : « AAAA-MM-JJ ‹nom de l'équipe› » (`nomReunion`, propriété `nom_equipe` des Réglages communs, « équipe » sans elle) et « AAAA-MM-JJ ‹Prénom› » (`creerNoteDuo`). Les notes sont retrouvées par leur type et leur date (`noteReunion`, `noteDuo`), jamais par leur nom. Les anciens noms sont renommés au démarrage par `app.fileManager.renameFile`.
- **Recherche** : Omnisearch (⇧ ⌘ O, ⇧ ⌘ F). Le module de base « Recherche » est désactivé (`core-plugins.json`); ⌘ O reste le sélecteur rapide. Depuis l'Accueil, la fenêtre d'Omnisearch se pose sur le champ de la page, sans fond assombri. Le champ « Rechercher » en haut de l'explorateur de fichiers fait de même, avec des résultats plus larges que la barre (560 px au plus, 2026-12-02).
- **Menus** : titre gris et **×** (fonctions `titreMenu` et `titreContexte`); au clic droit, Créer un contact et Créer une idée portent le pictogramme de leur type (`IC.personne`, `IC.ideeCreer`), comme les menus Créer et Idées (2026-12-07); « Create new note from template », de Templater, est retiré du clic droit.
- **Menus contextuels** (2026-12-07, option A) : un écouteur posé sur chaque zone de Portulan, en bouillonnement (`menuContextuel` : processeurs des blocs `portulan` et `portulan-recu`, `.portulan-tdb`, `.portulan-passerelle`; lot avC91), reçoit le clic droit; un écouteur de la fenêtre en capture (lots avC89 et avC90) faisait agir chaque clic suivant comme un clic droit : plus de menu de l'éditeur (Formater, Paragraphe, Couper, Coller). L'élément le plus proche qui porte `__portulanMenu` donne son menu : ligne d'une note (Journal, Idées, Récents de l'Accueil : `menuNote`), d'un document (`menuDocument` : Ouvrir, Ouvrir sur le Web, Copier l'adresse, Modifier, Retirer) ou d'un jalon (`menuJalon` : Terminer, Rouvrir, Modifier, Retirer), lien du tableau de bord (`menuLiens` : Ouvrir, Ouvrir sur le Web, Copier l'adresse, Espaces), colonne (le menu du clic, ou « Modifier » vers Avancement; le titre nomme la colonne, l'entrée ne le répète pas, lot avC92). Lien vers une note : `menuNote`; adresse web : `menuAdresse`. Ailleurs, aucun menu, sauf Copier avec une sélection. Titre gris et × (`titreContexte`). Retirer, en rouge à la fin, s'applique tout de suite; l'avis offre Annuler (`S.retirerDocument`, `S.retirerJalon`). Terminer et Rouvrir (`S.terminerJalon`, `S.rouvrirJalon`) : mêmes effets que la fenêtre. Modifier ouvre la fenêtre sur l'élément (`S.ajouterDocument(f, cle)`, `S.avancement(f, champ, cle)`). Fenêtre Avancement : Mettre à jour garde aussi un jalon en modification (`J.enCours`). Apple, Human Interface Guidelines, « Context menus »; Primer, « Action menu ».
- **Explorateur** : en haut, le champ « Rechercher », l'icône de la note du jour (`portulan-explorateur-jour` : `calendar-plus`, puis `calendar-check` quand la note existe; fonction `majNoteDuJour`) et **Journal** (`portulan-explorateur-journal`; dans le ruban jusqu'au 2026-12-03), posés par `champsExplorateur`. « À classer » (« + À classer » avant le 2026-12-03, renommé au démarrage) est placé en tête par `order`, dans `github-primer.css`; dossiers `0. Journal` et `3. Ressources/Idées` masqués (pages Journal et Idées, dont chaque ligne a le clic droit d'un lien : fonction `ligneFichier`); aucune ligne d'indentation; pastille orange, à la hauteur de la ligne, devant la note ouverte.
- **Onglets** : une note n'est ouverte qu'une fois (`openFile` de `WorkspaceLeaf`, remplacé par le script), sauf par les options du clic droit. Le **+** des onglets crée une note rapide dans `À classer`. Pages ouvertes en lecture (page Journal, page Idées, journal des modifications, fichiers de métadonnées; `enLecture`) : l'onglet est marqué (`__portulanLecture`), et la note suivante ouverte dans cet onglet reprend le mode par défaut d'Obsidian (`defaultViewMode`, `livePreview`; 2026-12-07). Avant, elle restait en lecture.

- **Réglages** (2026-12-06) : un bouton ⓘ au bout de chaque réglage de `Portulan/Réglages` (`.portulan-reglage-aide`, posé par l'observateur `window.__portulanAidesReglages`), avec une bulle au survol, au clavier et d'un clic : une phrase par réglage (`BULLES_REGLAGES`), sans le nom de la propriété. Nom accessible court, « Description : ‹réglage› » (`nomReglage`), et la phrase en `aria-description`, comme le Tooltip de Primer (libellé, puis description). Primer interdit une bulle sur un élément non interactif : la bulle au survol du libellé est retirée. Le détail est dans `documentation/02 Fonctionnalités.md`, section « Réglages », qui renvoie aux sections déjà écrites; la note n'a plus de section « Propriétés ». Libellés en blanc, titres de groupes en gris; « Responsable » s'affiche « Propriétaire » (clé `responsable` inchangée). Icône Synchroniser dans le texte : `<span class="portulan-icone-synchroniser">`, masque SVG de `github-primer.css`, aussi dans le Lisez-moi.
- **Tableaux Bases** (2026-12-06) : comme le tableau de bord des notes : en-tête gris sans fond ni gras, filets entre les rangées seulement, sans cadre; tableau à la largeur de ses colonnes (`.bases-view` en `fit-content`). Projets : colonnes Nom, État, Échéance (la propriété, modifiable), Priorité, puis les autres; État par la formule `etat_label` (classes `portulan-statut-‹statut›`, pictogrammes d'Octicons en masques CSS; `portulan-statut-retard`, quand l'échéance est passée, rougit l'échéance de la rangée par `:has()`, et `portulan-echeance-jour`, le jour même, la jaunit; le nom « portulan-etat » est déjà celui de l'élément de Portulan dans la barre d'état). `Projets.base` étant conservé à la mise à jour, le script y remet la disposition de Portulan quand sa formule `portulan_disposition` diffère de `DISPOSITION_PROJETS` (`FORMULES_PROJETS`, `VUES_PROJETS`, `LARGEURS_PROJETS`; filtres, tris et vues ajoutées gardés). Priorité en chiffre, alignée à droite en chiffres de largeur égale, comme les nombres du DataTable de Primer (colonne de 100 px; l'en-tête reste à gauche); clic sur le nom (`window.__portulanNomTableau`); menu de l'état sur `formula.etat_label`; Nouveau des tableaux Projets et Projets communs : commande Créer un projet (`window.__portulanNouveauProjet`, élément `.bases-toolbar-item` avec `svg.lucide-plus`).
- **Projets communs** (2026-12-06) : mêmes principes que Projets (colonnes Nom, État, Échéance, Priorité, puis les autres; formules `statut`, `retard`, `etat_label`, `echeance_etat` sans mot, en jaune le jour même (`gh-echeance-aujourdhui`); largeurs fixes; Nom = formule `projet`, clic par `window.__portulanNomTableau`; Nouveau → Créer un projet). L'échéance reste une formule : les fiches viennent des notes de projet. Un état inconnu (« À titre optionnel ») prend circle, en gris, comme le tableau de bord (`portulan-statut-autre`). Rappel : le tableau des coffres est recopié de `Portulan/Commun/.tableau/Projets communs.base` (`copierTableau`) quand cette copie change; à la publication, remplacer aussi la copie du répertoire commun, avec l'accord de la personne-ressource.
- **Projets communs : saisie** (2026-12-06) : fiches des collègues en lecture seule; ses propres projets (le lien de la colonne Nom mène à une note de type projet) modifiés dans leur note : menus de Portulan (`MENUS_COMMUNS`, case Menus des propriétés; le modèle « Démarrage — modifier une propriété » lit la note dans la formule `projet`), fenêtre de date pour l'échéance, case Statistiques internes. Un écouteur en phase de capture (`window.__portulanCommunLecture`) refuse toute autre saisie dans le corps du tableau : clic, clavier, collage, glisser-déposer, menu contextuel, focus. Vue « Tableau 2026-27 » par défaut : Nom, État, Échéance, Priorité, Responsable, Volet, Secteur, Statistiques internes, Commentaire.
- **Explorateur** (2026-12-06) : Tout réduire, bouton d'Obsidian déplacé au bout de la rangée du champ Rechercher (`placerReduire`; rangée d'icônes d'Obsidian masquée quand elle est vide). Dossiers verrouillés (`DOSSIERS_VERROUILLES`, plus le dossier des pièces jointes des réglages d'Obsidian) : `dragstart` annulé sur `.nav-folder-title[data-path]` (`window.__portulanVerrouDossiers`); événement `rename` : un dossier verrouillé déplacé ou renommé est remis à son ancien chemin, sauf s'il a suivi son parent.
## Signaler un problème

Voir [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Sécurité

Voir [`SECURITY.md`](SECURITY.md).

## Licences

© 2026 Les bibliothèques de l'Université de Montréal

- **MIT** (fichier [`LICENSE`](LICENSE)) : le code, soit le script de suivi, les modèles, les tableaux, le style, les scripts d'installation et les outils de production.
- **[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.fr)** : la documentation (`README.md`, `DECLARATION-IA.md`, `LICENCES-TIERS.md`, `SECURITY.md`, `guide-de-redaction.md`, `documentation/`, la page Hélios, le Lisez-moi et le Journal des modifications), le logo, les pictogrammes propres à Portulan, les bannières, les schémas et les images de l'installateur. Ces fichiers font exception au fichier `LICENSE` : la mention « associated documentation files » de la licence MIT ne s'y applique pas.

Les composants tiers conservent leur propre licence : voir [`LICENCES-TIERS.md`](LICENCES-TIERS.md). L'utilisation de l'intelligence artificielle générative est décrite dans [`DECLARATION-IA.md`](DECLARATION-IA.md).
