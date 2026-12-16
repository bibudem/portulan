# Prochaine version (2026.12.20)
Les changements de la prochaine version de Portulan, inscrits au fur et à mesure, regroupés par thème : une puce par thème, une phrase ou deux, pour les utilisateurs. Le numéro est celui que la production donnera ce mois-ci. À la production, `outils/produire_configuration.py` verse ces changements dans le journal des modifications de Portulan, sous le numéro et la date de la version, puis remet ce fichier à zéro.

## Changements
- **Rôles** : le menu du rôle d'un projet se termine par **Nouveau rôle…**, qui ajoute un rôle à la liste des réglages et le donne au projet. Les rôles y sont en ordre alphabétique, même ajoutés à la main dans les réglages. « Présenter » s'ajoute aux rôles proposés aux nouveaux coffres.
- **Propriétés** : le menu **Ajouter une propriété** présente les propriétés en ordre alphabétique, comme les menus **Volet** et **Secteur**, même quand une valeur est ajoutée à la fin de la liste commune.
- **Évènements** : la catégorie est inscrite avec la majuscule, comme dans le menu : « Atelier », « Journée d'études ». Au démarrage, Portulan corrige la catégorie des notes d'évènement existantes.
- **Contacts** : dans le panneau des propriétés, un clic sur **Organisateur**, **Formateur**, **Demandeur**, **Responsable**, **Bibl. disciplinaire** ou **Participants** ouvre la fenêtre de **Client**. Elle propose vos contacts, et un nom absent y reçoit sa fiche. Un nom déjà inscrit en texte qui a une fiche devient un lien vers elle.
- **Mises à jour** : quand une mise à jour échoue, la raison venue du système est dite en français : fichier occupé, accès refusé, disque plein, serveur introuvable.
