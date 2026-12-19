Les changements de Portulan, de la version la plus récente à la plus ancienne. Cette note apparaît une fois après chaque mise à jour. Sélectionnez une version pour la déplier.

```portulan
mise à jour
```
> [!version]+ 2026.12.30 (2026-12-18)
> - **Tableau de bord** : la colonne « Attentes » montre la première attente, puis le nombre des suivantes, comme la colonne « Jalons ». Les attentes restent toutes dans la fenêtre **Avancement**.

> [!version]- 2026.12.29 (2026-12-18)
> - **Documents** : un répertoire GitHub ne paraît plus dans la liste. Il passe dans la propriété `repertoires_github`, et le lien **GitHub** du tableau de bord l'ouvre.
> - **Tableau de bord** : les demandeurs, les participants et les autres listes paraissent une valeur par ligne. Sans jalon à venir, la colonne « Jalon » reste étroite, et la colonne « Attente » prend la place restante.

> [!version]- 2026.12.28 (2026-12-18)
> - **Explorateur de fichiers** : un dossier numéroté qui contient une nouvelle note garde son nom sur une ligne, suivi du point bleu. Son nom passait à la ligne à chaque lettre.

> [!version]- 2026.12.27 (2026-12-18)
> - **Notifications** : elles suivent le mode clair ou sombre, avec un contour. Une action dont le résultat se voit, comme l'enregistrement d'« Avancement », n'en affiche plus.
> - **Créer un projet** : **OneDrive** est une case de « Correspondances », comme Zotero et GitHub. Le champ « Répertoire » disparaît.
> - **Tableau de bord** : un projet montre son demandeur, avant les jalons.
> - **Avancement** : un jalon à venir peut avoir ses attentes, par **Ajouter une attente** dans son menu « ··· ». Elles passent au tableau de bord quand ce jalon devient le jalon courant.
> - **Documents** : un fichier .eml ou .msg porte l'étiquette « Archive courriel ». Un fichier déposé dans le dossier OneDrive du projet s'ajoute à la liste, avec l'étiquette « Nouveau » et un avertissement « À vérifier ».
> - **Notes** : les lignes des blocs « Documents » et « Avancement », et celles de la page « Journal », sont plus serrées. Dans l'aperçu en direct, les intertitres ont le même espacement qu'en mode lecture.

> [!version]- 2026.12.26 (2026-12-18)
> - **Projets** : dans les fenêtres « Avancement » et « Documents », l'encadré « Ajouter » disparaissait à la première saisie. Il reste maintenant affiché.

> [!version]- 2026.12.25 (2026-12-17)
> - **Projets** : votre nom est proposé en premier dans **Demandeur**, comme dans **Responsable**, à la création d'un projet et dans ses propriétés. Le nouveau réglage **Volet** choisit d'avance le volet de vos nouveaux projets.
> - **Évènements** : la fenêtre « Créer un évènement » a un champ **Projet**, avec le dossier, sous « Liens ». Le projet de la note ouverte y est choisi d'avance.
> - **Tableaux** : le tableau Projets reçoit sa disposition une seule fois. Son avis reparaissait à chaque démarrage.

> [!version]- 2026.12.24 (2026-12-16)
> - **Tableaux** : dans le tableau Projets, les colonnes Demandeur et Responsable sont plus larges. Dans tous les tableaux, une valeur coupée paraît en entier dans une infobulle, au survol.

> [!version]- 2026.12.23 (2026-12-16)
> - **Jalons et documents** : dans les fenêtres **Avancement** et **Documents**, le bouton **Ajouter** de l'encadré met le jalon ou le document dans la liste, et la fenêtre reste ouverte pour le suivant. **Enregistrer** écrit le tout dans la note.

> [!version]- 2026.12.22 (2026-12-16)
> - **Documents** : sur Mac, un document peut être un message de Mail, par son adresse `message://`. Un clic l'ouvre dans Mail.
> - **Fenêtres** : les fenêtres de Portulan se déplacent par leur barre de titre, pour voir ce qu'elles cachent.
> - **Propriétés** : la propriété Code s'appelle maintenant **GitHub**, comme dans la fenêtre **Espaces** et au tableau de bord.

> [!version]- 2026.12.21 (2026-12-16)
> - **Tableau de bord** : le lien **GitHub** d'un projet présente aussi les répertoires GitHub de la liste Documents. S'il y a plusieurs répertoires, le lien ouvre un menu qui les énumère.

> [!version]- 2026.12.20 (2026-12-16)
> - **Rôles** : le menu du rôle d'un projet se termine par **Nouveau rôle…**, qui ajoute un rôle à la liste des réglages et le donne au projet. Les rôles y sont en ordre alphabétique, même ajoutés à la main dans les réglages. « Présenter » s'ajoute aux rôles proposés aux nouveaux coffres.
> - **Propriétés** : le menu **Ajouter une propriété** présente les propriétés en ordre alphabétique, comme les menus **Volet** et **Secteur**, même quand une valeur est ajoutée à la fin de la liste commune.
> - **Évènements** : la catégorie est inscrite avec la majuscule, comme dans le menu : « Atelier », « Journée d'études ». Au démarrage, Portulan corrige la catégorie des notes d'évènement existantes.
> - **Contacts** : dans le panneau des propriétés, un clic sur **Organisateur**, **Formateur**, **Demandeur**, **Responsable**, **Bibl. disciplinaire** ou **Participants** ouvre la fenêtre de **Client**. Elle propose vos contacts, et un nom absent y reçoit sa fiche. Un nom déjà inscrit en texte qui a une fiche devient un lien vers elle.
> - **Mises à jour** : quand une mise à jour échoue, la raison venue du système est dite en français : fichier occupé, accès refusé, disque plein, serveur introuvable.

> [!version]- 2026.12.19 (2026-12-16)
> - **Mises à jour** : les textes de la mise à jour sont plus simples, de l'annonce à l'installation. Après l'installation, Obsidian redémarre maintenant ou plus tard. Si une mise à jour s'arrête en cours de route, l'avis offre **Réessayer**.
> - **Barre d'état** : les crochets d'Obsidian Sync et de Git n'y paraissent plus quand tout va bien. Ils reviennent en cas d'erreur, de déconnexion, de conflit, de pause ou de travail hors ligne.

> [!version]- 2026.12.18 (2026-12-15)
> - **Documents** : deux documents identiques se modifient, se retirent et se déplacent maintenant chacun de son côté; avant, l'action s'appliquait aux deux. Une adresse déjà dans la liste est refusée, à l'ajout comme à la modification, et le message nomme le document qui l'a.
> - **Avancement** : deux jalons identiques se modifient, se terminent, se rouvrent et se retirent maintenant chacun de son côté. Un jalon déjà dans la liste, à la même date, est refusé, à l'ajout comme à la modification.
> - **Projets** : l'avis qui suit le renommage d'un projet met la minuscule après le deux-points.
> - **Accueil** : quand un lien `obsidian://`, dans Things par exemple, lance Obsidian, la note du lien reste devant : l'Accueil, la note du jour et le journal des modifications ne passent plus par-dessus.

> [!version]- 2026.12.17 (2026-12-14)
> - **Propriétés** : **Ajouter une propriété** propose seulement les propriétés du type de la note qui manquent, sous leur nom français, et **Autre propriété…** ouvre la saisie d'Obsidian. Une propriété qui a un menu ou une fenêtre l'ouvre aussitôt. Un clic droit sur le nom d'une propriété offre **Retirer la propriété**. Prénom, Nom, Adresse et Zotero s'affichent maintenant en français, comme les autres propriétés.
> - **Projets** : une note de projet renommée emporte son dossier OneDrive et son projet Things, et ses liens **Infonuagique** et **Tâches** suivent. Les espaces doubles du nom sont réduites à une seule.

> [!version]- 2026.12.16 (2026-12-14)
> - **Client** : dans une note de projet, un clic sur la valeur de **Client** ouvre une fenêtre avec le champ de noms de **Demandeur** : les personnes et les organisations de vos contacts, et un nouveau nom s'ajoute comme personne, comme organisation ou sans fiche. Une personne ou une organisation devient un lien vers sa fiche; un clic sur un lien ouvre toujours la fiche.

> [!version]- 2026.12.15 (2026-12-10)
> - **Évènements** : un évènement va maintenant dans le journal, avec les notes du jour de la date de sa séance, sous le nom « AAAA-MM-JJ Nom », comme une rencontre, et il paraît dans la page **Journal**. Au démarrage, Portulan y déplace les évènements de `3. Ressources`, et les liens qui y mènent suivent. Un évènement dont la propriété **Projet** mène à un projet paraît sous ses documents, dans « Ressources rattachées au projet ».

> [!version]- 2026.12.14 (2026-12-10)
> - **Contacts** : une page Contacts, dans **Consulter**, présente toutes les fiches en tableau, en « Nom, Prénom », triées par nom de famille ou par prénom, avec une recherche et des filtres (Type, Unité, Organisation). Les fiches de personnes ont un prénom et un nom, demandés séparément à la création. Dans **Organisateur** et **Demandeur**, un nouveau nom s'ajoute comme personne ou comme organisation; une organisation n'a ni courriel ni lien Teams. La colonne Projets actifs nomme le premier projet de chacun, puis « +N », et **Nouveau** crée une personne ou une organisation.
> - **Archives** : une page Archives, dans **Consulter**, présente les projets archivés en tableau, de la clôture la plus récente à la plus ancienne, avec une recherche et des filtres (État, Année, Dossier).
> - **Explorateur** : `5. Contacts`, `4. Archives` et `Pièces jointes` n'y paraissent plus; leurs notes restent dans le coffre.
> - **Documents** : les ressources rattachées à un projet (propriété **Projet** d'une note de `3. Ressources`) paraissent sous ses documents, dans le groupe « Ressources rattachées au projet ».
> - **Clic droit** : les actions du tableau de bord d'une note (**Avancement**, **Documents**, **Espaces**, **Modifier**, **Transformer en projet**, **Créer une rencontre**, **Créer un évènement**, **Archiver le projet**, **Réactiver le projet**) paraissent aussi au clic droit sur la note, aux mêmes conditions : dans l'explorateur, sur un lien, sur une ligne de liste ou sur une rangée de tableau. Dans ce menu, **Renommer** rejoint **Supprimer**, comme dans l'explorateur.
> - **Fenêtres** : le bouton principal des fenêtres de modification s'appelle partout **Enregistrer** (**Modifier la fiche** et **Avancement** disaient « Mettre à jour »).
> - **Idées** : dans le tableau des idées (`3. Ressources/Idées`), **Nouveau** ouvre la fenêtre **Créer une idée**, la première colonne s'appelle « Nom » et l'état paraît avec son pictogramme, comme dans les tableaux Projets.
> - **Tableaux** : les tableaux Projets, Projets communs, Échéances et Idées prennent l'allure des pages Contacts et Archives : en-tête sur fond gris, rangées plus hautes et cadre aux coins arrondis. Dans Projets communs, la colonne Commentaire de la vue Tableau 2026-27 est plus étroite : la dernière colonne n'est plus coupée.

> [!version]- 2026.12.13 (2026-12-08)
> - **Documents** : changez l'ordre des documents en glissant un document par sa poignée, à sa gauche (au survol, dans la note), ou par **Monter**, **Descendre** et **Mettre en tête**. Pendant le glissement, un trait bleu montre la nouvelle place. Dans la liste de la note, le nouvel ordre s'enregistre tout de suite; dans la fenêtre **Documents**, il s'applique à **Enregistrer**.
> - **Things** : la commande « Ajouter le lien vers la note aux projets Things » ajoute le lien vers la note de projet aux projets Things créés avant la version 2026.12.12, à la fin de leurs notes, sans remplacer leur contenu. Un avis donne ensuite le nombre de projets mis à jour et les notes sans projet Things.

> [!version]- 2026.12.12 (2026-12-08)
> - **Deux appareils** : à l'ouverture d'Obsidian, Portulan attend que le dossier commun soit récupéré avant d'y écrire, et en cas de conflit, la version déjà envoyée par l'autre appareil est gardée. Un appareil resté fermé longtemps ne bloque plus la récupération du dossier commun.
> - **Things** : un jalon n'est pas une tâche. **Avancement** ne crée plus de tâches « Jalon : … » dans Things, et **Terminer** n'en marque plus; les jalons restent dans la section « Avancement » de la note. **Avancement** met toujours à jour l'échéance du projet Things. À la création d'un projet, les notes du projet Things reçoivent le lien vers la note de projet dans Obsidian.
> - **Barre d'état** : le crochet vert de la synchronisation est de nouveau dans un cercle, comme dans Obsidian; il se distingue du crochet gris du module Git.

> [!version]- 2026.12.11 (2026-12-08)
> - **Fenêtres séparées** : dans une note ouverte dans une nouvelle fenêtre, Portulan fonctionne comme dans la fenêtre principale (ordre des propriétés, poste au survol d'un nom, tableaux Projets et Projets communs, boutons ⓘ des Réglages, recherche, avis).
> - **Tableau de bord** : plus de bulle au survol des colonnes, tout est visible. Une valeur longue va à la ligne; toutes les attentes et toutes les personnes paraissent, chaque personne en lien vers sa fiche; un projet en retard montre aussi son état inscrit, en gris. Au clic droit, le prochain jalon offre le même menu que dans la liste Avancement de la note : **Terminer**, **Modifier**, qui ouvre Avancement sur ce jalon, et **Retirer**. Un lien vers plusieurs adresses ouvre le même menu au clic qu'au clic droit. Un lien dans un jalon ou une attente s'y affiche en lien, sans crochets, comme dans la liste Avancement.
> - **Fenêtre Avancement** : comme la fenêtre Documents, l'ajout et la modification d'un jalon ou d'une attente se font dans l'encadré du bas, puis **Mettre à jour**; plus de ✓ ni de + sur les lignes. Les menus « ··· » des fenêtres Avancement et Documents sont ceux du clic droit dans la note, avec leur titre et leurs pictogrammes; Documents y offre aussi **Ouvrir** et **Copier l'adresse**.
> - **Menus** : chaque menu a son titre gris et son ×, y compris le clic droit dans le texte d'une note (« Texte sélectionné » ou le nom de la note), sur une adresse web et dans les menus des propriétés (le nom de la propriété); un espace sépare les groupes d'entrées, sans trait, comme dans le menu Créer. Les menus des propriétés fonctionnent aussi dans une nouvelle fenêtre.
> - **Explorateur** : des notes et des dossiers pouvaient disparaître de l'explorateur, avec un vide à leur place, quand « À classer » contenait beaucoup de notes. Corrigé : « À classer » reste en tête, sans disparition.
> - **Propriétés** : une valeur longue dans une liste, comme une adresse OneDrive, reste entière dans un rectangle aux coins arrondis, au lieu d'un ovale autour du texte.
> - **Mise à jour** : la mise à jour depuis Obsidian remplace aussi le texte des licences du style (LICENCES-TIERS.txt).

> [!version]- 2026.12.10 (2026-12-08)
> - **Projets** : dans la liste Documents et dans la fenêtre Documents, chaque document montre son type, d'après son adresse : un pictogramme au début de la ligne et une étiquette après le titre, par exemple Word, Excel, PDF, Dossier, Teams ou Page web.
> - **Pictogrammes** : ceux de Portulan et la plupart de ceux d'Obsidian viennent maintenant d'Octicons, le jeu de pictogrammes de GitHub : ruban, explorateur, barres d'outils, menus, propriétés et fenêtres. Ils ont la même taille partout, dans l'interface comme dans les notes; le champ **Rechercher** de l'explorateur est un peu plus grand. Le logo de Portulan ne change pas.
> - **Explorateur** : les lignes de l'explorateur, des signets, de la recherche et du plan sont un peu plus hautes, comme l'arborescence des fichiers de GitHub.

> [!version]- 2026.12.9 (2026-12-08)
> - **Mises à jour** : Portulan cherche une nouvelle version à chaque démarrage d'Obsidian, et non plus une fois par jour.
> - **Démarrage** : la note « Raccourcis clavier » ne s'ouvre plus dans la barre latérale droite au démarrage.
> - **Projets** : dans la liste Documents, un lien vers une note, dans la description d'un document, s'ouvre d'un clic. Un document de votre OneDrive, synchronisé sur l'ordinateur, s'ouvre dans son application, par exemple draw.io ou Word; Option-clic (Alt sous Windows) ouvre la version web. Dans la fenêtre Documents, **Modifier** ouvre le document dans l'encadré du bas, avec des champs en pleine largeur; **Enregistrer** applique la modification.
> - **Teams** : les liens Teams ouverts par Portulan, dans la liste Documents, le tableau de bord ou l'avis d'archivage, s'ouvrent dans l'application Teams plutôt que sur le Web. Le réglage **Ouvrir Teams dans l'application**, sous Intégrations, coché par défaut, permet de revenir au Web; Option-clic (Alt sous Windows) ouvre aussi le Web.
> - **Menus** : le clic droit sur une ligne des listes Avancement et Documents, sur un lien ou une colonne du tableau de bord, ou sur une note récente de l'Accueil, ouvre un menu propre à l'élément, par exemple **Ouvrir sur le Web**, **Copier l'adresse**, **Terminer**, **Modifier** ou **Retirer**, avec **Annuler** dans l'avis. Le menu d'édition d'Obsidian (Formater, Couper, Coller) ne paraît plus sur les éléments de Portulan. Dans la fenêtre Avancement, **Mettre à jour** garde aussi un jalon en modification. Les entrées des menus ne répètent plus leur titre : **Modifier** sous « Échéance », **Installer la version**, **Afficher le dossier** et **Masquer le dossier** dans le menu de la version.

> [!version]- 2026.12.8 (2026-12-07)
> - **Contacts** : **Modifier**, dans le tableau de bord d'une fiche, ouvre une fenêtre avec ses propriétés de base : poste, unité, organisation, courriel et téléphone d'une personne, ou adresse d'une organisation. Une nouvelle fiche commence son historique par « Fiche créée », dans un tableau au style des autres tableaux de Portulan. Au survol du nom d'une personne, une bulle montre son poste et son unité.
> - **Interface** : au clic droit, Créer un contact et Créer une idée portent le pictogramme de leur type, comme le menu Créer. Dans le tableau de bord, une valeur vide s'accorde avec son libellé (Poste : « Aucun »). Tout champ d'adresse web affiche « Adresse URL ». Une note ouverte depuis la page Journal, la page Idées ou une fiche du tableau commun s'ouvre de nouveau en mode d'édition.
> - **Projets** : le tableau de bord nomme ses liens d'après leur service : OneDrive, Teams, GitHub. **Espaces** : cochez OneDrive, Teams ou GitHub, puis donnez son adresse URL, ou créez le dossier qui manque; à l'archivage, Portulan rappelle d'archiver l'équipe Teams.

> [!version]- 2026.12.7 (2026-12-07)
> - **Interface** : le titre de la note, les intertitres, les noms de l'explorateur, les onglets et l'en-tête s'affichent de nouveau tels qu'écrits, avec leurs majuscules.
> - **Tableaux** : la colonne État est plus large : « À titre optionnel » y tient en entier.

> [!version]- 2026.12.6 (2026-12-06)
> - **Journal des modifications** : après une mise à jour, s'il est déjà ouvert, son onglet revient devant, au lieu d'un deuxième.
> - **Accueil** : le champ de recherche dit « Rechercher », comme celui de l'explorateur.
> - **Tableaux** : présentation du tableau de bord des notes. Projets et Projets communs : colonnes Nom, État, Échéance et Priorité, puis les autres; l'état paraît comme dans la note, « En retard » compris; l'échéance passe au jaune le jour même et au rouge une fois dépassée; la priorité en chiffre, alignée à droite. Un clic sur le nom ouvre le projet; **Nouveau** ouvre la fenêtre Créer un projet. Dans Projets, l'échéance se modifie dans le tableau, et l'état, la priorité, le volet et le secteur ouvrent leur menu. Dans Projets communs, les fiches des collègues se lisent seulement; vos propres projets s'y modifient, et c'est leur note qui change.
> - **Installateur Windows** : il ne reste plus bloqué à « Connexion à GitHub » quand Git Credential Manager ne se ferme pas après la connexion dans le navigateur; au-delà de 10 minutes, il s'arrête avec un message.
> - **Réglages** : un bouton ⓘ au bout de chaque réglage affiche sa description, en une phrase, au survol, au clavier ou d'un clic.
> - **Interface** : le contour qui marque l'élément actif, au clavier (touche Tab) comme dans un champ en cours de saisie, est bleu, comme dans GitHub.
> - **Notes de projet** : dans **Avancement**, les jalons atteints sont repliés sous **Complétés**, au bas de la liste. Le tableau de bord écrit « Jalon » et « Attente » au singulier quand il y en a un, ou aucun. L'échéance y passe au jaune le jour même et au rouge une fois dépassée, comme dans les tableaux. Dans **Avancement**, la priorité paraît en chiffre seul, comme dans le tableau de bord.
> - **Mise à jour** : message de fin d'installation simplifié : « Signature vérifiée : clé ‹nom› ».
> - **Explorateur** : le bouton **Tout réduire** revient, au bout de la rangée du champ **Rechercher**. Les dossiers de la structure sont verrouillés : ils ne se déplacent plus par erreur, et un dossier déplacé quand même revient à sa place.

> [!version]- 2026.12.5 (2026-12-06)
> - **Mises à jour** : la fenêtre d'installation ne montre que la liste des changements de la version.
> - **Journal des modifications** : il s'ouvre en mode lecture, sans cadre autour des versions.

> [!version]- 2026.12.4 (2026-12-06)
> - **Mises à jour** : sur ordinateur, Portulan s'installe depuis Obsidian. Une notification, avec **Installer**, et un point vert après le numéro de version annoncent une version signée. **Mises à jour**, dans le menu de la version, ouvre ce journal, avec l'état en haut. Portulan vérifie la signature, fait une copie de sauvegarde, puis redémarre Obsidian.
> - **Notes de projet** : l'état **En retard**, en rouge, quand l'échéance est passée. Dans **Avancement**, le menu **···** modifie, rouvre ou retire un jalon ou une attente, classés sous **Courant**, **Suivants** et **Complétés**. Dans **Documents**, le même menu, avec les encadrés **Joint** et **Ajouter**. Les listes de la note sont verrouillées; leurs liens s'ouvrent d'un clic.
> - **Tableau de bord** : un clic sur l'état (projet, idée) ou sur l'évaluation (ressource) ouvre la liste des valeurs.
> - **Réglages** : l'effet de chaque réglage au survol de son nom, le détail dans la documentation. **Responsable** devient **Propriétaire**; texte de la note raccourci, avec l'icône **Synchroniser**.
> - **Dates** : toutes en AAAA-MM-JJ, en chiffres de largeur égale dans les listes.
> - **Propriétés** : **Ajouter une propriété** est une action en texte.
> - **Journal des modifications** : regroupé et resserré; chaque version se déplie. Le détail des anciennes versions reste dans l'historique du répertoire GitHub.
> - **Bannières** : variante Info de Primer, en bleu, pour « Fichier géré par Portulan » et l'encadré de mise à jour; une seule bannière par note, et le journal n'a plus « Fichier géré ».

> [!version]- 2026.12.3 (2026-12-05)
> - **Notes de projet** : un tableau de bord sous le titre : état aux couleurs de GitHub, échéance, priorité, prochain jalon, attente, liens et actions **Avancement**, **Documents** et **Propriétés**. « Historique » devient la liste « Avancement », convertie au démarrage. Les fenêtres **Avancement** (⌥ ⌘ A) et **Documents** (⌥ ⌘ D) les mettent à jour.
> - **Autres notes** : le même tableau de bord pour tous les types de Portulan.
> - **Things**, sur Mac : l'échéance et les jalons deviennent des dates du projet Things.
> - **Titres** : ceux de GitHub, en minuscules, comme l'explorateur et les onglets; numéros des dossiers masqués.
> - **Noms** : réunion interne « AAAA-MM-JJ ‹équipe› », duo « AAAA-MM-JJ ‹Prénom› », renommés au démarrage; « documents » devient **Infonuagique**.
> - **Journal et recherche** : nom complet et date de chaque note; le **×** de la recherche efface le texte.

> [!version]- 2026.12.2 (2026-12-03)
> - **Ruban et explorateur** : **Suivre** devient **Consulter**; l'icône de la note du jour est en haut de l'explorateur; nouveaux pictogrammes.
> - **Journal et Idées** : la page s'ouvre en haut.

> [!version]- 2026.12.1 (2026-12-03)
> - **Interface** : police Mona Sans et texte de 14 px partout; pictogrammes d'Iconoir; ruban réorganisé, logo fixe; plus de filets; le bleu est réservé aux liens.
> - **Accueil et Journal** : la Passerelle devient l'Accueil, et l'ancien Accueil, Lisez-moi; nouvelle page Journal, par années et par mois; « Journal quotidien » devient « Note du jour ».
> - **Explorateur et recherche** : « + À classer » devient « À classer »; champ **Rechercher** (Omnisearch) en haut de l'explorateur.
> - **Idées** : menu **Idées** du ruban (**Créer**, **Liste**), type facultatif, dossier masqué.
> - **Fenêtres** : plus de « facultatif » ni de filets; champs qui s'agrandissent; messages à l'infinitif.
> - **Réglages** : groupes titrés; cases **OneDrive** et **Développement**, avec leur fenêtre de configuration.
> - **Clic droit** : **Supprimer** pour toute note.

> [!version]- 2026.12.0 (2026-12-02)
> - **Passerelle et recherche** : la page « Nouvel onglet » devient la Passerelle; Omnisearch remplace la recherche d'Obsidian.
> - **Onglets** : une note déjà ouverte revient devant; le **+** des onglets crée une note à classer.
> - **Ruban et menus** : ruban élargi; menus titrés, fermés par un **×**.
> - **Contacts** : sous-dossiers **Personnes** et **Organisations**.
> - **Créer un projet** : deux colonnes; échéance et demandeur obligatoires.
> - **Journal quotidien** : **Créer une rencontre** et **Créer un évènement**; « Activités de la journée ».
> - **Deux appareils** : la fiche d'un projet est envoyée dès sa modification.

> [!version]- 2026.11.38 à 2026.11.47 (2026-11-30)
> - **Installation** : l'installateur se télécharge du répertoire public `bibudem/portulan`, sans compte GitHub; les étapes du premier lancement sont à sa dernière page.
> - **Duos et réunions internes** : propriété **Participants**; repères de partage à droite des titres; texte reçu précédé du prénom.
> - **Réglages communs** : **Équipe interne**, dans l'ordre de la prise de notes, et **Hors rotation**.
> - **Classement** : une note à classer déposée dans un dossier prend le type de ce dossier.
> - **Propriétés et notifications** : le même ordre et le même style partout.
> - **Réglages** : libellés en français; case **Mode développeur**.
> - **Deuxième appareil** : un modèle copié par Obsidian Sync n'est plus exécuté.

> [!version]- 2026.11.17 à 2026.11.37 (2026-11-29)
> - **Idées** : l'organisateur d'idées, avec **Transformer en projet**.
> - **Notes de projet** : boutons sous les propriétés, dont **Archiver le projet** et **Réactiver le projet**.
> - **Marque** : pictogramme de Portulan devant les titres et dans les notifications; bannière des fichiers gérés.
> - **Ruban et barre d'état** : icônes **Créer**, **Tableaux** et **Synchroniser** (⌥ ⌘ S); le dossier `Portulan` est masqué, et le menu de la version l'affiche.
> - **Menus** : ceux d'Obsidian, avec les entrées de Portulan en tête.

> [!version]- 2026.11.11 à 2026.11.16 (2026-11-28)
> - **Structure** : tout Portulan dans le dossier `Portulan`; vocabulaire « commun »; répertoire `portulan-bibudem/commun-rcs`.
> - **Apparence** : modes clair et sombre de Primer; nouveau logo.
> - **Modèles** : une nouvelle note n'a que ses propriétés remplies.
> - **Réglages communs** : priorités, volets et secteurs propres à l'équipe.
> - **Contacts** : import vCard; liste de personnes copiée de Teams ou d'Outlook (⌥ ⌘ C).
> - **Jalons** : commande « Ajouter un jalon » (⌥ ⌘ H).
> - **Deuxième appareil** : l'installateur le reconnaît.

> [!version]- 2026.11.1 à 2026.11.9 (jusqu'au 2026-11-26)
> - **Première version** (2026.11.1), puis « Ajouter au suivi » et ce journal.
> - **Partage** : projets partagés entre collaborateurs internes; duos et réunions internes, chiffrés.
> - **Création** : menu **+** et une fenêtre par type de note, au même gabarit.
> - **Espaces du projet** : dossier OneDrive, projet Things, dossier de code et répertoire GitHub, collection Zotero, à la création, à l'archivage et à la suppression.
> - **Tableau de suivi** : échéances en retard en rouge, mois actifs, commentaire au survol.
> - **Propriétés** : menus des choix permis et commande « Modifier une propriété ».
> - **Tâches** : case `taches_actives`, pour gérer ses tâches ailleurs.
