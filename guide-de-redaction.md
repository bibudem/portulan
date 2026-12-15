# Guide de rédaction de Portulan

Règles adoptées le 2026-11-28. Elles s'appliquent à tout ce que lisent les utilisateurs et l'équipe : documentation (`documentation/`, page Hélios), README du projet et du répertoire commun, notes de Portulan (`source/`), fenêtres et messages de Portulan, installateurs, notes du coffre de travail.

Elles ne s'appliquent pas aux archives (entrées publiées du journal des modifications), aux commentaires du code ni à `CLAUDE.md`.

## Présentation de Portulan

Décision du 2026-11-28 : ne plus présenter Portulan comme fait « pour l'équipe RCS ». Partout où Portulan est présenté, écrire ces deux phrases, toujours sur deux lignes séparées :

> Portulan est une configuration d'Obsidian : suivi et partage des projets, création guidée des notes et automatisation des flux de travail.
>
> *Portulan est un projet développé à l'interne par l'équipe Recherche et communication savante (Direction de la recherche et des initiatives numériques) des Bibliothèques de l'Université de Montréal.*

La deuxième ligne est une mention de provenance : elle s'écrit en italique, partout (2026-11-28).

Slogan, choisi le 2026-11-28 : « Guidez vos notes, pilotez vos projets ». À côté du logo, sans ponctuation finale, comme un titre. Dans une phrase : « Portulan : guidez vos notes, pilotez vos projets. », avec une minuscule après le deux-points.

Noms officiels, ceux de la page « Notre équipe » du site des Bibliothèques (vérifiés le 2026-11-28) : l'équipe « Recherche et communication savante », au singulier, et la « Direction de la recherche et des initiatives numériques ».

## Règles générales

1. **Un seul mode pour les consignes : l'impératif, au vouvoiement** (« Ouvrez », « Sélectionnez », « Choisissez »). L'OQLF accepte l'infinitif et l'impératif, à condition de les employer de manière uniforme dans un même texte; pour le Web, elle suggère de s'adresser directement aux gens avec *vous*.
2. **Phrases courtes, une idée par phrase, à la voix active.** L'information essentielle vient en premier.
3. **Des verbes plutôt que des noms dans le texte courant** (« ouvrir une session » plutôt que « ouverture d'une session »). Les libellés (titres, cases, étapes d'avancement) restent des groupes nominaux.
4. **Titres courts** (environ 60 caractères au plus), majuscule initiale seulement, sans ponctuation finale.
5. **Procédures en étapes numérotées**, une action par étape. Énumérations en listes à puces plutôt qu'en longues phrases.
6. **Éléments d'interface en gras, tels qu'ils s'affichent** : **Paramètres** → **Templater**. Noms de boutons en gras aussi, comme dans Primer et GitHub : **Synchroniser**, **Ajouter au suivi**. Noms de fichiers, de dossiers et de propriétés en code : `Portulan/Réglages`, `taches_actives`.
7. **« Sélectionnez » plutôt que « cliquez »** (2026-11-29) : on sélectionne un bouton, un menu, une option ou une icône (« Sélectionnez **Ajouter au suivi** »). « Clic droit » et « double-cliquez » restent, puisque ce sont des gestes et non des choix.
8. **Ton neutre dans les notes de Portulan** (2026-11-29) : ni « vous » ni « vos » hors des consignes, qui restent à l'impératif (« Les notes restent dans le coffre de leur auteur. » plutôt que « Vos notes demeurent dans votre coffre. »). Le titulaire du coffre est le « propriétaire du coffre ».
9. **Pas de redite** : un renseignement se dit une fois, au meilleur endroit; ailleurs, un lien.
10. **Typographie québécoise (OQLF)** :
   - espace insécable avant le deux-points;
   - aucune espace avant le point-virgule, le point d'interrogation et le point d'exclamation;
   - guillemets français « », avec une espace insécable à l'intérieur;
   - points de suspension en un seul caractère (…), collés au mot qui précède;
   - trait d'union, tiret (–) et flèche (→) selon leur usage.
11. **Vocabulaire** (2026-12-15) : « copie de sauvegarde » ou « sauvegarde », jamais « copie de sécurité » (choix de l'équipe; « copie de sauvegarde » est le premier terme de la fiche du [Grand dictionnaire terminologique](https://vitrinelinguistique.oqlf.gouv.qc.ca/fiche-gdt/fiche/8382867/copie-de-sauvegarde)).

## Interfaces (installateurs, fenêtres et messages de Portulan)

1. **Titre de page ou de fenêtre** : court, sans ponctuation finale (« Coffre », « Identité »).
2. **Sous le titre, une seule phrase**, qui dit quoi faire. Une liste seulement pour des cas distincts. Pas de second paragraphe.
3. **Libellés des cases et des champs** : groupes nominaux, sans point final.
4. **Descriptions des cases** : une phrase complète au présent, qui décrit ce qui se passe, avec un point final; même construction partout.
5. **Étapes d'avancement** : groupe nominal suivi de points de suspension (« Configuration du coffre… »).
6. **Boutons** : un verbe précis (« Installer », « Créer », « Archiver »); « Terminer » à la dernière page d'un assistant (2026-11-29). Dans l'installateur, aucun nom de bouton dans le texte : Inno Setup ne peut pas le mettre en gras.
7. **Messages** : ce qui s'est passé, puis quoi faire, à l'impératif (« Zotero ne répond pas. Ouvrez Zotero, puis réessayez. »).
8. **Page d'accueil d'un assistant** : le nom et la version en titre, la phrase de présentation, puis la condition à remplir avant de commencer (2026-11-29).
9. **Bannière ou encadré, jamais les deux** (2026-11-29) : une note qui a la bannière de Portulan (« Fichier géré par Portulan ») n'a pas d'encadré (« > [!NOTE] ») qui redit la même chose. Le message va dans la bannière.

### Textes de l'installateur

Les textes en vigueur de l'installateur sont dans `outils/inno/portulan.iss`, leur seule source.

## Sources

- OQLF, Banque de dépannage linguistique : [Distinction entre l'impératif et l'infinitif](https://vitrinelinguistique.oqlf.gouv.qc.ca/24208/la-grammaire/le-verbe/modes/imperatif/distinction-entre-limperatif-et-linfinitif); [Principes de rédaction pour le Web](https://vitrinelinguistique.oqlf.gouv.qc.ca/25035/banque-de-depannage-linguistique/la-redaction-et-la-communication/redaction-pour-le-web/principes-de-redaction-pour-le-web); [Espacement avant et après les signes de ponctuation et les symboles](https://vitrinelinguistique.oqlf.gouv.qc.ca/22039/la-typographie/espacement/espacement-avant-et-apres-les-signes-de-ponctuation-et-les-symboles).
- Microsoft, Windows UX guidelines : [Wizards](https://learn.microsoft.com/en-ie/Windows/Win32/uxguide/win-wizards); [User Interface Text](https://learn.microsoft.com/en-ie/Windows/Win32/uxguide/text-ui).

## Boutons
Une action propre à un type de note devient un bouton sous les propriétés (2026-11-29) : il paraît seulement quand l'action est possible, en variante « Default » de Primer, de taille moyenne, et il ne double aucune entrée de menu. Son libellé est un verbe à l'infinitif, suivi de son objet : **Ajouter un jalon**, **Archiver le projet**.
