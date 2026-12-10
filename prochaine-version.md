# Prochaine version (2026.12.15)
Les changements de la prochaine version de Portulan, inscrits au fur et à mesure, regroupés par thème : une puce par thème, une phrase ou deux, pour les utilisateurs. Le numéro est celui que la production donnera ce mois-ci. À la production, `outils/produire_configuration.py` verse ces changements dans le journal des modifications de Portulan, sous le numéro et la date de la version, puis remet ce fichier à zéro.

## Changements
- **Évènements** : un évènement va maintenant dans le journal, avec les notes du jour de la date de sa séance, sous le nom « AAAA-MM-JJ Nom », comme une rencontre, et il paraît dans la page **Journal**. Au démarrage, Portulan y déplace les évènements de `3. Ressources`, et les liens qui y mènent suivent. Un évènement dont la propriété **Projet** mène à un projet paraît sous ses documents, dans « Ressources rattachées au projet ».
