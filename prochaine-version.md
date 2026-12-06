# Prochaine version (2026.12.4)
Les changements de la prochaine version de Portulan, inscrits au fur et à mesure, regroupés par thème : une puce par thème, une phrase ou deux, pour les utilisateurs. Le numéro est celui que la production donnera ce mois-ci. À la production, `outils/produire_configuration.py` verse ces changements dans le journal des modifications de Portulan, sous le numéro et la date de la version, puis remet ce fichier à zéro.

## Changements
- **Mises à jour** : sur ordinateur, Portulan s'installe depuis Obsidian. Une notification, avec **Installer**, et un point vert après le numéro de version annoncent une version signée. **Mises à jour**, dans le menu de la version, ouvre ce journal, avec l'état en haut. Portulan vérifie la signature, fait une copie de sécurité, puis redémarre Obsidian.
- **Notes de projet** : l'état **En retard**, en rouge, quand l'échéance est passée. Dans **Avancement**, le menu **···** modifie, rouvre ou retire un jalon ou une attente, classés sous **Courant**, **Suivants** et **Complétés**. Dans **Documents**, le même menu, avec les encadrés **Joint** et **Ajouter**. Les listes de la note sont verrouillées; leurs liens s'ouvrent d'un clic.
- **Tableau de bord** : un clic sur l'état (projet, idée) ou sur l'évaluation (ressource) ouvre la liste des valeurs.
- **Réglages** : l'effet de chaque réglage au survol de son nom, le détail dans la documentation. **Responsable** devient **Propriétaire**; texte de la note raccourci, avec l'icône **Synchroniser**.
- **Dates** : toutes en AAAA-MM-JJ, en chiffres de largeur égale dans les listes.
- **Propriétés** : **Ajouter une propriété** est une action en texte.
- **Journal des modifications** : regroupé et resserré; chaque version se déplie. Le détail des anciennes versions reste dans l'historique du répertoire GitHub.
- **Bannières** : variante Info de Primer, en bleu, pour « Fichier géré par Portulan » et l'encadré de mise à jour; une seule bannière par note, et le journal n'a plus « Fichier géré ».
