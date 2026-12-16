---
description: Installation de Portulan sur un poste Windows, premier lancement, vérification et mise à jour.
---
## Introduction
L'installation nécessite un poste Windows et se fait en quatre étapes :
1. [[#GitHub|Préparez votre compte GitHub]].
2. [[#Installateur|Lancez l'installateur]].
3. [[#Premier lancement|Activez les modules dans Obsidian]].
4. [[#Vérification|Vérifiez le partage]].
## GitHub
GitHub héberge les fichiers partagés. Un compte est nécessaire.
1. Utilisez un compte GitHub dont l'adresse principale est votre adresse `@umontreal.ca`. Si vous n'en avez pas, créez-en un sur [github.com](https://github.com) avec cette adresse. Si votre compte utilise une autre adresse, ajoutez-y votre adresse `@umontreal.ca` et faites-en l'adresse principale : photo de profil → **Settings** → **Emails**. GitHub n'autorise qu'un seul compte gratuit : n'en créez pas un second.
2. Activez la double authentification : voir [[#Double authentification]].
3. Transmettez l'identifiant de votre compte à la personne-ressource : voir [[06 Dépannage#Contact|Contact]]. L'identifiant apparaît quand vous sélectionnez votre photo de profil, en haut à droite de github.com.
4. Acceptez l'invitation à rejoindre l'organisation `portulan-bibudem`, reçue par courriel.
### Double authentification
L'organisation `portulan-bibudem` exige la double authentification : sans elle, l'invitation ne peut pas être acceptée. À chaque connexion, GitHub demande ensuite un code à six chiffres, produit par une application d'authentification.
1. Installez une application d'authentification sur votre téléphone, par exemple Microsoft Authenticator.
2. Sur github.com, sélectionnez votre photo de profil, puis **Settings** → **Password and authentication**.
3. Sélectionnez **Enable two-factor authentication**.
4. Lisez le code QR avec l'application, puis entrez le code à six chiffres.
5. Sélectionnez **Download** pour enregistrer les codes de récupération. Conservez-les en lieu sûr, hors du coffre : ils vous permettront de vous connecter si vous perdez votre téléphone.
6. Sélectionnez **I have saved my recovery codes**.
## Installateur
L'installateur `Portulan-‹version›.exe` est joint à la [dernière version](https://github.com/bibudem/portulan/releases/latest) du répertoire GitHub public `bibudem/portulan`. Il installe Obsidian et Git au besoin, puis Portulan, dans un nouveau coffre ou dans un coffre existant. Dans un coffre où Portulan est déjà installé, il fait la [[#Mise à jour|mise à jour]].
| | Nouveau coffre | Coffre existant |
| --- | --- | --- |
| Situation | Vous n'avez pas de coffre Obsidian, ou vous repartez de zéro | Vous avez déjà un coffre et voulez le conserver |
| Emplacement | Celui que propose l'installateur : `OneDrive\Obsidian\Université de Montréal` | Le dossier racine du coffre, qui contient le dossier caché `.obsidian` |
| Contenu conservé | — | Vos notes, vos dossiers, votre thème et vos autres modules |

1. Fermez Obsidian.
2. Sur la page de la [dernière version](https://github.com/bibudem/portulan/releases/latest), téléchargez `Portulan-‹version›.exe`, puis ouvrez-le.
3. Suivez les étapes de l'installateur. Dans un coffre existant sans classement PARA, indiquez le dossier de vos notes de projet : toute note créée dans ce dossier devient une note de projet. La page **Modules** offre quatre fonctions : le gestionnaire de contacts, le gestionnaire de tâches, les menus des propriétés et l'organisateur d'idées.
4. Si Windows demande d'autoriser Git pour Windows, sélectionnez **Oui**.
5. Si la fenêtre « Connect to GitHub » apparaît, sélectionnez **Sign in with your browser**, puis connectez-vous à GitHub. Sur la page « Authorize Git Credential Manager », vérifiez que `portulan-bibudem` apparaît sous « Organization access », sélectionnez **Authorize git-ecosystem**, puis fermez l'onglet.
6. À la page « Installation terminée », sélectionnez **Terminer**. Obsidian s'ouvre.

Vous pourrez ensuite modifier vos choix dans la note `Portulan/Réglages` : voir [[02 Fonctionnalités#Réglages|Réglages]]. Si l'installation s'arrête, transmettez le journal `Portulan - journal d'installation.log`, qui s'ouvre dans le Bloc-notes, à la personne-ressource : voir [[06 Dépannage#Contact|Contact]].
## Premier lancement
L'installateur ne peut pas activer les modules : effectuez ces étapes sur chaque appareil. Sans elles, les nouvelles notes restent vides et le suivi ne démarre pas. La page finale de l'installateur les reprend.
1. **Faire confiance à l'auteur du coffre.** À l'ouverture, Obsidian le demande. Sélectionnez **Faire confiance à l'auteur et activer les modules**. Les paramètres s'ouvrent. Si la fenêtre n'apparaît pas, ouvrez les paramètres avec la roue dentée, en bas à gauche.
2. **Activer Templater.** À gauche, sous **Modules complémentaires**, sélectionnez **Templater**, puis activez :
    - **Trigger Templater on new file creation**
    - **Enable startup templates**

    Chaque fois, cochez **I understand the risks**, puis sélectionnez **Enable**.
3. **Redémarrer Obsidian.** Fermez les paramètres, puis redémarrez Obsidian. L'Accueil apparaît : voir [[02 Fonctionnalités#Accueil|Accueil]].

Si Obsidian ne s'ouvre pas à la fin de l'installation, ouvrez-le et sélectionnez **Ouvrir**, à droite de « Ouvrir un dossier comme coffre ». Collez le chemin du coffre, déjà dans le presse-papiers, avec <kbd>Ctrl</kbd>+<kbd>V</kbd>, puis sélectionnez **Sélectionner un dossier**.
> [!important] Coffre existant
> Ajoutez vos notes de projet au suivi une à une : voir [[03 Suivi et partage#Notes existantes|Notes existantes]].
## Vérification
1. Sélectionnez l'icône **Créer** du ruban → **Projet**. Inscrivez un nom d'essai, puis sélectionnez **Créer**.
2. Vérifiez que le fichier `‹projet› (fiche).md` apparaît dans `Portulan/Commun/Membres/‹Prénom Nom›`.
3. Sélectionnez l'icône **Synchroniser** du ruban de gauche.
4. Sur github.com, vérifiez que le fichier apparaît dans `portulan-bibudem/commun-rcs`.
5. Supprimez la note d'essai. Son fichier de métadonnées est mis à la corbeille.

En cas de problème, voir [[06 Dépannage]].
## Mise à jour
La mise à jour conserve vos notes et vos réglages. Sur ordinateur, elle se fait depuis Obsidian.
1. Quand une nouvelle version est publiée, une notification l'annonce, avec **Installer la version ‹version›**, et un point vert suit le numéro de version, en bas à droite. Fermez d'abord Obsidian sur vos autres appareils.
2. Sélectionnez **Installer la version ‹version›**, dans la notification ou dans le menu du numéro de version. Pour vérifier vous-même, sélectionnez **Mises à jour** : le haut du journal des modifications indique si une version est disponible, avec **Installer la version ‹version›**.
3. Lisez les notes de la version, cochez la case, puis sélectionnez **Installer**. Portulan vérifie la signature de la version, puis copie les fichiers qu'il remplace dans `Documents/Sauvegardes Obsidian`.
4. Sélectionnez **Redémarrer**, ou **Plus tard** pour redémarrer Obsidian vous-même. Si la mise à jour s'arrête en cours de route, sélectionnez **Réessayer** dans l'avis. La note `Journal des modifications` apparaît une fois. Elle reste accessible par l'Accueil ou par le numéro de version.

Portulan n'annonce et n'installe que les versions signées par son responsable. Si la mise à jour depuis Obsidian échoue, sous Windows :
1. Fermez Obsidian.
2. Lancez le nouvel installateur, comme à l'[[#Installateur|installation]], et choisissez le même coffre.
3. Ouvrez Obsidian.
## Deuxième appareil
Un même coffre peut servir sur deux appareils, synchronisé par Obsidian Sync ou par un autre service. Seul le dossier `Portulan/Commun` fait exception : le module Git le synchronise sur chaque appareil.
1. Sur chaque appareil, avant la première synchronisation du deuxième, excluez `Portulan/Commun` de la synchronisation. Avec Obsidian Sync, activez d'abord le module principal Sync, désactivé dans un nouveau coffre (**Paramètres** → **Modules principaux** → **Sync**), puis : **Paramètres** → **Sync** → **Dossiers exclus** → **Gérer**, choisissez le dossier, puis sélectionnez **Terminé**. Avec un autre service, utilisez son réglage équivalent.
2. Copiez le fichier `Portulan/Machines/.cle-privee.json` du premier appareil au même endroit sur le deuxième, par une clé USB ou AirDrop, avant le premier lancement du deuxième. Obsidian Sync ne copie pas les fichiers dont le nom commence par un point. Sans cette copie, Portulan crée une nouvelle clé, et les notes de duo reçues ensuite ne sont plus lisibles sur le premier appareil. Ne déposez jamais ce fichier dans OneDrive, dans un courriel ni dans GitHub.
3. Sur le deuxième appareil, lancez l'installateur. Il copie le répertoire GitHub dans `Portulan/Commun`, sans toucher au reste du coffre.
4. Effectuez les étapes du [[#Premier lancement|premier lancement]].
