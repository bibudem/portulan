<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/png/portulan-banniere-accueil-transparente-sombre.png">
  <img alt="Portulan : guidez vos notes, pilotez vos projets" src="logo/png/portulan-banniere-accueil-transparente.png">
</picture>

# Déclaration d'utilisation de l'intelligence artificielle générative

## Déclaration DDIA

**Outil d'intelligence artificielle :** Claude Opus 5.5 (claude-opus-5-5), utilisé depuis le 8 octobre 2026 par Claude Code d'Anthropic. Cet outil peut produire du code ou des analyses erronés, et ses résultats ont été testés et validés par une personne.

**Conceptualisation :** Le besoin, soit suivre et partager les projets d'une équipe dans Obsidian sans changer d'outil, ainsi que les choix finaux ont été déterminés par l'auteur du projet. L'IAG a proposé des façons de réaliser ces besoins, avec leurs avantages et leurs inconvénients, entre lesquelles l'auteur a choisi.

**Méthodologie :** L'IAG a vérifié la syntaxe du code avant chaque essai. L'auteur a essayé chaque version dans un coffre d'essai, puis dans son coffre de travail, et l'installateur Windows dans une machine virtuelle. Avant toute modification d'un script ou d'un modèle, une copie de sécurité était faite. La production d'une version s'arrête si la source contient une valeur propre à un poste.

**Exécution :** L'IAG a rédigé le code du script de suivi et des modèles (JavaScript, pour Templater), le style (CSS), les scripts d'installation (PowerShell et shell), le script de l'installateur Windows (Inno Setup) et les outils de production (Python). L'auteur a relevé les défauts à l'essai et en a demandé la correction.

**Visualisation :** L'interface suit le système de design Primer de GitHub, à la demande de l'auteur. L'auteur a conçu le logo et les pictogrammes; l'IAG les a générés d'après ses indications (`logo/produire_logo.py`). L'IAG a produit les schémas de la documentation.

**Rédaction - Révision et édition :** L'IAG a rédigé la documentation, les textes de l'interface, le README et une ébauche de la présente déclaration, révisés par l'auteur. L'auteur a choisi la terminologie et fixé les règles de rédaction que l'IAG applique.

**Administration du projet :** L'IAG a repéré les licences des composants distribués avec Portulan, sans que cela constitue un avis juridique.

**Confidentialité et sécurité :** Ce répertoire ne contient aucune donnée d'équipe : les données de suivi sont dans le répertoire commun de chaque équipe, privé. Les exemples utilisent des noms fictifs. À la demande de l'auteur, l'IAG a eu accès à son coffre de travail et à la copie du répertoire commun de son équipe, pour des essais et des corrections. Aucune de ces notes n'est incluse dans ce répertoire.

## Répartition du travail

**Mon travail :**

- définir le besoin et les fonctionnalités : suivi des projets, notes partagées, duos, réunions internes, installateur;
- choisir, à chaque étape, entre les approches proposées;
- concevoir le logo et les pictogrammes;
- demander que l'interface suive les principes de Primer;
- diriger la conception de l'interface : intitulés, libellés, ordre des propriétés, messages;
- fixer la terminologie et les règles de rédaction;
- essayer chaque version, sur macOS et dans une machine virtuelle Windows, et relever les défauts;
- valider chaque étape par l'examen du résultat, et écrire chaque commit.

**Le travail de l'IAG (Claude) :**

- proposer des façons de réaliser les idées de l'auteur, avec leurs avantages et leurs inconvénients, et signaler ses propres erreurs;
- rédiger le code, le style, les scripts d'installation et les outils de production;
- vérifier la syntaxe du code et corriger les défauts relevés;
- générer le logo et les pictogrammes d'après la conception de l'auteur;
- produire les schémas et la page de documentation;
- rédiger la documentation, le README et la présente ébauche de déclaration.

## Outils et programmes utilisés

**Intelligence artificielle générative**

| Outil | Usage |
|---|---|
| Claude Opus 5.5, par Claude Code (Anthropic) | Accompagnement, rédaction du code et de la documentation, schémas, explications |

**Composants distribués avec Portulan**

| Composant | Version | Licence | Titulaire | Usage |
|---|---|---|---|---|
| [Templater](https://github.com/SilentVoid13/Templater) | 2.27.0 | AGPL-3.0 | SilentVoid13 | Exécution du script de suivi et des modèles |
| [Tasks](https://github.com/obsidian-tasks-group/obsidian-tasks) | 8.6.0 | MIT | Clare Macrae, Ilyas Landikov et Martin Schenck | Gestion des tâches |
| [Git](https://github.com/Vinzent03/obsidian-git) (module d'Obsidian) | 2.44.0 | MIT | Vinzent03, Denis Olehov | Synchronisation avec le répertoire commun |
| [Omnisearch](https://github.com/scambier/obsidian-omnisearch) | 1.32.0 | GPL-3.0 | Simon Cambier | Recherche dans le coffre |
| [GitHub Flavored Markdown](https://github.com/tofrankie/obsidian-theme-gfm) (thème) | 1.1.1 | MIT | Frankie | Thème d'Obsidian |
| [Primer Primitives](https://github.com/primer/primitives) | — | MIT | GitHub Inc. | Couleurs et mesures du style |
| [Octicons](https://github.com/primer/octicons) | — | MIT | GitHub Inc. | Icônes |
| [github-markdown-css](https://github.com/sindresorhus/github-markdown-css) | — | MIT | Sindre Sorhus | Présentation des notes |
| [Mona Sans](https://github.com/github/mona-sans) | — | OFL-1.1 | The Mona Sans Project Authors | Police du logo, convertie en tracés |
| [Inno Setup](https://jrsoftware.org/isinfo.php) | 7.1.1 | Inno Setup License | Jordan Russell, Martijn Laan | Installateur Windows |

Le code source de Templater 2.27.0 est disponible dans son [répertoire GitHub](https://github.com/SilentVoid13/Templater/releases/tag/2.27.0), et celui d'Omnisearch 1.32.0 dans le sien ([scambier/obsidian-omnisearch](https://github.com/scambier/obsidian-omnisearch)).

**Logiciels installés par l'installateur, non distribués avec Portulan**

| Logiciel | Source | Usage |
|---|---|---|
| Obsidian | winget, paquet `Obsidian.Obsidian` | Application de notes |
| Git pour Windows | winget, paquet `Git.Git` | Synchronisation |

**Outils de développement**

| Outil | Usage |
|---|---|
| Python | Production des versions, de la page de documentation et des schémas |
| Node.js | Vérification de la syntaxe du script |
| Playwright | Rendu des schémas |
| Git et GitHub CLI | Suivi des versions, publication |
