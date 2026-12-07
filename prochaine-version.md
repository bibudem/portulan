# Prochaine version (2026.12.6)
Les changements de la prochaine version de Portulan, inscrits au fur et à mesure, regroupés par thème : une puce par thème, une phrase ou deux, pour les utilisateurs. Le numéro est celui que la production donnera ce mois-ci. À la production, `outils/produire_configuration.py` verse ces changements dans le journal des modifications de Portulan, sous le numéro et la date de la version, puis remet ce fichier à zéro.

## Changements
- **Journal des modifications** : après une mise à jour, s'il est déjà ouvert, son onglet revient devant, au lieu d'un deuxième.
- **Accueil** : le champ de recherche dit « Rechercher », comme celui de l'explorateur.
- **Tableaux** : présentation du tableau de bord des notes. Projets et Projets communs : colonnes Nom, État, Échéance et Priorité, puis les autres; l'état paraît comme dans la note, « En retard » compris; l'échéance passe au jaune le jour même et au rouge une fois dépassée; la priorité en chiffre, alignée à droite. Un clic sur le nom ouvre le projet; **Nouveau** ouvre la fenêtre Créer un projet. Dans Projets, l'échéance se modifie dans le tableau, et l'état, la priorité, le volet et le secteur ouvrent leur menu. Dans Projets communs, les fiches des collègues se lisent seulement; vos propres projets s'y modifient, et c'est leur note qui change.
- **Installateur Windows** : il ne reste plus bloqué à « Connexion à GitHub » quand Git Credential Manager ne se ferme pas après la connexion dans le navigateur; au-delà de 10 minutes, il s'arrête avec un message.
- **Réglages** : un bouton ⓘ au bout de chaque réglage affiche sa description, en une phrase, au survol, au clavier ou d'un clic.
- **Interface** : le contour qui marque l'élément actif, au clavier (touche Tab) comme dans un champ en cours de saisie, est bleu, comme dans GitHub.
- **Notes de projet** : dans **Avancement**, les jalons atteints sont repliés sous **Complétés**, au bas de la liste. Le tableau de bord écrit « Jalon » et « Attente » au singulier quand il y en a un, ou aucun. L'échéance y passe au jaune le jour même et au rouge une fois dépassée, comme dans les tableaux. Dans **Avancement**, la priorité paraît en chiffre seul, comme dans le tableau de bord.
- **Mise à jour** : message de fin d'installation simplifié : « Signature vérifiée : clé ‹nom› ».
- **Explorateur** : le bouton **Tout réduire** revient, au bout de la rangée du champ **Rechercher**. Les dossiers de la structure sont verrouillés : ils ne se déplacent plus par erreur, et un dossier déplacé quand même revient à sa place.
