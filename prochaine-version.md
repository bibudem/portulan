# Prochaine version (2026.12.12)
Les changements de la prochaine version de Portulan, inscrits au fur et à mesure, regroupés par thème : une puce par thème, une phrase ou deux, pour les utilisateurs. Le numéro est celui que la production donnera ce mois-ci. À la production, `outils/produire_configuration.py` verse ces changements dans le journal des modifications de Portulan, sous le numéro et la date de la version, puis remet ce fichier à zéro.

## Changements
- **Deux appareils** : à l'ouverture d'Obsidian, Portulan attend que le dossier commun soit récupéré avant d'y écrire, et en cas de conflit, la version déjà envoyée par l'autre appareil est gardée. Un appareil resté fermé longtemps ne bloque plus la récupération du dossier commun.
- **Things** : un jalon n'est pas une tâche. **Avancement** ne crée plus de tâches « Jalon : … » dans Things, et **Terminer** n'en marque plus; les jalons restent dans la section « Avancement » de la note. **Avancement** met toujours à jour l'échéance du projet Things. À la création d'un projet, les notes du projet Things reçoivent le lien vers la note de projet dans Obsidian.
- **Barre d'état** : le crochet vert de la synchronisation est de nouveau dans un cercle, comme dans Obsidian; il se distingue du crochet gris du module Git.
