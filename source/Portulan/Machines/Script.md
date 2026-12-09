<%*
/* ------------------------------------------------------------------ *
 * Miroir : script de suivi de Portulan (modèle de démarrage Templater)
 *
 * Rôle : pour chaque note de projet dont la case metadonnees_partagees est cochée,
 * écrire un fichier de métadonnées dans le dossier de l'utilisateur,
 * Portulan/Commun/Membres/<responsable inscrit dans Réglages> (Partage, puis Équipe, avant le 2026-11-28).
 * Le fichier ne contient que les propriétés partagées, celles du tableau
 * de suivi. Le texte de la note n'est jamais copié.
 *
 * Sens unique : note de projet → fichier de métadonnées. Le fichier de
 * métadonnées ne se modifie jamais à la main : la mise à jour suivante de
 * la note de projet le remplacerait.
 *
 * Aussi : copies des projets où un autre utilisateur vous nomme collaborateur RCS,
 * notes partagées (projets, duos, réunions internes, notes communes), menu + et fenêtres de création,
 * ligne d'état et protection au clavier, mois actifs, renommage et suppression des notes de projet,
 * copie du tableau de référence (.tableau/Projets communs.base) dans Portulan/Tableaux (2026-11-28)
 * du coffre, ouverture unique de l'Accueil (LISEZ-MOI avant le 2026-11-28),
 * ouverture du Journal des modifications après chaque mise à jour.
 *
 * Lancement : Paramètres → Templater → « Enable startup templates »,
 * réglage propre à chaque appareil.
 * ------------------------------------------------------------------ */

const OBS = tp.obsidian;
const CHEMIN_REGLAGES = "Portulan/Réglages.md";
// Dossier du répertoire GitHub dans le coffre. Les fichiers de métadonnées vont dans
// DOSSIER_DEPOT/<nom inscrit dans « responsable » des réglages> (2026-11-01).
// « Commun » (2026-11-28 : vocabulaire générique; « Équipe » avant, « Partage » plus tôt).
const DOSSIER_DEPOT = "Portulan/Commun";
// Nouvelle structure (2026-11-28) : tout ce qui vient de Portulan est dans « Portulan/ »; la mécanique
// dans « Portulan/Machines » (masquée dans l'explorateur). Dans le répertoire GitHub commun (« Portulan/Commun ») :
// un dossier par personne sous « Membres », les réglages communs dans « Réglages communs.md », les notes communes dans « Notes ».
const DOSSIER_PORTULAN = "Portulan";
const DOSSIER_MACHINES = DOSSIER_PORTULAN + "/Machines";
const DOSSIER_MEMBRES = DOSSIER_DEPOT + "/Membres";
// « Réglages communs » (2026-11-28; « Listes communes » avant) : configuration de l'équipe.
const CHEMIN_LISTES = DOSSIER_DEPOT + "/Réglages communs.md";
const CHEMIN_ACCUEIL = DOSSIER_PORTULAN + "/Lisez-moi.md";   // « Accueil.md » avant le 2026-12-02 : l'Accueil est maintenant la page des onglets vides (Passerelle)
// Pictogramme de Portulan (logo/pictogramme, 2026-11-28) pour addIcon : grille de 24 mise à l'échelle de 100, une couleur.
const ICONE_PORTULAN = '<g transform="scale(4.1667)" stroke-linecap="round" stroke-linejoin="round"><path d="M1 21C3.5 20.4 5.5 20.6 8 20.2 10.5 19.8 12.5 20.1 15 19.8 17.5 19.5 20 19.6 23 20 20.5 20.5 18 20.6 15.5 20.9 13 21.2 11 21 8.5 21.3 6 21.6 3.5 21.6 1 21Z" fill="currentColor" stroke="currentColor" stroke-width=".8"/><path d="M10.5 6.5q-4 5-6.5 11.5h6.5Z" fill="currentColor" stroke="currentColor" stroke-width="2"/><path d="M13.25 18.00L13.25 14.90L15.93 16.45Z" fill="currentColor" stroke="currentColor" stroke-width=".8"/><path d="M13.75 14.03L16.43 15.58L19.63 10.04L16.95 8.49Z" fill="currentColor" stroke="currentColor" stroke-width=".8"/><path d="M20.01 9.39L20.46 8.61Q20.81 8.01 20.20 7.66L18.73 6.81Q18.12 6.46 17.77 7.06L17.33 7.84Z" fill="currentColor" stroke="currentColor" stroke-width=".8"/></g>';
OBS.addIcon("portulan", ICONE_PORTULAN);   // inscrit dès ici : les notifications s'en servent (2026-11-29)
// Icône « Créer » (2026-11-29, variante 3 « grand + ») : le pictogramme réduit à gauche (échelle 0,6,
// ramené à l'origine), un grand + centré à droite. Une seule couleur. Sert au ruban, aux fenêtres et aux menus.
// Taille B (2026-11-29) : pictogramme à 72 %, + un peu plus petit.
// Variante 2 (2026-11-29) : pictogramme à 85 %, même échelle en largeur
// et en hauteur, + réduit à droite.
const ICONE_PORTULAN_CREER = '<g transform="translate(0 23) scale(0.85)"><g transform="translate(-4 -27)">' + ICONE_PORTULAN + '</g></g>' +
  '<path d="M89 42v16M81 50h16" fill="none" stroke="currentColor" stroke-width="8" stroke-linecap="round"/>';
OBS.addIcon("portulan-creer", ICONE_PORTULAN_CREER);
// Icônes Explorer (avec la carte de Lucide), Journal, Phare et Gouvernail (2026-12-01) : retirées le 2026-12-08, jamais
// employées; tous les autres pictogrammes viennent d'Octicons (ci-dessous).
// Pictogrammes (2026-12-08) : tous ceux de Portulan viennent d'Octicons (Primer, GitHub, licence MIT; avis dans
// .obsidian/snippets/LICENCES-TIERS.txt), comme sur GitHub; Iconoir et Lucide (le jeu d'Obsidian) avant. Seul le
// pictogramme de Portulan, la marque, est un dessin propre. Un seul pictogramme par notion (Primer : « Maintain
// consistency in the use of icons across your product or brand »); une variante « Créer » prend celui de son type.
// États du tableau de bord d'après StateLabel de Primer (issue-draft, issue-opened, issue-closed, skip; clock pour En
// attente). Octicons 19.15.1 (2026-12-05), puis 19.43.0 (2026-12-08). Tracés de 16 px, pleins, ajoutés sous le nom
// « octicon-… ». Pour un autre pictogramme : build/data.json du paquet npm @primer/octicons, heights › 16 › path.
const OCTICONS = {
  "alert": '<path d="M6.457 1.047c.659-1.234 2.427-1.234 3.086 0l6.082 11.378A1.75 1.75 0 0 1 14.082 15H1.918a1.75 1.75 0 0 1-1.543-2.575Zm1.763.707a.25.25 0 0 0-.44 0L1.698 13.132a.25.25 0 0 0 .22.368h12.164a.25.25 0 0 0 .22-.368Zm.53 3.996v2.5a.75.75 0 0 1-1.5 0v-2.5a.75.75 0 0 1 1.5 0ZM9 11a1 1 0 1 1-2 0 1 1 0 0 1 2 0Z"></path>',
  "kebab-horizontal": '<path d="M8 9a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3ZM1.5 9a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3Zm13 0a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3Z"></path>',
  "issue-draft": '<path d="M14.307 11.655a.75.75 0 0 1 .165 1.048 8.05 8.05 0 0 1-1.769 1.77.75.75 0 0 1-.883-1.214 6.552 6.552 0 0 0 1.44-1.439.75.75 0 0 1 1.047-.165Zm-2.652-9.962a.75.75 0 0 1 1.048-.165 8.05 8.05 0 0 1 1.77 1.769.75.75 0 0 1-1.214.883 6.552 6.552 0 0 0-1.439-1.44.75.75 0 0 1-.165-1.047ZM6.749.097a8.074 8.074 0 0 1 2.502 0 .75.75 0 1 1-.233 1.482 6.558 6.558 0 0 0-2.036 0A.751.751 0 0 1 6.749.097ZM.955 6.125a.75.75 0 0 1 .624.857 6.558 6.558 0 0 0 0 2.036.75.75 0 1 1-1.482.233 8.074 8.074 0 0 1 0-2.502.75.75 0 0 1 .858-.624Zm14.09 0a.75.75 0 0 1 .858.624c.13.829.13 1.673 0 2.502a.75.75 0 1 1-1.482-.233 6.558 6.558 0 0 0 0-2.036.75.75 0 0 1 .624-.857Zm-8.92 8.92a.75.75 0 0 1 .857-.624 6.558 6.558 0 0 0 2.036 0 .75.75 0 1 1 .233 1.482c-.829.13-1.673.13-2.502 0a.75.75 0 0 1-.624-.858Zm-4.432-3.39a.75.75 0 0 1 1.048.165 6.552 6.552 0 0 0 1.439 1.44.751.751 0 0 1-.883 1.212 8.05 8.05 0 0 1-1.77-1.769.75.75 0 0 1 .166-1.048Zm2.652-9.962A.75.75 0 0 1 4.18 2.74a6.556 6.556 0 0 0-1.44 1.44.751.751 0 0 1-1.212-.883 8.05 8.05 0 0 1 1.769-1.77.75.75 0 0 1 1.048.166Z"></path>',
  "issue-opened": '<path d="M8 9.5a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3Z"></path><path d="M8 0a8 8 0 1 1 0 16A8 8 0 0 1 8 0ZM1.5 8a6.5 6.5 0 1 0 13 0 6.5 6.5 0 0 0-13 0Z"></path>',
  "clock": '<path d="M8 0a8 8 0 1 1 0 16A8 8 0 0 1 8 0ZM1.5 8a6.5 6.5 0 1 0 13 0 6.5 6.5 0 0 0-13 0Zm7-3.25v2.992l2.028.812a.75.75 0 0 1-.557 1.392l-2.5-1A.751.751 0 0 1 7 8.25v-3.5a.75.75 0 0 1 1.5 0Z"></path>',
  "issue-closed": '<path d="M11.28 6.78a.75.75 0 0 0-1.06-1.06L7.25 8.69 5.78 7.22a.75.75 0 0 0-1.06 1.06l2 2a.75.75 0 0 0 1.06 0l3.5-3.5Z"></path><path d="M16 8A8 8 0 1 1 0 8a8 8 0 0 1 16 0Zm-1.5 0a6.5 6.5 0 1 0-13 0 6.5 6.5 0 0 0 13 0Z"></path>',
  "skip": '<path d="M8 0a8 8 0 1 1 0 16A8 8 0 0 1 8 0ZM1.5 8a6.5 6.5 0 1 0 13 0 6.5 6.5 0 0 0-13 0Zm9.78-2.22-5.5 5.5a.749.749 0 0 1-1.275-.326.749.749 0 0 1 .215-.734l5.5-5.5a.751.751 0 0 1 1.042.018.751.751 0 0 1 .018 1.042Z"></path>',
  "circle": '<path d="M0 8a8 8 0 1 1 16 0A8 8 0 0 1 0 8Zm8-6.5a6.5 6.5 0 1 0 0 13 6.5 6.5 0 0 0 0-13Z"></path>',
  "file": '<path d="M2 1.75C2 .784 2.784 0 3.75 0h6.586c.464 0 .909.184 1.237.513l2.914 2.914c.329.328.513.773.513 1.237v9.586A1.75 1.75 0 0 1 13.25 16h-9.5A1.75 1.75 0 0 1 2 14.25Zm1.75-.25a.25.25 0 0 0-.25.25v12.5c0 .138.112.25.25.25h9.5a.25.25 0 0 0 .25-.25V6h-2.75A1.75 1.75 0 0 1 9 4.25V1.5Zm6.75.062V4.25c0 .138.112.25.25.25h2.688l-.011-.013-2.914-2.914-.013-.011Z"></path>',
  "file-directory": '<path d="M0 2.75C0 1.784.784 1 1.75 1H5c.55 0 1.07.26 1.4.7l.9 1.2a.25.25 0 0 0 .2.1h6.75c.966 0 1.75.784 1.75 1.75v8.5A1.75 1.75 0 0 1 14.25 15H1.75A1.75 1.75 0 0 1 0 13.25Zm1.75-.25a.25.25 0 0 0-.25.25v10.5c0 .138.112.25.25.25h12.5a.25.25 0 0 0 .25-.25v-8.5a.25.25 0 0 0-.25-.25H7.5c-.55 0-1.07-.26-1.4-.7l-.9-1.2a.25.25 0 0 0-.2-.1Z"></path>',
  "file-code": '<path d="M4 1.75C4 .784 4.784 0 5.75 0h5.586c.464 0 .909.184 1.237.513l2.914 2.914c.329.328.513.773.513 1.237v8.586A1.75 1.75 0 0 1 14.25 15h-9a.75.75 0 0 1 0-1.5h9a.25.25 0 0 0 .25-.25V6h-2.75A1.75 1.75 0 0 1 10 4.25V1.5H5.75a.25.25 0 0 0-.25.25v2.5a.75.75 0 0 1-1.5 0Zm1.72 4.97a.75.75 0 0 1 1.06 0l2 2a.75.75 0 0 1 0 1.06l-2 2a.749.749 0 0 1-1.275-.326.749.749 0 0 1 .215-.734l1.47-1.47-1.47-1.47a.75.75 0 0 1 0-1.06ZM3.28 7.78 1.81 9.25l1.47 1.47a.751.751 0 0 1-.018 1.042.751.751 0 0 1-1.042.018l-2-2a.75.75 0 0 1 0-1.06l2-2a.751.751 0 0 1 1.042.018.751.751 0 0 1 .018 1.042Zm8.22-6.218V4.25c0 .138.112.25.25.25h2.688l-.011-.013-2.914-2.914-.013-.011Z"></path>',
  "file-media": '<path d="M16 13.25A1.75 1.75 0 0 1 14.25 15H1.75A1.75 1.75 0 0 1 0 13.25V2.75C0 1.784.784 1 1.75 1h12.5c.966 0 1.75.784 1.75 1.75ZM1.75 2.5a.25.25 0 0 0-.25.25v10.5c0 .138.112.25.25.25h.94l.03-.03 6.077-6.078a1.75 1.75 0 0 1 2.412-.06L14.5 10.31V2.75a.25.25 0 0 0-.25-.25Zm12.5 11a.25.25 0 0 0 .25-.25v-.917l-4.298-3.889a.25.25 0 0 0-.344.009L4.81 13.5ZM7 6a2 2 0 1 1-3.999.001A2 2 0 0 1 7 6ZM5.5 6a.5.5 0 1 0-1 0 .5.5 0 0 0 1 0Z"></path>',
  "file-zip": '<path d="M3.5 1.75v11.5c0 .09.048.173.126.217a.75.75 0 0 1-.752 1.298A1.748 1.748 0 0 1 2 13.25V1.75C2 .784 2.784 0 3.75 0h5.586c.464 0 .909.185 1.237.513l2.914 2.914c.329.328.513.773.513 1.237v8.586A1.75 1.75 0 0 1 12.25 15h-.5a.75.75 0 0 1 0-1.5h.5a.25.25 0 0 0 .25-.25V4.664a.25.25 0 0 0-.073-.177L9.513 1.573a.25.25 0 0 0-.177-.073H7.25a.75.75 0 0 1 0 1.5h-.5a.75.75 0 0 1 0-1.5h-3a.25.25 0 0 0-.25.25Zm3.75 8.75h.5c.966 0 1.75.784 1.75 1.75v3a.75.75 0 0 1-.75.75h-2.5a.75.75 0 0 1-.75-.75v-3c0-.966.784-1.75 1.75-1.75ZM6 5.25a.75.75 0 0 1 .75-.75h.5a.75.75 0 0 1 0 1.5h-.5A.75.75 0 0 1 6 5.25Zm.75 2.25h.5a.75.75 0 0 1 0 1.5h-.5a.75.75 0 0 1 0-1.5ZM8 6.75A.75.75 0 0 1 8.75 6h.5a.75.75 0 0 1 0 1.5h-.5A.75.75 0 0 1 8 6.75ZM8.75 3h.5a.75.75 0 0 1 0 1.5h-.5a.75.75 0 0 1 0-1.5ZM8 9.75A.75.75 0 0 1 8.75 9h.5a.75.75 0 0 1 0 1.5h-.5A.75.75 0 0 1 8 9.75Zm-1 2.5v2.25h1v-2.25a.25.25 0 0 0-.25-.25h-.5a.25.25 0 0 0-.25.25Z"></path>',
  "markdown": '<path d="M14.85 3c.63 0 1.15.52 1.14 1.15v7.7c0 .63-.51 1.15-1.15 1.15H1.15C.52 13 0 12.48 0 11.84V4.15C0 3.52.52 3 1.15 3ZM9 11V5H7L5.5 7 4 5H2v6h2V8l1.5 1.92L7 8v3Zm2.99.5L14.5 8H13V5h-2v3H9.5Z"></path>',
  "table": '<path d="M0 1.75C0 .784.784 0 1.75 0h12.5C15.216 0 16 .784 16 1.75v12.5A1.75 1.75 0 0 1 14.25 16H1.75A1.75 1.75 0 0 1 0 14.25ZM6.5 6.5v8h7.75a.25.25 0 0 0 .25-.25V6.5Zm8-1.5V1.75a.25.25 0 0 0-.25-.25H6.5V5Zm-13 1.5v7.75c0 .138.112.25.25.25H5v-8ZM5 5V1.5H1.75a.25.25 0 0 0-.25.25V5Z"></path>',
  "video": '<path d="M0 3.75C0 2.784.784 2 1.75 2h12.5c.966 0 1.75.784 1.75 1.75v8.5A1.75 1.75 0 0 1 14.25 14H1.75A1.75 1.75 0 0 1 0 12.25Zm1.75-.25a.25.25 0 0 0-.25.25v8.5c0 .138.112.25.25.25h12.5a.25.25 0 0 0 .25-.25v-8.5a.25.25 0 0 0-.25-.25Z"></path><path d="M6 10.559V5.442a.25.25 0 0 1 .379-.215l4.264 2.559a.25.25 0 0 1 0 .428l-4.264 2.559A.25.25 0 0 1 6 10.559Z"></path>',
  "globe": '<path d="M8 0a8 8 0 1 1 0 16A8 8 0 0 1 8 0ZM5.78 8.75a9.64 9.64 0 0 0 1.363 4.177c.255.426.542.832.857 1.215.245-.296.551-.705.857-1.215A9.64 9.64 0 0 0 10.22 8.75Zm4.44-1.5a9.64 9.64 0 0 0-1.363-4.177c-.307-.51-.612-.919-.857-1.215a9.927 9.927 0 0 0-.857 1.215A9.64 9.64 0 0 0 5.78 7.25Zm-5.944 1.5H1.543a6.507 6.507 0 0 0 4.666 5.5c-.123-.181-.24-.365-.352-.552-.715-1.192-1.437-2.874-1.581-4.948Zm-2.733-1.5h2.733c.144-2.074.866-3.756 1.58-4.948.12-.197.237-.381.353-.552a6.507 6.507 0 0 0-4.666 5.5Zm10.181 1.5c-.144 2.074-.866 3.756-1.58 4.948-.12.197-.237.381-.353.552a6.507 6.507 0 0 0 4.666-5.5Zm2.733-1.5a6.507 6.507 0 0 0-4.666-5.5c.123.181.24.365.353.552.714 1.192 1.436 2.874 1.58 4.948Z"></path>',
  "mark-github": '<path d="M6.766 11.328c-2.063-.25-3.516-1.734-3.516-3.656 0-.781.281-1.625.75-2.188-.203-.515-.172-1.609.063-2.062.625-.078 1.468.25 1.968.703.594-.187 1.219-.281 1.985-.281.765 0 1.39.094 1.953.265.484-.437 1.344-.765 1.969-.687.218.422.25 1.515.046 2.047.5.593.766 1.39.766 2.203 0 1.922-1.453 3.375-3.547 3.64.531.344.89 1.094.89 1.954v1.625c0 .468.391.734.86.547C13.781 14.359 16 11.53 16 8.03 16 3.61 12.406 0 7.984 0 3.563 0 0 3.61 0 8.031a7.88 7.88 0 0 0 5.172 7.422c.422.156.828-.125.828-.547v-1.25c-.219.094-.5.156-.75.156-1.031 0-1.64-.562-2.078-1.609-.172-.422-.36-.672-.719-.719-.187-.015-.25-.093-.25-.187 0-.188.313-.328.625-.328.453 0 .844.281 1.25.86.313.452.64.655 1.031.655s.641-.14 1-.5c.266-.265.47-.5.657-.656"></path>',
  "comment-discussion": '<path d="M1.75 1h8.5c.966 0 1.75.784 1.75 1.75v5.5A1.75 1.75 0 0 1 10.25 10H7.061l-2.574 2.573A1.458 1.458 0 0 1 2 11.543V10h-.25A1.75 1.75 0 0 1 0 8.25v-5.5C0 1.784.784 1 1.75 1ZM1.5 2.75v5.5c0 .138.112.25.25.25h1a.75.75 0 0 1 .75.75v2.19l2.72-2.72a.749.749 0 0 1 .53-.22h3.5a.25.25 0 0 0 .25-.25v-5.5a.25.25 0 0 0-.25-.25h-8.5a.25.25 0 0 0-.25.25Zm13 2a.25.25 0 0 0-.25-.25h-.5a.75.75 0 0 1 0-1.5h.5c.966 0 1.75.784 1.75 1.75v5.5A1.75 1.75 0 0 1 14.25 12H14v1.543a1.458 1.458 0 0 1-2.487 1.03L9.22 12.28a.749.749 0 0 1 .326-1.275.749.749 0 0 1 .734.215l2.22 2.22v-2.19a.75.75 0 0 1 .75-.75h1a.25.25 0 0 0 .25-.25Z"></path>',
  "plus-circle": '<path d="M8 0a8 8 0 1 1 0 16A8 8 0 0 1 8 0ZM1.5 8a6.5 6.5 0 1 0 13 0 6.5 6.5 0 0 0-13 0Zm7.25-3.25v2.5h2.5a.75.75 0 0 1 0 1.5h-2.5v2.5a.75.75 0 0 1-1.5 0v-2.5h-2.5a.75.75 0 0 1 0-1.5h2.5v-2.5a.75.75 0 0 1 1.5 0Z"></path>',
  "project": '<path d="M1.75 0h12.5C15.216 0 16 .784 16 1.75v12.5A1.75 1.75 0 0 1 14.25 16H1.75A1.75 1.75 0 0 1 0 14.25V1.75C0 .784.784 0 1.75 0ZM1.5 1.75v12.5c0 .138.112.25.25.25h12.5a.25.25 0 0 0 .25-.25V1.75a.25.25 0 0 0-.25-.25H1.75a.25.25 0 0 0-.25.25ZM11.75 3a.75.75 0 0 1 .75.75v7.5a.75.75 0 0 1-1.5 0v-7.5a.75.75 0 0 1 .75-.75Zm-8.25.75a.75.75 0 0 1 1.5 0v5.5a.75.75 0 0 1-1.5 0ZM8 3a.75.75 0 0 1 .75.75v3.5a.75.75 0 0 1-1.5 0v-3.5A.75.75 0 0 1 8 3Z"></path>',
  "calendar": '<path d="M4.75 0a.75.75 0 0 1 .75.75V2h5V.75a.75.75 0 0 1 1.5 0V2h1.25c.966 0 1.75.784 1.75 1.75v10.5A1.75 1.75 0 0 1 13.25 16H2.75A1.75 1.75 0 0 1 1 14.25V3.75C1 2.784 1.784 2 2.75 2H4V.75A.75.75 0 0 1 4.75 0ZM2.5 7.5v6.75c0 .138.112.25.25.25h10.5a.25.25 0 0 0 .25-.25V7.5Zm10.75-4H2.75a.25.25 0 0 0-.25.25V6h11V3.75a.25.25 0 0 0-.25-.25Z"></path>',
  "log": '<path d="M5 8.25a.75.75 0 0 1 .75-.75h4a.75.75 0 0 1 0 1.5h-4A.75.75 0 0 1 5 8.25ZM4 10.5A.75.75 0 0 0 4 12h4a.75.75 0 0 0 0-1.5H4Z"></path><path d="M13-.005c1.654 0 3 1.328 3 3 0 .982-.338 1.933-.783 2.818-.443.879-1.028 1.758-1.582 2.588l-.011.017c-.568.853-1.104 1.659-1.501 2.446-.398.789-.623 1.494-.623 2.136a1.5 1.5 0 1 0 2.333-1.248.75.75 0 0 1 .834-1.246A3 3 0 0 1 13 16H3a3 3 0 0 1-3-3c0-1.582.891-3.135 1.777-4.506.209-.322.418-.637.623-.946.473-.709.923-1.386 1.287-2.048H2.51c-.576 0-1.381-.133-1.907-.783A2.68 2.68 0 0 1 0 2.995a3 3 0 0 1 3-3Zm0 1.5a1.5 1.5 0 0 0-1.5 1.5c0 .476.223.834.667 1.132A.75.75 0 0 1 11.75 5.5H5.368c-.467 1.003-1.141 2.015-1.773 2.963-.192.289-.381.571-.558.845C2.13 10.711 1.5 11.916 1.5 13A1.5 1.5 0 0 0 3 14.5h7.401A2.989 2.989 0 0 1 10 13c0-.979.338-1.928.784-2.812.441-.874 1.023-1.748 1.575-2.576l.017-.026c.568-.853 1.103-1.658 1.501-2.448.398-.79.623-1.497.623-2.143 0-.838-.669-1.5-1.5-1.5Zm-10 0a1.5 1.5 0 0 0-1.5 1.5c0 .321.1.569.27.778.097.12.325.227.74.227h7.674A2.737 2.737 0 0 1 10 2.995c0-.546.146-1.059.401-1.5Z"></path>',
  "person-add": '<path d="M7.9 8.548h-.001a5.528 5.528 0 0 1 3.1 4.659.75.75 0 1 1-1.498.086A4.01 4.01 0 0 0 5.5 9.5a4.01 4.01 0 0 0-4.001 3.793.75.75 0 1 1-1.498-.085 5.527 5.527 0 0 1 3.1-4.66 3.5 3.5 0 1 1 4.799 0ZM13.25 0a.75.75 0 0 1 .75.75V2h1.25a.75.75 0 0 1 0 1.5H14v1.25a.75.75 0 0 1-1.5 0V3.5h-1.25a.75.75 0 0 1 0-1.5h1.25V.75a.75.75 0 0 1 .75-.75ZM5.5 4a2 2 0 1 0-.001 3.999A2 2 0 0 0 5.5 4Z"></path>',
  "people": '<path d="M2 5.5a3.5 3.5 0 1 1 5.898 2.549 5.508 5.508 0 0 1 3.034 4.084.75.75 0 1 1-1.482.235 4 4 0 0 0-7.9 0 .75.75 0 0 1-1.482-.236A5.507 5.507 0 0 1 3.102 8.05 3.493 3.493 0 0 1 2 5.5ZM11 4a3.001 3.001 0 0 1 2.22 5.018 5.01 5.01 0 0 1 2.56 3.012.749.749 0 0 1-.885.954.752.752 0 0 1-.549-.514 3.507 3.507 0 0 0-2.522-2.372.75.75 0 0 1-.574-.73v-.352a.75.75 0 0 1 .416-.672A1.5 1.5 0 0 0 11 5.5.75.75 0 0 1 11 4Zm-5.5-.5a2 2 0 1 0-.001 3.999A2 2 0 0 0 5.5 3.5Z"></path>',
  "share-android": '<path d="M15 3a3 3 0 0 1-5.175 2.066l-3.92 2.179a2.994 2.994 0 0 1 0 1.51l3.92 2.179a3 3 0 1 1-.73 1.31l-3.92-2.178a3 3 0 1 1 0-4.133l3.92-2.178A3 3 0 1 1 15 3Zm-1.5 10a1.5 1.5 0 1 0-3.001.001A1.5 1.5 0 0 0 13.5 13Zm-9-5a1.5 1.5 0 1 0-3.001.001A1.5 1.5 0 0 0 4.5 8Zm9-5a1.5 1.5 0 1 0-3.001.001A1.5 1.5 0 0 0 13.5 3Z"></path>',
  "megaphone": '<path d="M3.25 9a.75.75 0 0 1 .75.75c0 2.142.456 3.828.733 4.653a.122.122 0 0 0 .05.064.212.212 0 0 0 .117.033h1.31c.085 0 .18-.042.258-.152a.45.45 0 0 0 .075-.366A16.743 16.743 0 0 1 6 9.75a.75.75 0 0 1 1.5 0c0 1.588.25 2.926.494 3.85.293 1.113-.504 2.4-1.783 2.4H4.9c-.686 0-1.35-.41-1.589-1.12A16.4 16.4 0 0 1 2.5 9.75.75.75 0 0 1 3.25 9Z"></path><path d="M0 6a4 4 0 0 1 4-4h2.75a.75.75 0 0 1 .75.75v6.5a.75.75 0 0 1-.75.75H4a4 4 0 0 1-4-4Zm4-2.5a2.5 2.5 0 1 0 0 5h2v-5Z"></path><path d="M15.59.082A.75.75 0 0 1 16 .75v10.5a.75.75 0 0 1-1.189.608l-.002-.001h.001l-.014-.01a5.775 5.775 0 0 0-.422-.25 10.63 10.63 0 0 0-1.469-.64C11.576 10.484 9.536 10 6.75 10a.75.75 0 0 1 0-1.5c2.964 0 5.174.516 6.658 1.043.423.151.787.302 1.092.443V2.014c-.305.14-.669.292-1.092.443C11.924 2.984 9.713 3.5 6.75 3.5a.75.75 0 0 1 0-1.5c2.786 0 4.826-.484 6.155-.957.665-.236 1.154-.47 1.47-.64.144-.077.284-.161.421-.25l.014-.01a.75.75 0 0 1 .78-.061Z"></path>',
  "bookmark": '<path d="M3 2.75C3 1.784 3.784 1 4.75 1h6.5c.966 0 1.75.784 1.75 1.75v11.5a.75.75 0 0 1-1.227.579L8 11.722l-3.773 3.107A.751.751 0 0 1 3 14.25Zm1.75-.25a.25.25 0 0 0-.25.25v9.91l3.023-2.489a.75.75 0 0 1 .954 0l3.023 2.49V2.75a.25.25 0 0 0-.25-.25Z"></path>',
  "person": '<path d="M10.561 8.073a6.005 6.005 0 0 1 3.432 5.142.75.75 0 1 1-1.498.07 4.5 4.5 0 0 0-8.99 0 .75.75 0 0 1-1.498-.07 6.004 6.004 0 0 1 3.431-5.142 3.999 3.999 0 1 1 5.123 0ZM10.5 5a2.5 2.5 0 1 0-5 0 2.5 2.5 0 0 0 5 0Z"></path>',
  "organization": '<path d="M1.75 16A1.75 1.75 0 0 1 0 14.25V1.75C0 .784.784 0 1.75 0h8.5C11.216 0 12 .784 12 1.75v12.5c0 .085-.006.168-.018.25h2.268a.25.25 0 0 0 .25-.25V8.285a.25.25 0 0 0-.111-.208l-1.055-.703a.749.749 0 1 1 .832-1.248l1.055.703c.487.325.779.871.779 1.456v5.965A1.75 1.75 0 0 1 14.25 16h-3.5a.766.766 0 0 1-.197-.026c-.099.017-.2.026-.303.026h-3a.75.75 0 0 1-.75-.75V14h-1v1.25a.75.75 0 0 1-.75.75Zm-.25-1.75c0 .138.112.25.25.25H4v-1.25a.75.75 0 0 1 .75-.75h2.5a.75.75 0 0 1 .75.75v1.25h2.25a.25.25 0 0 0 .25-.25V1.75a.25.25 0 0 0-.25-.25h-8.5a.25.25 0 0 0-.25.25ZM3.75 6h.5a.75.75 0 0 1 0 1.5h-.5a.75.75 0 0 1 0-1.5ZM3 3.75A.75.75 0 0 1 3.75 3h.5a.75.75 0 0 1 0 1.5h-.5A.75.75 0 0 1 3 3.75Zm4 3A.75.75 0 0 1 7.75 6h.5a.75.75 0 0 1 0 1.5h-.5A.75.75 0 0 1 7 6.75ZM7.75 3h.5a.75.75 0 0 1 0 1.5h-.5a.75.75 0 0 1 0-1.5ZM3 9.75A.75.75 0 0 1 3.75 9h.5a.75.75 0 0 1 0 1.5h-.5A.75.75 0 0 1 3 9.75ZM7.75 9h.5a.75.75 0 0 1 0 1.5h-.5a.75.75 0 0 1 0-1.5Z"></path>',
  "light-bulb": '<path d="M8 1.5c-2.363 0-4 1.69-4 3.75 0 .984.424 1.625.984 2.304l.214.253c.223.264.47.556.673.848.284.411.537.896.621 1.49a.75.75 0 0 1-1.484.211c-.04-.282-.163-.547-.37-.847a8.456 8.456 0 0 0-.542-.68c-.084-.1-.173-.205-.268-.32C3.201 7.75 2.5 6.766 2.5 5.25 2.5 2.31 4.863 0 8 0s5.5 2.31 5.5 5.25c0 1.516-.701 2.5-1.328 3.259-.095.115-.184.22-.268.319-.207.245-.383.453-.541.681-.208.3-.33.565-.37.847a.751.751 0 0 1-1.485-.212c.084-.593.337-1.078.621-1.489.203-.292.45-.584.673-.848.075-.088.147-.173.213-.253.561-.679.985-1.32.985-2.304 0-2.06-1.637-3.75-4-3.75ZM5.75 12h4.5a.75.75 0 0 1 0 1.5h-4.5a.75.75 0 0 1 0-1.5ZM6 15.25a.75.75 0 0 1 .75-.75h2.5a.75.75 0 0 1 0 1.5h-2.5a.75.75 0 0 1-.75-.75Z"></path>',
  "inbox": '<path d="M2.8 2.06A1.75 1.75 0 0 1 4.41 1h7.18c.7 0 1.333.417 1.61 1.06l2.74 6.395c.04.093.06.194.06.295v4.5A1.75 1.75 0 0 1 14.25 15H1.75A1.75 1.75 0 0 1 0 13.25v-4.5c0-.101.02-.202.06-.295Zm1.61.44a.25.25 0 0 0-.23.152L1.887 8H4.75a.75.75 0 0 1 .6.3L6.625 10h2.75l1.275-1.7a.75.75 0 0 1 .6-.3h2.863L11.82 2.652a.25.25 0 0 0-.23-.152Zm10.09 7h-2.875l-1.275 1.7a.75.75 0 0 1-.6.3h-3.5a.75.75 0 0 1-.6-.3L4.375 9.5H1.5v3.75c0 .138.112.25.25.25h12.5a.25.25 0 0 0 .25-.25Z"></path>',
  "book": '<path d="M0 1.75A.75.75 0 0 1 .75 1h4.253c1.227 0 2.317.59 3 1.501A3.743 3.743 0 0 1 11.006 1h4.245a.75.75 0 0 1 .75.75v10.5a.75.75 0 0 1-.75.75h-4.507a2.25 2.25 0 0 0-1.591.659l-.622.621a.75.75 0 0 1-1.06 0l-.622-.621A2.25 2.25 0 0 0 5.258 13H.75a.75.75 0 0 1-.75-.75Zm7.251 10.324.004-5.073-.002-2.253A2.25 2.25 0 0 0 5.003 2.5H1.5v9h3.757a3.75 3.75 0 0 1 1.994.574ZM8.755 4.75l-.004 7.322a3.752 3.752 0 0 1 1.992-.572H14.5v-9h-3.495a2.25 2.25 0 0 0-2.25 2.25Z"></path>',
  "stopwatch": '<path d="M5.75.75A.75.75 0 0 1 6.5 0h3a.75.75 0 0 1 0 1.5h-.75v1l-.001.041a6.724 6.724 0 0 1 3.464 1.435l.007-.006.75-.75a.749.749 0 0 1 1.275.326.749.749 0 0 1-.215.734l-.75.75-.006.007a6.75 6.75 0 1 1-10.548 0L2.72 5.03l-.75-.75a.751.751 0 0 1 .018-1.042.751.751 0 0 1 1.042-.018l.75.75.007.006A6.72 6.72 0 0 1 7.25 2.541V1.5H6.5a.75.75 0 0 1-.75-.75ZM8 14.5a5.25 5.25 0 1 0-.001-10.501A5.25 5.25 0 0 0 8 14.5Zm.389-6.7 1.33-1.33a.75.75 0 1 1 1.061 1.06L9.45 8.861A1.503 1.503 0 0 1 8 10.75a1.499 1.499 0 1 1 .389-2.95Z"></path>',
  "list-unordered": '<path d="M5.75 2.5h8.5a.75.75 0 0 1 0 1.5h-8.5a.75.75 0 0 1 0-1.5Zm0 5h8.5a.75.75 0 0 1 0 1.5h-8.5a.75.75 0 0 1 0-1.5Zm0 5h8.5a.75.75 0 0 1 0 1.5h-8.5a.75.75 0 0 1 0-1.5ZM2 14a1 1 0 1 1 0-2 1 1 0 0 1 0 2Zm1-6a1 1 0 1 1-2 0 1 1 0 0 1 2 0ZM2 4a1 1 0 1 1 0-2 1 1 0 0 1 0 2Z"></path>',
  "home": '<path d="M6.906.664a1.749 1.749 0 0 1 2.187 0l5.25 4.2c.415.332.657.835.657 1.367v7.019A1.75 1.75 0 0 1 13.25 15h-3.5a.75.75 0 0 1-.75-.75V9H7v5.25a.75.75 0 0 1-.75.75h-3.5A1.75 1.75 0 0 1 1 13.25V6.23c0-.531.242-1.034.657-1.366l5.25-4.2Zm1.25 1.171a.25.25 0 0 0-.312 0l-5.25 4.2a.25.25 0 0 0-.094.196v7.019c0 .138.112.25.25.25H5.5V8.25a.75.75 0 0 1 .75-.75h3.5a.75.75 0 0 1 .75.75v5.25h2.75a.25.25 0 0 0 .25-.25V6.23a.25.25 0 0 0-.094-.195Z"></path>',
  "info": '<path d="M0 8a8 8 0 1 1 16 0A8 8 0 0 1 0 8Zm8-6.5a6.5 6.5 0 1 0 0 13 6.5 6.5 0 0 0 0-13ZM6.5 7.75A.75.75 0 0 1 7.25 7h1a.75.75 0 0 1 .75.75v2.75h.25a.75.75 0 0 1 0 1.5h-2a.75.75 0 0 1 0-1.5h.25v-2h-.25a.75.75 0 0 1-.75-.75ZM8 6a1 1 0 1 1 0-2 1 1 0 0 1 0 2Z"></path>',
  "sync": '<path d="M1.705 8.005a.75.75 0 0 1 .834.656 5.5 5.5 0 0 0 9.592 2.97l-1.204-1.204a.25.25 0 0 1 .177-.427h3.646a.25.25 0 0 1 .25.25v3.646a.25.25 0 0 1-.427.177l-1.38-1.38A7.002 7.002 0 0 1 1.05 8.84a.75.75 0 0 1 .656-.834ZM8 2.5a5.487 5.487 0 0 0-4.131 1.869l1.204 1.204A.25.25 0 0 1 4.896 6H1.25A.25.25 0 0 1 1 5.75V2.104a.25.25 0 0 1 .427-.177l1.38 1.38A7.002 7.002 0 0 1 14.95 7.16a.75.75 0 0 1-1.49.178A5.5 5.5 0 0 0 8 2.5Z"></path>',
  "gear": '<path d="M8 0a8.2 8.2 0 0 1 .701.031C9.444.095 9.99.645 10.16 1.29l.288 1.107c.018.066.079.158.212.224.231.114.454.243.668.386.123.082.233.09.299.071l1.103-.303c.644-.176 1.392.021 1.82.63.27.385.506.792.704 1.218.315.675.111 1.422-.364 1.891l-.814.806c-.049.048-.098.147-.088.294.016.257.016.515 0 .772-.01.147.038.246.088.294l.814.806c.475.469.679 1.216.364 1.891a7.977 7.977 0 0 1-.704 1.217c-.428.61-1.176.807-1.82.63l-1.102-.302c-.067-.019-.177-.011-.3.071a5.909 5.909 0 0 1-.668.386c-.133.066-.194.158-.211.224l-.29 1.106c-.168.646-.715 1.196-1.458 1.26a8.006 8.006 0 0 1-1.402 0c-.743-.064-1.289-.614-1.458-1.26l-.289-1.106c-.018-.066-.079-.158-.212-.224a5.738 5.738 0 0 1-.668-.386c-.123-.082-.233-.09-.299-.071l-1.103.303c-.644.176-1.392-.021-1.82-.63a8.12 8.12 0 0 1-.704-1.218c-.315-.675-.111-1.422.363-1.891l.815-.806c.05-.048.098-.147.088-.294a6.214 6.214 0 0 1 0-.772c.01-.147-.038-.246-.088-.294l-.815-.806C.635 6.045.431 5.298.746 4.623a7.92 7.92 0 0 1 .704-1.217c.428-.61 1.176-.807 1.82-.63l1.102.302c.067.019.177.011.3-.071.214-.143.437-.272.668-.386.133-.066.194-.158.211-.224l.29-1.106C6.009.645 6.556.095 7.299.03 7.53.01 7.764 0 8 0Zm-.571 1.525c-.036.003-.108.036-.137.146l-.289 1.105c-.147.561-.549.967-.998 1.189-.173.086-.34.183-.5.29-.417.278-.97.423-1.529.27l-1.103-.303c-.109-.03-.175.016-.195.045-.22.312-.412.644-.573.99-.014.031-.021.11.059.19l.815.806c.411.406.562.957.53 1.456a4.709 4.709 0 0 0 0 .582c.032.499-.119 1.05-.53 1.456l-.815.806c-.081.08-.073.159-.059.19.162.346.353.677.573.989.02.03.085.076.195.046l1.102-.303c.56-.153 1.113-.008 1.53.27.161.107.328.204.501.29.447.222.85.629.997 1.189l.289 1.105c.029.109.101.143.137.146a6.6 6.6 0 0 0 1.142 0c.036-.003.108-.036.137-.146l.289-1.105c.147-.561.549-.967.998-1.189.173-.086.34-.183.5-.29.417-.278.97-.423 1.529-.27l1.103.303c.109.029.175-.016.195-.045.22-.313.411-.644.573-.99.014-.031.021-.11-.059-.19l-.815-.806c-.411-.406-.562-.957-.53-1.456a4.709 4.709 0 0 0 0-.582c-.032-.499.119-1.05.53-1.456l.815-.806c.081-.08.073-.159.059-.19a6.464 6.464 0 0 0-.573-.989c-.02-.03-.085-.076-.195-.046l-1.102.303c-.56.153-1.113.008-1.53-.27a4.44 4.44 0 0 0-.501-.29c-.447-.222-.85-.629-.997-1.189l-.289-1.105c-.029-.11-.101-.143-.137-.146a6.6 6.6 0 0 0-1.142 0ZM11 8a3 3 0 1 1-6 0 3 3 0 0 1 6 0ZM9.5 8a1.5 1.5 0 1 0-3.001.001A1.5 1.5 0 0 0 9.5 8Z"></path>',
  "history": '<path d="m.427 1.927 1.215 1.215a8.002 8.002 0 1 1-1.6 5.685.75.75 0 1 1 1.493-.154 6.5 6.5 0 1 0 1.18-4.458l1.358 1.358A.25.25 0 0 1 3.896 6H.25A.25.25 0 0 1 0 5.75V2.104a.25.25 0 0 1 .427-.177ZM7.75 4a.75.75 0 0 1 .75.75v2.992l2.028.812a.75.75 0 0 1-.557 1.392l-2.5-1A.751.751 0 0 1 7 8.25v-3.5A.75.75 0 0 1 7.75 4Z"></path>',
  "search": '<path d="M10.68 11.74a6 6 0 0 1-7.922-8.982 6 6 0 0 1 8.982 7.922l3.04 3.04a.749.749 0 0 1-.326 1.275.749.749 0 0 1-.734-.215ZM11.5 7a4.499 4.499 0 1 0-8.997 0A4.499 4.499 0 0 0 11.5 7Z"></path>',
  "x": '<path d="M3.72 3.72a.75.75 0 0 1 1.06 0L8 6.94l3.22-3.22a.749.749 0 0 1 1.275.326.749.749 0 0 1-.215.734L9.06 8l3.22 3.22a.749.749 0 0 1-.326 1.275.749.749 0 0 1-.734-.215L8 9.06l-3.22 3.22a.751.751 0 0 1-1.042-.018.751.751 0 0 1-.018-1.042L6.94 8 3.72 4.78a.75.75 0 0 1 0-1.06Z"></path>',
  "trash": '<path d="M11 1.75V3h2.25a.75.75 0 0 1 0 1.5H2.75a.75.75 0 0 1 0-1.5H5V1.75C5 .784 5.784 0 6.75 0h2.5C10.216 0 11 .784 11 1.75ZM4.496 6.675l.66 6.6a.25.25 0 0 0 .249.225h5.19a.25.25 0 0 0 .249-.225l.66-6.6a.75.75 0 0 1 1.492.149l-.66 6.6A1.748 1.748 0 0 1 10.595 15h-5.19a1.75 1.75 0 0 1-1.741-1.575l-.66-6.6a.75.75 0 1 1 1.492-.15ZM6.5 1.75V3h3V1.75a.25.25 0 0 0-.25-.25h-2.5a.25.25 0 0 0-.25.25Z"></path>',
  "milestone": '<path d="M7.75 0a.75.75 0 0 1 .75.75V3h3.634c.414 0 .814.147 1.13.414l2.07 1.75a1.75 1.75 0 0 1 0 2.672l-2.07 1.75a1.75 1.75 0 0 1-1.13.414H8.5v5.25a.75.75 0 0 1-1.5 0V10H2.75A1.75 1.75 0 0 1 1 8.25v-3.5C1 3.784 1.784 3 2.75 3H7V.75A.75.75 0 0 1 7.75 0Zm4.384 8.5a.25.25 0 0 0 .161-.06l2.07-1.75a.248.248 0 0 0 0-.38l-2.07-1.75a.25.25 0 0 0-.161-.06H2.75a.25.25 0 0 0-.25.25v3.5c0 .138.112.25.25.25h9.384Z"></path>',
  "lock": '<path d="M4 4a4 4 0 0 1 8 0v2h.25c.966 0 1.75.784 1.75 1.75v5.5A1.75 1.75 0 0 1 12.25 15h-8.5A1.75 1.75 0 0 1 2 13.25v-5.5C2 6.784 2.784 6 3.75 6H4Zm8.25 3.5h-8.5a.25.25 0 0 0-.25.25v5.5c0 .138.112.25.25.25h8.5a.25.25 0 0 0 .25-.25v-5.5a.25.25 0 0 0-.25-.25ZM10.5 6V4a2.5 2.5 0 1 0-5 0v2Z"></path>',
  "check-circle": '<path d="M0 8a8 8 0 1 1 16 0A8 8 0 0 1 0 8Zm1.5 0a6.5 6.5 0 1 0 13 0 6.5 6.5 0 0 0-13 0Zm10.28-1.72-4.5 4.5a.75.75 0 0 1-1.06 0l-2-2a.751.751 0 0 1 .018-1.042.751.751 0 0 1 1.042-.018l1.47 1.47 3.97-3.97a.751.751 0 0 1 1.042.018.751.751 0 0 1 .018 1.042Z"></path>',
  "cloud": '<path d="M2 7.25A5.225 5.225 0 0 1 7.25 2a5.222 5.222 0 0 1 4.767 3.029A4.472 4.472 0 0 1 16 9.5c0 2.505-1.995 4.5-4.5 4.5h-8A3.474 3.474 0 0 1 0 10.5c0-1.41.809-2.614 2.001-3.17Zm1.54.482a.75.75 0 0 1-.556.832c-.86.22-1.484.987-1.484 1.936 0 1.124.876 2 2 2h8c1.676 0 3-1.324 3-3s-1.324-3-3-3a.75.75 0 0 1-.709-.504A3.72 3.72 0 0 0 7.25 3.5C5.16 3.5 3.5 5.16 3.5 7.25c.002.146.014.292.035.436l.004.036.001.008Z"></path>',
  "code": '<path d="m11.28 3.22 4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.749.749 0 0 1-1.275-.326.749.749 0 0 1 .215-.734L13.94 8l-3.72-3.72a.749.749 0 0 1 .326-1.275.749.749 0 0 1 .734.215Zm-6.56 0a.751.751 0 0 1 1.042.018.751.751 0 0 1 .018 1.042L2.06 8l3.72 3.72a.749.749 0 0 1-.326 1.275.749.749 0 0 1-.734-.215L.47 8.53a.75.75 0 0 1 0-1.06Z"></path>',
  "chevron-right": '<path d="M6.22 3.22a.75.75 0 0 1 1.06 0l4.25 4.25a.75.75 0 0 1 0 1.06l-4.25 4.25a.751.751 0 0 1-1.042-.018.751.751 0 0 1-.018-1.042L9.94 8 6.22 4.28a.75.75 0 0 1 0-1.06Z"></path>',
  "plus": '<path d="M7.75 2a.75.75 0 0 1 .75.75V7h4.25a.75.75 0 0 1 0 1.5H8.5v4.25a.75.75 0 0 1-1.5 0V8.5H2.75a.75.75 0 0 1 0-1.5H7V2.75A.75.75 0 0 1 7.75 2Z"></path>',
  "columns": '<path d="M2.75 0h2.5C6.216 0 7 .784 7 1.75v12.5A1.75 1.75 0 0 1 5.25 16h-2.5A1.75 1.75 0 0 1 1 14.25V1.75C1 .784 1.784 0 2.75 0Zm8 0h2.5C14.216 0 15 .784 15 1.75v12.5A1.75 1.75 0 0 1 13.25 16h-2.5A1.75 1.75 0 0 1 9 14.25V1.75C9 .784 9.784 0 10.75 0ZM2.5 1.75v12.5c0 .138.112.25.25.25h2.5a.25.25 0 0 0 .25-.25V1.75a.25.25 0 0 0-.25-.25h-2.5a.25.25 0 0 0-.25.25Zm8 0v12.5c0 .138.112.25.25.25h2.5a.25.25 0 0 0 .25-.25V1.75a.25.25 0 0 0-.25-.25h-2.5a.25.25 0 0 0-.25.25Z"></path>',
  "browser": '<path d="M0 2.75C0 1.784.784 1 1.75 1h12.5c.966 0 1.75.784 1.75 1.75v10.5A1.75 1.75 0 0 1 14.25 15H1.75A1.75 1.75 0 0 1 0 13.25ZM14.5 6h-13v7.25c0 .138.112.25.25.25h12.5a.25.25 0 0 0 .25-.25Zm-6-3.5v2h6V2.75a.25.25 0 0 0-.25-.25ZM5 2.5v2h2v-2Zm-3.25 0a.25.25 0 0 0-.25.25V4.5h2v-2Z"></path>',
  "pencil": '<path d="M11.013 1.427a1.75 1.75 0 0 1 2.474 0l1.086 1.086a1.75 1.75 0 0 1 0 2.474l-8.61 8.61c-.21.21-.47.364-.756.445l-3.251.93a.75.75 0 0 1-.927-.928l.929-3.25c.081-.286.235-.547.445-.758l8.61-8.61Zm.176 4.823L9.75 4.81l-6.286 6.287a.253.253 0 0 0-.064.108l-.558 1.953 1.953-.558a.253.253 0 0 0 .108-.064Zm1.238-3.763a.25.25 0 0 0-.354 0L10.811 3.75l1.439 1.44 1.263-1.263a.25.25 0 0 0 0-.354Z"></path>',
  "link-external": '<path d="M3.75 2h3.5a.75.75 0 0 1 0 1.5h-3.5a.25.25 0 0 0-.25.25v8.5c0 .138.112.25.25.25h8.5a.25.25 0 0 0 .25-.25v-3.5a.75.75 0 0 1 1.5 0v3.5A1.75 1.75 0 0 1 12.25 14h-8.5A1.75 1.75 0 0 1 2 12.25v-8.5C2 2.784 2.784 2 3.75 2Zm6.854-1h4.146a.25.25 0 0 1 .25.25v4.146a.25.25 0 0 1-.427.177L13.03 4.03 9.28 7.78a.751.751 0 0 1-1.042-.018.751.751 0 0 1-.018-1.042l3.75-3.75-1.543-1.543A.25.25 0 0 1 10.604 1Z"></path>',
  "copy": '<path d="M0 6.75C0 5.784.784 5 1.75 5h1.5a.75.75 0 0 1 0 1.5h-1.5a.25.25 0 0 0-.25.25v7.5c0 .138.112.25.25.25h7.5a.25.25 0 0 0 .25-.25v-1.5a.75.75 0 0 1 1.5 0v1.5A1.75 1.75 0 0 1 9.25 16h-7.5A1.75 1.75 0 0 1 0 14.25Z"></path><path d="M5 1.75C5 .784 5.784 0 6.75 0h7.5C15.216 0 16 .784 16 1.75v7.5A1.75 1.75 0 0 1 14.25 11h-7.5A1.75 1.75 0 0 1 5 9.25Zm1.75-.25a.25.25 0 0 0-.25.25v7.5c0 .138.112.25.25.25h7.5a.25.25 0 0 0 .25-.25v-7.5a.25.25 0 0 0-.25-.25Z"></path>',
  "issue-reopened": '<path d="M5.029 2.217a6.5 6.5 0 0 1 9.437 5.11.75.75 0 1 0 1.492-.154 8 8 0 0 0-14.315-4.03L.427 1.927A.25.25 0 0 0 0 2.104V5.75A.25.25 0 0 0 .25 6h3.646a.25.25 0 0 0 .177-.427L2.715 4.215a6.491 6.491 0 0 1 2.314-1.998ZM1.262 8.169a.75.75 0 0 0-1.22.658 8.001 8.001 0 0 0 14.315 4.03l1.216 1.216a.25.25 0 0 0 .427-.177V10.25a.25.25 0 0 0-.25-.25h-3.646a.25.25 0 0 0-.177.427l1.358 1.358a6.501 6.501 0 0 1-11.751-3.11.75.75 0 0 0-.272-.506Z"></path><path d="M9.06 9.06a1.5 1.5 0 1 1-2.12-2.12 1.5 1.5 0 0 1 2.12 2.12Z"></path>',
  "download": '<path d="M2.75 14A1.75 1.75 0 0 1 1 12.25v-2.5a.75.75 0 0 1 1.5 0v2.5c0 .138.112.25.25.25h10.5a.25.25 0 0 0 .25-.25v-2.5a.75.75 0 0 1 1.5 0v2.5A1.75 1.75 0 0 1 13.25 14Z"></path><path d="M7.25 7.689V2a.75.75 0 0 1 1.5 0v5.689l1.97-1.969a.749.749 0 1 1 1.06 1.06l-3.25 3.25a.749.749 0 0 1-1.06 0L4.22 6.78a.749.749 0 1 1 1.06-1.06l1.97 1.969Z"></path>',
  "grabber": '<path d="M10 13a1 1 0 1 1 0-2 1 1 0 0 1 0 2Zm0-4a1 1 0 1 1 0-2 1 1 0 0 1 0 2Zm-4 4a1 1 0 1 1 0-2 1 1 0 0 1 0 2Zm5-9a1 1 0 1 1-2 0 1 1 0 0 1 2 0ZM7 8a1 1 0 1 1-2 0 1 1 0 0 1 2 0ZM6 5a1 1 0 1 1 0-2 1 1 0 0 1 0 2Z"></path>',
  "arrow-up": '<path d="M3.47 7.78a.75.75 0 0 1 0-1.06l4.25-4.25a.75.75 0 0 1 1.06 0l4.25 4.25a.751.751 0 0 1-.018 1.042.751.751 0 0 1-1.042.018L9 4.81v7.44a.75.75 0 0 1-1.5 0V4.81L4.53 7.78a.75.75 0 0 1-1.06 0Z"></path>',
  "arrow-down": '<path d="M13.03 8.22a.75.75 0 0 1 0 1.06l-4.25 4.25a.75.75 0 0 1-1.06 0L3.47 9.28a.751.751 0 0 1 .018-1.042.751.751 0 0 1 1.042-.018l2.97 2.97V3.75a.75.75 0 0 1 1.5 0v7.44l2.97-2.97a.75.75 0 0 1 1.06 0Z"></path>',
  "move-to-top": '<path d="M3 2.25a.75.75 0 0 1 .75-.75h8.5a.75.75 0 0 1 0 1.5h-8.5A.75.75 0 0 1 3 2.25Zm5.53 2.97 3.75 3.75a.749.749 0 1 1-1.06 1.06L8.75 7.561v6.689a.75.75 0 0 1-1.5 0V7.561L4.78 10.03a.749.749 0 1 1-1.06-1.06l3.75-3.75a.749.749 0 0 1 1.06 0Z"></path>',
  "chat": '<path d="m1.594 10.822-.795 3.481a.75.75 0 0 0 .898.898l3.481-.795a7 7 0 1 0-3.584-3.584m1.52.085a.75.75 0 0 0-.054-.488l-.058-.124a5.5 5.5 0 1 1 2.703 2.703l-.124-.058a.75.75 0 0 0-.488-.054l-2.566.587Z"></path>'
};
for (const [nom, contenu] of Object.entries(OCTICONS))
  OBS.addIcon("octicon-" + nom, '<g transform="scale(6.25)" fill="currentColor" stroke="none">' + contenu + '</g>');
// Tracés de 24 px (OCTICONS_24, fonction IC24) : employés quelques heures le 2026-12-08 dans le ruban et l'explorateur,
// retirés : toutes les icônes ont 16 px, comme celles des notes et comme l'Octicon d'un IconButton de Primer.
const IC = { creer: "octicon-plus-circle", jour: "octicon-log", rencontre: "octicon-comment-discussion", duo: "octicon-person-add", reunion: "octicon-people",
  commune: "octicon-share-android", projet: "octicon-project", projetCreer: "octicon-project", noteJour: "octicon-calendar", noteJourCreer: "octicon-calendar", echeances: "octicon-stopwatch", dossier: "octicon-file-directory", ressource: "octicon-bookmark",
  evenement: "octicon-megaphone", personne: "octicon-person", contact: "octicon-person", organisation: "octicon-organization",
  idee: "octicon-light-bulb", ideeCreer: "octicon-light-bulb", aClasser: "octicon-inbox", consulter: "octicon-book", lisezMoi: "octicon-info", info: "octicon-info",
  synchroniser: "octicon-sync", reglages: "octicon-gear", historique: "octicon-history",
  fermer: "octicon-x", chercher: "octicon-search", supprimer: "octicon-trash", jalon: "octicon-milestone",
  verrou: "octicon-lock", ok: "octicon-check-circle", aVenir: "octicon-circle", fait: "octicon-issue-closed", prochain: "octicon-issue-opened", fichier: "octicon-file", attention: "octicon-alert", nuage: "octicon-cloud",
  code: "octicon-code", tableau: "octicon-table", page: "octicon-file", accueil: "octicon-home",
  chevron: "octicon-chevron-right", liste: "octicon-list-unordered",
  // menus du clic droit et boutons des fenêtres (2026-12-08; noms Lucide, ceux d'Obsidian, avant)
  nouvelOnglet: "octicon-plus", versLaDroite: "octicon-columns", nouvelleFenetre: "octicon-browser", modifier: "octicon-pencil",
  ouvrir: "octicon-link-external", web: "octicon-globe", copier: "octicon-copy", rouvrir: "octicon-issue-reopened",
  installer: "octicon-download",
  // ordre des documents (2026-12-08) : poignée de glisser-déposer et entrées du menu « ··· »
  poignee: "octicon-grabber", monter: "octicon-arrow-up", descendre: "octicon-arrow-down", enTete: "octicon-move-to-top" };   // pas « portulan-passerelle » : Obsidian donne le nom de l'icône en classe à son image, et .portulan-passerelle est la page
// Notifications (2026-11-29) : le pictogramme de Portulan, avec sa voile et sa
// gomme rouges (github-primer.css, .portulan-avis), remplace le préfixe « Portulan : » du message.
// Notifications (2026-11-29) : un X ferme toute notification de Portulan. Avec une cible (chemin ou
// nom d'une note créée sans être ouverte), le lien « Ouvrir » suit le message, et la notification reste jusqu'à ce
// qu'on la ferme : Primer déconseille les notifications qui disparaissent seules et demande, si on en garde, de pouvoir
// les laisser affichées (primer.style/accessibility/toasts, WCAG 2.2.1). Un clic dans une notification la ferme
// (Notice d'Obsidian, lu dans 1.15.1). Libellé des créations : « [Type] ajouté(e) : « [nom] ». Ouvrir ».
// Toujours affichée jusqu'à fermeture (2026-11-29);
// duree reste dans les appels, sans effet. S.avis sert aux modèles de Templater (même style, même X).
// action (2026-12-06) : { libelle, faire }, un lien qui lance une action de Portulan (« Installer », mise à jour), après « Ouvrir ».
const avis = (message, duree, cible, action) => {
  const fragment = document.createDocumentFragment();
  let notice = null;
  const ligne = fragment.createSpan({ cls: "portulan-avis" });
  try { OBS.setIcon(ligne.createSpan({ cls: "portulan-avis-marque" }), "portulan"); } catch (e) { /* icône absente */ }
  const texteEl = ligne.createSpan({ cls: "portulan-avis-texte", text: String(message).replace(/^\p{Ll}/u, c => c.toUpperCase()) });   // majuscule initiale, sans le préfixe
  // Note déjà ouverte (2026-11-29) : pas de lien.
  const fichierCible = cible ? (trouver(cible) || app.metadataCache.getFirstLinkpathDest(String(cible).replace(/\.md$/, ""), "")) : null;
  if (fichierCible && app.workspace.getActiveFile()?.path === fichierCible.path) cible = null;
  if (cible) {
    texteEl.appendText(" ");
    const a = texteEl.createEl("a", { cls: "portulan-avis-lien", text: "Ouvrir", href: "#" });
    a.addEventListener("click", e => {
      e.preventDefault();
      const f = trouver(cible) || app.metadataCache.getFirstLinkpathDest(String(cible).replace(/\.md$/, ""), "");
      if (f instanceof OBS.TFile) app.workspace.getLeaf(false).openFile(f).catch(err => console.error("Portulan, ouvrir", err));
    });
  }
  if (action) {
    texteEl.appendText(" ");
    const a = texteEl.createEl("a", { cls: "portulan-avis-lien", text: action.libelle, href: "#" });
    a.addEventListener("click", e => { e.preventDefault(); notice?.hide(); action.faire(); });
  }
  const x = ligne.createEl("button", { cls: "clickable-icon portulan-avis-fermer", attr: { type: "button", "aria-label": "Fermer" } });
  try { OBS.setIcon(x, IC.fermer); } catch (e) { x.setText("×"); }
  notice = new OBS.Notice(fragment, 0);
  return notice;
};
const ETIQUETTE = "#projet-suivi";   // avant le 2026-11-06; encore reconnue
// Case « metadonnees_partagees » (2026-11-06) : remplace l'étiquette #projet-suivi. Cochée, les métadonnées
// de la note de projet sont envoyées au répertoire GitHub (tableau de suivi); décochée, elles en sont retirées.
const PROP_SUIVI = "metadonnees_partagees";
const TYPE_FICHE = "fichier de métadonnées";   // valeur de la propriété type des fichiers de métadonnées
const DELAI_MS = 2000;
const DOSSIER_REUNIONS = "Réunions";   // notes de réunion RCS, dans Partage (2026-11-05)
const DOSSIER_POINTS = "Points d'information";   // points d'information d'une réunion, un fichier par personne (2026-11-05)
const TYPE_POINT = "point d'information";
const PROP_PROPRIETAIRE = "proprietaire";   // copie d'un projet reçu d'un autre utilisateur (2026-11-05)

// Valeurs d'état d'un coffre existant → valeurs de la liste commune des états.
const CORRESPONDANCE_ETATS = {
  "À débuter": "À commencer",
  "Abandonné": "Annulé",
  "Terminée": "Terminé"
};
// Un mois est coché automatiquement tant que l'état est l'un de ceux-ci.
// « En continu » retiré (2026-11-28) : une responsabilité sans fin est un dossier, selon PARA.
const ETATS_ACTIFS = ["En cours"];

// --- Une seule instance active, même si le modèle est relancé -------
const S = window.__suiviRCS = window.__suiviRCS || {};
S.avis = avis;   // notifications des modèles de Templater (2026-11-29)
if (S.refs) for (const [source, ref] of S.refs) source.offref(ref);
S.refs = [];
S.minuteries = S.minuteries || {};
// Fenêtres séparées (2026-12-08) : une note ouverte dans une nouvelle fenêtre est dans une autre page, avec son propre
// document; un écouteur ou un observateur posé sur la page principale n'y voit rien. pagesOuvertes donne la page
// principale et celle de chaque fenêtre séparée (floatingSplit de l'espace de travail, champ doc; lu dans Obsidian
// 1.15.1); partout(sélecteur) cherche dans toutes. surChaquePage(cle, poser) appelle poser(page) pour chaque page
// ouverte et pour chaque fenêtre qui s'ouvre ensuite (évènement window-open de l'API d'Obsidian); poser rend sa
// fonction de retrait, appelée à la fermeture de la fenêtre (window-close), quand la même clé est reposée (script
// relancé) et au déchargement de Templater. Les styles du <head> et les classes du <body> de la page principale sont
// recopiés par Obsidian dans chaque fenêtre (lu dans Obsidian 1.15.1) : rien à faire pour le style de Portulan.
// Chaque fenêtre a aussi ses propres constructeurs : « x instanceof Element » est faux pour un élément d'une fenêtre
// séparée. estElement et estNoeud testent nodeType, valable dans toutes les fenêtres; styleDe lit le style calculé avec
// la fenêtre de l'élément.
const estElement = x => x?.nodeType === 1;   // Node.ELEMENT_NODE
const estNoeud = x => typeof x?.nodeType === "number";
const styleDe = (el, pseudo) => (el.ownerDocument?.defaultView || window).getComputedStyle(el, pseudo);   // dans la page de l'élément
const pagesOuvertes = () => [document, ...[...(app.workspace.floatingSplit?.children || [])].map(w => w?.doc).filter(d => d && d !== document)];
const partout = sel => pagesOuvertes().flatMap(p => [...p.querySelectorAll(sel)]);
const retirerBulles = () => partout(".portulan-bulle").forEach(x => x.remove());
const ecouterPage = (page, types, fn) => {   // en capture; rend la fonction de retrait
  for (const t of types) page.addEventListener(t, fn, true);
  return () => { for (const t of types) page.removeEventListener(t, fn, true); };
};
const surChaquePage = (cle, poser) => {
  const registre = window.__portulanPages = window.__portulanPages || {};
  registre[cle]?.();
  const retraits = new Map();
  const sur = page => {
    if (!page || retraits.has(page)) return;
    try { retraits.set(page, poser(page) || (() => {})); } catch (e) { console.error("Portulan, fenêtre séparée", cle, e); }
  };
  const fermer = page => { try { retraits.get(page)?.(); } catch (e) { /* fenêtre déjà fermée */ } retraits.delete(page); };
  pagesOuvertes().forEach(sur);
  const refs = [app.workspace.on("window-open", (ww, win) => sur(ww?.doc || win?.document)),
    app.workspace.on("window-close", () => [...retraits.keys()].filter(p => p !== document && (!p.defaultView || p.defaultView.closed)).forEach(fermer))];
  const tout = () => {
    refs.forEach(r => app.workspace.offref(r));
    [...retraits.keys()].forEach(fermer);
    if (registre[cle] === tout) delete registre[cle];
  };
  registre[cle] = tout;
  app.plugins?.plugins?.["templater-obsidian"]?.register?.(tout);
};

// --- Outils ----------------------------------------------------------
const texte = v => (v === null || v === undefined) ? "" : String(v).trim();
const liste = v => Array.isArray(v) ? v : (texte(v) === "" ? [] : [v]);
// Propriété dossiers_en_ligne en liste (2026-12-01; « documents » jusqu'au 2026-12-04) : plusieurs adresses par projet ou dossier. À
// l'archivage et à la réactivation, seul l'élément qui mène au dossier OneDrive déplacé change. Une ancienne valeur
// texte (une seule adresse) est lue comme une liste d'un élément, et écrite en liste si elle change.
const remplacerDocument = (fm, ancienne, nouvelle) => {
  const pareil = x => nfc(decoder(texte(x))) === nfc(decoder(ancienne)), l = liste(fm.dossiers_en_ligne);
  if (l.some(pareil)) fm.dossiers_en_ligne = l.map(x => pareil(x) ? nouvelle : x);
};
// Service d'une adresse en ligne (2026-12-07) : « onedrive » (OneDrive : *-my.sharepoint.com, onedrive.live.com, 1drv.ms),
// « teams » (teams.microsoft.com, teams.live.com, teams.cloud.microsoft, nouveau domaine de Teams sur le Web),
// « github » (github.com), sinon "". Sert aux liens du tableau de bord d'un projet, nommés d'après leur service, à la
// fenêtre Espaces et au rappel Teams de l'archivage.
const serviceEnLigne = x => {
  let h = "";
  try { h = new URL(texte(x)).hostname.toLowerCase(); } catch (e) { return ""; }
  if (/(^|\.)teams\.(microsoft\.com|live\.com|cloud\.microsoft)$/.test(h)) return "teams";
  if (/-my\.sharepoint\.com$/.test(h) || h === "onedrive.live.com" || h === "1drv.ms") return "onedrive";
  if (h === "github.com" || h === "www.github.com") return "github";
  return "";
};
// Adresses Teams d'un projet (2026-12-07) : la propriété teams, puis une adresse Teams de dossiers_en_ligne.
const teamsDe = fm => [...liste(fm?.teams), ...liste(fm?.dossiers_en_ligne).filter(x => serviceEnLigne(x) === "teams")].map(texte).filter(Boolean);
const dateISO = v => { const m = texte(v).match(/^\d{4}-\d{2}-\d{2}/); return m ? m[0] : ""; };
const nomSimple = v => {
  // lien interne avec alias (Dossier/Prénom Nom|Alias) → "Alias" ; lien interne simple → "Prénom Nom".
  // Aucun crochet double dans ce commentaire : Obsidian le prendrait pour un lien (vue graphique).
  let s = texte(v).replace(/^\[\[/, "").replace(/\]\]$/, "");
  const [cible, alias] = s.split("|");
  return texte(alias) || texte(cible).split("/").pop();
};
const nettoyer = s => nfc(s).replace(/[\\/:*?"<>|#^\[\]]/g, " ").replace(/\s+/g, " ").trim();
const moisCourant = () => window.moment().format("YYYY-MM");
const aujourdhui = () => window.moment().format("YYYY-MM-DD");
// Propriétés vides retirées (2026-11-27) : une nouvelle note n'a que ses propriétés remplies; les
// autres s'ajoutent par « Ajouter une propriété ». Une clé sans valeur ni élément de liste est retirée. « mois » reste
// (propriété masquée, lue par le tableau RCS). Les modèles l'appellent sur leur entête.
S.sansVides = (yaml, garder = ["mois"]) => String(yaml).split("\n").filter((l, i, a) => {
  const m = l.match(/^([A-Za-z_][\w-]*):\s*(""|'')?\s*$/);
  return !m || garder.includes(m[1]) || /^\s+- /.test(a[i + 1] || "");
}).join("\n");
// Jalon (2026-11-27) : une rangée dans le tableau de la section « Historique », créée à la fin de la note au besoin
// (pas d'Historique dans les modèles, sauf ceux des fiches de contact et d'organisation depuis le 2026-12-07; tableau
// Date | Jalon). Une ancienne liste
// « - AAAA-MM-JJ — texte » de la section est d'abord convertie en tableau, si elle n'a rien d'autre.
const ENTETE_HISTORIQUE = ["| Date | Jalon |", "| --- | --- |"];
const rangeeJalon = (jour, t) => "| " + jour + " | " + (t.charAt(0).toUpperCase() + t.slice(1)).replace(/\|/g, "\\|") + " |";
// Historique d'une fiche neuve (2026-12-07) : une fiche de contact ou d'organisation naît avec sa section « Historique » et
// sa première rangée, « Fiche créée », à la date de création; les jalons suivants (fiche vérifiée, importée) viennent
// dessous. Avant, la section ne paraissait qu'au premier jalon, et la création n'y était pas notée.
S.historiqueCree = (jour = aujourdhui()) => ["## Historique", ...ENTETE_HISTORIQUE, rangeeJalon(jour, "fiche créée")].join("\n");
const historiqueEnTableau = lignes => {
  const rangees = [], autres = [];
  for (const x of lignes) {
    if (!x.trim() || /^\|\s*(Date|-{3,})/.test(x)) continue;
    if (/^\|/.test(x)) { rangees.push(x); continue; }
    const m = x.match(/^- (\d{4}-\d{2}-\d{2}) [—–-] (.+)$/);
    if (m) rangees.push(rangeeJalon(m[1], m[2].trim())); else autres.push(x);
  }
  return { rangees, autres };
};
const avecJalon = (t, texteJalon, jour = aujourdhui()) => {
  const l = t.replace(/\s+$/, "").split("\n");
  const i = l.findIndex(x => /^## Historique\s*$/.test(x));
  if (i < 0) return l.join("\n") + "\n\n## Historique\n" + [...ENTETE_HISTORIQUE, rangeeJalon(jour, texteJalon)].join("\n") + "\n";
  let j = l.findIndex((x, k) => k > i && /^#{1,2} /.test(x));
  if (j < 0) j = l.length;
  const { rangees, autres } = historiqueEnTableau(l.slice(i + 1, j));
  // Historique rédigé à la main (sous-puces, périodes, encadrés) : laissé tel quel, le jalon y est ajouté en liste,
  // pour ne pas détacher un détail de sa ligne.
  if (autres.length) {
    let k = j;
    while (k > i + 1 && !l[k - 1].trim()) k--;
    l.splice(k, 0, "- " + jour + " — " + texteJalon);
    return l.join("\n") + "\n";
  }
  // Ordre chronologique (2026-11-27) : la rangée va après la dernière rangée de même date ou plus ancienne.
  const dateDe = x => (x.match(/^\|\s*(\d{4}-\d{2}-\d{2})/) || [])[1] || "";
  let k = rangees.length;
  while (k > 0 && dateDe(rangees[k - 1]) > jour) k--;
  rangees.splice(k, 0, rangeeJalon(jour, texteJalon));
  l.splice(i + 1, j - i - 1, ...ENTETE_HISTORIQUE, ...rangees, ...(j < l.length ? [""] : []));
  return l.join("\n") + "\n";
};
// Avancement (2026-12-04, option B; en bloc le 2026-12-05) : dans une note de projet, la section « Avancement » contient
// un bloc ```portulan``` dont la première ligne est « avancement », puis une ligne par jalon, triée par date : « ✓ » s'il
// est atteint, sa date (AAAA-MM-JJ) et son texte. Ex. « ✓ 2026-10-02 Demande reçue », « 2027-01-15 Dépôt du plan ».
// Portulan le dessine en liste, comme la page Journal (blocAvancement). Le prochain jalon est le premier sans ✓.
// Au démarrage, l'« Historique » (Date | Jalon) et le tableau « Jalon | Échéance | Terminé » (2026-12-04) d'une note de
// projet y sont convertis; la liste de la section « Documents » devient de même un bloc « documents » (lireDocuments).
// Une section rédigée autrement reste telle quelle. Une note partagée (partage ou collaborateurs internes) n'est pas
// convertie : ses sections sont partagées.
const N_ESP = " ";
const RE_AVANCEMENT = /^## Avancement\s*$/, RE_DOCUMENTS = /^## Documents\s*$/;
const bornesSection = (l, re) => {
  const i = l.findIndex(x => re.test(x));
  if (i < 0) return null;
  const j = l.findIndex((x, k) => k > i && /^#{1,2} /.test(x));
  return [i, j < 0 ? l.length : j];
};
const cellules = x => x.trim().replace(/^\|/, "").replace(/\|$/, "").split(/(?<!\\)\|/).map(c => c.trim());
// Bloc ```portulan``` d'un genre (« avancement », « documents ») entre les lignes a et b : [ligne ```portulan, ligne ```].
const blocDans = (l, a, b, genre) => {
  for (let i = a; i < b; i++) {
    if (!/^```portulan\s*$/.test(l[i]) || nfc((l[i + 1] || "").trim()) !== genre) continue;
    const j = l.findIndex((x, k) => k > i + 1 && /^```\s*$/.test(x));
    return [i, j < 0 || j >= b ? b - 1 : j];
  }
  return null;
};
// Lignes d'un bloc ou, à défaut, lignes anciennes (filtre ancien) de la section; null sans section.
const lignesSection = (t, re, genre, ancien) => {
  const l = t.split("\n"), b = bornesSection(l, re);
  if (!b) return null;
  const bl = blocDans(l, b[0] + 1, b[1], genre);
  return { bloc: !!bl, lignes: bl ? l.slice(bl[0] + 2, bl[1]) : l.slice(b[0] + 1, b[1]).filter(ancien) };
};
// Écrit le bloc d'une section, à la place du bloc et des lignes anciennes; garde le reste du texte de la section. Sans
// section, elle est créée avant la section avantDe, ou à la fin de la note.
const avecBloc = (t, titre, genre, lignes, ancien, avantDe) => {
  const l = t.replace(/\s+$/, "").split("\n"), b = bornesSection(l, new RegExp("^## " + titre + "\\s*$"));
  const bloc = ["```portulan", genre, ...lignes, "```"];
  if (!b) {
    const h = avantDe ? l.findIndex(x => avantDe.test(x)) : -1;
    if (h < 0) return l.join("\n") + "\n\n## " + titre + "\n" + bloc.join("\n") + "\n";
    let k = h;
    while (k > 0 && !l[k - 1].trim()) k--;
    l.splice(k, h - k, "", "## " + titre, ...bloc, "");
    return l.join("\n") + "\n";
  }
  const bl = blocDans(l, b[0] + 1, b[1], genre);
  const garde = l.slice(b[0] + 1, b[1]).filter((x, k) => { const i = b[0] + 1 + k; return !(bl && i >= bl[0] && i <= bl[1]) && x.trim() && !ancien(x); });
  l.splice(b[0] + 1, b[1] - b[0] - 1, ...garde, ...bloc, ...(b[1] < l.length ? [""] : []));
  return l.join("\n") + "\n";
};
const ligneTableau = x => /^\s*\|/.test(x);
const lireJalon = x => {
  const m = x.trim().match(/^(✓\s*)?(\d{4}-\d{2}-\d{2}(?!\d))?\s*(.*)$/);
  return { jalon: m[3].trim(), date: m[2] || "", fait: !!m[1] };
};
const lireAvancement = t => {
  const s = lignesSection(t, RE_AVANCEMENT, "avancement", ligneTableau);
  if (!s) return null;
  if (s.bloc) return s.lignes.filter(x => x.trim()).map(lireJalon).filter(j => j.jalon);
  return s.lignes.filter(x => !/^\s*\|\s*(Jalon\s*\||:?-{3,})/.test(x)).map(x => {
    const [jalon = "", date = "", fait = ""] = cellules(x);
    return { jalon: jalon.replace(/\\\|/g, "|"), date: dateISO(date), fait: !!fait };
  }).filter(j => j.jalon);
};
const ligneJalon = j => (j.fait ? "✓ " : "") + (j.date ? j.date + " " : "") + majuscule(j.jalon.replace(/\s+/g, " ").trim());
const trierJalons = l => l.map((x, i) => ({ x, i }))
  .sort((a, b) => ((a.x.date || "9999") < (b.x.date || "9999") ? -1 : (a.x.date || "9999") > (b.x.date || "9999") ? 1 : a.i - b.i)).map(o => o.x);
const prochainJalon = l => trierJalons(l || []).find(j => !j.fait) || null;
const avecAvancement = (t, jalons) => avecBloc(t, "Avancement", "avancement", trierJalons(jalons).map(ligneJalon), ligneTableau, null);
// Historique « Date | Jalon » d'une note de projet : la section devient « Avancement », à la même place; null sinon.
const convertirHistorique = t => {
  const l = t.split("\n"), b = bornesSection(l, /^## Historique\s*$/);
  if (!b || lireAvancement(t)) return null;
  const { rangees, autres } = historiqueEnTableau(l.slice(b[0] + 1, b[1]));
  if (autres.length) return null;
  const jalons = rangees.map(x => { const [date = "", jalon = ""] = cellules(x); return { jalon: jalon.replace(/\\\|/g, "|"), date: dateISO(date), fait: true }; })
    .filter(x => x.jalon);
  l.splice(b[0], b[1] - b[0], "## Avancement", "```portulan", "avancement", ...trierJalons(jalons).map(ligneJalon), "```", ...(b[1] < l.length ? [""] : []));
  return l.join("\n");
};
// Tableau « Jalon | Échéance | Terminé » (2026-12-04) : devient le bloc; null s'il n'y en a pas.
const convertirAvancement = t => {
  const s = lignesSection(t, RE_AVANCEMENT, "avancement", ligneTableau);
  return s && !s.bloc && s.lignes.length ? avecAvancement(t, lireAvancement(t)) : null;
};
// Documents : une ligne par document, « [Titre](adresse) — description » (description facultative, 2026-12-05).
const RE_DOCUMENT = /^(?:[-*]\s+)?\[((?:\\.|[^\]\\])*)\]\(([^()\s]+)\)\s*(?:[—–-]\s*)?(.*)$/;
const ligneListeDocument = x => /^\s*[-*]\s+\[/.test(x);
const lireDocuments = t => {
  const s = lignesSection(t, RE_DOCUMENTS, "documents", ligneListeDocument);
  if (!s) return null;
  return s.lignes.map(x => x.trim().match(RE_DOCUMENT)).filter(Boolean).map(m => ({ titre: m[1], adresse: m[2], description: m[3].trim() }));
};
const ligneDocument = d => "[" + d.titre + "](" + d.adresse + ")" + (d.description ? " — " + d.description : "");
const avecDocuments = (t, docs) => avecBloc(t, "Documents", "documents", docs.map(ligneDocument), ligneListeDocument, /^## (Avancement|Historique)\s*$/);
// Liste « - [Titre](adresse) » de la section Documents : devient le bloc, si chaque ligne de la section est un tel lien.
const convertirDocuments = t => {
  const l = t.split("\n"), b = bornesSection(l, RE_DOCUMENTS);
  if (!b || blocDans(l, b[0] + 1, b[1], "documents")) return null;
  const s = l.slice(b[0] + 1, b[1]).filter(x => x.trim());
  if (!s.length || !s.every(x => ligneListeDocument(x) && RE_DOCUMENT.test(x.trim()))) return null;
  return avecDocuments(t, lireDocuments(t));
};
// Jalon atteint d'une note de projet (archivage, réactivation, « Ajouter un jalon ») : une ligne ✓ dans Avancement,
// créé au besoin, l'Historique converti si convertir; un Historique non converti garde l'ancien format (avecJalon).
const jalonProjet = (t, texteJalon, jour = aujourdhui(), convertir = true) => {
  if (convertir) t = convertirHistorique(t) ?? convertirAvancement(t) ?? t;
  const a = lireAvancement(t);
  if (!a && /^## Historique\s*$/m.test(t)) return avecJalon(t, texteJalon, jour);
  return avecAvancement(t, [...(a || []), { jalon: texteJalon, date: jour, fait: true }]);
};
const notePartagee = f => { const fm = app.metadataCache.getFileCache(f)?.frontmatter || {}; return !!texte(fm.partage) || liste(fm.collaborateurs_rcs).length > 0; };

// macOS peut écrire les accents sous forme décomposée (NFD) : « Système »
// devient alors une autre suite d'octets. On compare toujours en NFC.
const nfc = s => String(s).normalize("NFC");
const trouver = chemin => app.vault.getAbstractFileByPath(chemin)
  || app.vault.getAllLoadedFiles().find(f => nfc(f.path) === nfc(chemin)) || null;
// Hors des notes de l'utilisateur : le dossier Système (ses propres notes de fonctionnement) et le dossier Portulan.
const horsNotes = chemin => { const p = nfc(chemin); return p.startsWith(nfc("Système/")) || p.startsWith(nfc(DOSSIER_PORTULAN + "/")); };

const reglages = () => {
  const f = trouver(CHEMIN_REGLAGES);
  const fm = f ? app.metadataCache.getFileCache(f)?.frontmatter : null;
  if (!fm || fm.suivi_actif !== true) return null;
  const nom = nettoyer(texte(liste(fm.responsable)[0]));
  if (!nom || nom === "Prénom Nom") return null;
  const dossier = nfc(OBS.normalizePath(DOSSIER_MEMBRES + "/" + nom));
  return { dossier, responsable: nom, volet: texte(fm.volet_defaut) };
};
// Tâches dans les notes (2026-11-12) : case « taches_actives » de Réglages. Absente = cochée, puisque la mise à
// jour ne remplace jamais Réglages. Décochée : les modèles n'écrivent aucune section de tâches.
S.tachesActives = () => {
  const f = trouver(CHEMIN_REGLAGES);
  return !f || app.metadataCache.getFileCache(f)?.frontmatter?.taches_actives !== false;
};
// Dossier OneDrive et projet Things à la création (2026-11-21) : réglages dossier_onedrive, adresse_onedrive et
// things_actif de Réglages. Vides ou absents : rien n'est créé. Sur ordinateur seulement : Node.js, intégré à Obsidian
// sur ordinateur, écrit hors du coffre; l'iPhone ne l'a pas.
const nodeRequire = OBS.Platform?.isDesktopApp && typeof window.require === "function" ? window.require : null;
const fmReglages = () => { const f = trouver(CHEMIN_REGLAGES); return (f && app.metadataCache.getFileCache(f)?.frontmatter) || {}; };
// Liens Teams dans l'application (2026-12-07, choix B) : un lien profond Teams (https://teams.microsoft.com/l/...) que
// Portulan ouvre (documents, liens du tableau de bord et des descriptions, avis d'archivage) passe par le protocole
// msteams://, qui ouvre l'application Teams sans l'écran de choix du navigateur (Microsoft Learn, « Deep links »). Seuls
// les liens en teams.microsoft.com/l/ sont des liens profonds : une adresse copiée du navigateur reste sur le Web.
// Réglage teams_application (Intégrations), absent = coché; décoché : le Web. Option-clic (Alt sous Windows) : le Web.
// Sur ordinateur seulement (shell.openExternal d'Electron); si l'ouverture échoue, par exemple sans l'application, le
// Web. Les liens écrits dans le texte des notes et la propriété teams restent à Obsidian, donc au Web.
const RE_LIEN_TEAMS = /^https:\/\/teams\.microsoft\.com\/l\//i;
const teamsEnApplication = x => !!nodeRequire && RE_LIEN_TEAMS.test(x) && fmReglages().teams_application !== false;
const ouvrirLien = (x, e) => {
  if (!e?.altKey && teamsEnApplication(x)) {
    nodeRequire("electron").shell.openExternal("msteams://" + x.slice("https://".length)).catch(err => {
      console.warn("Portulan, ouverture dans Teams", err);
      window.open(x);
    });
    return;
  }
  window.open(/^[a-z][\w+.-]*:/i.test(x) ? x : "file://" + encodeURI(x));
};
// Type d'un document (2026-12-08, option C), d'après son adresse : rien n'est inscrit dans la note. L'extension du fichier
// d'abord, seul indice fiable : Portulan construit les adresses OneDrive à partir de l'adresse d'un dossier (« :f: »), même
// pour un fichier. Sans extension : Teams, GitHub, une vidéo (YouTube, Vimeo, Panopto); pour OneDrive et SharePoint, la
// lettre de l'adresse (:w: Word, :x: Excel, :p: PowerPoint, :b: PDF; sens non documenté par Microsoft, tiré de réponses
// d'utilisateurs de Microsoft Tech Community), sinon Dossier; une autre adresse web : Page web; un chemin de l'ordinateur :
// Dossier. Une extension inconnue s'affiche en majuscules. Pictogrammes : Octicons (Primer), comme sur GitHub.
const TYPES_EXTENSIONS = {
  docx: ["Word", "file"], doc: ["Word", "file"], docm: ["Word", "file"], dotx: ["Word", "file"],
  xlsx: ["Excel", "table"], xls: ["Excel", "table"], xlsm: ["Excel", "table"], csv: ["CSV", "table"],
  pptx: ["PowerPoint", "file"], ppt: ["PowerPoint", "file"], pptm: ["PowerPoint", "file"], pdf: ["PDF", "file"],
  md: ["Markdown", "markdown"], drawio: ["draw.io", "file"], txt: ["Texte", "file"],
  png: ["Image", "file-media"], jpg: ["Image", "file-media"], jpeg: ["Image", "file-media"], gif: ["Image", "file-media"],
  svg: ["Image", "file-media"], webp: ["Image", "file-media"], heic: ["Image", "file-media"], tif: ["Image", "file-media"], tiff: ["Image", "file-media"],
  zip: ["Archive", "file-zip"], "7z": ["Archive", "file-zip"], rar: ["Archive", "file-zip"], gz: ["Archive", "file-zip"],
  mp4: ["Vidéo", "video"], mov: ["Vidéo", "video"], m4v: ["Vidéo", "video"], webm: ["Vidéo", "video"],
  mp3: ["Audio", "file-media"], m4a: ["Audio", "file-media"], wav: ["Audio", "file-media"],
  html: ["HTML", "file-code"], htm: ["HTML", "file-code"], json: ["JSON", "file-code"], xml: ["XML", "file-code"],
  py: ["Python", "file-code"], js: ["JavaScript", "file-code"], css: ["CSS", "file-code"], ipynb: ["Jupyter", "file-code"]
};
const PAGES_WEB = new Set(["html", "htm", "php", "asp", "aspx", "jsp", "cfm"]);
const typeDocument = adresse => {
  const a = texte(adresse);
  let u = null;
  try { u = new URL(a); } catch (e) { /* chemin sans protocole */ }
  let chemin = u ? u.pathname : a;
  try { chemin = decodeURIComponent(chemin); } catch (e) { /* chemin gardé tel quel */ }
  const nom = chemin.replace(/[\\/]+$/, "").split(/[\\/]/).pop().toLowerCase();
  const m = nom.match(/\.([a-z0-9]{1,5})$/);
  const ext = /\.drawio\.(svg|png)$/.test(nom) ? "drawio" : m && /[a-z]/.test(m[1]) ? m[1] : "";
  const type = (libelle, icone) => ({ libelle, icone: "octicon-" + icone });
  const connu = TYPES_EXTENSIONS[ext], parExtension = () => connu ? type(connu[0], connu[1]) : type(ext.toUpperCase(), "file");
  const protocole = u ? u.protocol.toLowerCase() : "";
  if (u && protocole !== "file:" && !/^https?:$/.test(protocole))
    return type(protocole === "mailto:" ? "Courriel" : majuscule(protocole.replace(/:$/, "")), "file");
  if (!/^https?:$/.test(protocole)) return ext ? parExtension() : type("Dossier", "file-directory");
  const service = serviceEnLigne(a), hote = u.hostname.toLowerCase();
  if (service === "teams") return type("Teams", "chat");   // chat : comment-discussion est la rencontre (2026-12-08)
  if (service === "onedrive" || /\.sharepoint\.com$/.test(hote)) {
    if (ext && ext !== "aspx") return parExtension();
    const lettre = (u.pathname.match(/^\/:([a-z]):\//i) || [])[1]?.toLowerCase();
    const office = { w: ["Word", "file"], x: ["Excel", "table"], p: ["PowerPoint", "file"], b: ["PDF", "file"] }[lettre];
    return office ? type(office[0], office[1]) : lettre === "u" ? type("Fichier", "file") : type("Dossier", "file-directory");
  }
  if (service === "github") return type("GitHub", "mark-github");
  if (/(^|\.)(youtube\.com|youtu\.be|vimeo\.com|panopto\.com)$/.test(hote)) return type("Vidéo", "video");
  if (ext && !PAGES_WEB.has(ext) && connu) return parExtension();
  return type("Page web", "globe");
};
// Chemin de OneDrive sur cet ordinateur, « ~ » remplacé par le dossier personnel; null si le réglage est vide ou le chemin absent.
// Case onedrive_actif (2026-12-02) : décochée, OneDrive n'a aucun effet. Absente (coffre d'avant 2026.12.1, jusqu'à
// ce que le script l'ajoute au démarrage) : le dossier rempli suffit, comme avant.
S.dossierOneDrive = () => {
  if (fmReglages().onedrive_actif === false) return null;
  const brut = texte(fmReglages().dossier_onedrive);
  if (!brut || !nodeRequire) return null;
  const chemin = brut.startsWith("~") ? nodeRequire("os").homedir() + brut.slice(1) : brut;
  return nodeRequire("fs").existsSync(chemin) ? chemin : null;
};
// Mode développeur (2026-11-29) : case dev de Réglages, décochée par défaut et absente des
// installateurs. Fonctions de développement : dossier de code et répertoire GitHub (création, archivage, réactivation,
// suppression). Décochée ou absente : dossier_developer et github_proprietaire n'ont aucun effet.
S.modeDeveloppeur = () => fmReglages().dev === true;
// Dossier des projets de code (propriété dossier_developer de Réglages), ou null (2026-11-26). Mode développeur seulement.
S.dossierDeveloper = () => {
  if (!S.modeDeveloppeur()) return null;
  const brut = texte(fmReglages().dossier_developer);
  if (!brut || !nodeRequire) return null;
  const chemin = brut.startsWith("~") ? nodeRequire("os").homedir() + brut.slice(1) : brut;
  return nodeRequire("fs").existsSync(chemin) ? chemin : null;
};
// Forme technique d'un nom de projet : minuscules, sans accents, « _ » à la place des espaces et des apostrophes,
// sans autre ponctuation (note « Organisation des fichiers »).
const formeTechnique = nom => nfc(nom).normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
  .replace(/[\s'\u2019]+/g, "_").replace(/[^a-z0-9_-]/g, "");
// Dossier du projet dans dossier_developer, ou null. Deux indices, dans l'ordre : la forme technique du nom de la
// note, puis le dernier segment de la propriété code (adresse du répertoire GitHub).
S.dossierCode = f => {
  const racine = S.dossierDeveloper();
  if (!racine) return null;
  const path = nodeRequire("path"), fs = nodeRequire("fs");
  const ft = formeTechnique(f.basename);
  const code = texte(app.metadataCache.getFileCache(f)?.frontmatter?.code).replace(/\.git$/, "").replace(/\/+$/, "");
  const candidats = [ft, ft.replace(/-/g, "_"), ft.replace(/-/g, ""), code ? code.split("/").pop() : ""]
    .filter(x => x && !x.includes("/") && !x.startsWith(".") && x !== "_archives");
  for (const c of candidats) {
    try { if (fs.statSync(path.join(racine, c)).isDirectory()) return path.join(racine, c); } catch (e) {}
  }
  return null;
};
// --- Zotero (2026-11-26) ---------------------------------------------------------------------------------------
// Case zotero_actif de Réglages, sur ordinateur, avec Zotero 10 ou plus récent. Sur macOS, Portulan ouvre Zotero s'il
// est fermé (zPret); ailleurs, Zotero doit être ouvert. Portulan passe par l'interface
// locale de Zotero (http://127.0.0.1:23119/api). La première écriture ouvre une fenêtre d'autorisation dans Zotero :
// « Toujours autoriser » donne une clé locale, conservée sur cet appareil, hors du coffre. Aucune clé de zotero.org.
// Création : collection au nom du projet, sous la collection « 1. Projets ». Archivage : la collection va sous « 4. Archives ».
const ZOTERO_API = "http://127.0.0.1:23119/api";   // 127.0.0.1 et non localhost : Zotero écoute en IPv4 seulement
S.zoteroActif = () => fmReglages().zotero_actif === true && !!nodeRequire;
// Module « Contacts » (2026-11-26) : case contacts_actif de Réglages. Décochée ou absente : comportement d'avant le module.
S.contactsActif = () => fmReglages().contacts_actif === true;
// Idées (2026-11-29, documents « Portulan — menus contextuels » et conversation) : case idees_actif de
// Réglages. Une seule entrée, « Ajouter une idée » (clic droit dans le texte, menu Créer, palette, ⌃ ⌥ I) : elle crée la
// note d'idée dans 3. Ressources/Idées, qui paraît aussitôt dans le tableau des idées (Idées.base). Plus de section
// « À trier » depuis le 2026-11-29 (une idée abandonnée, on la supprime). Le bouton « Transformer en projet » de
// la note crée le projet; l'idée reste, à l'état Retenue, avec le lien vers le projet (propriété lien).
S.ideesActif = () => fmReglages().idees_actif === true;
const DOSSIER_IDEES = "3. Ressources/Idées", BASE_IDEES = DOSSIER_IDEES + "/Idées.base", CHEMIN_PAGE_IDEES = DOSSIER_PORTULAN + "/Tableaux/Idées.md";
const TYPE_IDEE = "idée", ETATS_IDEE = ["À explorer", "En réflexion", "Retenue", "Abandonnée"];
const zEntete = (r, nom) => { const h = r.headers || {}, k = Object.keys(h).find(x => x.toLowerCase() === nom.toLowerCase()); return k ? h[k] : ""; };
// Requêtes par le module http de Node, et non par Obsidian (requestUrl) : Zotero ferme sans répondre une connexion
// venue du navigateur intégré d'Obsidian (constaté le 2026-11-26, « net::ERR_EMPTY_RESPONSE »).
const zReq = (methode, chemin, corps, entetes) => new Promise((resolve, reject) => {
  const donnees = corps ? JSON.stringify(corps) : null;
  const h = Object.assign({}, entetes || {}, donnees ? { "Content-Type": "application/json", "Content-Length": nodeRequire("buffer").Buffer.byteLength(donnees) } : {});
  const req = nodeRequire("http").request({ host: "127.0.0.1", port: 23119, path: "/api" + chemin, method: methode, headers: h, timeout: 120000 }, res => {
    let texteRecu = ""; res.setEncoding("utf8"); res.on("data", d => { texteRecu += d; });
    res.on("end", () => { let json = null; try { json = texteRecu ? JSON.parse(texteRecu) : null; } catch (e) { /* réponse sans JSON */ }
      resolve({ status: res.statusCode, headers: res.headers, json, text: texteRecu }); });
  });
  req.on("error", e => reject(new Error("Zotero ne répond pas. Ouvrir Zotero, puis recommencer. (" + e.message + ")")));
  req.on("timeout", () => req.destroy(new Error("délai dépassé")));
  if (donnees) req.write(donnees);
  req.end();
});
const zSession = async () => {
  const r = await zReq("GET", "/");
  if (r.status === 403) throw new Error("Zotero refuse l'accès des autres applications (Réglages de Zotero, Avancé).");
  const serveur = zEntete(r, "Zotero-Server-ID");
  if (!serveur) throw new Error("Zotero 10 ou plus récent est requis.");
  const memoire = "portulan.zotero.cle." + serveur;
  const demander = async () => {
    const a = await zReq("POST", "/local/authorize", { appName: "Portulan" }, { "Zotero-Server-ID": serveur });
    const cle = a.status === 200 && a.json ? a.json.key : "";
    if (!cle) throw new Error("écriture non autorisée dans Zotero.");
    if (a.json.remember) ecrireMemoire(memoire, cle);
    return cle;
  };
  return { serveur, cle: lireMemoire(memoire) || await demander(), demander };
};
const zEcrire = async (methode, chemin, corps, plus) => {
  const s = await zSession();
  const envoyer = cle => zReq(methode, chemin, corps, Object.assign({ "Zotero-Server-ID": s.serveur, "Zotero-API-Key": cle }, plus || {}));
  let r = await envoyer(s.cle);
  if (r.status === 401) r = await envoyer(await s.demander());
  return r;
};
// Zotero prêt à répondre (2026-11-26). zSonde renvoie le code de la réponse, 0 si rien n'écoute. Sur macOS, si rien
// n'écoute, zPret ouvre Zotero en arrière-plan (open -g -a), puis sonde chaque seconde, 30 secondes au plus. Zotero
// reste ouvert ensuite. Code 200 : la bibliothèque répond. Code 403 : l'accès est refusé dans Zotero, attendre n'y change rien.
const zSonde = () => new Promise(resolve => {
  const req = nodeRequire("http").request({ host: "127.0.0.1", port: 23119, path: "/api/users/0/collections?limit=1", method: "GET", timeout: 2000 },
    res => { res.resume(); resolve(res.statusCode || 0); });
  req.on("error", () => resolve(0));
  req.on("timeout", () => { req.destroy(); resolve(0); });
  req.end();
});
const ZOTERO_ATTENTE = 30;   // secondes
const zPret = async () => {
  if (await zSonde()) return;
  if (!OBS.Platform.isMacOS) return;
  const avisZotero = avis("ouverture de Zotero…", 0);
  try {
    await new Promise(ok => nodeRequire("child_process").execFile("open", ["-g", "-a", "Zotero"], { timeout: 10000 }, () => ok()));
    for (let n = 0; n < ZOTERO_ATTENTE; n++) {
      await new Promise(ok => setTimeout(ok, 1000));
      const code = await zSonde();
      if (code === 200 || code === 403) return;
    }
  } finally { avisZotero.hide(); }
};
const zCollections = async () => {
  await zPret();
  const r = await zReq("GET", "/users/0/collections");
  if (r.status !== 200 || !Array.isArray(r.json)) throw new Error("liste des collections illisible (code " + r.status + ").");
  return r.json.map(c => Object.assign({ key: c.key, version: c.version }, c.data || {}));
};
const zTrouver = (cols, nom, parent) => cols.find(c => nfc(c.name) === nfc(nom) && (c.parentCollection || "") === (parent || ""));
const zCreer = async (nom, parent) => {
  const r = await zEcrire("POST", "/users/0/collections", [{ name: nfc(nom), parentCollection: parent || false }]);
  const j = r.json || {}, cle = (j.success && j.success["0"]) || (j.successful && j.successful["0"] && j.successful["0"].key);
  if (!cle) throw new Error("collection « " + nom + " » non créée (code " + r.status + ").");
  return typeof cle === "string" ? cle : cle.key;
};
const zLien = cle => "zotero://select/library/collections/" + cle;
// Crée la collection du projet sous « 1. Projets » (créée au besoin). Une collection du même nom, déjà là, est reprise.
// Renvoie le lien de la collection, "" si rien n'est fait.
S.creerCollectionZotero = async nom => {
  if (!S.zoteroActif() || !nom) return "";
  try {
    const cols = await zCollections();
    const parent = (zTrouver(cols, DOSSIER_PROJETS, "") || {}).key || await zCreer(DOSSIER_PROJETS, "");
    const deja = zTrouver(cols, nom, parent);
    return zLien(deja ? deja.key : await zCreer(nom, parent));
  } catch (e) { avis("collection Zotero non créée. " + e.message, 12000); return ""; }
};
// Collection Zotero d'une note de projet : celle de sa propriété zotero, sinon celle de son nom sous « 1. Projets ».
const zCollectionDuProjet = (cols, f) => {
  const x = texte(app.metadataCache.getFileCache(f)?.frontmatter?.zotero).match(/collections[/]([A-Z0-9]{8})/);
  if (x) return cols.find(c => c.key === x[1]) || null;
  const parent = zTrouver(cols, DOSSIER_PROJETS, "");
  return parent ? (zTrouver(cols, f.basename, parent.key) || null) : null;
};
// Archivage : la collection du projet va sous « 4. Archives » (créée au besoin). Son lien reste valide. Rien n'est supprimé.
S.archiverCollectionZotero = async f => {
  if (!S.zoteroActif()) return;
  const cols = await zCollections(), col = zCollectionDuProjet(cols, f);
  if (!col) return;
  const archives = (zTrouver(cols, DOSSIER_ARCHIVES, "") || {}).key || await zCreer(DOSSIER_ARCHIVES, "");
  if (col.parentCollection === archives) return;
  if (zTrouver(cols, col.name, archives)) throw new Error("« " + col.name + " » existe déjà sous « " + DOSSIER_ARCHIVES + " ».");
  const r = await zEcrire("PATCH", "/users/0/collections/" + col.key, { parentCollection: archives }, { "If-Unmodified-Since-Version": String(col.version) });
  if (r.status !== 204 && r.status !== 200) throw new Error("code " + r.status + ".");
};
// Répertoire GitHub d'une note de projet, sous la forme « propriétaire/nom », d'après sa propriété code. "" si la
// propriété n'est pas une adresse de GitHub (2026-11-26).
S.depotGitHub = f => {
  if (!S.modeDeveloppeur()) return "";   // fonction de développement (2026-11-29)
  const code = texte(app.metadataCache.getFileCache(f)?.frontmatter?.code);
  const x = code.match(/^https:\/\/github\.com\/([\w.-]+)\/([\w.-]+?)(?:\.git)?\/?$/);
  return x && nodeRequire ? x[1] + "/" + x[2] : "";
};
// Crée le dossier du projet dans dossier_developer, sous la forme technique du nom : fichier « .gitignore », Git
// initialisé, puis répertoire GitHub privé chez github_proprietaire (Réglages), créé par gh. Renvoie l'adresse du
// répertoire GitHub, "" si seul le dossier local est créé, null si rien n'est créé (2026-11-26).
const GITIGNORE_CODE = ["# Environnement et fichiers du système", ".venv/", "__pycache__/", ".DS_Store", "",
  "# Documents produits par le code (sorties, résultats, archives construites) : à inscrire ici", "",
  "# Documents sous droit d'auteur et fichiers sensibles (données personnelles, clés, identifiants) : à inscrire ici", "",
  "# Configuration locale de la copie vers Teams", "synchro-teams.conf", ""].join("\n");
S.creerDossierCode = nom => {
  const racine = S.dossierDeveloper(), ft = formeTechnique(nom || "");
  if (!racine || !ft) return null;
  const path = nodeRequire("path"), fs = nodeRequire("fs"), cp = nodeRequire("child_process");
  const dossier = path.join(racine, ft);
  if (fs.existsSync(dossier)) { avis("le dossier « " + ft + " » existe déjà dans Developer. Rien n'est créé.", 10000); return null; }
  try {
    fs.mkdirSync(dossier);
    fs.writeFileSync(path.join(dossier, ".gitignore"), GITIGNORE_CODE);
    cp.execFileSync("git", ["-C", dossier, "init", "-b", "main"], { encoding: "utf8", timeout: 15000 });
  } catch (e) { avis("dossier de code non créé. " + e.message, 10000); return null; }
  const proprietaire = texte(fmReglages().github_proprietaire);
  if (!proprietaire) return "";
  const gh = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh"].find(p => fs.existsSync(p));
  if (!gh) { avis("gh introuvable. GitHub non créé.", 10000); return ""; }
  // Premier envoi à la création (2026-11-26) : le fichier .gitignore est validé sous le message
  // « Création du projet », puis envoyé. Sans cet envoi, l'archivage ne touche pas à GitHub. C'est la seule validation
  // et le seul envoi que Portulan fait sans confirmation. Si la validation échoue, le répertoire est créé sans envoi.
  let valide = false;
  try {
    cp.execFileSync("git", ["-C", dossier, "add", ".gitignore"], { encoding: "utf8", timeout: 15000 });
    cp.execFileSync("git", ["-C", dossier, "commit", "-m", "Création du projet"], { encoding: "utf8", timeout: 15000 });
    valide = true;
  } catch (e) { avis("premier envoi non fait, la validation Git a échoué. " + e.message, 15000); }
  try {
    cp.execFileSync(gh, ["repo", "create", proprietaire + "/" + ft, "--private", "--source", dossier, "--remote", "origin", ...(valide ? ["--push"] : [])],
      { encoding: "utf8", timeout: 90000 });
    return "https://github.com/" + proprietaire + "/" + ft;
  } catch (e) { avis("GitHub non créé. " + e.message, 15000); return ""; }
};
// Crée « <bloc>/<nom> » dans OneDrive (un dossier existant est conservé). Renvoie l'adresse web du dossier,
// "" si adresse_onedrive est vide, null si rien n'est créé.
S.creerDossierDocuments = (bloc, nom) => {
  const racine = S.dossierOneDrive();
  if (!racine || !nom) return null;
  const path = nodeRequire("path"), fs = nodeRequire("fs");
  try { fs.mkdirSync(path.join(racine, nfc(bloc), nfc(nom)), { recursive: true }); }
  catch (e) { avis("dossier OneDrive non créé. " + e.message, 10000); return null; }
  const adresse = texte(fmReglages().adresse_onedrive).replace(/\/+$/, "");
  return adresse ? adresse + "/" + [bloc, nom].map(x => encodeURIComponent(nfc(x))).join("/") : "";
};
// Crée le projet Things du même nom, dans un domaine existant (Things ne crée pas de domaine par lien). Mac seulement.
// Lien de Things vers Obsidian (2026-12-08) : les notes du projet Things reçoivent le lien obsidian:// de la note de projet
// (chemin : la note, depuis la racine du coffre; action open, vault et file, sans .md : « Obsidian URI » de l'aide
// d'Obsidian; paramètre notes d'add-project : « Things URL scheme »). Le lien d'Obsidian vers Things est la propriété
// taches. Un jalon n'est pas une tâche : les jalons restent dans la section Avancement de la note.
// Lien obsidian:// d'une note (chemin depuis la racine du coffre, sans .md); vide sans chemin. Aussi pour la commande
// « Ajouter le lien vers la note aux projets Things » (2026-12-08).
const lienObsidian = chemin => {
  const note = texte(chemin).replace(/\.md$/i, "");
  return note ? "obsidian://open?vault=" + encodeURIComponent(app.vault.getName()) + "&file=" + encodeURIComponent(nfc(note)) : "";
};
S.creerProjetThings = (nom, domaine, chemin = "") => {
  if (fmReglages().things_actif !== true || !nodeRequire || !nom || nodeRequire("os").platform() !== "darwin") return false;
  const lien = lienObsidian(chemin);
  const url = "things:///add-project?title=" + encodeURIComponent(nfc(nom)) + (domaine ? "&area=" + encodeURIComponent(nfc(domaine)) : "")
    + (lien ? "&notes=" + encodeURIComponent(lien) : "");
  nodeRequire("child_process").execFile("open", ["-g", url], e => { if (e) avis("projet Things non créé. " + e.message, 10000); });
  return true;
};
// Case things_actif cochée, sur un Mac : sert au rappel de créer le domaine d'un nouveau dossier.
S.thingsActif = () => fmReglages().things_actif === true && !!nodeRequire && nodeRequire("os").platform() === "darwin";

// --- Archivage à « Terminé » ou « Annulé » (2026-11-21) -------------------------------------------------------
// Case archivage_actif de Réglages, sur ordinateur. Quand l'état d'une note de projet de « 1. Projets » devient Terminé ou
// Annulé, une fenêtre propose l'archivage. Archiver : le dossier OneDrive du projet va dans « 4. Archives » (propriété
// dossiers_en_ligne mise à jour), l'Historique reçoit une ligne, la note va dans « 4. Archives », et le projet Things est marqué
// terminé ou annulé par AppleScript (macOS demande l'autorisation la première fois). Plus tard : rien ne bouge; la vue
// « Terminés à archiver » de Projets.base garde le projet en vue.
const ETATS_FIN = { "Terminé": "completed", "Annulé": "canceled" };
const DOSSIER_PROJETS = "1. Projets", DOSSIER_ARCHIVES = "4. Archives";
const archivageActif = () => fmReglages().archivage_actif === true && !!nodeRequire;
const estProjetActif = f => f instanceof OBS.TFile && f.extension === "md" && f.parent && nfc(f.parent.path) === nfc(DOSSIER_PROJETS)
  && app.metadataCache.getFileCache(f)?.frontmatter?.type === "projet";
const etatDe = f => nfc(texte(app.metadataCache.getFileCache(f)?.frontmatter?.etat));
const decoder = s => { try { return decodeURIComponent(s); } catch (e) { return s; } };
const adresseDossier = (bloc, nom) => {
  const adresse = texte(fmReglages().adresse_onedrive).replace(/\/+$/, "");
  return adresse ? adresse + "/" + [bloc, nom].map(x => encodeURIComponent(nfc(x))).join("/") : "";
};
// Section « Documents » (2026-12-04) : liens ajoutés par « Ajouter un document ». À l'archivage et à la réactivation, une
// adresse de la section qui commence par l'adresse du dossier OneDrive déplacé suit le dossier, comme la propriété
// dossiers_en_ligne. Comparaison après décodage, en NFC; la suite de l'adresse est réencodée. Un lien de partage, qui ne
// contient pas le chemin du dossier, ne change pas.
const encoderChemin = s => s.split("/").map(x => encodeURIComponent(x).replace(/\(/g, "%28").replace(/\)/g, "%29")).join("/");
const remplacerDansDocuments = (t, ancienne, nouvelle) => {
  const l = t.split("\n"), i = l.findIndex(x => /^## Documents\s*$/.test(x));
  if (i < 0) return t;
  let j = l.findIndex((x, k) => k > i && /^#{1,2} /.test(x));
  if (j < 0) j = l.length;
  const de = nfc(decoder(ancienne)).replace(/\/+$/, ""), vers = nouvelle.replace(/\/+$/, "");
  let change = false;
  for (let k = i + 1; k < j; k++) l[k] = l[k].replace(/\]\(([^()\s]+)\)/g, (m, url) => {
    const d = nfc(decoder(url));
    if (d !== de && !d.startsWith(de + "/")) return m;
    change = true;
    return "](" + vers + encoderChemin(d.slice(de.length)) + ")";
  });
  return change ? l.join("\n") : t;
};
// États connus, pour repérer le passage à Terminé ou Annulé, et non chaque modification d'une note déjà terminée.
const etatsConnus = new Map();
app.workspace.onLayoutReady(() => setTimeout(() => {
  for (const f of app.vault.getMarkdownFiles()) if (estProjetActif(f)) etatsConnus.set(f.path, etatDe(f));
}, 3000));
S.refs.push([app.vault, app.vault.on("rename", (f, ancien) => {
  if (etatsConnus.has(ancien)) { etatsConnus.set(f.path, etatsConnus.get(ancien)); etatsConnus.delete(ancien); }
})]);
S.refs.push([app.metadataCache, app.metadataCache.on("changed", f => {
  if (!estProjetActif(f)) return;
  const etat = etatDe(f), avant = etatsConnus.get(f.path);
  etatsConnus.set(f.path, etat);
  if (avant === undefined || avant === etat || !ETATS_FIN[etat] || !archivageActif()) return;
  S.proposerArchivage(f, etat).catch(e => console.error("Portulan, archivage", e));
})]);
// --- Réactivation d'un projet archivé (2026-11-29) ---------------------------------------------
// L'inverse de l'archivage, par le bouton « Réactiver le projet » d'une note de projet de « 4. Archives » (archivage_actif,
// sur ordinateur). La fenêtre demande le nouvel état (états actifs, En cours par défaut) et, si le projet a un répertoire
// GitHub, offre de le désarchiver. Reviennent : le dossier OneDrive (et la propriété dossiers_en_ligne), le dossier de code de
// « _archives », la collection Zotero sous « 1. Projets », la note dans « 1. Projets ». L'Historique reçoit un jalon. Le
// projet Things, terminé, est hors d'atteinte du script : une notification rappelle de le rouvrir. Un élément qui existe
// déjà à destination n'est pas déplacé, et une notification le dit.
const estProjetArchive = f => f instanceof OBS.TFile && f.extension === "md" && f.parent && nfc(f.parent.path) === nfc(DOSSIER_ARCHIVES)
  && app.metadataCache.getFileCache(f)?.frontmatter?.type === "projet";
// Dossier de code archivé : mêmes noms candidats que S.dossierCode, dans « _archives ».
const dossierCodeArchive = f => {
  const racine = S.dossierDeveloper();
  if (!racine) return null;
  const path = nodeRequire("path"), fs = nodeRequire("fs"), base = path.join(racine, "_archives");
  const ft = formeTechnique(f.basename);
  const code = texte(app.metadataCache.getFileCache(f)?.frontmatter?.code).replace(/\.git$/, "").replace(/\/+$/, "");
  for (const c of [ft, ft.replace(/-/g, "_"), ft.replace(/-/g, ""), code ? code.split("/").pop() : ""].filter(x => x && !x.includes("/") && !x.startsWith("."))) {
    try { if (fs.statSync(path.join(base, c)).isDirectory()) return path.join(base, c); } catch (e) {}
  }
  return null;
};
const reactiverCollectionZotero = async f => {
  const cols = await zCollections(), archives = zTrouver(cols, DOSSIER_ARCHIVES, "");
  const col = zCollectionDuProjet(cols, f) || (archives ? zTrouver(cols, f.basename, archives.key) : null);
  if (!col) return;
  const projets = (zTrouver(cols, DOSSIER_PROJETS, "") || {}).key || await zCreer(DOSSIER_PROJETS, "");
  if (col.parentCollection === projets) return;
  if (zTrouver(cols, col.name, projets)) throw new Error("« " + col.name + " » existe déjà sous « " + DOSSIER_PROJETS + " ».");
  const r = await zEcrire("PATCH", "/users/0/collections/" + col.key, { parentCollection: projets }, { "If-Unmodified-Since-Version": String(col.version) });
  if (r.status !== 204 && r.status !== 200) throw new Error("code " + r.status + ".");
};
S.reactiverProjet = async f => {
  if (S.reactivationOuverte) return;
  S.reactivationOuverte = true;
  try {
    const nom = f.basename, path = nodeRequire("path"), fs = nodeRequire("fs");
    if (trouver(DOSSIER_PROJETS + "/" + f.name)) { avis("« " + DOSSIER_PROJETS + "/" + f.name + " » existe déjà. Réactivation annulée.", 10000); return; }
    const L = listesCommunes();
    const etats = (Array.isArray(L.etats) && L.etats.length ? L.etats : ["À commencer", "En cours", "En attente", "Terminé", "Annulé"])
      .map(x => nfc(texte(x))).filter(x => x && !ETATS_FIN[x]);
    const racine = S.dossierOneDrive(), codeArchive = dossierCodeArchive(f), depot = S.depotGitHub(f);
    const lignes = ["La note revient dans « " + DOSSIER_PROJETS + " »."];
    if (racine && fs.existsSync(path.join(racine, DOSSIER_ARCHIVES, nom))) lignes.push("Le dossier OneDrive aussi.");
    if (codeArchive) lignes.push("Le dossier « " + path.basename(codeArchive) + " » revient de « _archives ».");
    if (S.zoteroActif()) lignes.push("Sa collection Zotero, s'il en a une, revient sous « " + DOSSIER_PROJETS + " ».");
    if (S.thingsActif()) lignes.push("Le projet Things est à rouvrir dans Things.");
    const v = await dialogue({ titre: "Réactivation du projet", intro: "« " + nom + " » reprend. " + lignes.join(" "), bouton: "Réactiver",
      champs: [{ cle: "etat", type: "liste", libelle: "État", options: etats.map(x => [x, x]), valeur: etats.includes("En cours") ? "En cours" : etats[0] },
               ...(depot ? [{ cle: "github", type: "case", libelle: "Désarchiver GitHub", aide: depot, valeur: false }] : [])] });
    if (!v) return;
    // 1. Dossier OneDrive, et adresse de la propriété dossiers_en_ligne si elle menait au dossier archivé.
    if (racine) {
      const de = path.join(racine, DOSSIER_ARCHIVES, nom), vers = path.join(racine, DOSSIER_PROJETS, nom);
      if (fs.existsSync(de)) {
        if (fs.existsSync(vers)) avis("« " + DOSSIER_PROJETS + "/" + nom + " » existe déjà dans OneDrive. Dossier non déplacé.", 10000);
        else {
          try {
            fs.renameSync(de, vers);
            const ancienne = adresseDossier(DOSSIER_ARCHIVES, nom), nouvelle = adresseDossier(DOSSIER_PROJETS, nom);
            if (ancienne) {
              await app.fileManager.processFrontMatter(f, fm => remplacerDocument(fm, ancienne, nouvelle));
              await app.vault.process(f, t => remplacerDansDocuments(t, ancienne, nouvelle));
            }
          } catch (e) { avis("dossier OneDrive non déplacé. " + e.message, 10000); }
        }
      }
    }
    // 2. Dossier de code, de « _archives » vers dossier_developer.
    if (codeArchive) {
      const versCode = path.join(path.dirname(path.dirname(codeArchive)), path.basename(codeArchive));
      if (fs.existsSync(versCode)) avis("« " + path.basename(codeArchive) + " » existe déjà dans Developer. Dossier non déplacé.", 10000);
      else { try { fs.renameSync(codeArchive, versCode); } catch (e) { avis("dossier « " + path.basename(codeArchive) + " » non déplacé. " + e.message, 10000); } }
    }
    // 3. Répertoire GitHub, si la case est cochée.
    if (v.github && depot) {
      const gh = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh"].find(x => fs.existsSync(x));
      if (!gh) avis("gh introuvable. GitHub non désarchivé.", 10000);
      else nodeRequire("child_process").execFile(gh, ["repo", "unarchive", depot, "--yes"], { timeout: 60000 },
        err => avis(err ? "GitHub non désarchivé. " + err.message : "GitHub « " + depot + " » désarchivé.", 10000));
    }
    // 4. Collection Zotero.
    if (S.zoteroActif()) await reactiverCollectionZotero(f).catch(err => avis("collection Zotero non déplacée. " + err.message, 12000));
    // 5. Jalon et état, puis la note, avec la mise à jour des liens qui y mènent.
    await app.vault.process(f, x => jalonProjet(x, "projet réactivé", aujourdhui(), !notePartagee(f)));
    await app.fileManager.processFrontMatter(f, fm => { fm.etat = v.etat; });
    await app.fileManager.renameFile(f, DOSSIER_PROJETS + "/" + f.name);
    avis("« " + nom + " » réactivé, à l'état " + v.etat + "." + (S.thingsActif() ? " Rouvrir son projet dans Things." : ""), 10000);
  } finally { S.reactivationOuverte = false; }
};
S.proposerArchivage = async (f, etat) => {
  if (S.archivageOuvert) return;
  S.archivageOuvert = true;
  try {
    const nom = f.basename, racine = S.dossierOneDrive();
    const avecOneDrive = !!racine && nodeRequire("fs").existsSync(nodeRequire("path").join(racine, DOSSIER_PROJETS, nom));
    const lignes = ["La note va dans « " + DOSSIER_ARCHIVES + " »."];
    if (avecOneDrive) lignes.push("Le dossier OneDrive aussi.");
    const dossierCode = S.dossierCode(f);
    if (dossierCode) lignes.push("Le dossier « " + nodeRequire("path").basename(dossierCode) + " » de Developer va dans « _archives », si Git n'a rien en attente.");
    if (S.thingsActif()) lignes.push("Le projet Things est marqué " + (etat === "Terminé" ? "terminé." : "annulé."));
    if (S.zoteroActif()) lignes.push("Sa collection Zotero, s'il en a une, va sous « " + DOSSIER_ARCHIVES + " ».");
    // Teams (2026-12-07) : hors de portée de Portulan; la fenêtre, puis un avis, rappellent d'archiver l'équipe.
    if (teamsDe(app.metadataCache.getFileCache(f)?.frontmatter).length) lignes.push("L'équipe Teams reste à archiver dans Teams.");
    const depot = S.depotGitHub(f);
    const v = await dialogue({ titre: "Archivage du projet", intro: "« " + nom + " » est " + etat.toLowerCase() + ". " + lignes.join(" "),
      champs: depot ? [{ cle: "github", type: "case", libelle: "Archiver GitHub", aide: depot, valeur: false }] : [],
      bouton: "Archiver" });
    if (v) await S.archiverProjet(f, etat, { github: v.github ? depot : "" });
  } finally { S.archivageOuvert = false; }
};
S.archiverProjet = async (f, etat, options = {}) => {
  const nom = f.basename, cible = DOSSIER_ARCHIVES + "/" + f.name, teamsProjet = teamsDe(app.metadataCache.getFileCache(f)?.frontmatter);
  if (trouver(cible)) { avis("« " + cible + " » existe déjà. Archivage annulé.", 10000); return; }
  // 1. Dossier OneDrive, s'il existe, et adresse de la propriété dossiers_en_ligne si elle menait à ce dossier.
  const racine = S.dossierOneDrive();
  if (racine) {
    const path = nodeRequire("path"), fs = nodeRequire("fs");
    const de = path.join(racine, DOSSIER_PROJETS, nom), vers = path.join(racine, DOSSIER_ARCHIVES, nom);
    if (fs.existsSync(de)) {
      if (fs.existsSync(vers)) avis("« " + DOSSIER_ARCHIVES + "/" + nom + " » existe déjà dans OneDrive. Dossier non déplacé.", 10000);
      else {
        try {
          fs.renameSync(de, vers);
          const ancienne = adresseDossier(DOSSIER_PROJETS, nom), nouvelle = adresseDossier(DOSSIER_ARCHIVES, nom);
          if (ancienne) {
            await app.fileManager.processFrontMatter(f, fm => remplacerDocument(fm, ancienne, nouvelle));
            await app.vault.process(f, t => remplacerDansDocuments(t, ancienne, nouvelle));
          }
        } catch (e) { avis("dossier OneDrive non déplacé. " + e.message, 10000); }
      }
    }
  }
  let codeEnAttente = false;
  // 1 bis. Dossier du projet dans dossier_developer (2026-11-26) : déplacé dans « _archives » si Git n'a rien en
  // attente. Le répertoire GitHub n'est pas touché.
  const dossierCode = S.dossierCode(f);
  if (dossierCode) {
    const path = nodeRequire("path"), fs = nodeRequire("fs"), cp = nodeRequire("child_process");
    const nomCode = path.basename(dossierCode), versCode = path.join(path.dirname(dossierCode), "_archives", nomCode);
    const git = args => cp.execFileSync("git", ["-C", dossierCode, ...args], { encoding: "utf8", timeout: 15000 }).trim();
    try {
      let motif = "";
      if (fs.existsSync(path.join(dossierCode, ".git"))) {
        if (git(["status", "--porcelain"])) motif = "des fichiers ne sont pas validés";
        else {
          let amont = true;
          try { git(["rev-parse", "--abbrev-ref", "@{u}"]); } catch (e) { amont = false; }
          if (!amont) motif = "la branche n'a jamais été envoyée";
          else if (git(["rev-list", "--count", "@{u}..HEAD"]) !== "0") motif = "des commits ne sont pas envoyés";
        }
      }
      if (motif) { codeEnAttente = true; avis("dossier « " + nomCode + " » non déplacé, " + motif + ".", 15000); }
      else if (fs.existsSync(versCode)) avis("« _archives/" + nomCode + " » existe déjà. Dossier non déplacé.", 10000);
      else {
        fs.mkdirSync(path.dirname(versCode), { recursive: true });
        fs.renameSync(dossierCode, versCode);
        if (fs.existsSync(path.join(versCode, "synchro-teams.conf")))
          avis("« " + nomCode + " » a une copie vers Teams. Retirer sa configuration du registre de l'outil.", 15000);
      }
    } catch (e) { avis("dossier « " + nomCode + " » non déplacé. " + e.message, 10000); }
  }
  // 1 ter. Répertoire GitHub en lecture seule (2026-11-26), si la case de la fenêtre est cochée et si rien n'attend
  // dans le dossier de code. L'opération se défait sur GitHub : Settings, « Danger Zone », « Unarchive this repository ».
  if (options.github) {
    if (codeEnAttente) avis("GitHub laissé tel quel, du travail n'est pas envoyé.", 15000);
    else {
      const gh = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh"].find(p => nodeRequire("fs").existsSync(p));
      if (!gh) avis("gh introuvable. GitHub non archivé.", 10000);
      else nodeRequire("child_process").execFile(gh, ["repo", "archive", options.github, "--yes"], { timeout: 60000 },
        e => avis(e ? "GitHub non archivé. " + e.message
          : "GitHub « " + options.github + " » archivé.", 10000));
    }
  }
  // 1 quater. Collection Zotero du projet (2026-11-26) : déplacée sous « 4. Archives ».
  if (S.zoteroActif()) await S.archiverCollectionZotero(f).catch(e => avis("collection Zotero non déplacée. " + e.message, 12000));
  // 2. Une ligne à la fin de l'Historique (un jalon), créé au besoin.
  await app.vault.process(f, t => jalonProjet(t, "projet " + (etat === "Terminé" ? "terminé" : "annulé") + " et archivé", aujourdhui(), !notePartagee(f)));
  // 3. La note, avec mise à jour des liens qui y mènent.
  await app.fileManager.renameFile(f, cible);
  // 4. Le projet Things, par AppleScript, sans jeton d'autorisation. Seulement s'il est parmi les projets
  // actifs et encore ouvert. Un projet déjà terminé, par exemple depuis l'autre ordinateur, passe aux éléments
  // terminés de Things, hors de portée de « project "…" » : rien à faire, aucun avis (2026-11-24).
  if (S.thingsActif()) {
    const nomAS = nfc(nom).replace(/\\/g, "\\\\").replace(/"/g, '\\"');
    const p = 'project "' + nomAS + '"';
    nodeRequire("child_process").execFile("osascript", [
      "-e", 'tell application "Things3"',
      "-e", "if exists " + p + " then",
      "-e", "if status of " + p + " is open then set status of " + p + " to " + ETATS_FIN[etat],
      "-e", "end if",
      "-e", "end tell"],
      e => { if (e) avis("projet Things non mis à jour. " + e.message, 10000); });
  }
  // 5. Teams (2026-12-07) : l'équipe reste à archiver dans Teams; l'avis l'ouvre.
  if (teamsProjet.length) avis("« " + nom + " » archivé. Archivez aussi son équipe dans Teams.", 0, null, { libelle: "Ouvrir Teams", faire: () => ouvrirLien(teamsProjet[0]) });
  else avis("« " + nom + " » archivé.", 6000);
};

const estSuivie = cache => {
  const v = cache?.frontmatter?.[PROP_SUIVI];
  if (typeof v === "boolean") return v;
  return (OBS.getAllTags(cache) || []).some(t => t.toLowerCase() === ETIQUETTE);
};
// Note marquée de l'ancienne étiquette : la case la remplace (à l'ouverture de la note).
const aEtiquetteSuivi = fm => liste(fm?.tags).map(t => String(t).replace(/^#/, "").toLowerCase()).includes("projet-suivi");
const migrerSuivi = x => {
  if (typeof x[PROP_SUIVI] !== "boolean") x[PROP_SUIVI] = aEtiquetteSuivi(x);
  const t = liste(x.tags).filter(e => String(e).replace(/^#/, "").toLowerCase() !== "projet-suivi");
  if (t.length) x.tags = t; else delete x.tags;
};
const dansPartage = (cfg, chemin) => nfc(chemin) === nfc(cfg.dossier) || nfc(chemin).startsWith(nfc(cfg.dossier) + "/");
const horsPortee = (cfg, chemin) => dansPartage(cfg, chemin) || horsNotes(chemin);
// Fiche du tableau (2026-11-11) : « ‹projet› (fiche).md ». Un nom distinct de celui du projet : la fiche ne
// rend pas le nom du projet ambigu pour les liens. Avant 2026.11.5, la fiche portait le nom du projet.
const SUFFIXE_FICHE = " (fiche)";
const cheminFiche = (cfg, nom) => OBS.normalizePath(cfg.dossier + "/" + nettoyer(nom) + SUFFIXE_FICHE + ".md");
const nomDeFiche = f => nfc(f.basename).replace(/ \(fiche\)$/, "");
// Fichier de métadonnées d'une note, à la casse près (2026-11-06) : macOS et Windows ne distinguent pas
// « analyse textuelle.md » de « Analyse textuelle.md ». Une note renommée Obsidian fermé retrouve ainsi son fichier.
const pareilCasse = (a, b) => nfc(a).toLowerCase() === nfc(b).toLowerCase();
const trouverFiche = (cfg, nom) => {
  const chemin = cheminFiche(cfg, nom), enfants = trouver(cfg.dossier)?.children || [];
  // Fiche au nom d'avant 2026.11.5 : retrouvée ici, puis renommée par traiter.
  return trouver(chemin) || enfants.find(c => c instanceof OBS.TFile && pareilCasse(c.name, chemin.split("/").pop()))
    || enfants.find(c => c instanceof OBS.TFile && pareilCasse(c.name, nettoyer(nom) + ".md")
      && app.metadataCache.getFileCache(c)?.frontmatter?.type === TYPE_FICHE) || null;
};
// Renommage des fiches d'avant 2026.11.5, une fois au démarrage.
app.workspace.onLayoutReady(() => setTimeout(async () => {
  const cfg = reglages();
  if (!cfg) return;
  for (const c of [...(trouver(cfg.dossier)?.children || [])]) {
    if (!(c instanceof OBS.TFile) || c.extension !== "md" || nfc(c.basename).endsWith(SUFFIXE_FICHE)) continue;
    if (app.metadataCache.getFileCache(c)?.frontmatter?.type !== TYPE_FICHE) continue;
    const cible = c.parent.path + "/" + c.basename + SUFFIXE_FICHE + ".md";
    if (!trouver(cible)) await app.vault.rename(c, cible).catch(e => console.warn("Portulan, renommage de fiche", e));
  }
}, 5000));

// --- Rendu YAML déterministe (même entrée → même texte) --------------
const scalaire = v => typeof v === "number" || typeof v === "boolean" ? String(v) : JSON.stringify(v);
const yaml = obj => Object.entries(obj).map(([cle, v]) => {
  if (Array.isArray(v)) return v.length ? cle + ":\n" + v.map(x => "  - " + scalaire(x)).join("\n") : cle + ": []";
  if (v === null || v === undefined || v === "") return cle + ":";
  return cle + ": " + scalaire(v);
}).join("\n");
const sansMaj = contenu => contenu.replace(/^maj:.*\r?\n/m, "");

const construire = (cfg, fichier, fm, ancienne) => {
  const etatBrut = texte(fm.etat);
  const etat = CORRESPONDANCE_ETATS[etatBrut] || etatBrut;
  let responsables = liste(fm.responsable).map(nomSimple).filter(Boolean);
  if (!responsables.length && cfg.responsable) responsables = [cfg.responsable];
  const mois = new Set();
  for (const m of liste(fm.mois).concat(ancienne ? liste(ancienne.mois) : [])) {
    const s = texte(m).slice(0, 7);
    if (/^\d{4}-\d{2}$/.test(s)) mois.add(s);
  }
  if (ETATS_ACTIFS.includes(etat)) mois.add(moisCourant());
  const prio = texte(fm.priorite) === "" ? NaN : Number(fm.priorite);
  return {
    type: TYPE_FICHE,
    // Un seul responsable : en texte, comme dans la note de projet et dans types.json (2026-11-29, essai 7 : une liste
    // faisait paraître un triangle d'avertissement à côté de « Responsable »). Plusieurs : en liste, que verifier.py
    // du répertoire commun signale.
    responsable: responsables.length > 1 ? responsables : (responsables[0] || ""),
    collaborateurs_rcs: liste(fm.collaborateurs_rcs).map(nomSimple).filter(Boolean),
    // Bibliothécaire disciplinaire (2026-11-06) : au tableau de suivi, par son nom; le lien vers la fiche de
    // contact reste dans la note, puisque les fiches de contact sont propres à chaque coffre.
    bibliothecaire_disciplinaire: liste(fm.bibliothecaire_disciplinaire).map(nomSimple).filter(Boolean),
    volet: texte(fm.volet) || cfg.volet,
    secteur: texte(fm.secteur),
    etat: etat,
    priorite: Number.isFinite(prio) ? prio : "",
    stats_rcs: fm.stats_rcs === true || /^(oui|true|vrai)$/i.test(texte(fm.stats_rcs)),
    commentaire: texte(fm.commentaire),
    echeance: dateISO(fm.echeance),
    mois: [...mois].sort(),
    source: fichier.path
  };
};

// Sans encadré depuis le 2026-11-29 (variante D) : la bannière « Fichier géré par Portulan », ajoutée à
// l'affichage avec le lien vers la note source, le remplace. « nom » n'est plus écrit.
const rendre = (donnees, maj, nom) => [
  "---", yaml(donnees), "maj: " + maj, "---",
  ""
].join("\n");

// --- Écriture d'un fichier de métadonnées -------------------------------------------
// Retourne "creee", "modifiee", "retiree", "inchangee" ou "ignoree".
const traiter = async (cfg, fichier) => {
  if (!(fichier instanceof OBS.TFile) || fichier.extension !== "md") return "ignoree";
  if (horsPortee(cfg, fichier.path)) return "ignoree";
  const cache = app.metadataCache.getFileCache(fichier);
  if (!cache) return "ignoree";
  const fm = cache.frontmatter || {};
  if (fm.type === TYPE_FICHE) return "ignoree";
  // Copie d'un projet d'un autre utilisateur (collaborateur) : son propriétaire tient le fichier.
  if (texte(fm[PROP_PROPRIETAIRE]) && nettoyer(texte(fm[PROP_PROPRIETAIRE])) !== cfg.responsable) return "ignoree";

  const chemin = cheminFiche(cfg, fichier.basename);
  let cible = trouverFiche(cfg, fichier.basename);
  const ancienne = cible instanceof OBS.TFile ? (app.metadataCache.getFileCache(cible)?.frontmatter || {}) : null;
  // Casse différente de celle de la note : le fichier prend le nom de la note.
  if (cible instanceof OBS.TFile && nfc(cible.name) !== nfc(chemin.split("/").pop())) {
    try { await app.vault.rename(cible, cible.parent.path + "/" + chemin.split("/").pop()); }
    catch (e) { console.warn("Portulan, renommage du fichier de métadonnées", e); }
    cible = trouverFiche(cfg, fichier.basename);
  }

  if (!estSuivie(cache)) {
    // Étiquette retirée : retirer le fichier de métadonnées, s'il provient bien de cette note.
    if (ancienne && ancienne.source === fichier.path) {
      await app.vault.trash(cible, true);
      return "retiree";
    }
    return "ignoree";
  }
  if (cible && !(cible instanceof OBS.TFile)) return "ignoree";
  if (ancienne && ancienne.source && ancienne.source !== fichier.path
      && trouver(ancienne.source)) {
    avis("deux notes portent le nom « " + fichier.basename + " ». Renommer l'une d'elles.", 8000);
    return "ignoree";
  }

  const donnees = construire(cfg, fichier, fm, ancienne);
  if (cible) {
    const actuel = await app.vault.read(cible);
    if (sansMaj(actuel) === sansMaj(rendre(donnees, "", fichier.basename))) return "inchangee";
    await app.vault.modify(cible, rendre(donnees, aujourdhui(), fichier.basename));
    return "modifiee";
  }
  if (!trouver(cfg.dossier)) await app.vault.createFolder(cfg.dossier);
  // Écrire dans le dossier tel qu'il existe sur le disque (NFC ou NFD).
  const dossierReel = trouver(cfg.dossier)?.path || cfg.dossier;
  await app.vault.create(dossierReel + "/" + chemin.split("/").pop(), rendre(donnees, aujourdhui(), fichier.basename));
  return "creee";
};

// Première récupération du dossier commun (2026-12-08) : un appareil resté fermé longtemps réécrivait les fiches à
// l'ouverture d'Obsidian, d'après les notes reçues par Obsidian Sync, avant d'avoir récupéré celles de l'autre appareil;
// Git refusait ensuite la récupération (« would be overwritten by merge ») ou s'arrêtait sur un conflit. Avant toute
// écriture dans le dossier commun (fiches, clé publique, duos, réunions, projets partagés, notes communes), Portulan
// attend la fin d'une récupération : la commande Pull du module Git, puis une tâche placée juste après elle dans la file
// du module (promiseQueue, interne : une tâche à la fois, dans l'ordre; le module doit être prêt, gitReady; lus dans
// obsidian-git 2.44.0). Au plus 2 minutes, puis on écrit comme avant (module qui ne devient pas prêt, ou file changée).
// Sans attente (2026-12-08) quand il n'y a rien à récupérer : module Git désactivé (absent de enabledPlugins), ou
// module sans dépôt dans le dossier commun (repositoryMissing, posé par le module après sa vérification; lu dans
// obsidian-git 2.44.0) : coffre d'essai, appareil sans clone. Une fois par session d'Obsidian (S.premierPull).
const premierPull = () => S.premierPull || (S.premierPull = new Promise(resolve => {
  let fini = false;
  const ouvrir = () => { if (!fini) { fini = true; clearTimeout(limite); resolve(); } };
  const limite = setTimeout(ouvrir, 2 * 60 * 1000);
  const essayer = () => {
    if (fini) return;
    const git = app.plugins?.plugins?.["obsidian-git"];
    const actifs = app.plugins?.enabledPlugins;
    if ((typeof actifs?.has === "function" && !actifs.has("obsidian-git")) || git?.repositoryMissing === true) { ouvrir(); return; }
    if (!git?.gitReady || typeof git.promiseQueue?.addTask !== "function" || !app.commands?.commands?.["obsidian-git:pull"]) {
      setTimeout(essayer, 1000);   // module pas encore prêt (ou absent) : la limite de 2 minutes s'applique
      return;
    }
    try {
      S.dernierPull = Date.now();
      app.commands.executeCommandById("obsidian-git:pull");
      git.promiseQueue.addTask(() => Promise.resolve(), ouvrir);
    } catch (e) { ouvrir(); }
  };
  essayer();
}));
// Conflits du dossier commun (2026-12-08) : réglage « Merge strategy on conflicts » du module Git à « Their changes »
// (mergeStrategy theirs) : une récupération qui trouve un conflit garde la version déjà envoyée par l'autre appareil
// (git merge --strategy-option=theirs, lu dans obsidian-git 2.44.0) au lieu de s'arrêter. Les fiches sont refaites à
// partir des notes : Portulan réécrit une fiche à la prochaine modification de sa note. Réglé dans le paquet
// (data.json) et ici, au démarrage, s'il est encore à « None » (coffres installés avant 2026.12.12); « Our changes »,
// choisi par l'utilisateur, est gardé.
app.workspace.onLayoutReady(() => setTimeout(async () => {
  try {
    const git = app.plugins?.plugins?.["obsidian-git"];
    if (!git?.settings || (git.settings.mergeStrategy ?? "none") !== "none") return;
    git.settings.mergeStrategy = "theirs";
    await (typeof git.saveSettings === "function" ? git.saveSettings() : git.saveData?.(git.settings));
  } catch (e) { console.warn("Portulan, réglage du module Git", e); }
}, 5000));
const planifier = fichier => {
  if (!(fichier instanceof OBS.TFile) || fichier.extension !== "md") return;
  clearTimeout(S.minuteries[fichier.path]);
  S.minuteries[fichier.path] = setTimeout(async () => {
    delete S.minuteries[fichier.path];
    const cfg = reglages();
    if (!cfg) return;
    try {
      await premierPull();   // dossier commun récupéré d'abord (2026-12-08)
      const r = await traiter(cfg, fichier);
      // Fiche validée et envoyée tout de suite (2026-12-01), comme les duos et les réunions. Avec deux appareils
      // ouverts, chacun réécrit la fiche quand la note de projet arrive par Obsidian Sync. Une fiche non validée
      // faisait refuser la récupération de celle de l'autre appareil (« Your local changes … would be overwritten
      // by merge »), jusqu'à la validation automatique, aux dix minutes. Validée, une fiche identique fusionne.
      if (["creee", "modifiee", "retiree"].includes(r) && app.commands?.commands?.["obsidian-git:push"])
        app.commands.executeCommandById("obsidian-git:push");
    }
    catch (e) { console.error("Portulan", e); avis("" + e.message, 8000); }
  }, DELAI_MS);
};

// --- Écouteurs ---------------------------------------------------------
S.refs.push([app.metadataCache, app.metadataCache.on("changed", f => { planifier(f); planifierCopie(f); planifierTour(f); })]);

S.refs.push([app.vault, app.vault.on("rename", async (f, ancienChemin) => {
  const cfg = reglages();
  if (!cfg || !(f instanceof OBS.TFile) || f.extension !== "md") return;
  const ancienNom = ancienChemin.split("/").pop().replace(/\.md$/, "");
  const ancienneFiche = trouverFiche(cfg, ancienNom);
  const fm = ancienneFiche ? app.metadataCache.getFileCache(ancienneFiche)?.frontmatter : null;
  if (fm && fm.source === ancienChemin && ancienNom !== f.basename) {
    const nouveau = cheminFiche(cfg, f.basename);
    if (!trouver(nouveau)) await app.vault.rename(ancienneFiche, nouveau);
  }
  planifier(f);
})]);

// --- Suppression des espaces d'un projet (2026-11-26) --------------------------------------------------
// Case suppression_active de Réglages, sur ordinateur. Quand une note de projet de « 1. Projets » ou de « 4. Archives »
// est supprimée, une fenêtre propose de supprimer aussi ses espaces : dossier OneDrive, projet Things, dossier de code,
// répertoire GitHub, collection Zotero. Aucune case n'est cochée au départ : une suppression par erreur ne détruit rien.
// Les dossiers vont à la corbeille du Mac, et le projet Things à la corbeille de Things. GitHub conserve un répertoire
// supprimé pendant 90 jours. Limites voulues : seul un répertoire GitHub du compte github_proprietaire est offert;
// rien n'est supprimé dans Teams; plusieurs notes supprimées en même temps (dossier, Obsidian Sync) n'ouvrent aucune fenêtre.
// Un réglage par espace (2026-11-28) : suppression_onedrive et suppression_zotero décident si le dossier
// OneDrive et la collection Zotero sont offerts; suppression_active garde Things, le dossier de code et GitHub. Une clé
// absente prend la valeur de suppression_active, comme avant.
const reglageSuppression = cle => { const r = fmReglages(); return typeof r[cle] === "boolean" ? r[cle] : r.suppression_active === true; };
const suppressionAutres = () => fmReglages().suppression_active === true;
const suppressionActive = () => (suppressionAutres() || reglageSuppression("suppression_onedrive") || reglageSuppression("suppression_zotero")) && !!nodeRequire;
const versCorbeille = async chemin => {
  try { await nodeRequire("electron").shell.trashItem(chemin); return; } catch (e) { /* repli : le Finder */ }
  const posix = chemin.replace(/\\/g, "\\\\").replace(/"/g, '\\"');
  await new Promise((ok, non) => nodeRequire("child_process").execFile("osascript",
    ["-e", 'tell application "Finder" to delete (POSIX file "' + posix + '" as alias)'], { timeout: 30000 }, e => e ? non(e) : ok()));
};
const lancer1 = (commande, args, delai) => new Promise(resolve =>
  nodeRequire("child_process").execFile(commande, args, { encoding: "utf8", timeout: delai || 15000 }, (e, sortie) => resolve({ e, sortie: texte(sortie).trim() })));
const projetThings = nom => 'project "' + nfc(nom).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
// Espaces qui existent encore pour le projet. Chaque espace est vérifié avant d'être offert.
S.espacesDuProjet = async (nom, fm) => {
  const path = nodeRequire("path"), fs = nodeRequire("fs"), l = [];
  const estDossier = d => { try { return fs.statSync(d).isDirectory(); } catch (e) { return false; } };
  const od = reglageSuppression("suppression_onedrive") ? S.dossierOneDrive() : "";
  if (od) for (const b of [DOSSIER_PROJETS, DOSSIER_ARCHIVES]) {
    const d = path.join(od, b, nom);
    if (estDossier(d)) { l.push({ valeur: "onedrive", libelle: "OneDrive", aide: b + "/" + nom, chemin: d }); break; }
  }
  if (suppressionAutres() && S.thingsActif()) {
    const r = await lancer1("osascript", ["-e", 'tell application "Things3" to return (exists ' + projetThings(nom) + ")"]);
    if (!r.e && r.sortie === "true") l.push({ valeur: "things", libelle: "Things", aide: nom });
  }
  const racine = suppressionAutres() ? S.dossierDeveloper() : "", adresse = texte(fm.code).replace(/\.git$/, "").replace(/\/+$/, "");
  if (racine) {
    const ft = formeTechnique(nom);
    const candidats = [ft, ft.replace(/-/g, "_"), ft.replace(/-/g, ""), adresse ? adresse.split("/").pop() : ""]
      .filter(x => x && !x.includes("/") && !x.startsWith(".") && x !== "_archives");
    const trouve = [racine, path.join(racine, "_archives")].flatMap(b => candidats.map(c => [b, c])).find(([b, c]) => estDossier(path.join(b, c)));
    if (trouve) l.push({ valeur: "developer", libelle: "Developer", aide: (trouve[0] === racine ? "" : "_archives/") + trouve[1], chemin: path.join(trouve[0], trouve[1]) });
  }
  const m = adresse.match(/^https:\/\/github\.com\/([\w.-]+)\/([\w.-]+)$/), proprietaire = texte(fmReglages().github_proprietaire);
  const gh = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh"].find(x => fs.existsSync(x));
  if (suppressionAutres() && S.modeDeveloppeur() && m && gh && proprietaire && m[1].toLowerCase() === proprietaire.toLowerCase()) {
    const r = await lancer1(gh, ["repo", "view", m[1] + "/" + m[2], "--json", "name"], 20000);
    if (!r.e) l.push({ valeur: "github", libelle: "GitHub", aide: m[1] + "/" + m[2], depot: m[1] + "/" + m[2], gh });
  }
  const z = texte(fm.zotero).match(/collections[/]([A-Z0-9]{8})/);
  if (reglageSuppression("suppression_zotero") && S.zoteroActif() && z) {
    try {
      const col = (await zCollections()).find(c => c.key === z[1]);
      if (col) l.push({ valeur: "zotero", libelle: "Zotero", aide: nfc(col.name), col });
    } catch (e) { /* Zotero ne répond pas : la collection n'est pas offerte */ }
  }
  return l;
};
const supprimerEspace = async (e, nom) => {
  if (e.valeur === "onedrive" || e.valeur === "developer") return versCorbeille(e.chemin);
  if (e.valeur === "things") {
    const r = await lancer1("osascript", ["-e", 'tell application "Things3" to delete ' + projetThings(nom)]);
    if (r.e) throw r.e;
    return;
  }
  if (e.valeur === "github") {
    const r = await lancer1(e.gh, ["repo", "delete", e.depot, "--yes"], 60000);
    if (r.e) throw new Error(/delete_repo|403/.test(r.e.message) ? "Autorisation manquante. Dans le Terminal : gh auth refresh -s delete_repo" : r.e.message);
    return;
  }
  if (e.valeur === "zotero") {
    const r = await zEcrire("DELETE", "/users/0/collections/" + e.col.key, null, { "If-Unmodified-Since-Version": String(e.col.version) });
    if (r.status !== 204 && r.status !== 200) throw new Error("code " + r.status + ".");
  }
};
S.proposerSuppression = async ({ nom, fm }) => {
  if (S.suppressionOuverte) return;
  S.suppressionOuverte = true;
  try {
    const espaces = await S.espacesDuProjet(nom, fm);
    if (!espaces.length) return;
    const v = await dialogue({ titre: "Suppression des espaces du projet", danger: true, bouton: "Supprimer",
      intro: "« " + nom + " » est supprimée. Les espaces cochés le seront aussi.",
      champs: [{ cle: "espaces", type: "cases", libelle: "Espaces", colonne: true, valeur: [],
        options: espaces.map(e => ({ valeur: e.valeur, libelle: e.libelle, aide: e.aide })) }],
      verifier: x => (x.espaces || []).length ? null : { cle: "espaces", message: "Cocher au moins un espace, ou sélectionner Annuler." } });
    if (!v) return;
    const faits = [];
    for (const e of espaces.filter(e => v.espaces.includes(e.valeur))) {
      try { await supprimerEspace(e, nom); faits.push(e.libelle); }
      catch (err) { avis("" + e.libelle + " non supprimé. " + err.message, 15000); }
    }
    if (faits.length) avis("« " + nom + " », espaces supprimés : " + faits.join(", ") + ".", 10000);
  } finally { S.suppressionOuverte = false; }
};
// L'évènement « deleted » du cache donne les propriétés de la note supprimée. Les suppressions sont comptées pendant
// une seconde et demie : une seule note supprimée ouvre la fenêtre, plusieurs n'ouvrent rien. Les fichiers de « Système »
// ne comptent pas : Portulan y retire le fichier de métadonnées de la note au même moment.
let supprLot = [], supprNombre = 0, supprMinuterie = null;
S.refs.push([app.metadataCache, app.metadataCache.on("deleted", (f, avant) => {
  if (!suppressionActive() || !(f instanceof OBS.TFile) || f.extension !== "md") return;
  const chemin = nfc(f.path);
  if (horsNotes(chemin)) return;
  supprNombre += 1;
  const fm = avant && avant.frontmatter;
  if (fm && fm.type === "projet" && (chemin.startsWith(nfc(DOSSIER_PROJETS) + "/") || chemin.startsWith(nfc(DOSSIER_ARCHIVES) + "/")))
    supprLot.push({ nom: nfc(f.basename), fm });
  window.clearTimeout(supprMinuterie);
  supprMinuterie = window.setTimeout(() => {
    const lot = supprLot, nombre = supprNombre;
    supprLot = []; supprNombre = 0;
    if (nombre === 1 && lot.length === 1) S.proposerSuppression(lot[0]).catch(e => console.error("Portulan, suppression des espaces", e));
  }, 1500);
})]);

S.refs.push([app.vault, app.vault.on("delete", async f => {
  const cfg = reglages();
  if (!cfg || !(f instanceof OBS.TFile) || f.extension !== "md" || horsPortee(cfg, f.path)) return;
  const fiche = trouverFiche(cfg, f.basename);
  const fm = fiche ? app.metadataCache.getFileCache(fiche)?.frontmatter : null;
  if (fm && fm.source === f.path) await app.vault.trash(fiche, true);
})]);

// --- Projets partagés avec un collaborateur (2026-11-05) ----------------------
// Quand le fichier de métadonnées d'un autre utilisateur porte votre nom dans « collaborateurs_rcs »,
// une note de projet est créée dans votre coffre : propriétés du projet, corps vide, propriété
// « proprietaire ». Seul le propriétaire modifie les propriétés : dans la copie, elles se remettent
// à jour d'elles-mêmes, et vos modifications sont remplacées. Le corps de la copie vous appartient
// et n'est jamais partagé. La copie ne produit pas de fichier de métadonnées (voir traiter).
const PROPS_COPIE = ["etat", "priorite", "responsable", "collaborateurs_rcs", "bibliothecaire_disciplinaire", "volet", "secteur", "stats_rcs", "echeance", "commentaire", "mois"];
S.conflits = S.conflits || new Set();
const dossierProjets = () => {
  const modeles = app.plugins?.plugins?.["templater-obsidian"]?.settings?.folder_templates || [];
  const e = modeles.find(x => /(^|\/)Projet( suivi)?\.md$/i.test(texte(x.template)));
  return e ? texte(e.folder).replace(/^\/+|\/+$/g, "") : "";
};
const proprietaireDe = (cfg, chemin) => {
  const p = nfc(chemin);
  if (!p.startsWith(nfc(DOSSIER_MEMBRES) + "/") || dansPartage(cfg, p)) return "";
  const morceaux = p.slice(nfc(DOSSIER_MEMBRES).length + 1).split("/");
  return morceaux.length === 2 ? morceaux[0] : "";   // Commun/Membres/<propriétaire>/<projet>.md
};
// Encadré d'une copie de projet (2026-11-05) : l'essentiel seulement, ce que l'utilisateur ne doit pas faire.
// Ordre des propriétés (2026-11-05, principes Primer) : regroupées par sujet, deux par ligne dans
// l'affichage sur deux colonnes. « * » : les propriétés propres à l'utilisateur, avant les dates.
// Propriétés masquées (style de Portulan), à la fin : mois, partage, partage_id. Elles servent au
// tableau de suivi et au partage, pas à l'utilisateur.
// Aussi « proprietaire » (le nom est dans l'encadré de la copie) et « avec » (rencontre en duo : l'autre
// personne est déjà dans gestionnaire ou participants) : pas de double emploi (2026-11-06).
const PROPRIETES_MASQUEES = ["mois", "partage", "partage_id", PROP_PROPRIETAIRE, "avec", "nouveau", PROP_SUIVI];   // nouveau, PROP_SUIVI : 2026-11-27
// Ordre des propriétés (2026-11-06) : deux groupes, un par colonne (style du coffre, colonnes verticales).
// Gauche, le projet : creation (création de la note; « date » avant le 2026-11-06), maj, type, état, échéance.
// Droite, à partir de « volet » : classement, ressources, partage, puis les personnes. Une rencontre en duo
// garde « date » (date de la rencontre) et commence sa colonne de droite à « gestionnaire ».
// Ordre des propriétés, le même partout (2026-11-30) : le type, la date, les propriétés propres à la note,
// puis les personnes et le classement (colonne de droite), creation et maj; les participants toujours en dernier, sur les deux
// colonnes (2026-11-30).
const ORDRE_PROJET = ["type", "date", "tags", "dossier", "objectif", "etat", "attentes", "attentes_recues", "priorite", "echeance",
  "commentaire", "*", "volet", "secteur", "dossiers_en_ligne", "teams", "code", "taches", "lien", "stats_rcs", PROP_SUIVI,
  "responsable", "collaborateurs_rcs", "bibliothecaire_disciplinaire", "demandeur", "creation", "maj", "participants", ...PROPRIETES_MASQUEES];
const ORDRE_DUO = ["type", "date", "*", "gestionnaire", "creation", "maj", "participants", ...PROPRIETES_MASQUEES];
const ordreVoulu = (cles, ordre) => {
  const i = ordre.indexOf("*");
  return [...ordre.slice(0, i).filter(k => cles.includes(k)), ...cles.filter(k => !ordre.includes(k)),
          ...ordre.slice(i + 1).filter(k => cles.includes(k))];
};
const ordonner = (f, ordre) => {
  const voulu = ordreVoulu(Object.keys(f), ordre);
  if (voulu.join("|") === Object.keys(f).join("|")) return f;
  const v = { ...f };
  for (const k of Object.keys(f)) delete f[k];
  for (const k of voulu) f[k] = v[k];
  return f;
};
// Fiches en mode lecture (2026-11-29, essai 7) : un fichier de métadonnées ouvert depuis un tableau s'ouvrait en mode
// d'édition, avec le code de l'encadré (« > [!NOTE] ») visible. Il passe en mode lecture à l'ouverture.
// Pages Journal (2026-12-02) et Idées (2026-12-03) aussi : elles ne contiennent que leur bloc. Journal des modifications
// aussi (2026-12-06) : ses encadrés de version, sans cadre ni code.
const PAGES_EN_LECTURE = [DOSSIER_PORTULAN + "/Tableaux/Journal.md", CHEMIN_PAGE_IDEES, DOSSIER_PORTULAN + "/Journal des modifications.md"];
const enLecture = f => f instanceof OBS.TFile && (app.metadataCache.getFileCache(f)?.frontmatter?.type === TYPE_FICHE || PAGES_EN_LECTURE.some(c => nfc(f.path) === nfc(c)));
// Retour au mode d'édition (2026-12-07) : Obsidian garde le mode de l'onglet. Une note ouverte depuis une de ces pages,
// dans le même onglet (un lien de la page Journal, par exemple), restait en lecture, sans édition possible. L'onglet mis
// en lecture par Portulan est marqué (__portulanLecture); la note suivante qui s'y ouvre reprend le mode par défaut
// d'Obsidian (defaultViewMode : source par défaut, avec l'aperçu en direct si livePreview). Un onglet qu'on a mis soi-même
// en lecture, sans marque, n'est pas touché. Revenir à la page la remet en lecture.
const modeParDefaut = () => app.vault.getConfig?.("defaultViewMode") === "preview" ? null : { mode: "source", source: app.vault.getConfig?.("livePreview") === false };
S.refs.push([app.workspace, app.workspace.on("file-open", f => {
  try {
    if (!(f instanceof OBS.TFile)) return;
    const lecture = enLecture(f);
    for (const feuille of app.workspace.getLeavesOfType("markdown").filter(l => l.view?.file === f)) {
      const mode = feuille.view.getMode?.(), etat = feuille.getViewState();
      if (lecture) {
        feuille.__portulanLecture = true;
        if (mode !== "preview") feuille.setViewState({ ...etat, state: { ...etat.state, mode: "preview" } });
      } else if (feuille.__portulanLecture) {
        feuille.__portulanLecture = false;
        const voulu = modeParDefaut();
        if (voulu && mode === "preview") feuille.setViewState({ ...etat, state: { ...etat.state, ...voulu } });
      }
    }
  } catch (e) { console.warn("Portulan, mode de lecture :", e); }
})]);
// Onglets rouverts au démarrage sur une de ces pages : marqués eux aussi.
app.workspace.onLayoutReady(() => app.workspace.getLeavesOfType("markdown").forEach(l => { if (enLecture(l.view?.file)) l.__portulanLecture = true; }));
// À l'ouverture d'une note de projet suivie ou d'une rencontre en duo : propriétés remises en ordre.
S.ordonnerProprietes = async f => {
  if (!(f instanceof OBS.TFile) || f.extension !== "md" || horsNotes(f.path)) return;
  const cache = app.metadataCache.getFileCache(f), fm = cache?.frontmatter;
  if (!fm) return;
  const ordre = fm.type === "rencontre en duo" ? ORDRE_DUO : (fm.type === "projet" || estSuivie(cache)) ? ORDRE_PROJET : null;
  const migrer = ordre === ORDRE_PROJET && (typeof fm[PROP_SUIVI] !== "boolean" || aEtiquetteSuivi(fm));
  if (!ordre || (!migrer && ordreVoulu(Object.keys(fm), ordre).join("|") === Object.keys(fm).join("|"))) return;
  await app.fileManager.processFrontMatter(f, x => { if (migrer) migrerSuivi(x); ordonner(x, ordre); });
};
S.refs.push([app.workspace, app.workspace.on("file-open", f => { S.ordonnerProprietes(f).catch(e => console.error("Portulan, ordre", e)); })]);
// Ordre aussi en quittant les propriétés (2026-11-06) : un champ ajouté, qu'Obsidian place en bas, rejoint
// sa place (par exemple « lien » sous « code ») dès qu'on clique ailleurs, sans rouvrir la note.
// Rien ne bouge tant qu'on écrit dans les propriétés.
// Fenêtres séparées (2026-12-08) : l'écouteur est posé sur chaque page (surChaquePage) et remplacé à chaque lancement du
// script. La première ligne retire celui d'une version précédente, posé une seule fois sur la page principale.
document.removeEventListener("focusout", S.ordreAuDepart, true);
S.ordreAuDepart = evt => {
  const conteneur = evt.target?.closest?.(".metadata-container");
  if (!conteneur || (evt.relatedTarget && conteneur.contains(evt.relatedTarget))) return;
  const page = conteneur.ownerDocument || document;
  clearTimeout(S.minuterieOrdre);
  S.minuterieOrdre = setTimeout(() => {
    if (page.activeElement?.closest?.(".metadata-container")) return;
    S.ordonnerProprietes(app.workspace.getActiveFile()).catch(e => console.error("Portulan, ordre", e));
  }, 1000);   // le temps qu'Obsidian enregistre la propriété et mette son cache à jour
};
surChaquePage("ordre", page => ecouterPage(page, ["focusout"], S.ordreAuDepart));
// Encadré « info » marqué « portulan » : style propre (titre sans gras sauf le nom, texte collé au titre).
// Encadré des copies (avant 2026.11.5) : retiré; la ligne d'état dit qui gère les propriétés.
const RE_ENCADRE_COPIE = /^> \[!(?:info|portulan|info\|portulan)\] (?:Projet de|Notes de projet gérées par) [^\n]*\n(?:>[^\n]*\n?)*\n?/m;
const memeValeur = (a, b) => JSON.stringify(a ?? "") === JSON.stringify(b ?? "");
const copier = async (cfg, fiche) => {
  if (!(fiche instanceof OBS.TFile) || fiche.extension !== "md") return "ignoree";
  const proprietaire = proprietaireDe(cfg, fiche.path);
  if (!proprietaire) return "ignoree";
  const fm = app.metadataCache.getFileCache(fiche)?.frontmatter;
  if (!fm || fm.type !== TYPE_FICHE) return "ignoree";
  if (!liste(fm.collaborateurs_rcs).map(nomSimple).map(nettoyer).includes(cfg.responsable)) return "ignoree";
  const nom = nomDeFiche(fiche);
  // Une note du même nom existe déjà : la mettre à jour si c'est la copie de ce propriétaire.
  // À la casse près (2026-11-06) : une copie « analyse textuelle » reçoit le projet renommé « Analyse textuelle ».
  let existante = app.vault.getMarkdownFiles().find(f => pareilCasse(f.basename, nom) && !horsNotes(f.path));
  const valeurs = {};
  for (const cle of PROPS_COPIE) valeurs[cle] = cle === "responsable" ? (liste(fm[cle])[0] ?? "") : ["collaborateurs_rcs", "bibliothecaire_disciplinaire", "mois"].includes(cle) ? liste(fm[cle]) : (fm[cle] ?? "");
  if (existante) {
    const efm = app.metadataCache.getFileCache(existante)?.frontmatter || {};
    if (nettoyer(texte(efm[PROP_PROPRIETAIRE])) !== nettoyer(proprietaire)) {
      if (!S.conflits.has(nom)) {
        S.conflits.add(nom);
        avis("" + prenom(proprietaire) + " vous a ajouté au projet « " + nom + " », mais une de vos notes porte déjà ce nom. Renommer votre note pour recevoir le projet.", 10000);
      }
      return "ignoree";
    }
    if (RE_ENCADRE_COPIE.test(await app.vault.cachedRead(existante))) await app.vault.process(existante, c => c.replace(RE_ENCADRE_COPIE, ""));
    if (nfc(existante.basename) !== nfc(nom)) {
      try { await app.vault.rename(existante, (existante.parent?.path && existante.parent.path !== "/" ? existante.parent.path + "/" : "") + nettoyer(nom) + ".md"); }
      catch (e) { console.warn("Portulan, renommage de la copie", e); }
    }
    if (PROPS_COPIE.every(c => memeValeur(efm[c], valeurs[c]))) return "inchangee";
    await app.fileManager.processFrontMatter(existante, f => { for (const c of PROPS_COPIE) f[c] = valeurs[c]; ordonner(f, ORDRE_PROJET); });
    S.marquerNouveau?.(existante);
    return "modifiee";
  }
  // Nouvelle copie : au même chemin que chez le propriétaire si ce dossier existe, sinon dans le
  // dossier des notes de projet choisi à l'installation (le tableau ouvre alors le fichier de métadonnées).
  const source = texte(fm.source);
  const parentSource = source.includes("/") ? source.slice(0, source.lastIndexOf("/")) : "";
  let dossier = parentSource && trouver(parentSource) instanceof OBS.TFolder ? trouver(parentSource).path : dossierProjets();
  if (dossier && !trouver(dossier)) await app.vault.createFolder(dossier);
  if (dossier) dossier = trouver(dossier)?.path || dossier;
  const entete = { type: "projet", [PROP_SUIVI]: true, [PROP_PROPRIETAIRE]: proprietaire };
  for (const c of PROPS_COPIE) entete[c] = valeurs[c];
  ordonner(entete, ORDRE_PROJET.filter(k => k !== "creation"));   // creation ajoutée après, dans l'entête
  const corps = [
    "---", yaml(entete), "creation: " + aujourdhui(), "---",
    BLOC_PARTAGER,
    // Rien d'autre, comme le modèle de projet (2026-11-27, modèles vides; auparavant « ## Notes » et une puce).
    ""
  ].join("\n");
  S.marquerNouveau?.(await app.vault.create((dossier ? dossier + "/" : "") + nettoyer(nom) + ".md", corps));
  // Pas d'avis (2026-11-06) : la nouvelle note porte le point bleu dans l'explorateur.
  return "creee";
};
const planifierCopie = fiche => {
  const cfg = reglages();
  if (!cfg || !(fiche instanceof OBS.TFile) || !proprietaireDe(cfg, fiche.path)) return;
  const cle = "copie:" + fiche.path;
  clearTimeout(S.minuteries[cle]);
  S.minuteries[cle] = setTimeout(async () => {
    delete S.minuteries[cle];
    try { await copier(cfg, fiche); }
    catch (e) { console.error("Portulan, copie", e); }
  }, DELAI_MS);
};
S.toutCopier = async () => {
  const cfg = reglages();
  if (!cfg) return null;
  const bilan = { creee: 0, modifiee: 0, inchangee: 0, ignoree: 0 };
  for (const f of app.vault.getMarkdownFiles()) {
    if (!proprietaireDe(cfg, f.path)) continue;
    try { bilan[await copier(cfg, f)]++; } catch (e) { console.error("Portulan, copie", e); }
  }
  return bilan;
};
app.workspace.onLayoutReady(() => setTimeout(() => S.toutCopier(), 8000));

// === Réunion RCS (2026-11-08) : chacun écrit dans sa note de réunion ====================
// Même principe que les duos, les notes de projet partagées et les notes communes : chacun écrit dans sa note
// « AAAA-MM-JJ réunion RCS », dans ses rencontres. Les sections « Points d'information », « Tour de table » et
// « Compte rendu » sont envoyées, en clair, dans Partage/Réunions/<date>/<Prénom Nom>.json : un auteur par
// fichier. Le texte des autres apparaît sous le vôtre, section par section, avec leur prénom. « Notes » reste privée.
// Compte rendu : seule la personne désignée par la rotation l'écrit; celui d'une autre personne n'est ni envoyé
// ni affiché. Avant 2026.11.5 : une partie à part (fichier .md) par tour de table et par point d'information, et
// une note principale chez la gestionnaire. Les parties .md encore présentes sont lues comme du texte reçu.
const TYPE_REUNION = "réunion interne";   // « réunion RCS » avant le 2026-11-28
const TYPE_COMPTE_RENDU = "compte rendu de réunion";   // essai du 2026-11-08 seulement; encore reconnu
const SECTIONS_REUNION = ["Points d'information", "Tour de table", "Compte rendu"];
// Rotation de la prise de notes : l'ordre de « equipe_interne », sans « hors_rotation » (Réglages communs). La première personne prend les
// notes de la première réunion RCS (dossier de date dans Partage/Réunions), et chaque nouvelle date passe à la
// personne suivante. Un dossier de date créé par erreur décale donc la suite.
const ordrePriseDeNotes = () => {
  const hors = new Set(liste(listesCommunes().hors_rotation).map(n => nfc(nomSimple(n)).trim()));
  return equipeInterne().filter(n => !hors.has(n));
};
const preneurDeNotes = jour => {
  const ordre = ordrePriseDeNotes();
  if (!ordre.length) return "";
  const avant = (trouver(DOSSIER_DEPOT + "/" + DOSSIER_REUNIONS)?.children || [])
    .filter(c => c instanceof OBS.TFolder && /^\d{4}-\d{2}-\d{2}$/.test(c.name) && nfc(c.name) < jour).length;
  return ordre[avant % ordre.length];
};
// Texte d'une partie à part (avant 2026.11.5), sans ses propriétés ni son bandeau.
const corpsPartie = async f => (await app.vault.cachedRead(f)).replace(/^---\n[\s\S]*?\n---\n?/, "")
  .replace(/^> \[!info\|portulan\] (?:Tour de table pour la réunion RCS|Point d'information pour la réunion RCS|Compte rendu de la réunion RCS|Réunion RCS du) [^\n]*\n(?:>[^\n]*\n?)*/m, "").trim();
const noteReunion = jour => app.vault.getMarkdownFiles().find(x => {
  const fm = app.metadataCache.getFileCache(x)?.frontmatter;
  return fm?.type === TYPE_REUNION && dateISO(fm.date) === jour;
});
// Note de réunion : un titre par projet en cours sous « Tour de table »; sous « Compte rendu », une liste libre
// pour la personne qui prend les notes (2026-11-08 : plus de titre par membre), rien pour les autres.
// Nom d'une note de réunion interne (2026-12-05) : la date et le nom de l'équipe, « nom_equipe » des Réglages communs
// (« équipe » sans réglage). Le type n'est pas répété : la page Journal et le tableau de bord le donnent. La date seule
// serait le nom de la note du jour, dans le même dossier. Avant le 2026-12-05 : « AAAA-MM-JJ réunion interne ».
const nomReunion = () => nettoyer(nfc(texte(listesCommunes().nom_equipe))) || "équipe";
const creerNoteReunion = async (cfg, jour) => {
  const ici = dossierDuJour(jour), nom = jour + " " + nomReunion() + ".md";
  if ((trouver(ici)?.children || []).some(c => c instanceof OBS.TFile && pareilCasse(c.name, nom))) return null;   // homonyme : intouché
  const projets = projetsEnCours(cfg.responsable);
  return app.vault.create(await creerDossiers(ici) + "/" + nom, ["---", "type: " + TYPE_REUNION, "date: " + jour,
    // Participants (2026-11-30) : l'équipe interne des Réglages communs, remplie par Portulan; on peut en
    // ajouter ou en retirer. Ordre commun : type et date à gauche, participants à droite (github-primer.css).
    "participants:", ...equipeInterne().map(n => "  - " + JSON.stringify(n)), "---",
    BLOC_PARTAGER,
    // Ni puce vide ni « Autres points » (2026-11-30 : réduire le bruit) : une ligne vide sous chaque titre.
    "## Points d'information", "",
    "## Tour de table", ...(projets.length ? projets.flatMap(n => ["### " + n, ""]) : [""]),
    "## Compte rendu", "",
    "## Notes", "", ""].join("\n"));
};
// Texte envoyé : les sections partagées seulement, sans bandeau, sans bloc portulan, sans le texte reçu.
const texteReunion = (corps, preneur) => {
  const t = corps.replace(/^---\n[\s\S]*?\n---\n?/, "")
    .replace(/\n*^````portulan-recu[ \t]*\n[\s\S]*?^````[ \t]*(?:\n|$)/gm, "\n")
    .replace(/^```portulan[ \t]*\n[\s\S]*?^```[ \t]*\n?/gm, "");
  const morceaux = t.split(/^## (.+)$/m), garder = [];
  for (let i = 1; i < morceaux.length; i += 2) {
    const titre = morceaux[i].trim();
    if (!SECTIONS_REUNION.includes(titre) || (titre === "Compte rendu" && !preneur)) continue;
    garder.push("## " + titre + "\n" + morceaux[i + 1].replace(/^\n+|\n+$/g, ""));
  }
  return garder.join("\n").trim();
};
const envoyerReunion = async (cfg, note) => {
  const jour = dateISO(app.metadataCache.getFileCache(note)?.frontmatter?.date);
  if (!jour) return;
  const t = texteReunion(await app.vault.read(note), preneurDeNotes(jour) === cfg.responsable);
  const dossier = DOSSIER_DEPOT + "/" + DOSSIER_REUNIONS + "/" + jour, chemin = dossier + "/" + cfg.responsable + ".json";
  const a = app.vault.adapter, e = lireEnvois(), emp = empreinteTexte(t);
  if (e[chemin] === emp) return;
  if (estVide(retirerVides(t)) && !(await a.exists(chemin))) return;   // rien d'écrit encore : rien à envoyer
  await creerDossiers(dossier);
  await a.write(chemin, JSON.stringify({ v: 2, date: jour, auteur: cfg.responsable, envoye: new Date().toISOString(), texte: t }, null, 1));
  e[chemin] = emp; ecrireMemoire("portulan.envoisDuo", JSON.stringify(e));
  envoyerGit();
};
// Envoi quelques secondes après chaque modification de votre note de réunion, au plus une fois aux 30 secondes.
S.envoisReunion = S.envoisReunion || new Map();
const planifierEnvoiReunion = f => {
  const cfg = reglages();
  if (!cfg || !(f instanceof OBS.TFile) || app.metadataCache.getFileCache(f)?.frontmatter?.type !== TYPE_REUNION) return;
  const cle = "envoi-reunion:" + f.path;
  clearTimeout(S.minuteries[cle]);
  S.minuteries[cle] = setTimeout(async () => {
    delete S.minuteries[cle];
    S.envoisReunion.set(f.path, Date.now());
    try { await premierPull(); await envoyerReunion(cfg, f); } catch (e) { console.error("Portulan, réunion RCS", e); }
  }, Math.max(5 * 1000, (S.envoisReunion.get(f.path) || 0) + 30 * 1000 - Date.now()));
};
// Réception : le texte des autres, réunion par réunion. La note de réunion est créée à l'arrivée du premier texte.
const lireReunionsUneFois = async () => {
  const cfg = reglages();
  if (!cfg) return;
  const fmDe = c => app.metadataCache.getFileCache(c)?.frontmatter || {};
  for (const d of trouver(DOSSIER_DEPOT + "/" + DOSSIER_REUNIONS)?.children || []) {
    if (!(d instanceof OBS.TFolder) || !/^\d{4}-\d{2}-\d{2}$/.test(d.name)) continue;
    const jour = nfc(d.name), preneur = preneurDeNotes(jour), parts = {};
    const ajouter = (x, envoye, sections) => {
      x = nettoyer(x);
      if (!x || x === cfg.responsable) return;
      const p = parts[x] || (parts[x] = { envoye: "", sections: [] });
      for (const [s, c] of sections) if (SECTIONS_REUNION.includes(s) && (s !== "Compte rendu" || x === preneur) && !p.sections.some(([y]) => y === s)) p.sections.push([s, c]);
      if (texte(envoye) > p.envoye) p.envoye = texte(envoye);
    };
    for (const c of d.children) {
      if (!(c instanceof OBS.TFile)) continue;
      if (c.extension === "json") {
        let p = null;
        try { p = JSON.parse(await app.vault.adapter.read(c.path)); } catch (e) { p = null; }
        if (p) ajouter(texte(p.auteur), p.envoye, sectionsDe(retirerVides(assainir(p.texte || ""))));
      } else if (c.extension === "md") {   // avant 2026.11.5
        const type = fmDe(c).type, corps = (await corpsPartie(c)).replace(/^(#{1,4}) /gm, (m, h) => "#".repeat(h.length + 1) + " ");
        const s = { "partie de réunion": "Tour de table", [TYPE_COMPTE_RENDU]: "Compte rendu" }[type];
        if (s) ajouter(texte(fmDe(c).auteur), "", [ [s, retirerVides(assainir(corps))] ]);
      }
    }
    for (const c of trouver(d.path + "/" + DOSSIER_POINTS)?.children || [])
      if (c instanceof OBS.TFile && fmDe(c).type === TYPE_POINT) ajouter(texte(fmDe(c).auteur), "", [ ["Points d'information", retirerVides(assainir(await corpsPartie(c)))] ]);
    const recus = Object.keys(parts).filter(x => parts[x].sections.some(([, c]) => !estVide(c))).sort((a, b) => prenom(a).localeCompare(prenom(b), "fr"))
      .map(x => [x, parts[x]]);
    if (!recus.length) continue;
    try {
      const note = noteReunion(jour) || await creerNoteReunion(cfg, jour);
      if (!note) continue;
      const avant = await app.vault.read(note), apres = placerRecuesMulti(avant, recus);
      if (apres === avant) continue;
      noterSectionsNouvelles(note.path, avant, apres);
      await app.vault.process(note, c => placerRecuesMulti(c, recus));
      S.marquerNouveau(note);
    } catch (e) { console.error("Portulan, réunion RCS", e); }
  }
};
S.lireReunions = () => {
  if (!S.lectureReunions) S.lectureReunions = lireReunionsUneFois().finally(() => { S.lectureReunions = null; });
  return S.lectureReunions;
};
const planifierLectureReunions = () => {
  clearTimeout(S.minuteries.lectureReunions);
  S.minuteries.lectureReunions = setTimeout(() => S.lireReunions().catch(e => console.error("Portulan, réunion RCS", e)), DELAI_MS);
};
const dansReunions = f => f instanceof OBS.TFile && nfc(f.path).startsWith(nfc(DOSSIER_DEPOT + "/" + DOSSIER_REUNIONS) + "/");
// Appelée à chaque changement de note (métadonnées) : votre note de réunion part; une partie reçue est lue.
const planifierTour = fichier => { planifierEnvoiReunion(fichier); if (dansReunions(fichier)) planifierLectureReunions(); };
S.refs.push([app.vault, app.vault.on("modify", f => { if (dansReunions(f)) planifierLectureReunions(); })]);
S.refs.push([app.vault, app.vault.on("create", f => { if (dansReunions(f)) planifierLectureReunions(); })]);
if (S.minuterieReunions) clearInterval(S.minuterieReunions);
app.workspace.onLayoutReady(() => setTimeout(() => S.lireReunions().catch(e => console.error("Portulan, réunion RCS", e)), 15000));
S.minuterieReunions = setInterval(() => S.lireReunions().catch(e => console.error("Portulan, réunion RCS", e)), 60 * 1000);
// Propriétés masquées (2026-11-07) : note de réunion, et parties d'avant 2026.11.5. Portulan pose la classe
// « portulan-reunion » sur l'affichage de la note, en lecture comme en édition, sans propriété à ajouter.
const TYPES_VUE_REUNION = [TYPE_REUNION, "partie de réunion", TYPE_POINT, TYPE_COMPTE_RENDU];
const marquerVuesReunion = () => app.workspace.iterateAllLeaves(l => {
  const v = l.view;
  if (!(v instanceof OBS.MarkdownView)) return;
  const t = v.file ? texte(app.metadataCache.getFileCache(v.file)?.frontmatter?.type) : "";
  v.containerEl.toggleClass("portulan-reunion", TYPES_VUE_REUNION.includes(t));
  // Duo et réunion interne (2026-11-30) : Portulan remplit les propriétés; leurs valeurs se modifient (ajouter
  // ou retirer un participant), mais on ne peut pas ajouter de propriété (bouton masqué, commande d'Obsidian bloquée).
  v.containerEl.toggleClass("portulan-duo", t === TYPE_DUO);
  v.containerEl.toggleClass("portulan-sans-ajout", t === TYPE_DUO || TYPES_VUE_REUNION.includes(t));
});
S.refs.push([app.workspace, app.workspace.on("layout-change", marquerVuesReunion)]);
S.refs.push([app.workspace, app.workspace.on("file-open", () => setTimeout(marquerVuesReunion, 0))]);
S.refs.push([app.metadataCache, app.metadataCache.on("changed", () => marquerVuesReunion())]);
S.refs.push([app.workspace, app.workspace.on("active-leaf-change", () => setTimeout(marquerVuesReunion, 0))]);
app.workspace.onLayoutReady(() => setTimeout(marquerVuesReunion, 0));   // après le chargement du script (TYPE_DUO)

// --- Tableau commun (2026-11-01) ----------------------------------------
// Le répertoire GitHub contient le tableau de référence, « .tableau/Projets communs.base » (« Projets RCS.base », puis « Projets de l'équipe.base », avant le 2026-11-28).
// Le dossier commence par un point : Obsidian ne l'affiche pas, et un
// tableau modifié par mégarde dans un coffre n'est jamais envoyé au répertoire GitHub.
// Quand la version du répertoire GitHub change, le script la copie à la racine du
// coffre. Une modification locale du tableau (tri, largeur de colonne)
// reste en place jusqu'au changement suivant de la version du répertoire GitHub.
const TABLEAUX = [
  [DOSSIER_DEPOT + "/.tableau/Projets communs.base", DOSSIER_PORTULAN + "/Tableaux/Projets communs.base", "suiviRCS.tableau"]   // « Projets de l'équipe » avant le 2026-11-28
];
// Tableaux « Réunions RCS » et « Duos » retirés (2026-11-08) : ils faisaient double emploi avec le dossier des
// rencontres. Leurs copies dans le coffre vont à la corbeille, une fois.
app.workspace.onLayoutReady(() => setTimeout(async () => {
  for (const p of ["Réunions RCS.base", "Réunions d'équipe.base", dossierRencontres() + "/Duos.base", dossierRencontres() + "/Rencontres en duo.base"]) {
    const x = trouver(p);
    if (x instanceof OBS.TFile) await app.fileManager.trashFile(x).catch(e => console.warn("Portulan, tableau retiré", e));
  }
}, 6000));
const lireMemoire = cle => {
  try { return app.loadLocalStorage ? app.loadLocalStorage(cle) : window.localStorage.getItem(app.vault.getName() + "." + cle); }
  catch (e) { return null; }
};
const ecrireMemoire = (cle, valeur) => {
  try { app.saveLocalStorage ? app.saveLocalStorage(cle, valeur) : window.localStorage.setItem(app.vault.getName() + "." + cle, valeur); }
  catch (e) { /* mémoire indisponible : la copie sera refaite au prochain passage */ }
};
const copierTableau = async () => {
  let copie = false;
  for (const [source, cibleDef, cleMemoire, ancienDef] of TABLEAUX) {
    try {
      const cibleChemin = typeof cibleDef === "function" ? cibleDef() : cibleDef;
      const ancien = ancienDef ? app.vault.getAbstractFileByPath(ancienDef()) : null;
      if (ancien instanceof OBS.TFile && !app.vault.getAbstractFileByPath(cibleChemin)) await app.fileManager.renameFile(ancien, cibleChemin);
      // Tableau des duos (2026-11-05) : copié seulement si son dossier existe, pour ne pas créer
      // « Duos » dans un coffre existant qui ne s'en sert pas. L'ancien nom est renommé, pour éviter un doublon.
      if (typeof cibleDef === "function" && cibleChemin.includes("/") && !app.vault.getAbstractFileByPath(cibleChemin.slice(0, cibleChemin.lastIndexOf("/")))) continue;
      const adapter = app.vault.adapter;
      if (!(await adapter.exists(source))) continue;
      const contenu = await adapter.read(source);
      const cible = app.vault.getAbstractFileByPath(cibleChemin);
      if (cible instanceof OBS.TFile && lireMemoire(cleMemoire) === contenu) continue;
      if (cible instanceof OBS.TFile) await app.vault.modify(cible, contenu);
      else {
        const dossier = cibleChemin.includes("/") ? cibleChemin.slice(0, cibleChemin.lastIndexOf("/")) : "";
        if (dossier && !app.vault.getAbstractFileByPath(dossier)) await app.vault.createFolder(dossier);
        await app.vault.create(cibleChemin, contenu);
      }
      ecrireMemoire(cleMemoire, contenu);
      copie = true;
    } catch (e) {
      console.warn("Portulan, tableau :", e);
    }
  }
  return copie;
};
if (S.minuterieTableau) clearInterval(S.minuterieTableau);
app.workspace.onLayoutReady(() => setTimeout(copierTableau, 5000));
S.minuterieTableau = setInterval(copierTableau, 60 * 1000);
S.copierTableau = copierTableau;

// Accueil (LISEZ-MOI avant le 2026-11-28) : ouvert une seule fois, au premier lancement du coffre après l'installation
// ou la migration (2026-11-02). La note est fournie par la configuration; sans elle, rien ne se passe.
const LISEZ_MOI = CHEMIN_ACCUEIL;
const CLE_LISEZ_MOI = "portulan.accueilVu";
app.workspace.onLayoutReady(() => setTimeout(() => {
  try {
    if (lireMemoire(CLE_LISEZ_MOI)) return;
    const f = app.vault.getAbstractFileByPath(LISEZ_MOI);
    if (!(f instanceof OBS.TFile)) return;
    ecrireMemoire(CLE_LISEZ_MOI, "1");
    app.workspace.getLeaf(true).openFile(f);
  } catch (e) { console.warn("Portulan, Accueil :", e); }
}, 3000));

// --- Synchronisation complète (icône et commande Synchroniser; bouton de la note Réglages avant le 2026-11-29)
S.toutSynchroniser = async () => {
  const cfg = reglages();
  if (!cfg) return null;
  await premierPull();   // dossier commun récupéré d'abord (2026-12-08)
  const bilan = { creee: 0, modifiee: 0, retiree: 0, inchangee: 0, ignoree: 0, orphelines: [] };
  for (const f of app.vault.getMarkdownFiles()) {
    if (horsPortee(cfg, f.path)) continue;
    bilan[await traiter(cfg, f)]++;
  }
  const copies = await S.toutCopier();
  if (copies) bilan.copies = copies.creee + copies.modifiee;
  for (const f of app.vault.getMarkdownFiles().filter(f => dansPartage(cfg, f.path))) {
    const fm = app.metadataCache.getFileCache(f)?.frontmatter;
    if (fm?.type === TYPE_FICHE && fm.source && !trouver(fm.source)) bilan.orphelines.push(nomDeFiche(f));
  }
  return bilan;
};
// --- Comparaison de versions (AAAA.M.CORRECTIF) ------------------------
const versionNombres = v => String(v).split(".").map(Number);
const plusRecente = (a, b) => {
  const x = versionNombres(a), y = versionNombres(b);
  for (let i = 0; i < Math.max(x.length, y.length); i++) if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) > (y[i] || 0);
  return false;
};

// --- Journal des modifications (2026-11-04) -----------------------------
// Ouvert une fois après chaque mise à jour, au premier démarrage où Version.md indique une
// version plus récente que la dernière vue sur cet appareil. À l'installation, la version est
// seulement retenue : seul l'Accueil s'ouvre. Après un retour à une version antérieure, rien ne s'ouvre.
const JOURNAL = "Portulan/Journal des modifications.md";
const CLE_JOURNAL = "portulan.journalVu";
app.workspace.onLayoutReady(() => setTimeout(() => {
  try {
    const v = trouver("Portulan/Machines/Version.md");
    const actuelle = String((v && app.metadataCache.getFileCache(v)?.frontmatter?.version) || "");
    if (!actuelle) return;
    const vue = lireMemoire(CLE_JOURNAL);
    ecrireMemoire(CLE_JOURNAL, actuelle);
    if (!vue || !plusRecente(actuelle, vue)) return;
    const f = trouver(JOURNAL);
    if (!(f instanceof OBS.TFile)) return;
    // Onglet déjà ouvert (2026-12-06) : il revient devant, au lieu d'un deuxième onglet (le journal ouvert avant le
    // redémarrage d'une mise à jour). Un onglet restauré mais pas encore chargé est reconnu par son état.
    const ouvert = app.workspace.getLeavesOfType("markdown").find(l => l.view?.file === f || l.getViewState()?.state?.file === f.path);
    if (ouvert) app.workspace.revealLeaf(ouvert);
    else app.workspace.getLeaf(true).openFile(f);
  } catch (e) { console.warn("Portulan, journal des modifications :", e); }
}, 4000));

// --- Mise à jour depuis Obsidian (2026-12-06, version 2026.12.4) ---------------------------------------------------
// À chaque démarrage (2026-12-07; au plus une fois par jour avant) et par le menu de la version, Portulan demande à GitHub la dernière version
// publiée de bibudem/portulan (API « Get the latest release »). Une version plus récente que Version.md est signalée par
// un point sur le numéro de version et par une notification, une fois par version. « Installer la version ‹v› » télécharge
// le manifeste de la version et sa signature, vérifie la signature avec une des clés publiques de CLES_SIGNATURE (clés
// du responsable du projet, dans la Secure Enclave de ses Mac : outils/signature/signer.swift; décision du 2026-11-30),
// puis télécharge le paquet de configuration (standard ou minimale, selon le coffre) et vérifie son empreinte SHA-256
// contre le manifeste et contre celle de GitHub (champ « digest »). Un compte GitHub volé ne suffit donc pas à publier
// une version que Portulan installe. Ensuite : copie de sécurité, puis les règles des
// installateurs : dossier Portulan remplacé, sauf Réglages.md (texte seulement), Projets.base et Échéances.md; style
// remplacé; raccourcis et types de propriétés absents ajoutés; Version.md en dernier. Les modules complémentaires, Git
// et l'identité GitHub restent l'affaire de l'installateur. Ordinateur seulement (copie de sécurité par Node).
const DEPOT_PORTULAN = "bibudem/portulan";
// Clés publiques de signature (DER SubjectPublicKeyInfo, base64), affichées par « swift signature/signer.swift
// cle-publique » sur chaque Mac. Une clé perdue se retire, et une nouvelle s'ajoute, dans une version installée par
// l'installateur. Liste vide : aucune version ne s'installe depuis Obsidian.
const CLES_SIGNATURE = [
  { nom: "principale (Mac mini)", cle: "MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEYUW7ZacXIhlc6px5S2biXlCNP79Wj3Cyeo4kqzgnfEwHtPBdKm2ZPw+9vSn3xQBHgwZWfo8gTMRmc2h1YSEEQg==" },   // 2026-12-06
  { nom: "secours (MacBook)", cle: "MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEzqdsxdPbnr0obADnD7esustsNzjjn9HQ1DlEElwYOe90LVo/Ic29wJFAeAWY772a3gqcSXXW4OOGBghpn9DmGA==" },   // 2026-12-06
];
const signatureValide = (donnees, signature) => CLES_SIGNATURE.find(c => {
  try {
    return require("crypto").verify("sha256", donnees, { key: Buffer.from(c.cle, "base64"), format: "der", type: "spki", dsaEncoding: "ieee-p1363" },
      Buffer.from(texte(signature), "base64"));
  } catch (e) { return false; }
}) || null;
const CLE_MAJ_VERIFIEE = "portulan.majVerifiee", CLE_MAJ_DISPONIBLE = "portulan.majSignee", CLE_MAJ_ANNONCEE = "portulan.majAnnoncee";
const majPortulan = { derniere: null, signaler: () => {} };   // signaler : posé par la barre d'état
const versionInstallee = () => {
  const v = trouver(DOSSIER_MACHINES + "/Version.md");
  return String((v && app.metadataCache.getFileCache(v)?.frontmatter?.version) || "");
};
const configurationStandard = () => !!trouver(DOSSIER_MACHINES + "/Modèles automatiques/Projet.md");
const chercherMiseAJour = async () => {
  const r = await OBS.requestUrl({ url: "https://api.github.com/repos/" + DEPOT_PORTULAN + "/releases/latest",
    headers: { Accept: "application/vnd.github+json" } });
  const j = r.json || {};
  const nom = configurationStandard() ? "portulan_configuration-standard.zip" : "portulan_configuration-minimale.zip";
  const actif = n => (j.assets || []).find(x => x.name === n);
  const a = actif(nom), mf = actif("manifeste.json"), sg = actif("manifeste.json.sig");
  const m = { version: texte(j.tag_name).replace(/^v/, ""), notes: texte(j.body), page: texte(j.html_url),
    paquet: a ? { nom, adresse: texte(a.browser_download_url), empreinte: texte(a.digest) } : null,
    manifeste: mf && sg ? { adresse: texte(mf.browser_download_url), signature: texte(sg.browser_download_url) } : null };
  // Signature vérifiée dès la recherche (2026-12-06) : une version sans manifeste signé valide, pour ce paquet, n'est ni
  // annoncée ni offerte. L'installation vérifie de nouveau tout, au téléchargement.
  m.signee = false;
  if (m.paquet && m.manifeste && CLES_SIGNATURE.length) {
    try {
      const binaire = async adresse => Buffer.from((await OBS.requestUrl({ url: adresse })).arrayBuffer);
      const manifeste = await binaire(m.manifeste.adresse), signature = (await binaire(m.manifeste.signature)).toString("utf8");
      const mf = signatureValide(manifeste, signature) ? JSON.parse(manifeste.toString("utf8")) : null;
      m.signee = !!mf && mf.depot === DEPOT_PORTULAN && texte(mf.version) === m.version && !!texte(mf.paquets?.[m.paquet.nom]);
    } catch (e) { m.signee = false; }
  }
  ecrireMemoire(CLE_MAJ_VERIFIEE, String(Date.now()));
  ecrireMemoire(CLE_MAJ_DISPONIBLE, m.signee ? m.version : "");
  majPortulan.derniere = m;
  return m;
};
// Version disponible : signée seulement (2026-12-06).
const majDisponible = () => {
  const d = majPortulan.derniere, v = (d ? (d.signee ? d.version : "") : lireMemoire(CLE_MAJ_DISPONIBLE)) || "", a = versionInstallee();
  return v && a && plusRecente(v, a) ? v : "";
};
// Lecture d'une archive zip (méthodes 0 et 8), par le module zlib de Node : Obsidian n'a pas de lecteur de zip.
// Un chemin absolu ou qui remonte (« .. ») est refusé.
const lireZip = donnees => {
  const zlib = require("zlib"), b = Buffer.from(donnees);
  let e = b.length - 22;
  while (e >= 0 && b.readUInt32LE(e) !== 0x06054b50) e--;
  if (e < 0) throw new Error("archive illisible");
  const n = b.readUInt16LE(e + 10), fichiers = new Map();
  let p = b.readUInt32LE(e + 16);
  for (let k = 0; k < n; k++) {
    if (b.readUInt32LE(p) !== 0x02014b50) throw new Error("archive illisible");
    const methode = b.readUInt16LE(p + 10), taille = b.readUInt32LE(p + 20), ln = b.readUInt16LE(p + 28);
    const lx = b.readUInt16LE(p + 30), lc = b.readUInt16LE(p + 32), local = b.readUInt32LE(p + 42);
    const nom = nfc(b.toString("utf8", p + 46, p + 46 + ln));
    p += 46 + ln + lx + lc;
    if (nom.endsWith("/")) continue;
    if (nom.startsWith("/") || nom.split("/").includes("..")) throw new Error("chemin refusé dans l'archive : " + nom);
    const debut = local + 30 + b.readUInt16LE(local + 26) + b.readUInt16LE(local + 28), brut = b.subarray(debut, debut + taille);
    if (methode === 0) fichiers.set(nom, brut);
    else if (methode === 8) fichiers.set(nom, zlib.inflateRawSync(brut));
    else throw new Error("compression inconnue : " + nom);
  }
  return fichiers;
};
// Fichiers de l'utilisateur, jamais remplacés (mêmes noms que l'installateur Windows). Commun : copie du répertoire GitHub.
const MAJ_CONSERVES = new Set(["Portulan/Réglages.md", "Portulan/Machines/Version.md", "Portulan/Tableaux/Projets.base", "Portulan/Tableaux/Échéances.md"]);
// Fichiers du style remplacés aussi (2026-12-08) : l'extrait github-primer.css et le texte des licences de ses sources,
// à côté (LICENCES-TIERS.txt); avant, seul l'extrait : le texte des licences restait celui de l'installation.
const MAJ_STYLE = new Set([".obsidian/snippets/github-primer.css", ".obsidian/snippets/LICENCES-TIERS.txt"]);
const installerMiseAJour = async m => {
  const ad = app.vault.adapter, fs = require("fs"), path = require("path"), os = require("os"), crypto = require("crypto");
  if (!m?.paquet?.adresse || !m?.manifeste) throw new Error("la version " + m?.version + " s'installe avec l'installateur");
  if (!CLES_SIGNATURE.length) throw new Error("aucune clé de signature dans cette version de Portulan");
  // 1. Manifeste signé : la version et l'empreinte de chaque paquet.
  const binaire = async adresse => Buffer.from((await OBS.requestUrl({ url: adresse })).arrayBuffer);
  const manifeste = await binaire(m.manifeste.adresse), signature = (await binaire(m.manifeste.signature)).toString("utf8");
  const cle = signatureValide(manifeste, signature);
  if (!cle) throw new Error("signature de la version invalide : rien n'a été installé");
  let mf;
  try { mf = JSON.parse(manifeste.toString("utf8")); } catch (e) { throw new Error("manifeste illisible"); }
  if (mf.depot !== DEPOT_PORTULAN || texte(mf.version) !== m.version) throw new Error("le manifeste ne correspond pas à la version " + m.version);
  // 2. Paquet : son empreinte doit être celle du manifeste signé, et celle que GitHub publie.
  const donnees = await binaire(m.paquet.adresse);
  const empreinte = crypto.createHash("sha256").update(donnees).digest("hex");
  if (empreinte !== texte(mf.paquets?.[m.paquet.nom]).toLowerCase()) throw new Error("empreinte du paquet différente du manifeste signé");
  const github = m.paquet.empreinte.replace(/^sha256:/, "").toLowerCase();
  if (github && empreinte !== github) throw new Error("empreinte du paquet différente de celle de GitHub");
  const z = lireZip(donnees);
  const versionPaquet = ((z.get("Portulan/Machines/Version.md") || "").toString("utf8").match(/^version: *(.+)$/m) || [])[1];
  if (texte(versionPaquet) !== m.version) throw new Error("le paquet porte la version " + (versionPaquet || "inconnue"));
  // 3. Fichiers à écrire : nouveaux ou différents.
  const lireCoffre = async rel => (await ad.exists(rel)) ? Buffer.from(await ad.readBinary(rel)) : null;
  const ecrits = [];
  for (const [rel, contenu] of z) {
    const portulan = rel.startsWith("Portulan/") && !rel.startsWith("Portulan/Commun/");
    if (!(portulan || MAJ_STYLE.has(rel)) || MAJ_CONSERVES.has(rel)) continue;
    const actuel = await lireCoffre(rel);
    if (!actuel || !actuel.equals(contenu)) ecrits.push([rel, contenu, actuel]);
  }
  // 4. Copie de sécurité, avant toute écriture : les fichiers remplacés, les réglages et la version.
  const horodatage = window.moment().format("YYYY-MM-DD_HH[h]mmss");
  const copie = path.join(os.homedir(), "Documents", "Sauvegardes Obsidian", "Portulan_avant-mise-a-jour_" + app.vault.getName() + "_" + horodatage);
  const aCopier = [...ecrits.filter(x => x[2]).map(x => x[0]), "Portulan/Réglages.md", "Portulan/Machines/Version.md", ".obsidian/hotkeys.json", ".obsidian/types.json"];
  for (const rel of aCopier) {
    const actuel = await lireCoffre(rel);
    if (!actuel) continue;
    fs.mkdirSync(path.dirname(path.join(copie, rel)), { recursive: true });
    fs.writeFileSync(path.join(copie, rel), actuel);
  }
  // 5. Écriture par Obsidian (l'index et Obsidian Sync suivent).
  const ecrire = async (rel, contenu) => {
    const dossier = rel.split("/").slice(0, -1).join("/");
    if (dossier && !(await ad.exists(dossier))) await ad.mkdir(dossier);
    await ad.writeBinary(rel, contenu.buffer.slice(contenu.byteOffset, contenu.byteOffset + contenu.byteLength));
  };
  for (const [rel, contenu] of ecrits) await ecrire(rel, contenu);
  // Réglages.md : propriétés du coffre, texte de la version.
  const entete = /^---\n[\s\S]*?\n---\n/;
  const rs = (z.get("Portulan/Réglages.md") || "").toString("utf8"), rc = await lireCoffre("Portulan/Réglages.md");
  if (rs && rc) {
    const c = rc.toString("utf8"), ms = rs.match(entete), mc = c.match(entete);
    if (ms && mc && c.slice(mc[0].length) !== rs.slice(ms[0].length)) await ad.write("Portulan/Réglages.md", mc[0] + rs.slice(ms[0].length));
  }
  // Raccourcis de Portulan absents du coffre (même règle que l'installateur Mac) : jamais un raccourci du coffre
  // modifié, ni une touche déjà prise; seulement pour un module présent.
  const json = (b, defaut) => { try { return b ? JSON.parse(b.toString("utf8")) : defaut; } catch (e) { return defaut; } };
  const hp = json(z.get(".obsidian/hotkeys.json"), null);
  if (hp) {
    const hc = json(await lireCoffre(".obsidian/hotkeys.json"), {});
    const cles = l => (l || []).map(h => [...(h.modifiers || [])].sort().join("+") + "|" + String(h.key || "").toUpperCase());
    const prises = new Set(Object.values(hc).flatMap(cles));
    let ajoute = false;
    for (const [commande, touches] of Object.entries(hp)) {
      if (commande in hc) continue;
      const module = commande.includes(":") ? commande.split(":")[0] : "";
      if (module && !(await ad.exists(".obsidian/plugins/" + module))) continue;
      if (cles(touches).some(k => prises.has(k))) continue;
      hc[commande] = touches; ajoute = true;
    }
    if (ajoute) await ad.write(".obsidian/hotkeys.json", JSON.stringify(hc, null, 2));
  }
  // Types de propriétés absents du coffre (dossiers_en_ligne, attentes…) : ajoutés; un type existant n'est pas changé.
  const tp = json(z.get(".obsidian/types.json"), null);
  if (tp?.types) {
    const tc = json(await lireCoffre(".obsidian/types.json"), { types: {} });
    tc.types = tc.types || {};
    const manquants = Object.keys(tp.types).filter(k => !(k in tc.types));
    if (manquants.length) { for (const k of manquants) tc.types[k] = tp.types[k]; await ad.write(".obsidian/types.json", JSON.stringify(tc, null, 2)); }
  }
  // Version.md en dernier : une mise à jour interrompue garde l'ancien numéro, et peut être reprise.
  await ecrire("Portulan/Machines/Version.md", z.get("Portulan/Machines/Version.md"));
  return { fichiers: ecrits.length, copie, cle: cle.nom };
};
// Fenêtre « Mettre à jour Portulan », puis redémarrage d'Obsidian (le script de suivi est relu au lancement).
const proposerMiseAJour = async m => {
  const actuelle = versionInstallee();
  // Jamais une version non signée (2026-12-06) : elle n'est pas offerte; ce garde-fou ne sert qu'en cas d'appel imprévu.
  if (!m.signee) { avis("Portulan " + m.version + " n'est pas signée\u00a0: elle ne s'installe pas."); return; }
  const v = await dialogue({ titre: "Mettre à jour Portulan", icone: IC.installer, bouton: "Installer",
    intro: "La version " + m.version + " remplace la version " + actuelle + ". Vos notes et vos réglages sont conservés; une copie de sécurité est faite d'abord, dans Documents/Sauvegardes Obsidian.",
    champs: [
      { cle: "notes", type: "rendu", rendu: bloc => {
        const n = bloc.createDiv({ cls: "portulan-maj-notes markdown-rendered" });
        // Notes de la version (2026-12-06) : seulement la liste sous « ## Changements », sans la bannière ni l'installation.
        const lignes = texte(m.notes).replace(/\r\n/g, "\n").replace(/<picture>[\s\S]*?<\/picture>/g, "").split("\n");
        const debut = lignes.findIndex(l => /^##\s+changements\s*$/i.test(l.trim()));
        const fin = debut < 0 ? -1 : lignes.findIndex((l, i) => i > debut && /^##\s/.test(l));
        const changements = (debut < 0 ? lignes : lignes.slice(debut + 1, fin < 0 ? undefined : fin)).join("\n").trim();
        OBS.MarkdownRenderer.render(app, changements || "Aucune note de version.", n, "", MODULE).catch(() => n.setText(changements));
      } },
      { cle: "autres", type: "rendu", rendu: (bloc, val) => {
        const l = bloc.createEl("label", { cls: "portulan-case" });
        const i = l.createEl("input", { type: "checkbox" });
        val.autres = false;
        i.onchange = () => { val.autres = i.checked; };
        l.createSpan({ text: "Obsidian est fermé sur mes autres appareils, ou je n'en ai pas" });
      } }],
    verifier: x => x.autres ? null : { cle: "autres", message: "Fermer Obsidian sur les autres appareils, puis cocher la case." } });
  if (!v) return;
  const attente = avis("installation de Portulan " + m.version + "…", 0);
  try {
    const res = await installerMiseAJour(m);
    attente.hide();
    const ok = await dialogue({ titre: "Portulan " + m.version + " installé", bouton: "Redémarrer",
      intro: "Signature vérifiée : clé " + res.cle + ". " + res.fichiers + " fichiers mis à jour. Copie de sécurité : " + res.copie + ". Redémarrez Obsidian pour charger la nouvelle version.", champs: [] });
    if (ok) app.commands.executeCommandById("app:reload");
  } catch (e) {
    attente.hide();
    console.error("Portulan, mise à jour", e);
    avis("mise à jour impossible : " + e.message + ". Rien n'a été changé si l'erreur précède l'écriture; sinon, utilisez l'installateur.");
  }
};
// Menu de la version : « Installer la version ‹v› » ou « Rechercher une mise à jour ».
// Encadré « mise à jour », en haut du journal des modifications (2026-12-06, choix B; il remplace « Rechercher une mise
// à jour » du menu) : l'état, vérifié à l'ouverture de la note, et Installer quand une version signée est disponible.
// Bannière de Primer : succès (à jour), info (recherche, version signée disponible), attention (serveur muet). Une
// version non signée ne compte pas : le coffre est à jour. Une recherche de moins de dix minutes sert de nouveau : la note se redessine souvent.
const blocMiseAJour = el => {
  const b = el.createDiv({ cls: "portulan-banniere portulan-maj" });
  const icone = b.createSpan({ cls: "portulan-banniere-icone" }), corps = b.createDiv({ cls: "portulan-banniere-corps" });
  const actions = b.createDiv({ cls: "portulan-maj-actions" });
  const montrer = (genre, ic, message, bouton) => {
    b.className = "portulan-banniere portulan-maj" + (genre ? " portulan-banniere-" + genre : "");
    icone.empty(); OBS.setIcon(icone, ic); corps.setText(message); actions.empty();
    if (bouton) { const x = actions.createEl("button", { cls: "mod-cta", text: bouton[0] }); x.onclick = bouton[1]; }
  };
  const actuelle = versionInstallee();
  if (!OBS.Platform.isDesktopApp) { montrer("info", "portulan", "Portulan " + actuelle + ". Les mises à jour s'installent sur ordinateur."); return; }
  montrer("info", IC.chercher, "Portulan " + actuelle + "\u00a0: recherche d'une mise à jour…");
  const recente = majPortulan.derniere && Date.now() - Number(lireMemoire(CLE_MAJ_VERIFIEE) || 0) < 6e5;
  (recente ? Promise.resolve(majPortulan.derniere) : chercherMiseAJour()).then(m => {
    majPortulan.signaler();
    if (!majDisponible()) return montrer("succes", IC.ok, "Portulan " + actuelle + " est à jour.");
    montrer("info", IC.installer, "Portulan " + m.version + " est disponible (version installée\u00a0: " + actuelle + ").",
      ["Installer", () => proposerMiseAJour(m).catch(e => console.error("Portulan, mise à jour", e))]);
  }).catch(e => {
    console.warn("Portulan, recherche d'une mise à jour", e);
    montrer("", IC.attention, "Portulan " + actuelle + ". Le serveur ne répond pas\u00a0: réessayez plus tard.");
  });
};
// Au démarrage : à chaque démarrage (2026-12-07, choix A); la notification, une fois par version. Avant, au plus une fois par
// jour : une version publiée le matin n'était pas annoncée à qui avait cherché la veille ou le matin même. Une recherche fait
// une demande à l'API de GitHub (60 par heure sans connexion), puis télécharge le manifeste et sa signature.
if (OBS.Platform.isDesktopApp) app.workspace.onLayoutReady(() => setTimeout(async () => {
  try {
    await chercherMiseAJour();
    majPortulan.signaler();
    const v = majDisponible();
    if (v && lireMemoire(CLE_MAJ_ANNONCEE) !== v) {
      ecrireMemoire(CLE_MAJ_ANNONCEE, v);
      // Lien « Installer » dans la notification (2026-12-06, choix A) : il ouvre la fenêtre d'installation.
      avis("Portulan " + v + " est disponible.", 0, null, { libelle: "Installer", faire: () =>
        (majPortulan.derniere?.version === v ? Promise.resolve(majPortulan.derniere) : chercherMiseAJour())
          .then(proposerMiseAJour).catch(e => { console.error("Portulan, mise à jour", e); avis("le serveur ne répond pas\u00a0: réessayez plus tard."); }) });
    }
  } catch (e) { console.warn("Portulan, recherche d'une mise à jour au démarrage", e); }
}, 30000));

// === Interface : fenêtres, commandes, boutons et icônes (2026-11-05) ====================
// Les commandes de Portulan s'inscrivent sous leur vrai nom (« Templater: Rencontre en duo »),
// sans note ouverte. Les boutons s'écrivent dans une note par un bloc ```portulan```, et le
// ruban reçoit des icônes. Tout passe par le module Templater, déjà présent dans chaque coffre.
// Fenêtres de Portulan (2026-11-08) : gabarit des dialogues de Primer. Un titre et une croix; des champs au
// libellé placé au-dessus, avec une aide courte dessous; un pied avec « Annuler » et un bouton principal au verbe
// précis. Entrée valide, Échap annule. Champs : texte, date, liste (avec « Autre nom… »), cases, choix (une option
// peut porter un calendrier), case, filtre (cases sous un champ de filtre, 2026-11-11). Un champ avec « si » paraît
// seulement quand si(valeurs) est vrai. Un tableau de deux champs les place côte à côte. Retourne les valeurs, ou
// null si la fenêtre est annulée.
// Icône du titre (2026-11-27) : la même que l'entrée du menu + qui ouvre la fenêtre.
const dialogue = ({ titre, intro = "", champs, bouton, verifier, danger = false, icone = "", focus = "" }) => new Promise(resolve => {
  class Dialogue extends OBS.Modal {
    onOpen() {
      this.modalEl.addClass("portulan-dialogue");
      this.titleEl.empty();
      // Pictogramme de Portulan dans le titre (2026-11-29, variante A) : il remplace l'icône du type de note.
      // Une fenêtre qui crée ou ajoute (« Créer… », « Ajouter… », « Importer… ») prend le pictogramme avec un petit +,
      // celui de l'icône Créer du ruban. « icone » reste le paramètre des appels, pour le menu Créer.
      OBS.setIcon(this.titleEl.createSpan({ cls: "portulan-titre-icone" }), /^(Créer|Ajouter|Importer)\b/.test(titre) ? "portulan-creer" : "portulan");
      this.titleEl.createSpan({ text: titre });
      const v = {}, blocs = {}, saisies = [], conditions = [], calculs = [], dynamiques = [];
      if (intro) this.contentEl.createEl("p", { text: intro, cls: "portulan-intro" });
      const corps = this.contentEl.createDiv({ cls: "portulan-corps" });
      const valider = () => {
        for (const b of Object.values(blocs)) b.removeClass("portulan-erreur");
        const err = verifier ? verifier(v) : null;
        if (err) {
          const b = blocs[err.cle];
          b?.closest(".portulan-section-repliable")?.__ouvrir?.();
          if (b) { b.addClass("portulan-erreur"); b.querySelector(".portulan-message").setText(err.message); b.querySelector("input,textarea,select")?.focus(); }
          return;
        }
        this.fait = true;
        resolve(v);
        this.close();
      };
      const dessiner = (parent, ch) => {
        if (Array.isArray(ch)) {
          // Une colonne (2026-11-27, d'après « Forms » de Primer : « Default to vertically stacked
          // FormControls »). Un tableau de champs les empile, comme tout autre champ.
          const l = ch.filter(Boolean);
          if (!l.length) return;
          const rangee = parent.createDiv({ cls: "portulan-rangee" });
          return l.forEach(x => dessiner(rangee, x));
        }
        // Case vide d'une rangée (2026-11-26) : une liste seule conserve la demi-largeur.
        if (ch.type === "vide") { parent.createDiv(); return; }
        // Pile (2026-11-26) : plusieurs champs l'un sous l'autre dans une seule colonne d'une rangée.
        if (ch.pile) { const col = parent.createDiv({ cls: "portulan-pile" }); return ch.pile.filter(Boolean).forEach(x => dessiner(col, x)); }
        // Section (2026-11-27, Primer : « closely related fields […] should be labeled and visually grouped together ») :
        // un titre, puis ses champs. Une section sans champ affiché est masquée.
        // Côte à côte (2026-12-04, fenêtre Avancement) : des champs côte à côte, sur une grille dont gabarit donne les colonnes.
        if (Array.isArray(ch.cote)) {
          const g = parent.createDiv({ cls: "portulan-ligne" });
          g.style.gridTemplateColumns = ch.gabarit || "repeat(" + ch.cote.length + ", minmax(0, 1fr))";
          return ch.cote.filter(Boolean).forEach(x => dessiner(g, x));
        }
        if (ch.section) {
          const l = ch.champs.filter(Boolean);
          if (!l.length) return;
          const sec = parent.createDiv({ cls: "portulan-section" });
          // encadre (2026-12-06, fenêtre Documents) : la section dans un encadré, comme « Jalons » d'Avancement.
          if (ch.encadre) sec.addClass("portulan-section-encadree");
          const titre = sec.createDiv({ cls: "portulan-section-titre", text: ch.section });
          // colonnes: 2 (2026-12-01, pour « Créer un projet ») : les champs de la section sur deux
          // colonnes, de gauche à droite, puis à la ligne. Les autres sections et fenêtres restent sur une colonne.
          const col = sec.createDiv({ cls: "portulan-pile" + (ch.colonnes === 2 ? " portulan-deux-colonnes" : "") });
          l.forEach(x => dessiner(col, x));
          // Aucune fenêtre n'a de section repliable depuis le 2026-12-02 (chevrons retirés); le code reste pour « replie ».
          // Section repliable (2026-11-27; Progressive disclosure de Primer) : fermée à l'ouverture de
          // la fenêtre, avec un résumé d'une ligne de ses valeurs; un clic sur le titre l'ouvre. Une erreur dans un de ses
          // champs l'ouvre aussi.
          if (ch.replie) {
            sec.addClass("portulan-section-repliable");
            titre.empty();
            const b = titre.createEl("button", { cls: "portulan-section-bouton", attr: { type: "button", "aria-expanded": "false" } });
            OBS.setIcon(b.createSpan({ cls: "portulan-chevron" }), IC.chevron);
            b.createSpan({ text: ch.section });
            const resume = b.createSpan({ cls: "portulan-section-resume" });
            const basculer = o => { col.toggle(o); resume.toggle(!o); b.setAttr("aria-expanded", String(o)); sec.toggleClass("is-ouvert", o); };
            b.addEventListener("click", () => basculer(!sec.hasClass("is-ouvert")));
            sec.__ouvrir = () => basculer(true);
            if (typeof ch.resume === "function") dynamiques.push(() => resume.setText(ch.resume(v) || ""));
            basculer(ch.replie === "ouvert");
          }
          return;
        }
        // Groupe (2026-11-26) : un titre, puis des champs rapprochés l'un sous l'autre.
        if (ch.groupe) {
          const g = parent.createDiv({ cls: "portulan-champ" });
          g.createDiv({ cls: "portulan-libelle", text: ch.groupe });
          const col = g.createDiv({ cls: "portulan-pile portulan-pile-groupe" + (ch.ligne ? " portulan-groupe-ligne" : "") });
          return ch.champs.filter(Boolean).forEach(x => dessiner(col, x));
        }
        // Espace entre deux sections, sans ligne : les champs d'une section sont alors rapprochés (2026-11-26).
        if (ch.type === "separateur") { parent.createDiv({ cls: "portulan-separateur" }); corps.addClass("portulan-sections"); return; }
        const bloc = blocs[ch.cle] = parent.createDiv({ cls: "portulan-champ" });
        if (ch.si) conditions.push([bloc, ch.si]);
        // Champ dessiné par l'appelant (2026-12-04, encadré Jalons d'Avancement) : rendu(bloc, v, valider) remplit le bloc,
        // tient ses valeurs dans v; valider soumet la fenêtre.
        if (ch.type === "rendu") { bloc.addClass("portulan-rendu"); ch.rendu(bloc, v, valider); bloc.createDiv({ cls: "portulan-message" }); return; }
        if (ch.type === "case") {
          const l = bloc.createEl("label", { cls: "portulan-case" });
          const i = l.createEl("input", { type: "checkbox" });
          i.checked = v[ch.cle] = !!ch.valeur;
          i.onchange = () => { v[ch.cle] = i.checked; };
          const t = l.createSpan({ text: ch.libelle });
          if (ch.aide) t.createEl("small", { text: ch.aide });
          return;
        }
        const lib = bloc.createDiv({ cls: "portulan-libelle", text: ch.libelle });
        // Champ placé sous la case qui l'affiche (2026-11-26) : en retrait, sans répéter le libellé.
        if (ch.retrait) { bloc.addClass("portulan-retrait"); lib.hide(); }
        // Astérisque et état selon les valeurs (2026-11-26) : « requis » et « inactif » peuvent être des fonctions.
        // Un champ inactif reste à sa place, grisé; l'astérisque paraît seulement quand le champ est obligatoire.
        if (ch.requis) {
          const e = lib.createSpan({ text: " *", cls: "portulan-requis" });
          if (typeof ch.requis === "function") dynamiques.push(() => e.toggle(!!ch.requis(v)));
        }
        if (ch.inactif) dynamiques.push(() => {
          const off = !!ch.inactif(v);
          bloc.toggleClass("portulan-inactif", off);
          bloc.querySelectorAll("input,select,textarea").forEach(e => { e.disabled = off; });
        });
        if (ch.type === "texte" || ch.type === "date") {
          // Option « multiligne » (2026-12-02) : une zone de texte d'une ligne qui grandit vers le bas avec le texte,
          // jusqu'à 8 lignes, puis défile. Entrée valide la fenêtre, comme ailleurs; Maj + Entrée passe à la ligne.
          const multi = ch.multiligne && ch.type === "texte";
          const i = multi ? bloc.createEl("textarea", { cls: "portulan-saisie portulan-multiligne", attr: { rows: "1" } })
            : bloc.createEl("input", { type: ch.type === "date" ? "date" : "text", cls: "portulan-saisie" });
          const ajuster = () => {
            if (!multi) return;
            i.style.height = "auto";
            const max = (parseFloat(styleDe(i).lineHeight) || 20) * 8 + 12;
            i.style.height = Math.min(i.scrollHeight + 2, max) + "px";
            i.style.overflowY = i.scrollHeight + 2 > max ? "auto" : "hidden";
          };
          i.value = v[ch.cle] = ch.valeur || "";
          if (ch.min) i.min = ch.min;
          if (ch.indice) i.placeholder = ch.indice;
          i.oninput = () => { v[ch.cle] = i.value; bloc.removeClass("portulan-erreur"); ajuster(); };
          if (multi) setTimeout(ajuster, 0);
          // Valeur proposée (2026-11-26) : calculée d'après les autres champs, tant que le champ n'est pas modifié à la main.
          if (ch.calcul) { const c = { i, ch, libre: true }; calculs.push(c); i.addEventListener("input", () => { c.libre = false; }); }
          saisies.push(i);
        } else if (ch.type === "liste") {
          const s = bloc.createEl("select", { cls: "dropdown portulan-liste" });
          for (const [valeur, libelle] of ch.options) s.createEl("option", { value: valeur, text: libelle });
          s.value = v[ch.cle] = ch.valeur ?? "";
          let autre = null;
          if (ch.autre) {
            autre = bloc.createEl("input", { type: "text", cls: "portulan-saisie portulan-autre", placeholder: ch.autre });
            autre.value = v[ch.cle + "Autre"] = ch.valeurAutre || "";
            autre.oninput = () => { v[ch.cle + "Autre"] = autre.value; bloc.removeClass("portulan-erreur"); };
            autre.toggle(s.value === "@autre");
            saisies.push(autre);
          }
          // Le message d'erreur disparaît dès que le champ change, pour tous les types de champ (2026-12-02).
          s.onchange = () => { v[ch.cle] = s.value; bloc.removeClass("portulan-erreur"); if (autre) { autre.toggle(s.value === "@autre"); if (s.value === "@autre") autre.focus(); } };
        } else if (ch.type === "cases") {
          // Une option est un nom, ou un objet { valeur, libelle, aide } : l'aide paraît sous le libellé (2026-11-26).
          const coches = new Set(ch.valeur || []), grille = bloc.createDiv({ cls: "portulan-cases" + (ch.colonne ? " portulan-cases-colonne" : "") });
          const opts = ch.options.map(o => typeof o === "string" ? { valeur: o, libelle: o } : o);
          const maj = () => { v[ch.cle] = opts.map(o => o.valeur).filter(x => coches.has(x)); };
          maj();
          for (const o of opts) {
            const l = grille.createEl("label", { cls: "portulan-case" });
            const i = l.createEl("input", { type: "checkbox" });
            i.checked = coches.has(o.valeur);
            i.onchange = () => { if (i.checked) coches.add(o.valeur); else coches.delete(o.valeur); maj(); bloc.removeClass("portulan-erreur"); };
            const t = l.createSpan({ text: o.libelle });
            if (o.aide) t.createEl("small", { text: o.aide });
          }
        } else if (ch.type === "choix") {
          // Option « ligne » (2026-12-02) : les choix côte à côte, sur une ligne, sous le libellé.
          if (ch.ligne) bloc.addClass("portulan-choix-ligne");
          v[ch.cle] = ch.valeur;
          for (const o of ch.options) {
            const l = bloc.createEl("label", { cls: "portulan-choix" });
            const i = l.createEl("input", { type: "radio" });
            i.name = "portulan-" + ch.cle;
            i.checked = o.valeur === ch.valeur;
            i.onchange = () => { if (i.checked) v[ch.cle] = o.valeur; bloc.removeClass("portulan-erreur"); };
            const s = l.createSpan({ text: o.libelle });
            if (o.aide) s.createEl("small", { text: o.aide });
            // Option « Autre date » : un calendrier sous le libellé; y toucher coche l'option.
            if (o.date) {
              const d = s.createEl("input", { type: "date", cls: "portulan-saisie portulan-date" });
              d.value = v[ch.cle + "Date"] = o.date.valeur || "";
              if (o.date.min) d.min = o.date.min;
              const cocher = () => { i.checked = true; v[ch.cle] = o.valeur; bloc.removeClass("portulan-erreur"); };
              d.addEventListener("focus", cocher);
              d.addEventListener("input", () => { v[ch.cle + "Date"] = d.value; cocher(); });
              d.addEventListener("change", () => { v[ch.cle + "Date"] = d.value; cocher(); });
            }
          }
        } else if (ch.type === "filtre") {
          // Liste de noms (2026-11-27), d'après TextInputWithTokens de Primer (« an input for a value
          // that is a list ») : chaque nom choisi est une pastille dans le champ, retirée par son ×, ou par la touche de
          // retour arrière quand la saisie est vide (son texte revient alors dans la saisie, comme chez Primer). Les
          // suggestions paraissent sous le champ pendant la saisie seulement; le filtre ignore les accents et la casse.
          // Flèches haut et bas : suggestion active; Entrée : la choisir. Option « libre » : un nom absent s'ajoute par la
          // ligne « Ajouter « … » »; sa pastille est pareille aux autres (pointillé jugé laid). Option « unique » : un seul nom,
          // le nouveau remplace l'ancien. Remplace la liste à cases du 2026-11-11, jugée peu claire après un ajout.
          const plat = s => nfc(s).normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase().trim();
          const opts = ch.options, connu = n => opts.some(o => plat(o.valeur) === plat(n));
          const choisis = (ch.valeur || []).filter(Boolean).slice(0, ch.unique ? 1 : undefined);
          const boite = bloc.createDiv({ cls: "portulan-jetons" });
          const q = boite.createEl("input", { type: "text" });
          const liste = bloc.createDiv({ cls: "portulan-suggestions" });
          let actif = 0, items = [];
          const publier = () => { v[ch.cle] = choisis.slice(); if (choisis.length) bloc.removeClass("portulan-erreur"); };
          const dessinerJetons = () => {
            boite.querySelectorAll(".portulan-jeton").forEach(e => e.remove());
            for (const n of choisis) {
              const j = boite.createSpan({ cls: "portulan-jeton" + (connu(n) ? "" : " portulan-jeton-nouveau") });
              if (!connu(n)) j.setAttr("title", ch.titreNouveau || "Nom absent des contacts : une fiche sera créée");
              j.createSpan({ text: n });
              const x = j.createEl("button", { cls: "portulan-jeton-retirer", attr: { type: "button", "aria-label": "Retirer " + n } });
              OBS.setIcon(x, IC.fermer);
              x.addEventListener("click", e => { e.preventDefault(); choisis.splice(choisis.indexOf(n), 1); publier(); dessinerJetons(); q.focus(); });
              boite.insertBefore(j, q);
            }
            q.placeholder = choisis.length ? "" : (ch.indice || "Rechercher");
          };
          const suggerer = () => {
            liste.empty(); items = [];
            const x = plat(q.value);
            // Liste fermée (2026-11-27 : « Équipe RCS » peu clair) : sans « libre », tous les noms paraissent dès que le
            // champ a le focus, avant toute saisie. Avec « libre » (tous les contacts), il faut taper quelques lettres.
            const tous = !x && !ch.libre && q.ownerDocument.activeElement === q;
            if (!x && !tous) { liste.hide(); return; }
            const pris = new Set(choisis.map(plat));
            for (const o of opts) if (!pris.has(plat(o.valeur)) && plat(o.libelle + " " + (o.meta || "")).includes(x)) items.push({ texte: o.libelle, meta: o.meta, valeur: o.valeur });
            if (!tous) items = items.slice(0, 8);
            const n = ch.libre ? nettoyer(q.value) : "";
            if (n && !connu(n) && !pris.has(plat(n))) items.push({ ajout: true, texte: "Ajouter « " + n + " »", valeur: n });
            if (!items.length) liste.createDiv({ cls: "portulan-suggestion-vide", text: pris.has(x) ? "Déjà choisi" : "Aucun résultat" });
            actif = Math.min(actif, Math.max(items.length - 1, 0));
            items.forEach((it, k) => {
              it.l = liste.createDiv({ cls: "portulan-suggestion" + (it.ajout ? " portulan-suggestion-ajout" : "") + (k === actif ? " is-active" : "") });
              it.l.createSpan({ text: it.texte });
              if (it.meta) it.l.createEl("small", { text: it.meta });
              it.l.addEventListener("mousedown", e => { e.preventDefault(); ajouter(it.valeur); });
            });
            liste.show();
          };
          const ajouter = n => {
            if (!n) return;
            if (!choisis.some(c => plat(c) === plat(n))) { if (ch.unique) choisis.length = 0; choisis.push(n); }
            q.value = ""; actif = 0; publier(); dessinerJetons(); suggerer(); q.focus();
          };
          q.addEventListener("input", () => { actif = 0; suggerer(); });
          q.addEventListener("focus", () => { if (!ch.libre) suggerer(); });
          q.addEventListener("keydown", e => {
            if ((e.key === "ArrowDown" || e.key === "ArrowUp") && items.length) {
              e.preventDefault();
              actif = (actif + (e.key === "ArrowDown" ? 1 : items.length - 1)) % items.length;
              items.forEach((it, k) => it.l.toggleClass("is-active", k === actif));
            } else if (e.key === "Enter" && !e.isComposing) {
              e.preventDefault(); e.stopPropagation();
              if (items[actif]) ajouter(items[actif].valeur);
            } else if (e.key === "Backspace" && !q.value && choisis.length) {
              e.preventDefault(); q.value = choisis.pop(); publier(); dessinerJetons(); suggerer();
            }
          });
          q.addEventListener("blur", () => setTimeout(() => liste.hide(), 150));
          boite.addEventListener("mousedown", e => { if (e.target === boite) { e.preventDefault(); q.focus(); } });
          publier(); dessinerJetons(); liste.hide();
        }
        if (typeof ch.aide === "function") {
          const a = bloc.createDiv({ cls: "portulan-aide" });
          dynamiques.push(() => { const t = ch.aide(v) || ""; a.setText(t); a.toggle(!!t); });
        } else if (ch.aide) bloc.createDiv({ cls: "portulan-aide", text: ch.aide });
        bloc.createDiv({ cls: "portulan-message" });
      };
      for (const ch of champs) dessiner(corps, ch);
      const pied = this.contentEl.createDiv({ cls: "portulan-pied" });
      pied.createEl("button", { text: "Annuler" }).onclick = () => this.close();
      // Action destructive (2026-11-26) : bouton Danger de Primer depuis le 2026-11-29 (choix A), la classe
      // mod-destructive d'Obsidian, comme le bouton Supprimer de sa fenêtre de suppression (style dans github-primer.css).
      const principal = pied.createEl("button", { cls: danger ? "mod-destructive" : "mod-cta" });
      principal.onclick = valider;
      // Champs conditionnels : affichés selon les valeurs; une rangée dont tous les champs sont cachés l'est aussi.
      // Libellé du bouton (2026-11-21) : « bouton » est un texte, ou une fonction des valeurs (« Continuer » quand
      // une autre fenêtre suit).
      const maj = () => {
        for (const c of calculs) if (c.libre) c.i.value = v[c.ch.cle] = c.ch.calcul(v) || "";
        for (const f of dynamiques) f();
        for (const [b, si] of conditions) b.toggle(!!si(v));
        for (const rg of corps.querySelectorAll(".portulan-rangee")) rg.toggle([...rg.children].some(c => c.style.display !== "none"));
        for (const sec of corps.querySelectorAll(".portulan-section")) sec.toggle([...sec.lastElementChild.children].some(c => c.style.display !== "none"));
        principal.setText(typeof bouton === "function" ? bouton(v) : bouton);
      };
      maj();
      corps.addEventListener("input", maj);
      corps.addEventListener("change", maj);
      for (const i of saisies) i.addEventListener("keydown", e => { if (e.key === "Enter" && !e.isComposing && !(e.shiftKey && i.tagName === "TEXTAREA")) { e.preventDefault(); valider(); } });
      // focus (2026-12-04) : le champ à sélectionner à l'ouverture, par sa clé (clic sur une colonne du tableau de bord).
      setTimeout(() => ((focus && blocs[focus]?.querySelector("input, select, textarea")) || saisies[0] || pied.querySelector(".mod-cta"))?.focus(), 0);
    }
    onClose() { this.contentEl.empty(); if (!this.fait) resolve(null); }
  }
  new Dialogue(app).open();
});
// Date d'une rencontre (2026-11-07) : on prépare souvent sa partie un ou deux jours d'avance. Les rencontres à
// venir déjà commencées, par vous ou par d'autres, d'abord : tout le monde se retrouve sous la même date. Jamais de
// date passée.
const MOIS = ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"];
// Une seule fenêtre (2026-11-11) : les rencontres à venir déjà commencées, puis « Autre date » avec son calendrier.
// Sans rencontre commencée : le calendrier seul. « champs » s'ajoutent sous « Autre date » et ne paraissent qu'avec
// elle. Retourne { date, choix, … } ou null.
const majuscule = s => s.charAt(0).toUpperCase() + s.slice(1);
// Fenêtre offerte aux autres scripts de Portulan (menus des propriétés, 2026-11-21).
S.dialogue = dialogue;
const choisirDate = async ({ titre, libelle = "Date", commencees = [], champs = [], bouton = "Ouvrir la note" }) => {
  const aVenir = d => window.moment(texte(d), "YYYY-MM-DD", true).isValid() && texte(d) >= aujourdhui();
  if (!commencees.length) {
    const v = await dialogue({ titre, bouton,
      champs: [[{ cle: "date", type: "date", libelle, valeur: aujourdhui(), min: aujourdhui() }, ...champs]],
      verifier: x => aVenir(x.date) ? null : { cle: "date", message: "Choisir une date à venir." } });
    return v ? { ...v, choix: "@autre", date: texte(v.date) } : null;
  }
  const options = commencees.map(c => ({ valeur: c.valeur, libelle: texte(c.date), aide: c.aide }))
    .concat([{ valeur: "@autre", libelle: "Autre date", date: { valeur: aujourdhui(), min: aujourdhui() } }]);
  const v = await dialogue({ titre, bouton,
    champs: [{ cle: "choix", type: "choix", libelle, valeur: options[0].valeur, options }, ...champs.map(c => ({ ...c, si: x => x.choix === "@autre" }))],
    verifier: x => x.choix === "@autre" && !aVenir(x.choixDate) ? { cle: "choix", message: "Choisir une date à venir." } : null });
  if (!v) return null;
  return { ...v, date: v.choix === "@autre" ? texte(v.choixDate) : commencees.find(c => c.valeur === v.choix)?.date || "" };
};
const lireFm = chemin => { const f = trouver(chemin); return (f instanceof OBS.TFile && app.metadataCache.getFileCache(f)?.frontmatter) || {}; };
const listesCommunes = () => lireFm(CHEMIN_LISTES);
// Équipe interne (2026-11-30, option A) : la seule liste de noms des Réglages communs, « equipe_interne »,
// dans l'ordre de la rotation de la prise de notes. « hors_rotation » nomme ceux qui ne prennent pas les notes; « gestionnaire »
// désigne une personne de l'équipe. Remplace « collaborateurs_rcs » et « prise_de_notes » des Réglages communs (aucune
// compatibilité : un seul utilisateur, voir CLAUDE.md). Collaborateurs internes et participants en viennent.
const equipeInterne = () => liste(listesCommunes().equipe_interne).map(n => nfc(nomSimple(n)).trim()).filter(Boolean);
// Prénom seulement pour l'équipe RCS (2026-11-08) : noms de notes, titres de section,
// en-têtes d'encadré et avis. Le nom complet reste dans les menus, les propriétés, les fichiers de Partage,
// la ligne « Partagée avec … » et l'encadré d'une copie de projet. Deux membres de l'équipe (note Listes)
// qui ont le même prénom : nom complet pour les deux.
const prenom = nom => {
  const n = nfc(texte(nom)).trim(), p = n.split(" ")[0];
  if (!p || p === n) return n;
  const equipe = new Set(equipeInterne());
  if (gestionnaire()) equipe.add(gestionnaire());
  equipe.add(n);
  return [...equipe].filter(x => x.split(" ")[0] === p).length > 1 ? n : p;
};
const ouvrir = async f => { if (f instanceof OBS.TFile) await app.workspace.getLeaf(true).openFile(f); };
// Après la création par le menu + (2026-11-11) : le curseur va à la première puce vide, prêt à écrire. Obsidian
// sélectionne sinon le titre d'une nouvelle note, et une frappe le remplacerait. Attend que le modèle ait écrit.
const curseurPourEcrire = f => {
  if (!(f instanceof OBS.TFile)) return;
  let n = 0;
  const essai = () => {
    const vue = app.workspace.getActiveViewOfType(OBS.MarkdownView), ed = vue?.editor;
    if (vue?.file === f && ed && ed.getValue().trim()) {
      // Modèles vides (2026-11-27) : une puce vide d'un ancien modèle si elle existe; sinon la première ligne vide sous
      // les propriétés, hors d'un bloc de code, ajoutée au besoin. Jamais dans les propriétés.
      const n = ed.lineCount();
      let l = 0;
      while (l < n && !/^\s*- (\[ \] )?$/.test(ed.getLine(l))) l++;
      if (l >= n) {
        l = 0;
        if (ed.getLine(0) === "---") { l = 1; while (l < n && ed.getLine(l) !== "---") l++; l++; }
        for (let bloc = false; l < n; l++) {
          const x = ed.getLine(l);
          if (x.startsWith("```")) { bloc = !bloc; continue; }
          if (!bloc && !x.trim()) break;
        }
        if (l >= n) { ed.replaceRange("\n", { line: n - 1, ch: ed.getLine(n - 1).length }); l = n; }
      }
      ed.setCursor({ line: l, ch: ed.getLine(l).length });
      ed.focus();
      return;
    }
    if (++n < 25) setTimeout(essai, 200);
  };
  setTimeout(essai, 300);
};
// Ouverture en édition, curseur à la fin de la dernière ligne écrite (2026-11-05) : la puce vide
// « - » s'affiche comme une puce prête à remplir, au lieu d'un trait seul.
const ouvrirPourEcrire = async f => {
  if (!(f instanceof OBS.TFile)) return;
  const feuille = app.workspace.getLeaf(true);
  await feuille.openFile(f, { active: true, state: { mode: "source" } });
  const ed = feuille.view?.editor;
  if (!ed) return;
  let n = ed.lineCount() - 1;
  while (n > 0 && !ed.getLine(n).trim()) n--;
  ed.setCursor({ line: n, ch: ed.getLine(n).length });
  ed.focus();
};
const creerDossiers = async chemin => {
  let p = "";
  for (const s of chemin.split("/").filter(Boolean)) { p = p ? p + "/" + s : s; if (!trouver(p)) await app.vault.createFolder(p); }
  return trouver(chemin)?.path || chemin;
};
const ACTIFS = ["En cours"];   // « projets actifs » : seulement l'état En cours (2026-11-05)
// Projets en cours d'une personne (état En cours), comme responsable ou collaborateur RCS.
const projetsEnCours = nom => {
  const lignes = [];
  for (const f of app.vault.getMarkdownFiles()) {
    const p = nfc(f.path);
    if (!p.startsWith(nfc(DOSSIER_DEPOT) + "/") || p.startsWith(nfc(DOSSIER_DEPOT + "/" + DOSSIER_REUNIONS) + "/")) continue;
    const fm = app.metadataCache.getFileCache(f)?.frontmatter;
    if (!fm || fm.type !== TYPE_FICHE || !ACTIFS.includes(texte(fm.etat))) continue;
    const noms = liste(fm.responsable).concat(liste(fm.collaborateurs_rcs)).map(n => nfc(nomSimple(n)));
    if (!noms.includes(nfc(nom))) continue;
    // Le nom seul (2026-11-07) : l'état, la priorité et l'échéance étaient de trop. Ordre de priorité conservé.
    lignes.push({ prio: Number(fm.priorite) || 9, texte: "- " + nomDeFiche(f) });
  }
  lignes.sort((a, b) => a.prio - b.prio || a.texte.localeCompare(b.texte, "fr"));
  return lignes.map(l => l.texte.replace(/^- /, ""));
};

// --- Réunion RCS (bouton Créer de la note du jour; icône de la configuration minimale) -----
// Une seule action (2026-11-08) : choisir la date, puis votre note de réunion s'ouvre. Une seule fenêtre
// (2026-11-11) : les réunions à venir déjà commencées, avec la personne qui prend les notes, puis « Autre date ».
// Réunions RCS à venir déjà commencées, en ordre de date.
const reunionsAVenir = () => {
  const dates = new Set((trouver(DOSSIER_DEPOT + "/" + DOSSIER_REUNIONS)?.children || [])
    .filter(c => c instanceof OBS.TFolder && /^\d{4}-\d{2}-\d{2}$/.test(c.name)).map(c => nfc(c.name)));
  for (const x of app.vault.getMarkdownFiles()) {
    const fm = app.metadataCache.getFileCache(x)?.frontmatter;
    if (fm?.type === TYPE_REUNION && dateISO(fm.date)) dates.add(dateISO(fm.date));
  }
  return [...dates].filter(d => d >= aujourdhui()).sort();
};
// Avec une date (2026-11-26) : la fenêtre « Créer une rencontre » l'a déjà demandée, aucune fenêtre ne s'ouvre.
S.reunionRCS = async ({ date = "" } = {}) => {
  const cfg = reglages();
  if (!cfg) { avis("inscrire vos prénom et nom dans la note Réglages, puis cocher suivi_actif.", 10000); return; }
  const commencees = reunionsAVenir().map(d => ({ valeur: d, date: d,
    aide: "Déjà commencée" + (preneurDeNotes(d) ? " · prise de notes : " + preneurDeNotes(d) : "") }));
  const choix = dateISO(date) ? { date: dateISO(date) } : await choisirDate({ titre: "Réunion interne", commencees });
  if (!choix) return;
  const jour = choix.date;
  const note = noteReunion(jour) || await creerNoteReunion(cfg, jour);
  if (!note) { avis("une de vos notes porte déjà le nom « " + jour + " " + nomReunion() + " ». La renommer, puis recommencer.", 10000); return; }
  await ouvrir(note);
  S.lireReunions().catch(e => console.error("Portulan, réunion RCS", e));
};

// --- Ajouter au suivi (commande, menu contextuel d'une note) ----------------------------
// --- Formulaire du projet (2026-11-08) : une seule fenêtre au lieu de onze --------------------------
// Sert à la création (menu Créer → Projet, ou note créée dans le dossier des projets) et à « Ajouter au suivi »,
// prérempli alors avec ce que la note contient déjà. Retourne les propriétés prêtes à écrire, ou null.
// Libellés des priorités : liste « priorites » des Réglages communs, propre à chaque équipe (2026-11-28, principe
// d'adaptabilité). Sans elle, les chiffres 1 à 6. Toujours une priorité.
const libellesPriorites = () => { const l = listesCommunes().priorites; return [1, 2, 3, 4, 5, 6].map(n => nfc((Array.isArray(l) && texte(l[n - 1])) || String(n))); };
// Libellé affiché d'une priorité (2026-12-06) : le numéro, puis le libellé de l'équipe, sauf si ce libellé commence déjà
// par le numéro (« 2 — Échéance interne »), pour ne pas le numéroter deux fois.
const libellePriorite = (n, l) => l.startsWith(String(n)) ? l : n + " · " + l;
S.formulaireProjet = async ({ note = null, fm = {}, nom = "", intro = "" } = {}) => {   // nom, intro : Passer au projet (2026-11-29)
  const moi = reglages()?.responsable || "", L = listesCommunes(), R = lireFm("Portulan/Réglages.md");
  const lst = (...c) => (c.find(l => Array.isArray(l) && l.length) || []).map(x => nfc(String(x)));
  const tri = (a, b) => a.localeCompare(b, "fr");
  const etats = lst(L.etats, ["À commencer", "En cours", "En attente", "Terminé", "Annulé"]);
  const volets = lst(L.volets, R.volets), secteurs = lst(L.secteurs, R.secteurs);
  const notesDe = (d, type) => app.vault.getMarkdownFiles().filter(x => nfc(x.path).startsWith(nfc(d) + "/")
    && app.metadataCache.getFileCache(x)?.frontmatter?.type === type).map(x => nfc(x.basename)).sort(tri);
  const dossiers = notesDe("2. Dossiers", "dossier"), contacts = notesDe("5. Contacts", "contact").filter(n => n !== moi);
  const collegues = equipeInterne().filter(n => n !== moi).sort(tri);
  const un = x => nfc(nomSimple(liste(x)[0] ?? "")).trim();
  const avecAutre = (valeur, connus) => connus.includes(valeur) ? [valeur, ""] : valeur ? ["@autre", valeur] : ["", ""];
  const etat0 = nfc(texte(CORRESPONDANCE_ETATS[fm.etat] || fm.etat)), volet0 = nfc(texte(fm.volet)), secteur0 = nfc(texte(fm.secteur));
  const [resp, respAutre] = avecAutre(note ? un(fm.responsable) : moi, moi ? [moi] : []);
  const pris = nom => app.vault.getMarkdownFiles().some(x => pareilCasse(x.basename, nom));
  const collab0 = liste(fm.collaborateurs_rcs).map(n => nfc(nomSimple(n)).trim()).filter(n => collegues.includes(n));
  // Module Contacts (2026-11-27, étape 2) : si contacts_actif, Bibliothécaire disciplinaire et le responsable
  // « Autre… » deviennent la liste « Rechercher ou ajouter ». Un nom déjà inscrit sans fiche reste proposé.
  const avecContacts = S.contactsActif();
  const biblio0 = liste(fm.bibliothecaire_disciplinaire).map(n => nfc(nomSimple(n)).trim()).filter(Boolean);
  const demandeur0 = un(fm.demandeur);
  const choixContacts = (...noms) => {
    const o = optionsContacts().filter(x => x.valeur !== moi);
    for (const n of noms) if (n && !o.some(x => pareilCasse(x.valeur, n))) o.push({ valeur: n, libelle: n, meta: "" });
    return o;
  };
  const creerAussi = [
    S.zoteroActif() ? { valeur: "zotero", libelle: "Zotero", aide: "« 1. Projets »" } : null,
    S.dossierDeveloper() ? { valeur: "code", libelle: "GitHub", aide: "~/Developer" } : null
  ].filter(Boolean);
  // « Statistiques RCS » : une case (2026-11-27; auparavant liste Oui ou Non exigée). Non cochée : non.
  const gauche = {
    // Titre « Statistiques » et case « Inclure » (2026-12-01), comme « Correspondances ».
    stats: { cle: "stats", type: "cases", libelle: "Statistiques", colonne: true, options: [{ valeur: "inclure", libelle: "Inclure" }],
      valeur: fm.stats_rcs === true ? ["inclure"] : [] },
    dossier: dossiers.length ? { cle: "dossier", type: "liste", libelle: "Dossier", options: [ ["", "Aucun"], ...dossiers.map(d => [d, d])],
      valeur: dossiers.includes(un(fm.dossier)) ? un(fm.dossier) : "" } : null,
    dossiers_en_ligne: !note && S.dossierOneDrive() ? { cle: "dossiers_en_ligne", type: "liste", libelle: "Répertoire", valeur: "",
      options: [ ["", "Aucun"], ["onedrive", "OneDrive"], ["teams", "Teams"]] } : null
  };
  const v = await dialogue({
    titre: note ? "Ajouter au suivi" : "Créer un projet", icone: IC.projet,
    intro: note ? "« " + note.basename + " » entre au tableau de suivi avec ces valeurs." : intro,
    bouton: note ? "Ajouter au suivi" : "Créer",
    champs: [
      // Sections titrées (2026-11-27), d'après « Forms » de Primer : nom, Suivi, Classement,
      // Personnes, puis Espaces (création seulement). Une colonne; chaque liste à la largeur de sa valeur.
      note ? null : { cle: "nom", type: "texte", libelle: "Nom", requis: true, indice: "Ex. Atelier ORCID", valeur: nom },
      // Aucune section repliée, deux colonnes sauf Personnes (2026-12-01; auparavant toutes
      // repliables, Classement et Espaces fermées). Exception aux règles des fenêtres du README, propre à cette fenêtre.
      { section: "Suivi", colonnes: 2,
        champs: [
        { cle: "etat", type: "liste", libelle: "État", options: etats.map(e => [e, e]), valeur: etats.includes(etat0) ? etat0 : etats.includes("À commencer") ? "À commencer" : etats[0] },
        { cle: "priorite", type: "liste", libelle: "Priorité", requis: true, options: [ ["", "Choisir"], ...libellesPriorites().map((l, i) => [String(i + 1), libellePriorite(i + 1, l)])],
          valeur: [1, 2, 3, 4, 5, 6].includes(Number(fm.priorite)) ? String(Number(fm.priorite)) : "" },
        // Échéance (2026-12-01) : obligatoire, sous l'état.
        { cle: "echeance", type: "date", libelle: "Échéance", requis: true, valeur: dateISO(fm.echeance) },   // obligatoire : 2026-12-01
        // Statistiques, dans Suivi (2026-12-01; à la fin de la fenêtre auparavant).
        gauche.stats] },
      { section: "Classement", colonnes: 2,
        champs: [
        volets.length ? { cle: "volet", type: "liste", libelle: "Volet", options: [ ["", "Aucun"], ...volets.map(x => [x, x])],
          valeur: volets.includes(volet0) ? volet0 : note ? "" : nfc(texte(R.volet_defaut)) } : null,
        secteurs.length ? { cle: "secteur", type: "liste", libelle: "Secteur", options: [ ["", "Aucun"], ...secteurs.map(x => [x, x])],
          valeur: secteurs.includes(secteur0) ? secteur0 : "" } : null,
        gauche.dossier] },
      // Personnes : le responsable, puis une case par collaboration; le champ des noms paraît sous sa case cochée.
      // Deux colonnes (2026-12-01) : Responsable et Demandeur, puis Collaborateurs internes (Ajouter au suivi seulement).
      { section: "Contacts", colonnes: 2,
        champs: [
        // Responsable (2026-11-27) : la même liste que les autres champs de personnes, un seul nom.
        // Le nom de l'utilisateur vient en premier, choisi pour un nouveau projet.
        avecContacts ? { cle: "responsable", type: "filtre", libelle: "Responsable", unique: true, libre: true, indice: "Rechercher ou ajouter",
          options: [...(moi ? [{ valeur: moi, libelle: moi, meta: "" }] : []), ...choixContacts(respAutre)],
          valeur: resp === "@autre" ? [respAutre] : resp ? [resp] : [] }
        : { cle: "responsable", type: "liste", libelle: "Responsable", options: [...(moi ? [ [moi, moi] ] : []), ["@autre", "Autre…"]],
          valeur: resp, autre: "Nom du responsable", valeurAutre: respAutre },
        // Demandeur (2026-12-01) : une personne, obligatoire, dans Créer un projet et Ajouter au suivi.
        avecContacts ? { cle: "demandeur", type: "filtre", libelle: "Demandeur", unique: true, libre: true, requis: true,
          indice: "Rechercher ou ajouter", options: choixContacts(demandeur0), valeur: demandeur0 ? [demandeur0] : [] }
        : { cle: "demandeur", type: "texte", libelle: "Demandeur", requis: true, indice: "Prénom et nom", valeur: demandeur0 },
        // Bibliothécaire disciplinaire retiré de la fenêtre (2026-12-01) : la propriété s'ajoute dans la
        // note, par « Ajouter une propriété ». Ajouter au suivi conserve une valeur déjà inscrite.
        // Équipe RCS (2026-11-27) : le même champ de noms que les autres personnes, au lieu d'une liste de
        // cases; suggestions tirées de la liste de l'équipe seulement (Listes.md), sans ajout d'un nom absent.
        // Collaborateurs internes dans « Ajouter au suivi » seulement (2026-12-01) : à la création, la propriété
        // collaborateurs_rcs s'inscrit vide dans la note, et on y nomme les collègues pour partager le projet.
        note && collegues.length ? { cle: "collaborateurs", type: "filtre", libelle: "Collaborateurs internes", libre: false,
          indice: "Rechercher", options: collegues.map(n => ({ valeur: n, libelle: n, meta: "" })), valeur: collab0 } : null] },
      // « Intégrations » (2026-12-01; « Espaces » auparavant).
      note ? null : { section: "Intégrations", colonnes: 2,
        champs: [
        gauche.dossiers_en_ligne,
        creerAussi.length ? { cle: "creer", type: "cases", libelle: "Correspondances", colonne: true, options: creerAussi, valeur: [] } : null] },
    ].filter(Boolean),
    verifier: x => {
      const sansStats = null;
      // Priorité obligatoire (2026-11-28) : « Sans échéance » existe pour les projets sans date.
      if (!x.priorite) return { cle: "priorite", message: "Choisir la priorité." };
      if (!dateISO(x.echeance)) return { cle: "echeance", message: "Choisir l'échéance." };   // 2026-12-01
      if (!nettoyer(Array.isArray(x.demandeur) ? texte(x.demandeur[0] ?? "") : texte(x.demandeur))) return { cle: "demandeur", message: "Inscrire le demandeur." };
      if (note) return sansStats;
      const nom = nettoyer(texte(x.nom).replace(/\s+[-–—]\s+/g, " "));
      if (!nom) return { cle: "nom", message: "Inscrire le nom." };
      if (pris(nom)) return { cle: "nom", message: "Une note porte déjà ce nom. Choisir un autre nom." };
      return sansStats;
    }
  });
  if (!v) return null;
  // Un nom qui a une fiche dans 5. Contacts est inscrit en lien : le projet paraît dans les rétroliens de sa fiche.
  const lien = n => contacts.includes(n) ? "[" + "[" + n + "]" + "]" : n;
  // Module Contacts : chaque nom est inscrit en lien, avec ou sans fiche; le nom de l'utilisateur reste en texte.
  const lienToujours = n => "[" + "[" + (contacts.find(c => pareilCasse(c, n)) || n) + "]" + "]";
  const choisi = (x, a) => Array.isArray(x) ? texte(x[0] ?? "") : x === "@autre" ? texte(a) : texte(x);
  const b0 = Array.isArray(v.bibliothecaire) ? "" : nettoyer(texte(v.bibliothecaire)), r0 = nettoyer(choisi(v.responsable, v.responsableAutre)), r = contacts.find(c => pareilCasse(c, r0)) || r0, b = contacts.find(c => pareilCasse(c, b0)) || b0;
  const d0 = nettoyer(Array.isArray(v.demandeur) ? texte(v.demandeur[0] ?? "") : texte(v.demandeur)), d = contacts.find(c => pareilCasse(c, d0)) || d0;
  if (avecContacts) await S.creerFichesContacts([r, d]);
  return {
    nom: nettoyer(texte(v.nom).replace(/\s+[-–—]\s+/g, " ")),
    dossier: v.dossier ? "[" + "[" + v.dossier + "]" + "]" : "",
    etat: v.etat || "À commencer",
    priorite: v.priorite ? Number(v.priorite) : "",
    responsable: r ? (r === moi ? moi : avecContacts ? lienToujours(r) : lien(r)) : "",
    collaborateurs_rcs: (v.collaborateurs || []).map(lien),
    demandeur: d ? [avecContacts ? lienToujours(d) : lien(d)] : [],
    echeance: dateISO(v.echeance),
    bibliothecaire_disciplinaire: undefined,   // hors de la fenêtre (2026-12-01) : rien n'est écrit
    volet: v.volet || "",
    secteur: v.secteur || "",
    stats_rcs: (v.stats || []).includes("inclure"),
    dossiers_en_ligne: v.dossiers_en_ligne || "",
    code: (v.creer || []).includes("code"),
    zotero: (v.creer || []).includes("zotero")
  };
};
// --- Formulaires des autres notes (2026-11-11) : une fenêtre par type, au gabarit de « Créer un projet » ----------
// Les modèles les ouvrent quand la note est créée par clic droit → Nouvelle note; le menu + les ouvre avant de
// créer la note, et passe les valeurs au modèle (S.valeursRencontre, etc.). Les notes sont cherchées par leur type,
// où qu'elles soient rangées (2026-11-11 : l'organisation des dossiers reste libre), hors du dossier Système.
const notesDuType = type => app.vault.getMarkdownFiles().filter(x => !horsNotes(x.path)
  && app.metadataCache.getFileCache(x)?.frontmatter?.type === type).sort((a, b) => a.basename.localeCompare(b.basename, "fr"));
const nomPris = nom => app.vault.getMarkdownFiles().some(x => pareilCasse(x.basename, nom));
const nomPropre = s => nettoyer(texte(s).replace(/\s+[-–—]\s+/g, " "));
const champNom = (libelle, indice, aide = "") => ({ cle: "nom", type: "texte", libelle, requis: true, indice, aide });
const verifierNom = (quoi, unique = true) => x => !nomPropre(x.nom) ? { cle: "nom", message: "Inscrire " + quoi + "." }
  : unique && nomPris(nomPropre(x.nom)) ? { cle: "nom", message: "Une note porte déjà ce nom. Choisir un autre nom." } : null;
const optionsProjets = () => notesDuType("projet").map(f => {
  const fm = app.metadataCache.getFileCache(f)?.frontmatter || {};
  return { valeur: nfc(f.basename), libelle: nfc(f.basename), meta: [texte(fm.priorite) ? "P" + texte(fm.priorite) : "", texte(fm.etat)].filter(Boolean).join(" · ") };
});
// Dossiers (2026-11-13) : notes de type dossier, pour relier une rencontre à un dossier.
const optionsDossiers = () => notesDuType("dossier").map(f => ({ valeur: nfc(f.basename), libelle: nfc(f.basename), meta: "" }));
const optionsContacts = () => notesDuType("contact").map(f => {
  const fm = app.metadataCache.getFileCache(f)?.frontmatter || {};
  return { valeur: nfc(f.basename), libelle: nfc(f.basename), meta: texte(fm.unite) || "" };
});
// Sorte de rencontre (2026-11-21) : depuis le menu +, la fenêtre commence par un choix entre Rencontre, Réunion RCS
// et Duo, si le suivi est actif. Réunion RCS et Duo ouvrent ensuite leur propre fenêtre de date : le bouton devient
// « Continuer ». Le modèle Rencontre appelle la fenêtre sans ce choix. Retourne { sorte, … } ou null.
// date : celle de la note du jour d'où vient le bouton « Créer une rencontre » (2026-12-01).
S.formulaireRencontre = async ({ sortes = false, titre = "", date = "" } = {}) => {   // titre : classement d'une note (2026-11-29)
  const dossiers = optionsDossiers();
  const cfg = reglages(), avecSortes = sortes && !!cfg;
  const rencontre = x => !avecSortes || x.sorte === "rencontre";
  const duo = x => avecSortes && x.sorte === "duo", rcs = x => avecSortes && x.sorte === "rcs";
  // Une seule fenêtre (2026-11-26) : « Duo » et « RCS » n'ouvrent plus de deuxième fenêtre. Les champs restent à leur
  // place; ceux qui ne servent pas sont grisés. « Participant » sert à la gestionnaire, qui choisit avec qui elle fait le
  // duo; pour les autres utilisateurs, le duo est avec la gestionnaire, et le champ n'est pas offert.
  const g = avecSortes ? gestionnaire() : "", estG = !!g && cfg.responsable === g;
  const avec = !g ? [] : estG ? equipeInterne().filter(n => n !== g) : [g];
  const court = d => texte(d);   // AAAA-MM-JJ partout (2026-12-06)
  let reunions = [], duos = [];
  if (avecSortes) {
    try { reunions = reunionsAVenir().map(court); } catch (e) { console.error("Portulan, réunions à venir", e); }
    try { duos = g ? duosAVenir(g, estG ? avec : [cfg.responsable]).map(c => court(c.date) + (estG ? " (" + prenom(c.participant) + ")" : "")) : []; }
    catch (e) { console.error("Portulan, duos à venir", e); }
  }
  const commencees = x => { const l = rcs(x) ? reunions : duo(x) ? duos : []; return l.length ? "Déjà commencées : " + l.join(", ") + "." : ""; };
  const dateValide = d => window.moment(texte(d), "YYYY-MM-DD", true).isValid();
  const v = await dialogue({ titre: "Créer une rencontre", icone: IC.rencontre, bouton: "Créer",
    champs: [
      // Nom seul sur sa rangée (2026-11-27), puis la date et « Particularité » (« Aucune », « Duo », « RCS »).
      { cle: "nom", type: "texte", libelle: "Nom", requis: rencontre, inactif: x => !rencontre(x), indice: "Ex. Suivi Kerko", valeur: titre },
      [{ cle: "date", type: "date", libelle: "Date", requis: true, valeur: date || aujourdhui(), aide: commencees },
       // Boutons ronds sur une ligne (2026-12-02, choix B; liste déroulante avant) : un seul choix, visible d'un coup d'œil.
       avecSortes ? { cle: "sorte", type: "choix", ligne: true, libelle: "Particularité", valeur: "rencontre",
          options: [{ valeur: "rencontre", libelle: "Aucune" }, { valeur: "duo", libelle: "Duo" }, { valeur: "rcs", libelle: "Réunion interne" }] } : null],
      avecSortes ? [
        // « Participant » est offert à la gestionnaire seulement (2026-11-26) : pour un autre utilisateur, le champ ne
        // serait jamais actif.
        estG ? { cle: "participant", type: "liste", libelle: "Participant", requis: duo, inactif: x => !duo(x),
          options: avec.length ? avec.map(n => [n, n]) : [ ["", "Aucun"]], valeur: avec[0] || "" } : null] : null,
      // « Projet » et « Dossier » : listes déroulantes, un seul choix chacune; d'autres s'ajoutent dans les propriétés.
      // Section « Liens » (2026-11-27).
      { section: "Liens", champs: [{ cle: "projet", type: "liste", libelle: "Projet", options: [ ["", "Aucun"], ...optionsProjets().map(o => [o.valeur, o.libelle])], valeur: "", inactif: x => !rencontre(x) },
       dossiers.length ? { cle: "dossier", type: "liste", libelle: "Dossier", options: [ ["", "Aucun"], ...dossiers.map(o => [o.valeur, o.libelle])], valeur: "", inactif: x => !rencontre(x) } : null] },
      // Section « Contacts » (« Personnes » du 2026-11-27 au 2026-12-02; la même que dans les fenêtres projet et évènement).
      { section: "Contacts", champs: [
        { cle: "participants", type: "filtre", libelle: "Participants", indice: "Rechercher ou ajouter", options: optionsContacts(), libre: S.contactsActif(), inactif: x => !rencontre(x) }] }
    ].filter(Boolean),
    verifier: x => rencontre(x)
      ? (!nomPropre(x.nom) ? { cle: "nom", message: "Inscrire le nom." } : !dateValide(x.date) ? { cle: "date", message: "Choisir une date." } : null)
      : (!dateValide(x.date) || texte(x.date) < aujourdhui() ? { cle: "date", message: "Choisir une date à venir." } : null) });
  if (!v) return null;
  if (!rencontre(v)) return { sorte: v.sorte, date: texte(v.date), participant: texte(v.participant) };
  await S.creerFichesContacts(v.participants);
  return { sorte: "rencontre", titre: nomPropre(v.nom), date: texte(v.date), projets: v.projet ? [v.projet] : [], dossiers: v.dossier ? [v.dossier] : [], participants: v.participants || [] };
};
const CATEGORIES = ["formation", "atelier", "conférence", "journée d'études", "présentation", "autre"];
// date : celle de la note du jour d'où vient le bouton « Créer un évènement » (2026-12-01).
S.formulaireEvenement = async ({ date = "" } = {}) => {
  const contacts = notesDuType("contact").map(f => nfc(f.basename)), dossiers = notesDuType("dossier").map(f => nfc(f.basename));
  const v = await dialogue({ titre: "Créer un évènement", icone: IC.evenement, bouton: "Créer",
    champs: [
      // Ordre commun des fenêtres (2026-11-26) : nom, date, classement, liens, personnes, options de création.
      champNom("Nom", "Ex. Formation Python 101"),
      { cle: "seance", type: "date", libelle: "Date", valeur: date || aujourdhui() },
      // Sections (2026-11-27) : Classement, Contacts (« Personnes » avant le 2026-12-02).
      { section: "Classement", champs: [
       { cle: "categorie", type: "liste", libelle: "Catégorie", options: CATEGORIES.map(g => [g, g.charAt(0).toUpperCase() + g.slice(1)]), valeur: CATEGORIES[0] },
       dossiers.length ? { cle: "dossier", type: "liste", libelle: "Dossier", options: [ ["", "Aucun"], ...dossiers.map(d => [d, d])], valeur: "" } : null] },
      // Module Contacts (2026-11-27) : Formateur et Organisateur deviennent la liste « Rechercher ou ajouter », plusieurs noms.
      { section: "Contacts", champs: [
       S.contactsActif() ? { cle: "formateur", type: "filtre", libelle: "Formateur", libre: true, indice: "Rechercher ou ajouter", options: optionsContacts(), valeur: [] }
       : { cle: "formateur", type: "texte", libelle: "Formateur", indice: "Nom ou organisme" },
       S.contactsActif() ? { cle: "organisateur", type: "filtre", libelle: "Organisateur", libre: true, indice: "Rechercher ou ajouter", options: optionsContacts(), valeur: [] }
       : { cle: "organisateur", type: "texte", libelle: "Organisateur", indice: "Ex. Bibliothèques, RH" }] }
    ].filter(Boolean),
    verifier: verifierNom("le nom") });
  if (!v) return null;
  const noms = x => x.map(n => nettoyer(n)).filter(Boolean).map(n => contacts.find(c => pareilCasse(c, n)) || n);
  if (Array.isArray(v.formateur)) await S.creerFichesContacts([...v.formateur, ...(v.organisateur || [])]);
  return { nom: nomPropre(v.nom), categorie: v.categorie, seance: texte(v.seance) || aujourdhui(), organisateur: Array.isArray(v.organisateur) ? noms(v.organisateur) : texte(v.organisateur).trim(),
    formateur: Array.isArray(v.formateur) ? (v.formateur.length ? { contacts: v.formateur.map(n => nettoyer(n)).filter(Boolean).map(n => contacts.find(c => pareilCasse(c, n)) || n) } : null)
      : (t => !t ? null : (c => c ? { contact: c } : { texte: t })(contacts.find(c => pareilCasse(c, t))))(texte(v.formateur).trim()),
    dossier: v.dossier || "" };
};
const IAG = ["Claude (Anthropic)", "ChatGPT (OpenAI)", "Gemini (Google)", "Copilot (Microsoft)"];
// Projet prérempli (2026-11-21) : depuis le menu +, avec une note de projet ouverte.
S.formulaireRessource = async ({ projet = "", nom = "" } = {}) => {   // nom : classement d'une note à classer (2026-11-29)
  const contacts = notesDuType("contact").map(f => nfc(f.basename)), autre = x => x.sorte === "ressource de travail";
  const v = await dialogue({ titre: "Créer une ressource", icone: IC.ressource, bouton: "Créer",
    champs: [
      { ...champNom("Nom", "Ex. Guide Transkribus"), valeur: nom },
      // Choix entre deux valeurs ou plus (2026-11-26) : une liste déroulante, dans toutes les fenêtres.
      [{ cle: "sorte", type: "liste", libelle: "Origine", valeur: "référence",
         options: [ ["référence", "Production personnelle"], ["ressource de travail", "Autre source"]] },
       { cle: "projet", type: "liste", libelle: "Projet", options: [ ["", "Aucun"], ...optionsProjets().map(o => [o.valeur, o.libelle])], valeur: projet }],
      [{ cle: "provenance", type: "liste", libelle: "Provenance", si: autre, valeur: "",
         options: [ ["", "Aucune"], ...IAG.map(x => [x, x]), ["@autre", "Autre…"]], autre: "Organisme, site ou publication" },
       { cle: "evaluation", type: "liste", libelle: "Évaluation", si: autre, valeur: "À évaluer",
         options: ["À évaluer", "Vérifié", "Retenu", "Écarté"].map(x => [x, x]) }],
      { cle: "adresse", type: "texte", libelle: "Adresse", indice: "Adresse URL" }
    ],
    verifier: verifierNom("le nom") });
  if (!v) return null;
  const travail = autre(v);
  return { nom: nomPropre(v.nom), sorte: v.sorte, projet: v.projet || "", adresse: texte(v.adresse).trim(), libelle: texte(v.libelle).trim(),
    provenance: !travail ? null : v.provenance === "@autre" ? (t => (c => c ? { contact: c } : { texte: t })(contacts.find(c => pareilCasse(c, t))))(texte(v.provenanceAutre).trim())
      : IAG.includes(v.provenance) ? { texte: v.provenance } : v.provenance ? { contact: v.provenance } : null,
    evaluation: travail ? v.evaluation || "À évaluer" : "" };
};
// Note ouverte (2026-11-21) : depuis le menu +, avec une note de projet ou de rencontre ouverte, une case cochée
// propose d'y ajouter le contact. Dans un projet, le rôle choisi est la propriété qui reçoit le lien. Les rôles sont
// dans l'ordre des propriétés de la note de projet.
const ROLES_CONTACT = [["bibliothecaire_disciplinaire", "Bibliothécaire disciplinaire"], ["demandeur", "Demandeur"], ["participants", "Participant"]];
const ORGANISATION_DEFAUT = "Université de Montréal";
// Organisation d'après le domaine d'une adresse (2026-11-27) : table commune
// « organisations_par_domaine » de Partage/Listes.md (domaines vérifiés dans les pages officielles des universités); un
// domaine couvre ses sous-domaines (mail.mcgill.ca → mcgill.ca). Sans la table, seul umontreal.ca est reconnu. Domaine
// absent : organisation vide.
const organisationDe = courriel => {
  const domaine = texte(courriel).toLowerCase().split("@")[1] || "";
  const t = listesCommunes().organisations_par_domaine;
  const table = t && typeof t === "object" && !Array.isArray(t) ? t : { "umontreal.ca": ORGANISATION_DEFAUT };
  for (let d = domaine; d.includes("."); d = d.slice(d.indexOf(".") + 1)) {
    const k = Object.keys(table).find(x => x.trim().toLowerCase() === d);
    if (k) return nfc(texte(table[k])).trim();
  }
  return "";
};
const courrielPropose = nom => {
  const x = nomPropre(texte(nom)).normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase().trim().replace(/\s+/g, ".");
  return x ? x + "@umontreal.ca" : "";
};
// Fiche de contact créée en silence (2026-11-27, module Contacts, étape 3) : pour chaque nom choisi dans une fenêtre
// qui n'a encore aucune note, une fiche dans « 5. Contacts », sans fenêtre ni avis. Organisation : Université de
// Montréal; courriel proposé d'après le nom, à vérifier (mention dans l'historique de la fiche). La propriété
// « nouveau » marque la fiche jusqu'à sa première ouverture. Le nom de l'utilisateur (réglage responsable) est exclu.
// Fichier écrit avec son contenu : Templater n'applique le modèle du dossier qu'à un fichier vide.
// Contacts en deux sous-dossiers (2026-12-01) : « Personnes » (fiches de contact, type contact) et
// « Organisations » (type organisation : adresse, membres, responsables). Les fiches existantes vont dans « Personnes ».
const DOSSIER_CONTACTS = "5. Contacts/Personnes", DOSSIER_ORGANISATIONS = "5. Contacts/Organisations";
// Bannière « À vérifier » (2026-11-27) : un bloc Portulan, affiché en bannière d'avertissement de
// Primer avec un × (Banner : dismissible quand elle ne bloque pas le travail). Le × retire le bloc et ajoute
// « fiche vérifiée » à l'historique. Remplace l'encadré [!warning|portulan], affiché en code à l'arrivée dans la fiche;
// l'encadré des fiches déjà créées reste géré plus bas (case « Fiche vérifiée »).
const BLOC_A_VERIFIER = "```portulan\nà vérifier\n```";
const TEXTE_A_VERIFIER = "Fiche créée automatiquement. L'adresse courriel est générée selon la forme courante institutionnelle de l'Université de Montréal "
  + "(voir « [Courriel institutionnel infonuagique](https://wiki.umontreal.ca/spaces/SIE/pages/127176117/Courriel+institutionnel+infonuagique) »).";
const RE_BLOC_A_VERIFIER = /^```portulan\nà vérifier\n```\n?/m;
const TEXTE_AUTRE_SOURCE = "Voir les propriétés `provenance` et `consulte`. Le contenu n'est pas vérifié tant que `evaluation` n'a pas la valeur `Vérifié`. "
  + "Un point douteux va dans la section « À vérifier ». Ailleurs, il n'apparaît jamais comme un fait.";
// Encadré « À vérifier » (2026-11-27) : en tête de la fiche, visible à l'ouverture. Cocher « Fiche
// vérifiée » le retire; l'historique de la fiche reçoit la date de la vérification.
// Texte du 2026-11-27. Métadonnée « portulan » : encadré compact (github-primer.css).
const ENCADRE_A_VERIFIER = ["> [!warning|portulan] À vérifier",
  "> Fiche créée automatiquement. L'adresse courriel est générée selon la forme courante institutionnelle de l'Université de Montréal "
  + "(voir « [Courriel institutionnel infonuagique](https://wiki.umontreal.ca/spaces/SIE/pages/127176117/Courriel+institutionnel+infonuagique) »).",
  "> - [ ] Fiche vérifiée"];   // « Veuillez valider l'information. » retirée (2026-11-27 : redondante)
const RE_A_VERIFIER = /^> \[!warning(?:\|[^\]]*)?\] À vérifier\n(?:>.*(?:\n|$))*\n?/m, RE_VERIFIEE = /^> - \[[xX]\] Fiche vérifiée/m;
S.refs.push([app.metadataCache, app.metadataCache.on("changed", (f, data) => {
  if (!(f instanceof OBS.TFile) || typeof data !== "string" || !data.includes("] À vérifier")) return;
  const m = data.match(RE_A_VERIFIER);
  if (!m || !RE_VERIFIEE.test(m[0])) return;
  app.vault.process(f, c => {
    const m2 = c.match(RE_A_VERIFIER);
    if (!m2 || !RE_VERIFIEE.test(m2[0])) return c;
    return avecJalon(c.replace(RE_A_VERIFIER, ""), "fiche vérifiée");
  }).catch(e => console.warn("Portulan, fiche vérifiée", e));
})]);
S.creerFichesContacts = async noms => {
  if (!S.contactsActif()) return [];
  const moi = nfc(texte(reglages()?.responsable || fmReglages().responsable)).trim(), creees = [];
  for (const n of noms || []) {
    const nom = nettoyer(texte(n));
    if (!nom || pareilCasse(nom, moi) || app.metadataCache.getFirstLinkpathDest(nom, "")) continue;
    try {
      await creerDossiers(DOSSIER_CONTACTS);
      // Pas de section Tâches dans une fiche de contact (2026-11-27).
      await creerFicheContact(nom, { courriel: courrielPropose(nom), organisation: ORGANISATION_DEFAUT, bloc: BLOC_A_VERIFIER });
      creees.push(nom);
    } catch (e) { console.warn("Portulan, fiche de contact « " + nom + " »", e); }
  }
  return creees;
};
// --- Liste de personnes collée (2026-11-27, outil 1) ---------------------------------------------
// Pour peupler ses contacts depuis Teams ou Outlook : une sélection qui contient plusieurs personnes ou des adresses.
// Formes reconnues : « Nom <adresse> » (ce qu'Outlook copie de « De », « À », « Cc »; guillemets facultatifs; « Nom,
// Prénom » remis en « Prénom Nom »); une adresse seule (nom tiré de l'adresse : prenom.nom → Prenom Nom, accents à
// vérifier); des noms seuls, séparés par des points-virgules ou des retours à la ligne (participants copiés de Teams).
// Formats supposés d'après l'usage courant : à confirmer sur de vrais exemples.
const RE_ADRESSE = /[A-Za-z0-9._%+'-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/;
const majuscules = m => m.split("-").map(x => x.charAt(0).toUpperCase() + x.slice(1)).join("-");   // jean-philippe → Jean-Philippe
const nomDeAdresse = a => a.split("@")[0].split(/[._]+/).filter(Boolean).map(majuscules).join(" ");
const lirePersonnes = texteBrut => {
  const res = [], vus = new Set();
  const ajouter = (nom0, courriel) => {
    let nom = texte(nom0).replace(/^["'\s]+|["'\s]+$/g, "").replace(/\s*\((?:[^()]*)\)\s*$/, "");
    if (courriel && /^[^,]+,\s*[^,]+$/.test(nom)) nom = nom.split(/,\s*/).reverse().join(" ");
    let origine = courriel ? (nom ? "complet" : "adresse") : "nom";
    if (!nom && courriel) nom = nomDeAdresse(courriel);
    nom = nettoyer(nom);
    if (!nom || !/\p{L}/u.test(nom)) return;
    const cle = (courriel || nom).toLowerCase();
    if (vus.has(cle)) return;
    vus.add(cle); res.push({ nom, courriel: (courriel || "").toLowerCase(), origine });
  };
  // Liens déjà faits (2026-11-27 : « [[A]], [[B]] » donnait une seule fiche) : un lien, une personne.
  let reste = String(texteBrut).replace(/\r/g, "").replace(/\[\[([^\]|]+)(\|[^\]]*)?\]\]/g, (m, nom) => { ajouter(nom, ""); return "\n"; });
  reste = reste.replace(/"?([^"<>;\n]*?)"?\s*<\s*([^<>\s]+@[^<>\s]+)\s*>/g, (m, nom, a) => { ajouter(nom, a); return "\n"; });
  reste = reste.replace(new RegExp(RE_ADRESSE.source, "g"), a => { ajouter("", a); return "\n"; });
  for (const seg of reste.split(/[;\n]+/)) {
    const n = seg.replace(/^[\s,\-*•·]+|[\s,]+$/g, "").trim();
    if (n && n.split(/\s+/).length <= 6) ajouter(n, "");
  }
  return res;
};
S.lirePersonnes = lirePersonnes;
// Fiche de contact créée sans fenêtre : propriétés remplies seulement; bannière selon l'origine des données (courriel
// proposé d'après le nom, ou nom tiré de l'adresse); point bleu.
const creerFicheContact = async (nom, { courriel = "", organisation = "", bloc = "" } = {}) => {
  await creerDossiers(DOSSIER_CONTACTS);
  const jour = aujourdhui();
  const entete = S.sansVides(["type: contact", "organisation: " + (organisation ? JSON.stringify(organisation) : ""), "courriel: " + courriel,
    "teams: " + (courriel ? "https://teams.microsoft.com/l/chat/0/0?users=" + courriel : ""), "creation: " + JSON.stringify(jour), "nouveau: true"].join("\n"));
  // Corps jamais vide (2026-11-27 : une fiche sans bannière ouvrait « Créer un contact ») : Templater
  // 2.27.0 (on_file_creation) applique le modèle du dossier à toute note dont le corps est vide après les propriétés;
  // annuler la fenêtre mettait ensuite la fiche à la corbeille. Une ligne vide suffisait; depuis le 2026-12-07, le corps
  // contient la section Historique, avec « Fiche créée ».
  await app.vault.create(DOSSIER_CONTACTS + "/" + nom + ".md", ["---", entete, "---", ...(bloc ? [bloc, ""] : [""]), S.historiqueCree(jour), ""].join("\n"));
};
const BLOC_A_VERIFIER_NOM = "```portulan\nà vérifier nom\n```";
const TEXTE_A_VERIFIER_NOM = "Fiche créée automatiquement. Le nom est tiré de l'adresse courriel : les accents et la forme du nom sont à vérifier.";
// --- Import vCard (2026-11-27, module Contacts, étape 6) ---------------------------------------
// Lecture d'un fichier .vcf (versions 2.1, 3.0 et 4.0; RFC 6350) : lignes repliées, échappements, QUOTED-PRINTABLE.
// Champs repris : FN (nom de la note; à défaut, prénom et nom de N), ORG (organisation; 2e partie : unité), TITLE (poste),
// EMAIL (le préféré, sinon le premier), TEL (même règle). Le reste (photo, adresse, groupes) est ignoré.
const lireVCard = brut => {
  const physiques = String(brut).replace(/^﻿/, "").replace(/\r\n?/g, "\n").split("\n");
  const lignes = [];
  for (const l of physiques) {
    const prec = lignes.length ? lignes[lignes.length - 1] : null;
    if (prec !== null && /^[ \t]/.test(l)) lignes[lignes.length - 1] = prec + l.slice(1);               // ligne repliée
    else if (prec !== null && /QUOTED-PRINTABLE/i.test(prec.split(":")[0]) && /=$/.test(prec)) lignes[lignes.length - 1] = prec.slice(0, -1) + l;
    else lignes.push(l);
  }
  const qp = (v, charset) => {
    const octets = []; for (let i = 0; i < v.length; i++) {
      if (v[i] === "=" && /^[0-9A-Fa-f]{2}$/.test(v.slice(i + 1, i + 3))) { octets.push(parseInt(v.slice(i + 1, i + 3), 16)); i += 2; }
      else octets.push(v.charCodeAt(i) & 0xff);
    }
    try { return new TextDecoder(charset || "utf-8").decode(new Uint8Array(octets)); } catch (e) { return new TextDecoder("utf-8").decode(new Uint8Array(octets)); }
  };
  const parties = v => { const r = []; let cur = "";
    for (let i = 0; i < v.length; i++) { if (v[i] === "\\" && i + 1 < v.length) { cur += v[i] + v[i + 1]; i++; } else if (v[i] === ";") { r.push(cur); cur = ""; } else cur += v[i]; }
    r.push(cur); return r; };
  const desechapper = v => v.replace(/\\([nN,;\\])/g, (m, c) => c === "n" || c === "N" ? "\n" : c).trim();
  const cartes = []; let c = null;
  for (const l of lignes) {
    const i = l.indexOf(":"); if (i < 0) continue;
    const gauche = l.slice(0, i), valeur = l.slice(i + 1), morceaux = gauche.split(";");
    const nom = morceaux[0].split(".").pop().toUpperCase(), params = morceaux.slice(1).join(";").toUpperCase();
    if (nom === "BEGIN" && /VCARD/i.test(valeur)) { c = { emails: [], tels: [] }; continue; }
    if (nom === "END" && /VCARD/i.test(valeur)) { if (c) cartes.push(c); c = null; continue; }
    if (!c) continue;
    const charset = (params.match(/CHARSET=([\w-]+)/) || [])[1];
    const v = /QUOTED-PRINTABLE/.test(params) ? qp(valeur, charset && charset.toLowerCase()) : valeur;
    const pref = /PREF/.test(params);
    if (nom === "FN") c.fn = desechapper(v);
    else if (nom === "N") { const p = parties(v).map(desechapper); c.n = [p[1], p[0]].filter(Boolean).join(" "); }
    else if (nom === "ORG") { const p = parties(v).map(desechapper).filter(Boolean); c.org = p[0] || ""; c.unite = p[1] || ""; }
    else if (nom === "TITLE") c.titre = desechapper(v);
    else if (nom === "EMAIL") c.emails[pref ? "unshift" : "push"](desechapper(v));
    else if (nom === "TEL") c.tels[pref ? "unshift" : "push"](desechapper(v).replace(/^tel:/i, ""));
  }
  return cartes.map(x => ({ nom: nettoyer(x.fn || x.n || ""), organisation: x.org || "", unite: x.unite || "", poste: x.titre || "",
    courriel: (x.emails[0] || "").replace(/^mailto:/i, ""), telephone: x.tels[0] || "" }));
};
S.lireVCard = lireVCard;
// Import : choix du fichier, aperçu (nouveaux, fiches existantes à compléter, ignorés), puis écriture. Fiche existante :
// seules ses propriétés vides sont remplies, rien n'est remplacé, et l'historique le note. Nouvelle fiche : propriétés
// remplies seulement, point bleu, bannière verte de provenance (bloc « importée »), fermée par son ×.
// Historique : « Fiche créée » à la date de l'import (2026-12-07); « Importée de … » s'y ajoute à la fermeture de la bannière.
const choisirFichier = accept => new Promise(resolve => {
  const i = document.createElement("input"); i.type = "file"; i.accept = accept;
  i.onchange = () => resolve(i.files && i.files[0] ? i.files[0] : null);
  i.click();
});
S.importerVCard = async () => {
  if (!S.contactsActif()) { avis("activer d'abord contacts_actif dans la note Réglages.", 8000); return; }
  const fichier = await choisirFichier(".vcf,text/vcard,text/x-vcard");
  if (!fichier) return;
  const cartes = lireVCard(await fichier.text());
  const vus = new Set(), nouveaux = [], existants = [], ignores = [];
  for (const k of cartes) {
    if (!k.nom || vus.has(k.nom.toLowerCase())) { ignores.push(k); continue; }
    vus.add(k.nom.toLowerCase());
    const f = app.metadataCache.getFirstLinkpathDest(k.nom, "");
    if (!f) nouveaux.push(k);
    else if (app.metadataCache.getFileCache(f)?.frontmatter?.type === "contact") existants.push([f, k]);
    else ignores.push(k);
  }
  const pl = (n, s, p) => n + " " + (n > 1 ? p : s);
  const v = await dialogue({ titre: "Importer des contacts", icone: IC.contact, bouton: "Importer",
    intro: "« " + fichier.name + " » : " + [pl(nouveaux.length, "nouveau contact", "nouveaux contacts"),
      pl(existants.length, "fiche existante à compléter", "fiches existantes à compléter"),
      ignores.length ? pl(ignores.length, "ignoré (sans nom, en double ou nom déjà pris)", "ignorés (sans nom, en double ou nom déjà pris)") : null]
      .filter(Boolean).join(" · ") + ".", champs: [] });
  if (!v || (!nouveaux.length && !existants.length)) return;
  const jour = aujourdhui(), source = nettoyer(fichier.name).replace(/\s+/g, " ");
  await creerDossiers(DOSSIER_CONTACTS);
  let crees = 0, completees = 0;
  for (const k of nouveaux) {
    const q = x => x ? JSON.stringify(x) : "";
    const entete = S.sansVides(["type: contact", "poste: " + q(k.poste), "unite: " + q(k.unite), "organisation: " + q(k.organisation),
      "courriel: " + k.courriel, "teams: " + (k.courriel ? "https://teams.microsoft.com/l/chat/0/0?users=" + k.courriel : ""),
      "telephone: " + q(k.telephone), "creation: " + JSON.stringify(jour), "nouveau: true"].join("\n"));
    try { await app.vault.create(DOSSIER_CONTACTS + "/" + k.nom + ".md", ["---", entete, "---", "```portulan\nimportée " + jour + " " + source + "\n```", "", S.historiqueCree(jour), ""].join("\n")); crees++; }
    catch (e) { console.warn("Portulan, import vCard « " + k.nom + " »", e); }
  }
  for (const [f, k] of existants) {
    let change = false;
    await app.fileManager.processFrontMatter(f, fm => {
      const mettre = (c, x) => { if (x && (fm[c] === undefined || fm[c] === null || fm[c] === "")) { fm[c] = x; change = true; } };
      mettre("organisation", k.organisation); mettre("unite", k.unite); mettre("poste", k.poste); mettre("courriel", k.courriel);
      if (k.courriel) mettre("teams", "https://teams.microsoft.com/l/chat/0/0?users=" + k.courriel);
      mettre("telephone", k.telephone);
    });
    if (change) { completees++; await app.vault.process(f, t => avecJalon(t, "fiche complétée par l'import de « " + source + " »", jour)); }
  }
  avis("" + pl(crees, "contact importé", "contacts importés") + ", " + pl(completees, "fiche complétée", "fiches complétées")
    + (ignores.length ? ", " + pl(ignores.length, "ignoré", "ignorés") : "") + ".", 8000);
};
S.formulaireContact = async ({ projet = "", rencontre = "", nom = "" } = {}) => {   // nom : classement (2026-11-29)
  // Lien avec la note ouverte (2026-11-27 : case mal placée) : pour un projet, une seule liste « Rôle dans « … » »,
  // « Aucun » pour ne pas lier, au lieu d'une case suivie d'une liste; pour une rencontre, une case seule, à la fin.
  const lier = x => projet ? !!x.role : x.lier === true;
  const v = await dialogue({ titre: "Créer une personne", icone: IC.contact, bouton: "Créer",   // « Créer un contact » avant le 2026-12-01
    champs: [{ ...champNom("Nom", "Prénom et nom", ""), valeur: nom },
      // Propriétés du contact (2026-11-26). Le courriel est proposé d'après le nom : à vérifier avant de créer.
      [{ cle: "poste", type: "texte", libelle: "Poste", indice: "Ex. Bibliothécaire" },
       { cle: "unite", type: "texte", libelle: "Unité", indice: "Ex. Faculté de droit" }],
      [{ cle: "organisation", type: "texte", libelle: "Organisation", valeur: ORGANISATION_DEFAUT },
       { cle: "courriel", type: "texte", libelle: "Courriel", aide: "Adresse proposée d'après le nom. À vérifier.", calcul: x => courrielPropose(x.nom) }],
      projet ? { cle: "role", type: "liste", libelle: "Rôle dans « " + projet + " »", valeur: "participants",
        options: [ ["", "Aucun"], ...ROLES_CONTACT.map(([valeur, libelle]) => [valeur, libelle])] } : null,
      rencontre ? { cle: "lier", type: "case", libelle: "Ajouter aux participants de « " + rencontre + " »", valeur: true } : null].filter(Boolean),
    verifier: verifierNom("le nom") });
  return v ? { nom: nomPropre(v.nom), lier: lier(v), role: v.role || "", poste: texte(v.poste).trim(), unite: texte(v.unite).trim(),
    organisation: texte(v.organisation).trim(), courriel: texte(v.courriel).trim() } : null;
};
// Organisation (2026-12-01) : nom, adresse, puis les personnes liées, comme membres ou comme
// responsables. Le lien est inscrit dans l'organisation seulement : l'organisation paraît dans les rétroliens de la
// fiche de la personne. Un nom sans fiche reçoit une fiche dans « Personnes » (S.creerFichesContacts).
S.formulaireOrganisation = async ({ nom = "" } = {}) => {
  const v = await dialogue({ titre: "Créer une organisation", icone: IC.organisation, bouton: "Créer",
    champs: [{ ...champNom("Nom", "Ex. Faculté de droit"), valeur: nom },
      { cle: "adresse", type: "texte", multiligne: true, libelle: "Adresse", indice: "Ex. 3101, chemin de la Tour, Montréal (Québec)" },
      // Même règle que les autres fenêtres (2026-12-01) : « Rechercher ou ajouter » si contacts_actif, sinon un champ
      // libre, les noms séparés par des virgules.
      { section: "Contacts", champs: ["responsables", "membres"].map(cle => {
        const libelle = cle === "membres" ? "Membres" : "Responsables";
        return S.contactsActif() ? { cle, type: "filtre", libelle, libre: true, indice: "Rechercher ou ajouter", options: optionsContacts(), valeur: [] }
          : { cle, type: "texte", libelle, indice: "Prénom et nom, séparés par des virgules" };
      }) }],
    verifier: verifierNom("le nom") });
  if (!v) return null;
  const noms = l => (Array.isArray(l) ? l : texte(l).split(",")).map(n => nettoyer(texte(n))).filter(Boolean);
  await S.creerFichesContacts([...noms(v.responsables), ...noms(v.membres)]);
  // Adresse sur plusieurs lignes (Maj + Entrée, 2026-12-02) : une propriété d'une ligne, les lignes séparées par des virgules.
  return { nom: nomPropre(v.nom), adresse: texte(v.adresse).trim().replace(/\s*\n\s*/g, ", ").replace(/,(\s*,)+/g, ","), responsables: noms(v.responsables), membres: noms(v.membres) };
};
// Note ouverte (2026-11-21) : avec une note de projet ouverte, une case non cochée propose de ranger le projet dans
// le nouveau dossier, à la place de son dossier actuel.
S.formulaireDossier = async ({ projet = "", actuel = "", nom = "" } = {}) => {   // nom : classement (2026-11-29)
  const v = await dialogue({ titre: "Créer un dossier", icone: IC.dossier, bouton: "Créer",
    champs: [{ ...champNom("Nom", "Ex. Soutien aux collections"), valeur: nom },
      projet ? { cle: "ranger", type: "case", valeur: false,
        libelle: "Ranger le projet « " + projet + " » dans ce dossier" + (actuel ? ", à la place de « " + actuel + " »" : "") } : null].filter(Boolean),
    verifier: verifierNom("le nom") });
  return v ? { nom: nomPropre(v.nom), ranger: v.ranger === true } : null;
};
// Note du jour d'une autre date (clic droit → Nouvelle note dans le journal). Toute date, passée ou à venir.
S.formulaireJour = async ({ bouton = "Ouvrir le journal" } = {}) => {   // bouton : classement (2026-11-29)
  const v = await dialogue({ titre: "Note du jour", icone: IC.noteJourCreer, bouton,
    champs: [[{ cle: "date", type: "date", libelle: "Date", requis: true, valeur: aujourdhui() }]],
    verifier: x => window.moment(texte(x.date), "YYYY-MM-DD", true).isValid() ? null : { cle: "date", message: "Choisir une date." } });
  return v ? texte(v.date) : null;
};
S.ajouterAuSuivi = async note => {
  if (!(note instanceof OBS.TFile) || note.extension !== "md") { avis("ouvrir d'abord une note de projet.", 8000); return; }
  if (horsNotes(note.path)) { avis("les dossiers Système et Portulan sont exclus du suivi.", 8000); return; }
  if (!note.path.includes("/") && ["é" + "chéances.md", "lisez-moi.md"].includes(nfc(note.path).toLowerCase())) {
    avis("« " + note.basename + " » n'est pas une note de projet.", 8000); return;
  }
  const v = await S.formulaireProjet({ note, fm: app.metadataCache.getFileCache(note)?.frontmatter || {} });
  if (!v) return;
  await app.fileManager.processFrontMatter(note, fm => {
    fm[PROP_SUIVI] = true;
    migrerSuivi(fm);
    if (!fm.type) fm.type = "projet";
    // Propriétés vides retirées (2026-11-27) : une valeur vide retire la propriété au lieu d'écrire
    // une clé sans valeur; une propriété déjà remplie et absente de la fenêtre reste.
    const mettre = (c, x) => { if (x === "" || x === null || x === undefined || (Array.isArray(x) && !x.length)) delete fm[c]; else fm[c] = x; };
    if (v.dossier) fm.dossier = [v.dossier];
    fm.etat = v.etat;
    mettre("priorite", v.priorite);
    mettre("responsable", v.responsable);
    mettre("collaborateurs_rcs", v.collaborateurs_rcs);
    if (v.bibliothecaire_disciplinaire !== undefined) mettre("bibliothecaire_disciplinaire", v.bibliothecaire_disciplinaire);
    mettre("demandeur", v.demandeur);   // 2026-12-01
    mettre("echeance", v.echeance);   // 2026-12-01
    mettre("volet", v.volet);
    mettre("secteur", v.secteur);
    fm.stats_rcs = v.stats_rcs;
    if (!("mois" in fm)) fm.mois = null;
  });
  avis("« " + note.basename + " » ajoutée au suivi.", 6000);
};

// --- Synchroniser (2026-11-05; icône du ruban et commande depuis le 2026-11-29) -----------------------
// Refait les fichiers de métadonnées, puis lance tout de suite l'envoi Git (commande « Commit-and-sync »
// du module Git) au lieu d'attendre la synchronisation aux dix minutes. Le résultat s'affiche dans une notification
// (ou sous l'ancien bouton, s'il reste dans une note Réglages).
S.resynchroniser = async cible => {
  const b = await S.toutSynchroniser();
  let msg;
  if (!b) msg = "Inscrire vos prénom et nom dans responsable, puis cocher suivi_actif.";
  else {
    msg = "Dernière synchronisation le " + aujourdhui() + " à " + window.moment().format("HH:mm") + " : "
      + (b.creee + b.modifiee + b.inchangee) + " projet(s) à jour.";
    if (b.copies) msg += " Projets reçus d'autres utilisateurs : " + b.copies + ".";
    if (b.orphelines.length) msg += " Fichiers de métadonnées sans note de projet : " + b.orphelines.join(", ").replace(/\.+$/, "") + ".";
    if (app.commands?.commands?.["obsidian-git:push"]) app.commands.executeCommandById("obsidian-git:push");
    ecrireMemoire("portulan.resynchro", msg);
  }
  if (cible) cible.setText(msg); else avis("" + msg, 10000);
};

// === Rencontres en duo (2026-11-05) ====================================================
// Chaque rencontre réunit la gestionnaire (« gestionnaire » dans Listes) et un participant.
// Chacun écrit sa note dans son coffre. La note se partage d'elle-même (2026-11-07) :
// elle est chiffrée pour les deux seules personnes du duo (RSA-OAEP et AES-GCM, fonctions de
// chiffrement d'Obsidian) et déposée dans Partage/Duos, sous un nom opaque. Ensuite, chaque
// modification part d'elle-même (2026-11-05). Les notes de l'autre s'affichent dans votre note,
// dans la section « Notes reçues de X », remplacée à chaque réception. Plus de note commune séparée.
// Clé privée : Portulan/Machines/.cle-privee.json, dans le coffre, jamais envoyée à GitHub.
// Clé publique : Équipe/Membres/<Prénom Nom>/.cle-publique.json.
// Reprise : quand la clé d'une personne change, l'autre membre du duo chiffre de nouveau ses notes
// partagées pour la nouvelle clé, dans les mêmes fichiers.
const DOSSIER_DUOS = DOSSIER_DEPOT + "/Duos";
const CLE_PRIVEE = "Portulan/Machines/.cle-privee.json";
const NOM_CLE_PUBLIQUE = ".cle-publique.json";
const TYPE_DUO = "rencontre en duo", TYPE_COMMUNE = "rencontre en duo commune";
const sub = window.crypto.subtle;
const enB64 = buf => { let s = ""; for (const o of new Uint8Array(buf)) s += String.fromCharCode(o); return btoa(s); };
const deB64 = b => Uint8Array.from(atob(b), c => c.charCodeAt(0));
const RSA = { name: "RSA-OAEP", hash: "SHA-256" };
const empreinte = async jwk => enB64(await sub.digest("SHA-256", new TextEncoder().encode(jwk.n))).slice(0, 16);
const cleRencontre = (g, c, d) => nfc(g) + "|" + nfc(c) + "|" + d;
S.parties = S.parties || new Map();      // clé de rencontre → { auteur → contenu déchiffré }
S.duosLus = S.duosLus || new Map();      // fichier → date de modification déjà lue

const gestionnaire = () => nfc(texte(listesCommunes().gestionnaire));
const maCle = async cfg => {
  const a = app.vault.adapter;
  let paire = null;
  if (await a.exists(CLE_PRIVEE)) { try { paire = JSON.parse(await a.read(CLE_PRIVEE)); } catch (e) { paire = null; } }
  if (!paire || !paire.privee || !paire.publique) {
    const k = await sub.generateKey({ ...RSA, modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]) }, true, ["encrypt", "decrypt"]);
    paire = { privee: await sub.exportKey("jwk", k.privateKey), publique: await sub.exportKey("jwk", k.publicKey), date: aujourdhui() };
    await a.write(CLE_PRIVEE, JSON.stringify(paire));
  }
  // Clé publique dans le dossier de l'utilisateur, si elle manque ou diffère.
  const chemin = DOSSIER_MEMBRES + "/" + cfg.responsable + "/" + NOM_CLE_PUBLIQUE;
  const voulue = JSON.stringify({ nom: cfg.responsable, cle: paire.publique, empreinte: await empreinte(paire.publique) }, null, 2);
  if (!(await a.exists(DOSSIER_MEMBRES + "/" + cfg.responsable))) await a.mkdir(DOSSIER_MEMBRES + "/" + cfg.responsable);
  // Clé nouvelle ou changée : envoyée tout de suite à GitHub (2026-11-05), pour que l'autre membre du duo
  // puisse chiffrer pour elle sans attendre l'envoi automatique de Git, aux dix minutes.
  if (!(await a.exists(chemin)) || (await a.read(chemin)) !== voulue) { await premierPull(); await a.write(chemin, voulue); envoyerGit(); }
  return paire;
};
const clesPubliques = async () => {
  const a = app.vault.adapter, res = {};
  if (!(await a.exists(DOSSIER_MEMBRES))) return res;
  for (const d of (await a.list(DOSSIER_MEMBRES)).folders) {
    const f = d + "/" + NOM_CLE_PUBLIQUE;
    if (!(await a.exists(f))) continue;
    try { const o = JSON.parse(await a.read(f)); res[nfc(o.nom)] = o; } catch (e) { /* clé illisible : ignorée */ }
  }
  return res;
};
const chiffrer = async (contenu, destinataires) => {
  const aes = await sub.generateKey({ name: "AES-GCM", length: 256 }, true, ["encrypt", "decrypt"]);
  const brute = await sub.exportKey("raw", aes);
  const iv = window.crypto.getRandomValues(new Uint8Array(12));
  const donnees = await sub.encrypt({ name: "AES-GCM", iv }, aes, new TextEncoder().encode(JSON.stringify(contenu)));
  const cles = [];
  for (const jwk of destinataires) cles.push(enB64(await sub.encrypt(RSA, await sub.importKey("jwk", jwk, RSA, false, ["encrypt"]), brute)));
  return JSON.stringify({ v: 1, cles, iv: enB64(iv), donnees: enB64(donnees) });
};
const dechiffrer = async (enveloppe, privee) => {
  const e = JSON.parse(enveloppe);
  const cle = await sub.importKey("jwk", privee, RSA, false, ["decrypt"]);
  for (const c of e.cles || []) {
    let brute;
    try { brute = await sub.decrypt(RSA, cle, deB64(c)); } catch (err) { continue; }   // pas pour cette clé
    const aes = await sub.importKey("raw", brute, { name: "AES-GCM" }, false, ["decrypt"]);
    return JSON.parse(new TextDecoder().decode(await sub.decrypt({ name: "AES-GCM", iv: deB64(e.iv) }, aes, deB64(e.donnees))));
  }
  return null;
};
const deposer = async (contenu, destinataires, nom, dossier = DOSSIER_DUOS) => {
  await premierPull();   // dossier commun récupéré d'abord (2026-12-08)
  const a = app.vault.adapter;
  if (!(await a.exists(dossier))) await a.mkdir(dossier);
  const fichier = dossier + "/" + (nom || window.crypto.randomUUID()) + ".json";
  await a.write(fichier, await chiffrer(contenu, destinataires));
  return fichier.split("/").pop().replace(/\.json$/, "");
};

// Dossier des notes de rencontre : « Rencontres » du journal s'il existe, sinon « Rencontres en duo ».
const dossierRencontres = () => {
  const d = app.vault.getAllLoadedFiles().find(f => f instanceof OBS.TFolder && /^0\. journal\/rencontres$/i.test(nfc(f.path)));
  return d ? d.path : (trouver("Rencontres en duo") instanceof OBS.TFolder ? "Rencontres en duo" : "Rencontres");   // « Rencontres » : duos et réunions RCS (2026-11-07)
};
// Rencontres avec les notes du jour (2026-11-11) : une rencontre, un duo ou une réunion RCS va dans le dossier du
// note du jour de sa date, selon le module Notes quotidiennes, par exemple 0. Journal/2026/2026-11. Les noms commencent
// par la date : notes du jour et rencontres se suivent. Sans dossier de notes du jour : « Rencontres », par année
// et par mois, comme avant. Le modèle Rencontre s'en sert aussi (S.dossierDuJour).
const dossierDuJour = jour => {
  const jp = app.internalPlugins?.getPluginById?.("daily-notes"), opts = jp?.instance?.options || {};
  const dossier = texte(opts.folder).replace(/^\/+|\/+$/g, "");
  if (!jp || jp.enabled === false || !dossier) return dossierRencontres() + "/" + jour.slice(0, 4) + "/" + jour.slice(0, 7);
  const chemin = dossier + "/" + window.moment(jour, "YYYY-MM-DD").format(opts.format || "YYYY-MM-DD");
  return chemin.slice(0, chemin.lastIndexOf("/"));
};
S.dossierDuJour = dossierDuJour;
// Notes de l'autre personne, côte à côte avec les vôtres (choix du 2026-11-05) : dans chaque section,
// sous votre texte, un bloc cité qui commence par « > **Prénom Nom** ». Portulan remplace ces blocs à
// chaque réception; vous écrivez au-dessus d'eux. Une section que vous n'avez pas est ajoutée à la fin.
// Les premiers essais mettaient tout dans une section « Notes reçues de X » (ou « Notes de X »), à la fin :
// elle est retirée à la réception suivante.
const MARQUE_RECUES = "%" + "% notes reçues : mises à jour par Portulan, ne pas écrire ici %" + "%";   // premiers essais seulement
const echapper = t => t.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
const debutRecues = (corps, autre) => {
  const i = corps.indexOf(MARQUE_RECUES);
  if (i >= 0) { const h = corps.lastIndexOf("\n## ", i); return h >= 0 ? h + 1 : i; }
  const m = corps.match(new RegExp("^## Notes (reçues )?de " + echapper(autre) + "[ \\t]*$", "m"));
  return m ? m.index : -1;
};
// Bloc reçu : encadré « > [!note|portulan-recu] **Nom** · date » (2026-11-05, présentation Primer), ou bloc
// cité « > **Nom** (reçu le …) » des premiers essais.
// Bloc reçu, non modifiable (2026-11-06) : un bloc de code « portulan-recu » que Portulan dessine (nom, date,
// texte) et qui ne passe pas en mode d'édition au clic. Première ligne : « Nom · date ».
// Formats des premiers essais, encore reconnus : encadré « > [!note|portulan-recu] **Nom** · date » et
// bloc cité « > **Nom** (reçu le …) ».
const CLOTURE_RECU = "````";
const reCite = autre => new RegExp("\\n*^> (?:\\[!note\\|portulan-recu\\] )?\\*\\*" + echapper(autre) + "\\*\\*.*\\n?(?:^>.*\\n?)*", "gm");
// En-tête du bloc : le nom seul (2026-11-06; « Nom · date » avant, encore reconnu).
const reBlocRecu = autre => new RegExp("\\n*^````portulan-recu[ \\t]*\\n" + echapper(autre) + "(?: · [^\\n]*)?[ \\t]*\\n[\\s\\S]*?^````[ \\t]*(?:\\n|$)", "gm");
const aRecu = (corps, autre) => new RegExp("^````portulan-recu[ \\t]*\\n" + echapper(autre) + "(?: · [^\\n]*)?[ \\t]*$", "m").test(corps) || reCite(autre).test(corps);
// Retire les notes reçues (blocs reçus, anciens blocs cités et ancienne section de fin).
const sansRecues = (corps, autre) => {
  const d = debutRecues(corps, autre);
  return (d >= 0 ? corps.slice(0, d) : corps).replace(reBlocRecu(autre), "\n").replace(reCite(autre), "\n");
};
// Texte propre de la note : sans propriétés, sans bloc portulan, sans les notes reçues.
const textePropre = (corps, autre) => sansRecues(corps, autre).replace(/^---\n[\s\S]*?\n---\n?/, "")
  .replace(/^```portulan[ \t]*\n[\s\S]*?^```[ \t]*\n?/gm, "").trim();
const estVide = t => !String(t).replace(/^\s*(?:[-*+]\s*)?(?:\[.\]|☐|☑)?\s*$/gm, "").trim();
const sections = (corps, autre) => {
  const res = [];
  const morceaux = textePropre(corps, autre).split(/^## (.+)$/m);
  // Texte écrit avant le premier titre : envoyé dans « Agenda » (« Agenda et notes » avant le 2026-11-30), comme le texte sans
  // titre d'une note de projet va dans « Notes ».
  // Puces vides retirées du texte envoyé (2026-11-08) : les titres de projet sans détail restent.
  const net = t => t.replace(/^[ \t]*[-*+][ \t]*$/gm, "").replace(/\n{3,}/g, "\n\n").trim();
  if (!estVide(morceaux[0])) res.push(["Agenda", net(morceaux[0])]);
  for (let i = 1; i < morceaux.length; i += 2) if (!estVide(morceaux[i + 1])) res.push([morceaux[i].trim(), net(morceaux[i + 1])]);
  return res;
};
// Place les notes reçues dans les sections de la note, pour un ou plusieurs auteurs (rencontre en duo,
// note de projet). recus : [ [auteur, { envoye, sections }] ], dans l'ordre d'affichage. Retourne le texte.
const placerRecuesMulti = (corps, recus) => {
  const noms = recus.map(([x]) => x);
  // Sections qui contenaient des notes reçues : si elles se retrouvent sans aucun texte (section ajoutée
  // par Portulan pour un autre membre), leur titre est retiré aussi.
  const avecCite = new Set();
  let titre = null;
  let prec = "";
  for (const l of corps.split("\n")) {
    const m = l.match(/^## (.+)$/);
    if (m) titre = m[1].trim();
    else if (titre && noms.some(x => l.startsWith("> **" + x + "**") || l.startsWith("> [!note|portulan-recu] **" + x + "**")
      || (prec.startsWith("````portulan-recu") && (l.trim() === x || l.startsWith(x + " · "))))) avecCite.add(titre);
    prec = l;
  }
  let base = corps;
  for (const x of noms) base = sansRecues(base, x);
  const dc = typeof debutCollab === "function" ? debutCollab(base) : -1;   // ancienne section des projets
  if (dc >= 0) base = base.slice(0, dc);
  base = base.replace(/(?:\n[ \t]*)*$/, "") + "\n";
  for (const t of avecCite) base = base.replace(new RegExp("^## " + echapper(t) + "[ \\t]*\\n(?:[ \\t]*\\n)*(?=^## |(?![\\s\\S]))", "m"), "");
  const entete = enteteDe(base);
  const lignes = base.slice(entete.length).split("\n");
  const titres = [];   // [index de ligne, titre]
  lignes.forEach((l, i) => { const m = l.match(/^## (.+)$/); if (m) titres.push([i, m[1].trim().toLowerCase()]); });
  // Présentation de document, pas de conversation (2026-11-05, principes Primer) : un encadré par personne,
  // le nom et la date de la dernière version, sans l'heure.
  const cite = (x, p, contenu) => ["````portulan-recu", x,
    contenu.replace(/^`{4,}/gm, m => m.replace(/`/g, "'")), CLOTURE_RECU].join("\n");
  const ajouts = new Map(), aLaFin = new Map();   // ligne de titre → blocs; titre absent → blocs
  for (const [x, p] of recus) for (const [t, brut] of p.sections || []) {
    // Texte rendu sans effet d'abord (requêtes, intégrations retirées), puis section vide ignorée (2026-11-05).
    const contenu = assainir(brut || "").trim();
    if (estVide(contenu)) continue;
    const s = titres.find(([, y]) => y === t.toLowerCase());
    if (s) ajouts.set(s[0], (ajouts.get(s[0]) || []).concat(cite(x, p, contenu)));
    else aLaFin.set(t, (aLaFin.get(t) || []).concat(cite(x, p, contenu)));
  }
  // Insertion à la fin de chaque section (avant le titre suivant), de la dernière à la première.
  const fins = titres.map(([i], k) => [i, k + 1 < titres.length ? titres[k + 1][0] : lignes.length]);
  for (const [i, fin] of fins.reverse()) {
    if (!ajouts.has(i)) continue;
    let j = fin;
    while (j > i + 1 && !lignes[j - 1].trim()) j--;   // après la dernière ligne écrite de la section
    // Espacement (2026-11-05) : le bloc cité suit directement le texte, sans ligne vide, comme les lignes
    // d'une section; une ligne vide sépare seulement deux blocs (sinon ils se fondraient en un seul).
    lignes.splice(j, fin - j, (j === i + 1 ? "\n" : "") + ajouts.get(i).join("\n\n"));   // lignes vides de fin de section retirées
  }
  let texte = lignes.join("\n").replace(/\n{3,}/g, "\n\n").replace(/(?:\n[ \t]*)*$/, "") + "\n";
  // Section ajoutée : même présentation que les autres (titre, une ligne vide où écrire, puis les blocs cités; 2026-11-30).
  if (aLaFin.size) texte = texte.replace(/(?:\n[ \t]*)*$/, "") + "\n" + [...aLaFin].map(([t, b]) => "## " + t + "\n\n" + b.join("\n\n")).join("\n") + "\n";
  return entete + texte;
};
const placerRecues = (corps, autre, p) => placerRecuesMulti(corps, [ [autre, p] ]);
// Texte d'une note de projet reçu : découpé en sections; le texte avant le premier titre va dans « Notes ».
const sectionsDe = t => {
  const morceaux = String(t || "").split(/^## (.+)$/m), res = [];
  if (!estVide(morceaux[0])) res.push(["Notes", morceaux[0].trim()]);
  for (let i = 1; i < morceaux.length; i += 2) res.push([morceaux[i].trim(), (morceaux[i + 1] || "").trim()]);
  return res;
};
// Empreinte du texte envoyé : évite de renvoyer un texte inchangé.
const empreinteTexte = t => { let h = 5381; for (let i = 0; i < t.length; i++) h = ((h << 5) + h + t.charCodeAt(i)) | 0; return String(h); };
const lireEnvois = () => { try { return JSON.parse(lireMemoire("portulan.envoisDuo") || "{}"); } catch (e) { return {}; } };
const noterEnvoi = (chemin, t) => { const e = lireEnvois(); e[chemin] = empreinteTexte(t); ecrireMemoire("portulan.envoisDuo", JSON.stringify(e)); };
// Envoi Git immédiat (commande « Commit-and-sync » du module Git) et récupération immédiate (« Pull »).
const envoyerGit = () => { if (app.commands?.commands?.["obsidian-git:push"]) app.commands.executeCommandById("obsidian-git:push"); };
const recupererDuos = () => {
  const lire = () => {
    S.lireDuos().catch(e => console.error("Portulan, duos", e));
    if (S.lireProjets) S.lireProjets().catch(e => console.error("Portulan, projets", e));
    if (S.lireEquipe) S.lireEquipe().catch(e => console.error("Portulan, notes communes", e));
    if (S.lireReunions) S.lireReunions().catch(e => console.error("Portulan, réunion RCS", e));
  };
  if (Date.now() - (S.dernierPull || 0) > 25 * 1000 && app.commands?.commands?.["obsidian-git:pull"]) {
    S.dernierPull = Date.now();
    app.commands.executeCommandById("obsidian-git:pull");
    setTimeout(lire, 8000); setTimeout(lire, 20000);
  }
  lire();
};
// Participant d'un duo (2026-11-30) : propriété « participants », une seule personne, choisie dans l'équipe interne.
const participantDe = fm => nfc(nomSimple(liste(fm.participants)[0] ?? "")).trim();
const autreDe = (cfg, fm) => cfg.responsable === nfc(texte(fm.gestionnaire)) ? participantDe(fm) : nfc(texte(fm.gestionnaire));

// Note de rencontre : créée par « duo chef·fe », ou à la réception des notes de l'autre (2026-11-05).
const creerNoteDuo = async (cfg, g, participant, jour) => {
  const autre = cfg.responsable === g ? participant : g;
  const dossier = await creerDossiers(dossierDuJour(jour));   // avec les notes du jour (2026-11-11)
  const nom = jour + " " + prenom(autre);   // la date et le prénom (2026-12-05; « AAAA-MM-JJ duo avec ‹Prénom› » avant)
  const existante = trouver(dossier + "/" + nom + ".md");
  if (existante instanceof OBS.TFile) return existante;
  return await app.vault.create(dossier + "/" + nom + ".md", [
    "---", "type: " + TYPE_DUO, "date: " + jour, "avec: " + JSON.stringify(autre),
    "gestionnaire: " + JSON.stringify(g), "participants:", "  - " + JSON.stringify(participant), "partage:", "---",
    // Bouton en haut de la note, comme « créer » dans la note du jour : les boutons de Portulan sont
    // toujours au même endroit (2026-11-05).
    "```portulan", "partager", "```",
    // Trois sections dans les deux notes, toutes partagées (2026-11-30) : Agenda, Projets en cours, Notes.
    // Projets en cours : un titre par projet en cours du participant, dans sa note; une ligne vide chez la gestionnaire, ou
    // sans projet. Les projets de la gestionnaire n'y sont jamais générés. Ni puce vide (2026-11-30).
    "## Agenda", "",
    "## Projets en cours", ...(cfg.responsable === g || !projetsEnCours(participant).length ? [""] : projetsEnCours(participant).flatMap(n => ["### " + n, ""])),
    "## Notes", "",
    ""
  ].join("\n"));
};

// Duos à venir déjà commencés d'une gestionnaire avec les participants nommés, en ordre de date.
const duosAVenir = (g, noms) => {
  const fmDe = f => app.metadataCache.getFileCache(f)?.frontmatter;
  return [...new Map(app.vault.getMarkdownFiles().map(fmDe).filter(fm => fm && fm.type === TYPE_DUO
    && nfc(texte(fm.gestionnaire)) === g && noms.includes(participantDe(fm)) && dateISO(fm.date) >= aujourdhui())
    .map(fm => [dateISO(fm.date) + "|" + participantDe(fm), { date: dateISO(fm.date), participant: participantDe(fm) }])).values()]
    .sort((a, b) => a.date.localeCompare(b.date) || a.participant.localeCompare(b.participant, "fr"));
};
// Avec une date (2026-11-26) : la fenêtre « Créer une rencontre » l'a déjà demandée, aucune fenêtre ne s'ouvre.
S.nouvelleRencontre = async ({ date = "", participant: participantChoisi = "" } = {}) => {
  const cfg = reglages();
  if (!cfg) { avis("inscrire vos prénom et nom dans la note Réglages, puis cocher suivi_actif.", 10000); return; }
  const g = gestionnaire();
  if (!g) { avis("la note « Réglages communs » ne nomme pas de gestionnaire.", 10000); return; }
  // Une seule fenêtre (2026-11-11). Les duos à venir déjà commencés d'abord (créés par vous, ou reçus de l'autre
  // personne); choisir l'un d'eux ouvre sa note. La gestionnaire choisit aussi le participant, sous « Autre date ».
  const estGestionnaire = cfg.responsable === g;
  const noms = estGestionnaire ? equipeInterne().filter(n => n !== g) : [cfg.responsable];
  if (!noms.length) { avis("la note « Réglages communs » ne nomme personne dans l'équipe interne.", 10000); return; }
  const commences = duosAVenir(g, noms);
  const choix = dateISO(date) ? { date: dateISO(date), choix: "@autre", participant: participantChoisi || noms[0] } : await choisirDate({
    titre: estGestionnaire ? "Duo" : "Duo avec " + prenom(g),
    commencees: commences.map(c => ({ valeur: c.date + "|" + c.participant, date: c.date, aide: estGestionnaire ? "Avec " + c.participant + " · déjà commencé" : "Déjà commencé" })),
    champs: estGestionnaire ? [{ cle: "participant", type: "liste", libelle: "Participant", options: noms.map(n => [n, n]), valeur: noms[0] }] : []
  });
  if (!choix) return;
  const jour = choix.date;
  const participant = !estGestionnaire ? cfg.responsable : choix.choix === "@autre" ? nfc(texte(choix.participant)) : choix.choix.split("|")[1];
  await ouvrir(noteDuo(cleRencontre(g, participant, jour), TYPE_DUO) || await creerNoteDuo(cfg, g, participant, jour));
};

// Envoi de votre partie : chiffrée pour les deux seules personnes du duo, dans un fichier qui garde
// le même nom d'un envoi à l'autre (propriété partage_id).
const envoyerRencontre = async (cfg, note) => {
  const fm = app.metadataCache.getFileCache(note)?.frontmatter || {};
  const g = nfc(texte(fm.gestionnaire)), c = participantDe(fm), d = dateISO(fm.date), autre = autreDe(cfg, fm);
  const cles = await clesPubliques();
  // L'autre personne n'a pas encore de clé (version de Portulan sans partage) : le partage est activé
  // quand même; la note lui est envoyée dès que sa clé arrive (lecture de chaque minute). Même
  // fonctionnement que les notes de projet (2026-11-05).
  if (!cles[autre]) {
    if (!texte(fm.partage)) await app.fileManager.processFrontMatter(note, f => { f.partage = aujourdhui(); ordonner(f, ORDRE_DUO); });
    return null;
  }
  const corps = await app.vault.read(note);
  const paire = await maCle(cfg);
  const contenu = { v: 1, rencontre: { gestionnaire: g, participant: c, date: d }, auteur: cfg.responsable,
                    envoye: new Date().toISOString(), sections: sections(corps, autre) };
  const id = await deposer(contenu, [paire.publique, cles[autre].cle], texte(fm.partage_id) || null);
  noterEnvoi(note.path, textePropre(corps, autre));
  S.dernierEnvoi.set(note.path, Date.now());
  if (!texte(fm.partage) || texte(fm.partage_id) !== id)
    await app.fileManager.processFrontMatter(note, f => { if (!texte(f.partage)) f.partage = aujourdhui(); f.partage_id = id; ordonner(f, ORDRE_DUO); });
  envoyerGit();
  return null;
};
S.dernierEnvoi = S.dernierEnvoi || new Map();
// Bouton partager : un seul clic active le partage de la note. Retourne vrai si le partage est fait.
S.partagerRencontre = async (note, cible) => {
  const dire = (m, ms) => { if (cible) cible.setText(m); else avis("" + m, ms); };
  const cfg = reglages();
  const fm = note instanceof OBS.TFile ? app.metadataCache.getFileCache(note)?.frontmatter : null;
  if (!cfg || !fm || fm.type !== TYPE_DUO) { dire("Ouvrir une note de duo, puis recommencer.", 8000); return false; }
  const erreur = await envoyerRencontre(cfg, note);
  if (erreur) { dire(erreur, 10000); return false; }
  return true;
};
// Partage automatique (2026-11-07) : une note de duo, et une note de projet qui a des
// collaborateurs RCS (la vôtre ou la copie reçue), se partagent d'elles-mêmes avec les autres membres.
// Travailler ensemble, c'est se lire : plus de case à cocher. Une note de projet qui n'a plus de
// collaborateur RCS cesse d'être envoyée (les autres gardent la dernière version reçue).
S.premierEnvoi = S.premierEnvoi || new Set();
const suivrePartage = async f => {
  if (!(f instanceof OBS.TFile) || f.extension !== "md") return;
  const cfg = reglages(), fm = app.metadataCache.getFileCache(f)?.frontmatter;
  if (!cfg || !fm) return;
  const duo = fm.type === TYPE_DUO, projet = !duo && infoProjet(cfg, f);
  if ((duo || projet) && !texte(fm.partage)) {
    // Un seul premier envoi à la fois par note (2026-11-07) : l'ouverture et la modification d'une note
    // arrivent ensemble, et deux envois encore sans partage_id déposeraient deux fichiers.
    if (S.premierEnvoi.has(f.path) || Date.now() - (S.dernierEnvoi.get(f.path) || 0) < 30 * 1000) return;
    S.premierEnvoi.add(f.path);
    try { await (duo ? envoyerRencontre(cfg, f) : envoyerProjet(cfg, f)); } finally { S.premierEnvoi.delete(f.path); }
  }
  else if (!duo && !projet && fm.type === "projet" && texte(fm.partage)) await app.fileManager.processFrontMatter(f, x => { x.partage = null; });
};
S.refs.push([app.metadataCache, app.metadataCache.on("changed", f => { suivrePartage(f).catch(e => console.error("Portulan, partage", e)); })]);
S.refs.push([app.workspace, app.workspace.on("file-open", f => { suivrePartage(f).catch(e => console.error("Portulan, partage", e)); })]);
// Après le premier partage, chaque modification de votre texte part d'elle-même : 10 secondes après la
// dernière frappe, et au plus un envoi aux 30 secondes par note (synchronisation la plus rapide, 2026-11-05).
const planifierEnvoi = f => {
  if (!(f instanceof OBS.TFile) || f.extension !== "md") return;
  const fm = app.metadataCache.getFileCache(f)?.frontmatter;
  if (!fm || fm.type !== TYPE_DUO || !texte(fm.partage)) return;
  const cle = "envoi:" + f.path;
  clearTimeout(S.minuteries[cle]);
  const attente = Math.max(10 * 1000, (S.dernierEnvoi.get(f.path) || 0) + 30 * 1000 - Date.now());
  S.minuteries[cle] = setTimeout(async () => {
    delete S.minuteries[cle];
    try {
      const cfg = reglages();
      if (!cfg) return;
      const propre = textePropre(await app.vault.read(f), autreDe(cfg, app.metadataCache.getFileCache(f)?.frontmatter || {}));
      if (lireEnvois()[f.path] === empreinteTexte(propre)) return;   // texte inchangé : rien à envoyer
      await envoyerRencontre(cfg, f);
    } catch (e) { console.error("Portulan, envoi duo", e); }
  }, attente);
};
S.refs.push([app.metadataCache, app.metadataCache.on("changed", f => planifierEnvoi(f))]);
// Ouverture d'une note de rencontre : récupération immédiate des dernières notes. Tant qu'une note de
// rencontre est à l'écran, nouvelle récupération aux 30 secondes (2026-11-05). Aucun avis.
// Note partagée à l'écran : rencontre en duo, ou note de projet déjà partagée (2026-11-05).
const estDuo = f => f instanceof OBS.TFile && (app.metadataCache.getFileCache(f)?.frontmatter?.type === TYPE_DUO
  || !!texte(app.metadataCache.getFileCache(f)?.frontmatter?.partage));
S.refs.push([app.workspace, app.workspace.on("file-open", f => {
  if (!estDuo(f)) return;
  recupererDuos();
  if (app.metadataCache.getFileCache(f)?.frontmatter?.type === TYPE_DUO) corrigerPartager(f).catch(e => console.error("Portulan, bouton", e));
})]);
if (S.minuterieDuoOuvert) clearInterval(S.minuterieDuoOuvert);
S.minuterieDuoOuvert = setInterval(() => { if (estDuo(app.workspace.getActiveFile())) recupererDuos(); }, 30 * 1000);

const noteDuo = (cle, type) => app.vault.getMarkdownFiles().find(f => {
  const fm = app.metadataCache.getFileCache(f)?.frontmatter;
  return fm && fm.type === type && cleRencontre(texte(fm.gestionnaire), participantDe(fm), dateISO(fm.date)) === cle;
});
// Marqueur « nouveau » dans l'explorateur de fichiers (2026-11-05) : un point à côté d'une note où
// Portulan vient d'écrire du contenu reçu (notes d'un duo ou d'un projet, projet reçu ou mis à jour), et
// à côté de ses dossiers parents. Le point disparaît à l'ouverture de la note. Liste gardée sur l'appareil.
const lireNonLus = () => { try { return new Set(JSON.parse(lireMemoire("portulan.nonLus") || "[]")); } catch (e) { return new Set(); } };
const ecrireNonLus = n => { ecrireMemoire("portulan.nonLus", JSON.stringify([...n])); S.afficherNouveaux(); };
S.marquerNouveau = f => {
  if (!(f instanceof OBS.TFile) || app.workspace.getActiveFile() === f) return;   // déjà à l'écran
  const n = lireNonLus(); n.add(f.path); ecrireNonLus(n);
};
// Propriété « nouveau » (2026-11-27, module Contacts, étape 5) : une note où elle vaut true porte aussi le point,
// sur tous les appareils, puisque la propriété est synchronisée. Elle est retirée à la première ouverture de la note.
// Liste tenue à jour par les évènements du cache des métadonnées, pour ne pas relire tout le coffre.
const marquees = S.notesMarquees = new Set();
// Retrait différé (2026-11-27) : modifier la note à son ouverture affichait l'encadré « À vérifier » en code.
// Le point disparaît à l'ouverture; la propriété est retirée quand une autre note est ouverte.
const aRetirer = new Set();
const suivreMarque = (f, cache) => {
  if (!(f instanceof OBS.TFile) || aRetirer.has(f.path)) return;
  if ((cache || app.metadataCache.getFileCache(f))?.frontmatter?.nouveau === true) marquees.add(f.path); else marquees.delete(f.path);
};
for (const f of app.vault.getMarkdownFiles()) suivreMarque(f);
S.refs.push([app.metadataCache, app.metadataCache.on("changed", (f, _d, cache) => suivreMarque(f, cache))]);
S.refs.push([app.metadataCache, app.metadataCache.on("resolved", () => { for (const f of app.vault.getMarkdownFiles()) suivreMarque(f); })]);
S.afficherNouveaux = () => {
  const n = new Set([...lireNonLus(), ...marquees]), dossiers = new Set();
  for (const p of n) { const morceaux = p.split("/"); for (let i = 1; i < morceaux.length; i++) dossiers.add(morceaux.slice(0, i).join("/")); }
  for (const el of partout(".nav-file-title[data-path], .nav-folder-title[data-path]")) {
    const chemin = el.getAttribute("data-path");
    el.classList.toggle("portulan-nouveau", n.has(chemin) || (el.classList.contains("nav-folder-title") && dossiers.has(chemin)));
  }
};
S.refs.push([app.workspace, app.workspace.on("file-open", f => {
  for (const chemin of [...aRetirer]) {
    if (f instanceof OBS.TFile && f.path === chemin) continue;
    aRetirer.delete(chemin);
    const g = trouver(chemin);
    if (g instanceof OBS.TFile) app.fileManager.processFrontMatter(g, fm => { delete fm.nouveau; }).catch(e => console.warn("Portulan, propriété nouveau", e));
  }
  if (!(f instanceof OBS.TFile)) return;
  const n = lireNonLus();
  if (n.delete(f.path)) ecrireNonLus(n);
  if (app.metadataCache.getFileCache(f)?.frontmatter?.nouveau === true) { aRetirer.add(f.path); marquees.delete(f.path); S.afficherNouveaux(); }
})]);
S.refs.push([app.vault, app.vault.on("rename", (f, ancien) => {
  if (marquees.delete(ancien)) marquees.add(f.path);
  const n = lireNonLus();
  if (n.delete(ancien)) { n.add(f.path); ecrireNonLus(n); }
})]);
S.refs.push([app.vault, app.vault.on("delete", f => {
  marquees.delete(f.path);
  const n = lireNonLus();
  if (n.delete(f.path)) ecrireNonLus(n);
})]);
S.refs.push([app.workspace, app.workspace.on("layout-change", () => S.afficherNouveaux())]);
// L'explorateur redessine ses lignes (dossier ouvert, tri) : le marqueur est réappliqué chaque seconde et demie.
if (S.minuterieNouveaux) clearInterval(S.minuterieNouveaux);
S.minuterieNouveaux = setInterval(() => S.afficherNouveaux(), 1500);
// Curseur sur un bloc ```portulan``` (le bloc s'afficherait en code) : déplacé hors du bloc. Sert à
// l'ouverture d'une note et après l'ajout d'un bouton dans la note ouverte (2026-11-05).
// Début de la deuxième ligne sous le bloc (2026-12-01), et non plus fin de la note : l'éditeur fait défiler la vue jusqu'au
// curseur, et un journal long s'ouvrait sur son bas. La ligne qui suit le bloc compte encore comme « sur le bloc ».
// Fin de la note seulement si cette ligne n'existe pas ou fait partie d'un autre bloc.
S.curseurHorsBloc = fichier => {
  const vue = app.workspace.getActiveViewOfType(OBS.MarkdownView);
  if (!vue || vue.file !== fichier || vue.getMode() !== "source") return;
  const ed = vue.editor, ligne = ed.getCursor().line, n = ed.lineCount(), blocs = [];
  for (let i = 0, debut = -1; i < n; i++) {
    const l = ed.getLine(i).trim();
    if (debut < 0 && /^`{3,}portulan(-recu)?$/.test(l)) debut = i;
    else if (debut >= 0 && l.startsWith("```")) { blocs.push([debut, i]); debut = -1; }
  }
  const touche = x => blocs.find(([d, f]) => x >= d - 1 && x <= f + 1);
  const bloc = touche(ligne);
  if (!bloc) return;
  const cible = bloc[1] + 2;
  // Début de la ligne : la fin d'un long paragraphe, replié sur plusieurs lignes à l'écran, faisait encore défiler la vue.
  if (cible < n && !touche(cible)) ed.setCursor({ line: cible, ch: 0 });
  else ed.setCursor({ line: n - 1, ch: ed.getLine(n - 1).length });
};
// Ligne d'état (2026-11-08) : la même dans toute note partagée, sous les propriétés. Une icône (personnes, ou un
// cadenas pour la lecture seule), puis des compléments séparés par « · », comme les métadonnées de GitHub.
// Noms complets (règle du 2026-11-08 : exception aux prénoms).
const enListe = n => n.length < 2 ? n.join("") : n.slice(0, -1).join(", ") + " et " + n[n.length - 1];
const etatPartage = (cfg, f, fm) => {
  if (!cfg || !(f instanceof OBS.TFile)) return null;
  if (fm.type === TYPE_DUO) { const a = autreDe(cfg, fm); return texte(fm.partage) && a ? { icone: IC.personne, parties: ["Partagée avec " + a + ", chiffrée pour vous deux"], autres: [a] } : null; }   // « chiffrée » : 2026-11-30
  // Réunion RCS : la personne qui prend les notes, selon la rotation (2026-11-08).
  if (fm.type === TYPE_REUNION) {
    const qui = dateISO(fm.date) ? preneurDeNotes(dateISO(fm.date)) : "";
    return { icone: IC.reunion, parties: ["Partagée avec tous les utilisateurs, la section « Notes » en est exclue." + (qui ? " Prise de notes par " + qui + "." : "")] };   // texte du 2026-11-30
  }
  if (fm.type === TYPE_EQUIPE) {
    const i = infoEquipe(cfg, f);
    if (!i) return null;
    if (estModeTous(i.mode)) return { icone: IC.reunion, parties: ["Partagée avec tous les utilisateurs"] };
    return i.auteur === cfg.responsable ? { icone: IC.verrou, parties: ["Partagée avec tous les utilisateurs", "en lecture seule pour les autres"] }
      : { icone: IC.verrou, parties: ["Note de " + i.auteur, "lecture seule"] };
  }
  const i = infoProjet(cfg, f);
  if (!i || !i.autres.length) return null;
  const copie = i.proprietaire !== cfg.responsable;
  if (!copie && !texte(fm.partage)) return null;
  return { icone: IC.reunion, parties: ["Partagée avec " + enListe(i.autres), ...(copie ? ["propriétés gérées par " + i.proprietaire] : [])], autres: i.autres };
};
// Bouton « partager » : toujours en haut de la note, juste sous les propriétés (2026-11-05). Les notes
// des premiers essais, où il était en bas, sont corrigées à l'ouverture.
const BLOC_PARTAGER = "```portulan\npartager\n```";
const enteteDe = corps => (corps.match(/^---\n[\s\S]*?\n---\n/) || [""])[0];
const partagerEnHaut = corps => corps.slice(enteteDe(corps).length).startsWith(BLOC_PARTAGER + "\n");
const placerPartager = corps => {
  const entete = enteteDe(corps);
  const reste = corps.slice(entete.length).replace(/\n*```portulan[ \t]*\npartager[ \t]*\n```\n*/g, "\n\n").replace(/^\n+/, "").replace(/\s*$/, "\n");
  return entete + BLOC_PARTAGER + "\n" + reste;
};
const corrigerPartager = async f => {
  if (!(f instanceof OBS.TFile)) return;
  if (!partagerEnHaut(await app.vault.read(f))) { await app.vault.process(f, placerPartager); setTimeout(() => S.curseurHorsBloc(f), 150); }
};
// Texte reçu, rendu sans effet dans le coffre qui le reçoit (2026-11-05) : requêtes et intégrations retirées
// (propres au coffre de l'auteur), liens internes changés en texte (sinon un clic créerait une note vide),
// cases à cocher changées en symboles (sinon les tâches de l'autre entreraient dans vos requêtes Tasks).
const assainir = t => String(t)
  .replace(/```(?:tasks|dataview|dataviewjs|base|query)[\s\S]*?```\n?/g, "")
  .replace(/!\[{2}[^\]]*\]{2}/g, "")
  .replace(/\[{2}[^\]|]*\|([^\]]*)\]{2}/g, "$1")
  .replace(/\[{2}([^\]]*)\]{2}/g, (m, c) => c.split("#")[0].split("/").pop())
  .replace(/^(\s*[-*+] )\[(.)\] /gm, (m, d, c) => d + (c === " " ? "☐ " : "☑ "));
// Point bleu sur les blocs reçus qui ont changé (2026-11-06), comme dans l'explorateur de fichiers. La liste
// (section|auteur par note) est gardée sur l'appareil; elle s'efface quand on quitte la note.
const blocsRecus = corps => {
  const res = new Map(), L = corps.split("\n");
  let titre = "";
  for (let i = 0; i < L.length; i++) {
    const m = L[i].match(/^## (.+)$/);
    if (m) { titre = m[1].trim(); continue; }
    if (!/^````portulan-recu/.test(L[i])) continue;
    const auteur = (L[i + 1] || "").split(" · ")[0].trim(), c = [];
    let j = i + 2;
    while (j < L.length && !/^````[ \t]*$/.test(L[j])) c.push(L[j++]);
    res.set(titre + "|" + auteur, c.join("\n"));
    i = j;
  }
  return res;
};
const lireSectionsNouvelles = () => { try { return JSON.parse(lireMemoire("portulan.sectionsNouvelles") || "{}"); } catch (e) { return {}; } };
const noterSectionsNouvelles = (chemin, avant, apres) => {
  const a = blocsRecus(avant), b = blocsRecus(apres), n = lireSectionsNouvelles(), ens = new Set(n[chemin] || []);
  for (const [k, v] of b) if (a.get(k) !== v) ens.add(k);
  for (const k of [...ens]) if (!b.has(k)) ens.delete(k);
  if (ens.size) n[chemin] = [...ens]; else delete n[chemin];
  ecrireMemoire("portulan.sectionsNouvelles", JSON.stringify(n));
};
S.refs.push([app.workspace, app.workspace.on("file-open", f => {
  const prec = S.notePrecedente;
  S.notePrecedente = f instanceof OBS.TFile ? f.path : null;
  if (!prec || prec === S.notePrecedente) return;
  const n = lireSectionsNouvelles();
  if (n[prec]) { delete n[prec]; ecrireMemoire("portulan.sectionsNouvelles", JSON.stringify(n)); }
})]);
// Écrit les notes reçues dans la note. Retourne vrai à la première réception (aucun bloc avant).
const ecrireRecues = async (note, autre, p) => {
  const avant = await app.vault.read(note);
  if (placerRecues(avant, autre, p) === avant) return false;   // déjà à jour : aucune écriture
  noterSectionsNouvelles(note.path, avant, placerRecues(avant, autre, p));   // avant l'écriture : le bloc redessiné voit le point
  await app.vault.process(note, c => placerRecues(c, autre, p));
  S.marquerNouveau(note);
  return !aRecu(avant, autre) && debutRecues(avant, autre) < 0;
};

// Lecture des parties reçues, au démarrage, chaque minute et à l'ouverture d'une note de rencontre.
const lireDuosUneFois = async () => {
  const cfg = reglages();
  if (!cfg || !gestionnaire() || !sub) return;
  const a = app.vault.adapter;
  const paire = await maCle(cfg);
  const moi = cfg.responsable;
  const nouvelles = new Set();   // rencontres dont une partie vient d'arriver ou de changer
  if (await a.exists(DOSSIER_DUOS)) {
    for (const f of (await a.list(DOSSIER_DUOS)).files.filter(x => x.endsWith(".json"))) {
      const st = await a.stat(f);
      if (S.duosLus.get(f) === st?.mtime) continue;
      S.duosLus.set(f, st?.mtime);
      let p = null;
      try { p = await dechiffrer(await a.read(f), paire.privee); } catch (e) { p = null; }
      if (!p || !p.rencontre) continue;
      const cle = cleRencontre(p.rencontre.gestionnaire, p.rencontre.participant, p.rencontre.date);
      const parts = S.parties.get(cle) || {};
      const deja = parts[nfc(p.auteur)];
      if (!deja || deja.envoye <= p.envoye) { parts[nfc(p.auteur)] = p; nouvelles.add(cle); }
      S.parties.set(cle, parts);
    }
  }
  for (const cle of nouvelles) {
    const [g, c, d] = cle.split("|");
    if (moi !== g && moi !== c) continue;
    const autre = moi === g ? c : g, p = (S.parties.get(cle) || {})[autre];
    if (!p) continue;
    try {
      let note = noteDuo(cle, TYPE_DUO);
      if (!note) note = await creerNoteDuo(cfg, g, c, d);
      const premiere = await ecrireRecues(note, autre, p);
      // Avis seulement à la première réception : ensuite, la section se met à jour sans avis.
      // Pas d'avis (2026-11-06) : le point bleu, dans l'explorateur et dans l'encadré, signale la nouveauté.
    } catch (e) { console.error("Portulan, notes reçues", e); }
  }
  // Partage activé, pas encore envoyé (l'autre n'avait pas de clé) ou texte changé sans envoi : envoi.
  const clesDuo = await clesPubliques();
  for (const f of app.vault.getMarkdownFiles()) {
    const fm = app.metadataCache.getFileCache(f)?.frontmatter;
    if (!fm || fm.type !== TYPE_DUO || !texte(fm.partage) || !clesDuo[autreDe(cfg, fm)]) continue;
    try {
      if (lireEnvois()[f.path] !== empreinteTexte(textePropre(await app.vault.cachedRead(f), autreDe(cfg, fm)))) await envoyerRencontre(cfg, f);
    } catch (e) { console.error("Portulan, envoi duo", e); }
  }
  // Reprise : une clé publique a changé (réinstallation, nouvel ordinateur). Vos notes partagées avec
  // cette personne sont chiffrées de nouveau pour sa nouvelle clé, dans les mêmes fichiers.
  const cles = await clesPubliques();
  let connues = {};
  try { connues = JSON.parse(lireMemoire("portulan.clesConnues") || "{}"); } catch (e) { connues = {}; }
  for (const [nom, o] of Object.entries(cles)) {
    if (nom === moi) continue;
    if (connues[nom] && connues[nom] !== o.empreinte) {
      let n = 0;
      for (const f of app.vault.getMarkdownFiles()) {
        const fm = app.metadataCache.getFileCache(f)?.frontmatter;
        if (!fm || fm.type !== TYPE_DUO || !texte(fm.partage_id) || autreDe(cfg, fm) !== nom) continue;
        if (!(await envoyerRencontre(cfg, f))) n++;
      }
      // Notes de projet partagées avec cette personne : chiffrées de nouveau, sans avis.
      for (const f of app.vault.getMarkdownFiles()) {
        const i = infoProjet(cfg, f);
        if (i && texte(i.fm.partage_id) && i.autres.includes(nom)) await envoyerProjet(cfg, f);
      }
      // Libellé (2026-11-05) : sans « clé » (terme technique).
      // Pas d'avis (2026-11-06) : rien à faire pour l'utilisateur.
      void n;
    }
    connues[nom] = o.empreinte;
  }
  ecrireMemoire("portulan.clesConnues", JSON.stringify(connues));
};
// Une seule lecture à la fois : les appels qui arrivent pendant une lecture attendent sa fin.
S.lireDuos = () => {
  if (!S.lectureDuos) S.lectureDuos = lireDuosUneFois().finally(() => { S.lectureDuos = null; });
  return S.lectureDuos;
};
if (S.minuterieDuos) clearInterval(S.minuterieDuos);
app.workspace.onLayoutReady(() => setTimeout(() => S.lireDuos().catch(e => console.error("Portulan, duos", e)), 10000));
S.minuterieDuos = setInterval(() => S.lireDuos().catch(e => console.error("Portulan, duos", e)), 60 * 1000);
// Repères de partage (2026-11-30, variante C) : à droite de chaque titre de section d'une note de duo ou
// de réunion interne, à qui va le texte de la section. Duo : « Partagé avec ‹prénom› » (Agenda, Projets en cours, Notes).
// Réunion : « Partagé » (Points d'information, Tour de table), « Rédigé par ‹prénom› » (Compte rendu : la personne qui
// prend les notes, vous compris; aucun repère sans liste prise_de_notes), « Privé » (Notes).
// Le titre n'est jamais touché : CodeMirror refait une ligne dont un attribut change (readMutation et markDirty, lus dans
// app.js 1.15.1). Les repères sont dans une couche à part (.portulan-reperes), dans .cm-sizer en édition et dans
// .markdown-preview-sizer en lecture, placés d'après la position des titres affichés, et redessinés quand l'affichage change.
const repereSection = (cfg, fm, titre) => {
  const t = nfc(texte(titre));
  if (fm.type === TYPE_DUO) {
    const autre = autreDe(cfg, fm);
    return autre && ["agenda", "projets en cours", "notes"].includes(t.toLowerCase()) ? { icone: IC.personne, texte: "Partagé avec " + prenom(autre) } : null;
  }
  if (fm.type !== TYPE_REUNION) return null;
  if (t === "Points d'information" || t === "Tour de table") return { icone: IC.reunion, texte: "Partagé" };
  if (t === "Compte rendu") { const p = dateISO(fm.date) ? preneurDeNotes(dateISO(fm.date)) : ""; return p ? { icone: IC.reunion, texte: "Rédigé par " + prenom(p) } : null; }
  if (t === "Notes") return { icone: IC.verrou, texte: "Privé" };
  return null;
};
{
  window.__portulanReperes?.forEach?.(x => x.disconnect());
  const suivis = window.__portulanReperes = [];
  const vues = new Map(), attente = new Map();
  const typeDe = v => texte(v.file ? app.metadataCache.getFileCache(v.file)?.frontmatter?.type : "");
  const dansCouche = n => !!(estElement(n) ? n : n?.parentElement)?.closest?.(".portulan-reperes");
  const dessiner = v => {
    const cfg = reglages(), fm = v.file ? app.metadataCache.getFileCache(v.file)?.frontmatter : null;
    const actif = !!(cfg && fm && (fm.type === TYPE_DUO || fm.type === TYPE_REUNION));
    v.containerEl.toggleClass("portulan-a-reperes", actif);
    for (const [boite, choix] of [[".cm-sizer", ".cm-content > .cm-line.HyperMD-header-2"], [".markdown-preview-sizer", ":scope > div > h2"]]) {
      for (const sizer of v.containerEl.querySelectorAll(boite)) {
        let couche = sizer.querySelector(":scope > .portulan-reperes");
        if (!actif) { couche?.remove(); continue; }
        if (!couche) couche = sizer.createDiv({ cls: "portulan-reperes" });
        couche.empty();
        if (!sizer.offsetParent) continue;   // mode masqué (lecture ou édition)
        const rS = sizer.getBoundingClientRect();
        for (const h of sizer.querySelectorAll(choix)) {
          const r = repereSection(cfg, fm, h.textContent.replace(/^#+\s*/, ""));
          if (!r) continue;
          const rH = h.getBoundingClientRect(), st = styleDe(h);
          const haut = parseFloat(st.paddingTop) || 0, bas = parseFloat(st.paddingBottom) || 0;
          const el = couche.createDiv({ cls: "portulan-repere" });
          try { OBS.setIcon(el.createSpan({ cls: "portulan-repere-icone" }), r.icone); } catch (e) { /* icône absente */ }
          el.createSpan({ text: r.texte });
          el.style.top = (rH.top - rS.top + haut) + "px";
          el.style.height = Math.max(0, rH.height - haut - bas) + "px";
          el.style.right = (rS.right - rH.right) + "px";
        }
      }
    }
  };
  const demander = v => {
    if (attente.has(v)) return;
    attente.set(v, requestAnimationFrame(() => { attente.delete(v); try { dessiner(v); } catch (e) { console.error("Portulan, repères", e); } }));
  };
  const actualiser = () => {
    const vivantes = new Set();
    app.workspace.iterateAllLeaves(l => {
      const v = l.view;
      if (!(v instanceof OBS.MarkdownView)) return;
      vivantes.add(v);
      const actif = [TYPE_DUO, TYPE_REUNION].includes(typeDe(v));
      if (actif && !vues.has(v)) {
        const mo = new MutationObserver(ms => { if (ms.some(m => !dansCouche(m.target))) demander(v); });
        mo.observe(v.contentEl, { childList: true, subtree: true, characterData: true });
        const ro = new ResizeObserver(() => demander(v));
        ro.observe(v.contentEl);
        vues.set(v, [mo, ro]);
      } else if (!actif && vues.has(v)) { vues.get(v).forEach(o => o.disconnect()); vues.delete(v); }
      demander(v);
    });
    for (const [v, os] of vues) if (!vivantes.has(v)) { os.forEach(o => o.disconnect()); vues.delete(v); }
  };
  suivis.push({ disconnect: () => {
    for (const os of vues.values()) os.forEach(o => o.disconnect());
    vues.clear();
    partout(".portulan-reperes").forEach(c => c.remove());
    partout(".portulan-a-reperes").forEach(c => c.removeClass("portulan-a-reperes"));
  } });
  S.refs.push([app.workspace, app.workspace.on("layout-change", actualiser)]);
  S.refs.push([app.workspace, app.workspace.on("file-open", () => setTimeout(actualiser, 0))]);
  S.refs.push([app.workspace, app.workspace.on("active-leaf-change", () => setTimeout(actualiser, 0))]);
  S.refs.push([app.workspace, app.workspace.on("css-change", actualiser)]);
  S.refs.push([app.metadataCache, app.metadataCache.on("changed", () => actualiser())]);
  app.workspace.onLayoutReady(actualiser);
}

// === Notes de projet partagées (2026-11-05) ==============================================
// Même mécanisme que les rencontres en duo. Une note de projet se partage d'elle-même quand elle a des
// collaborateurs RCS : la vôtre (suivie), ou la copie reçue de son propriétaire (2026-11-07). Ensuite,
// chaque modification part d'elle-même. Le texte est chiffré
// pour les seuls membres du projet (propriétaire et collaborateurs RCS) et déposé dans Partage/Projets.
// Les notes des autres membres s'affichent dans la section « Notes reçues des collaborateurs », une
// sous-section par personne, remplacée à chaque réception. Les propriétés suivent le mécanisme habituel.
const DOSSIER_PROJETS_PARTAGES = DOSSIER_DEPOT + "/Projets";
const TITRE_COLLAB = "## Notes reçues des collaborateurs";
S.partiesProjets = S.partiesProjets || new Map();   // propriétaire|nom → { auteur → contenu déchiffré }
S.projetsLus = S.projetsLus || new Map();
const infoProjet = (cfg, f) => {
  if (!(f instanceof OBS.TFile) || f.extension !== "md" || horsNotes(f.path)) return null;
  const cache = app.metadataCache.getFileCache(f), fm = cache?.frontmatter;
  if (!fm || fm.type === TYPE_DUO) return null;
  const prop = nettoyer(texte(fm[PROP_PROPRIETAIRE]));
  const collabs = liste(fm.collaborateurs_rcs).map(nomSimple).map(nettoyer).filter(Boolean);
  let proprietaire;
  if (prop && prop !== cfg.responsable) proprietaire = prop;                    // copie reçue
  else if (estSuivie(cache) && collabs.length) proprietaire = cfg.responsable;   // votre note
  else return null;
  const membres = [...new Set([proprietaire, ...collabs])].sort((a, b) => a.localeCompare(b, "fr"));
  if (!membres.includes(cfg.responsable)) return null;
  return { proprietaire, nom: nfc(f.basename), membres, autres: membres.filter(m => m !== cfg.responsable), fm };
};
const cleProjet = i => i.proprietaire + "|" + i.nom.toLowerCase();   // à la casse près (2026-11-06)
const debutCollab = corps => { const m = corps.match(/^## Notes reçues des collaborateurs[ \t]*$/m); return m ? m.index : -1; };
// Texte partagé : sans propriétés, sans bloc portulan, sans l'encadré d'une copie, sans les notes reçues
// (blocs cités des membres, ancienne section « Notes reçues des collaborateurs »).
const texteProjet = (corps, membres = []) => {
  const d = debutCollab(corps);
  let t = d >= 0 ? corps.slice(0, d) : corps;
  for (const x of membres) t = sansRecues(t, x);
  return t.replace(/^---\n[\s\S]*?\n---\n?/, "")
    .replace(/^> \[!(?:info|portulan|info\|portulan)\] (?:Projet de|Notes de projet gérées par) [^\n]*\n(?:>[^\n]*\n?)*/m, "")
    .replace(/^```portulan[ \t]*\n[\s\S]*?^```[ \t]*\n?/gm, "").trim();
};
const empreinteProjet = (t, avec) => empreinteTexte(t + "\n|" + avec.join(","));
const envoyerProjet = async (cfg, note) => {
  const info = infoProjet(cfg, note);
  if (!info) return "Cette note n'a pas de collaborateur interne : rien à partager.";
  const cles = await clesPubliques();
  const avec = info.autres.filter(m => cles[m]);
  if (!avec.length) {   // aucun membre n'a encore de clé : partage activé, envoi dès qu'une clé arrive
    if (!texte(info.fm.partage)) await app.fileManager.processFrontMatter(note, f => { f.partage = aujourdhui(); ordonner(f, ORDRE_PROJET); });
    return null;
  }
  const corps = await app.vault.read(note), t = texteProjet(corps, info.autres);
  const paire = await maCle(cfg);
  const contenu = { v: 1, projet: { proprietaire: info.proprietaire, nom: info.nom }, auteur: cfg.responsable,
                    envoye: new Date().toISOString(), texte: t };
  const id = await deposer(contenu, [paire.publique, ...avec.map(m => cles[m].cle)], texte(info.fm.partage_id) || null, DOSSIER_PROJETS_PARTAGES);
  const e = lireEnvois(); e[note.path] = empreinteProjet(t, avec); ecrireMemoire("portulan.envoisDuo", JSON.stringify(e));
  S.dernierEnvoi.set(note.path, Date.now());
  if (!texte(info.fm.partage) || texte(info.fm.partage_id) !== id)
    await app.fileManager.processFrontMatter(note, f => { if (!texte(f.partage)) f.partage = aujourdhui(); f.partage_id = id; ordonner(f, ORDRE_PROJET); });
  envoyerGit();
  return null;
};
S.partagerProjet = async (note, cible) => {
  const dire = (m, ms) => { if (cible) cible.setText(m); else avis("" + m, ms); };
  const cfg = reglages();
  if (!cfg) { dire("Inscrire vos prénom et nom dans la note Réglages, puis cocher suivi_actif.", 8000); return false; }
  const erreur = await envoyerProjet(cfg, note);
  if (erreur) { dire(erreur, 10000); return false; }
  return true;
};
// Envoi de chaque modification après le premier partage, et bloc « partager » placé en haut d'une note
// de projet qui a des collaborateurs (votre note ou une copie reçue).
const planifierProjet = f => {
  const cfg = reglages();
  if (!cfg) return;
  const info = infoProjet(cfg, f);
  if (!info) return;
  const cle = "projet:" + f.path;
  clearTimeout(S.minuteries[cle]);
  const attente = texte(info.fm.partage) ? Math.max(10 * 1000, (S.dernierEnvoi.get(f.path) || 0) + 30 * 1000 - Date.now()) : 500;
  S.minuteries[cle] = setTimeout(async () => {
    delete S.minuteries[cle];
    try {
      const i = infoProjet(cfg, f);
      if (!i) return;
      const corps = await app.vault.read(f);
      if (!partagerEnHaut(corps)) { await app.vault.process(f, placerPartager); setTimeout(() => S.curseurHorsBloc(f), 150); return; }
      if (!texte(i.fm.partage)) return;
      const cles = await clesPubliques();
      if (lireEnvois()[f.path] === empreinteProjet(texteProjet(corps, i.autres), i.autres.filter(m => cles[m]))) return;
      await envoyerProjet(cfg, f);
    } catch (e) { console.error("Portulan, envoi projet", e); }
  }, attente);
};
S.refs.push([app.metadataCache, app.metadataCache.on("changed", f => planifierProjet(f))]);
// À l'ouverture d'une note de projet qui a des collaborateurs : bloc « partager » ajouté s'il manque.
S.refs.push([app.workspace, app.workspace.on("file-open", f => planifierProjet(f))]);
// Titres sans contenu retirés du texte reçu (2026-11-05) : les sections vides du modèle Projet (une puce
// vide, un tiret) ne s'affichent pas chez les autres. Un titre suivi d'un sous-titre qui a du contenu reste.
const retirerVides = t => {
  const lignes = String(t).split("\n"), garder = new Array(lignes.length).fill(true);
  const niveau = l => { const m = l.match(/^(#{1,6}) /); return m ? m[1].length : 0; };
  for (let i = 0; i < lignes.length; i++) {
    const n = niveau(lignes[i]);
    if (!n) continue;
    let j = i + 1, vide = true;
    for (; j < lignes.length && !niveau(lignes[j]); j++) if (lignes[j].replace(/^\s*(?:[-*+]\s*)?(?:\[.\]|☐|☑)?\s*$/, "").trim()) vide = false;
    if (vide && (j >= lignes.length || niveau(lignes[j]) <= n)) for (let k = i; k < j; k++) garder[k] = false;
  }
  return lignes.filter((l, i) => garder[i]).join("\n").trim();
};
// Section « Notes reçues des collaborateurs » : une sous-section par membre, triées par nom.
// Notes des autres membres : côte à côte avec les vôtres, comme dans la rencontre en duo (2026-11-05).
// Retourne les auteurs reçus pour la première fois dans cette note.
const ecrireCollab = async (cfg, note, info, parts) => {
  const auteurs = Object.keys(parts).filter(x => x !== cfg.responsable && info.membres.includes(x)).sort((a, b) => a.localeCompare(b, "fr"));
  if (!auteurs.length) return [];
  const recus = auteurs.map(x => [x, { envoye: parts[x].envoye, sections: sectionsDe(retirerVides(assainir(parts[x].texte || ""))) }]);
  const avant = await app.vault.read(note);
  if (placerRecuesMulti(avant, recus) === avant) return [];
  noterSectionsNouvelles(note.path, avant, placerRecuesMulti(avant, recus));   // avant l'écriture : le bloc redessiné voit le point
  await app.vault.process(note, c => placerRecuesMulti(c, recus));
  S.marquerNouveau(note);
  return auteurs.filter(x => !aRecu(avant, x) && !avant.includes("\n### " + x + "\n"));   // premières réceptions
};
const lireProjetsUneFois = async () => {
  const cfg = reglages();
  if (!cfg || !sub) return;
  // Membre qui peut maintenant recevoir (sa version de Portulan publie sa clé) : vos notes de projet
  // déjà partagées lui sont envoyées, sans attendre une modification (2026-11-05).
  const clesActuelles = await clesPubliques();
  for (const f of app.vault.getMarkdownFiles()) {
    const i = infoProjet(cfg, f);
    if (!i || !texte(i.fm.partage)) continue;
    const avec = i.autres.filter(m => clesActuelles[m]);
    if (!avec.length) continue;
    try {
      if (lireEnvois()[f.path] !== empreinteProjet(texteProjet(await app.vault.cachedRead(f), i.autres), avec)) await envoyerProjet(cfg, f);
    } catch (e) { console.error("Portulan, envoi projet", e); }
  }
  const a = app.vault.adapter;
  if (!(await a.exists(DOSSIER_PROJETS_PARTAGES))) return;
  const paire = await maCle(cfg);
  for (const f of (await a.list(DOSSIER_PROJETS_PARTAGES)).files.filter(x => x.endsWith(".json"))) {
    const st = await a.stat(f);
    if (S.projetsLus.get(f) === st?.mtime) continue;
    S.projetsLus.set(f, st?.mtime);
    let p = null;
    try { p = await dechiffrer(await a.read(f), paire.privee); } catch (e) { p = null; }
    if (!p || !p.projet) continue;
    const cle = nettoyer(p.projet.proprietaire) + "|" + nfc(p.projet.nom).toLowerCase();
    const parts = S.partiesProjets.get(cle) || {};
    const deja = parts[nfc(p.auteur)];
    if (!deja || deja.envoye <= p.envoye) parts[nfc(p.auteur)] = p;
    S.partiesProjets.set(cle, parts);
  }
  // Toutes les notes de projet qui ont des parties reçues, pas seulement celles qui viennent de changer :
  // la copie d'un projet peut être créée après l'arrivée des notes de son propriétaire. Écriture seulement
  // si la section diffère.
  for (const note of app.vault.getMarkdownFiles()) {
    const info = infoProjet(cfg, note);
    if (!info || !S.partiesProjets.has(cleProjet(info))) continue;
    try {
      const nouveaux = await ecrireCollab(cfg, note, info, S.partiesProjets.get(cleProjet(info)));
      // Pas d'avis (2026-11-06) : le point bleu, dans l'explorateur et dans l'encadré, signale la nouveauté.
      void nouveaux;
    } catch (e) { console.error("Portulan, notes de projet reçues", e); }
  }
};
S.lireProjets = () => {
  if (!S.lectureProjets) S.lectureProjets = lireProjetsUneFois().finally(() => { S.lectureProjets = null; });
  return S.lectureProjets;
};
if (S.minuterieProjets) clearInterval(S.minuterieProjets);
app.workspace.onLayoutReady(() => setTimeout(() => S.lireProjets().catch(e => console.error("Portulan, projets", e)), 12000));
S.minuterieProjets = setInterval(() => S.lireProjets().catch(e => console.error("Portulan, projets", e)), 60 * 1000);

// === Notes communes (2026-11-08; « notes d'équipe » avant le 2026-11-28) =========================================================
// Notes communes à tous les utilisateurs, comme les sections d'un bloc-notes OneNote d'équipe. Toute
// personne en crée une (menu + → Note commune, depuis le 2026-11-15) et choisit qui la modifie :
//  - « tous les utilisateurs » (« toute l'équipe » avant le 2026-11-28) : chacun écrit dans sa copie; le texte des autres apparaît sous le sien, section par
//    section, comme dans les notes de projet partagées. Personne ne modifie le texte d'un autre;
//  - son auteur seulement (exemple : la charte d'équipe) : les autres la lisent sans pouvoir la modifier.
// Chaque personne dépose son texte, en clair, dans Équipe/Notes/<identifiant>.json : un auteur par fichier.
// Une note se reconnaît d'un coffre à l'autre par equipe_id, et non par son nom.
// Limites : une note supprimée par son auteur reste chez les autres; aucune image ni pièce jointe.
const TYPE_EQUIPE = "note commune";   // « note d'équipe » avant le 2026-11-28 (encore reconnue)
const DOSSIER_EQUIPE = DOSSIER_DEPOT + "/Notes";   // « Équipe » avant le 2026-11-28
const MODE_EQUIPE = "tous les utilisateurs";   // « toute l'équipe » avant le 2026-11-28 (encore reconnue)
const estModeTous = v => [MODE_EQUIPE, "toute l'équipe"].includes(nfc(texte(v)));
S.partiesEquipe = S.partiesEquipe || new Map();   // equipe_id → { auteur → contenu }
S.equipeLus = S.equipeLus || new Map();           // fichier → { mtime, contenu }
// « 3. Ressources/Équipe RCS »; sans dossier « 3. Ressources » (coffre existant), « Équipe RCS » à la racine.
const dossierNotesEquipe = () => {
  const r = app.vault.getAllLoadedFiles().find(x => x instanceof OBS.TFolder && /^3\. ressources$/i.test(nfc(x.path)));
  return (r ? r.path + "/" : "") + "Notes communes";   // « Équipe RCS », puis « Équipe interne », avant le 2026-11-28
};
const infoEquipe = (cfg, f) => {
  if (!(f instanceof OBS.TFile) || f.extension !== "md") return null;
  const fm = app.metadataCache.getFileCache(f)?.frontmatter;
  if (!fm || fm.type !== TYPE_EQUIPE || !texte(fm.equipe_id)) return null;
  const auteur = nettoyer(texte(fm.auteur)), mode = nfc(texte(fm.modifiable_par));
  return { id: texte(fm.equipe_id), auteur, mode, nom: nfc(f.basename), fm, peutEcrire: estModeTous(mode) || auteur === cfg.responsable };
};
const noteEquipe = id => app.vault.getMarkdownFiles().find(x => {
  const fm = app.metadataCache.getFileCache(x)?.frontmatter;
  return fm?.type === TYPE_EQUIPE && texte(fm.equipe_id) === id;
});
// Texte envoyé : sans propriétés, sans bandeau, sans bloc portulan, sans les textes reçus des autres.
const texteEquipe = corps => corps.replace(/^---\n[\s\S]*?\n---\n?/, "")
  .replace(/\n*^````portulan-recu[ \t]*\n[\s\S]*?^````[ \t]*(?:\n|$)/gm, "\n")
  .replace(/^> \[!info\|portulan\] Note d'équipe [^\n]*\n(?:>[^\n]*\n?)*/m, "")
  .replace(/^```portulan[ \t]*\n[\s\S]*?^```[ \t]*\n?/gm, "").trim();
const envoyerEquipe = async (cfg, note) => {
  const i = infoEquipe(cfg, note);
  if (!i || !i.peutEcrire) return;
  const t = texteEquipe(await app.vault.read(note));
  const e = lireEnvois(), emp = empreinteTexte(t + "\n|" + i.nom + "|" + i.mode);
  if (e[note.path] === emp && texte(i.fm.partage_id)) return;
  const a = app.vault.adapter;
  if (!(await a.exists(DOSSIER_EQUIPE))) await a.mkdir(DOSSIER_EQUIPE);
  const id = texte(i.fm.partage_id) || window.crypto.randomUUID();
  await a.write(DOSSIER_EQUIPE + "/" + id + ".json", JSON.stringify({ v: 1, equipe_id: i.id, nom: i.nom, auteur_note: i.auteur,
    modifiable_par: i.mode, auteur: cfg.responsable, envoye: new Date().toISOString(), texte: t }, null, 1));
  e[note.path] = emp; ecrireMemoire("portulan.envoisDuo", JSON.stringify(e));
  S.dernierEnvoi.set(note.path, Date.now());
  if (texte(i.fm.partage_id) !== id) await app.fileManager.processFrontMatter(note, x => { x.partage_id = id; });
  envoyerGit();
};
// Envoi quelques secondes après chaque modification, au plus une fois aux 30 secondes.
const planifierEquipe = f => {
  const cfg = reglages();
  if (!cfg) return;
  const i = infoEquipe(cfg, f);
  if (!i || !i.peutEcrire) return;
  const cle = "equipe:" + f.path;
  clearTimeout(S.minuteries[cle]);
  S.minuteries[cle] = setTimeout(async () => {
    delete S.minuteries[cle];
    try { await premierPull(); await envoyerEquipe(cfg, f); } catch (e) { console.error("Portulan, note commune", e); }
  }, Math.max(5 * 1000, (S.dernierEnvoi.get(f.path) || 0) + 30 * 1000 - Date.now()));
};
S.refs.push([app.metadataCache, app.metadataCache.on("changed", f => planifierEquipe(f))]);
// Note gérée par une seule personne : un bandeau, puis son texte en lecture seule (bloc « équipe »).
const corpsLecture = (auteur, fichier) => [BLOC_PARTAGER, "```portulan", "commune " + fichier, "```", ""].join("\n");
const lireEquipeUneFois = async () => {
  const cfg = reglages();
  const a = app.vault.adapter;
  if (!cfg || !(await a.exists(DOSSIER_EQUIPE))) return;
  for (const f of (await a.list(DOSSIER_EQUIPE)).files.filter(x => x.endsWith(".json"))) {
    const st = await a.stat(f);
    let p = S.equipeLus.get(f);
    if (!p || p.mtime !== st?.mtime) {
      try { p = { mtime: st?.mtime, contenu: JSON.parse(await a.read(f)) }; } catch (e) { continue; }
      S.equipeLus.set(f, p);
    }
    const c = p.contenu;
    if (!c || !texte(c.equipe_id) || !texte(c.auteur)) continue;
    const parts = S.partiesEquipe.get(c.equipe_id) || {}, x = nettoyer(c.auteur);
    if (!parts[x] || parts[x].envoye <= c.envoye) parts[x] = { ...c, fichier: f.split("/").pop().replace(/\.json$/, "") };
    S.partiesEquipe.set(c.equipe_id, parts);
  }
  for (const [id, parts] of S.partiesEquipe) {
    // L'envoi de l'auteur de la note fait foi pour son nom et son mode.
    const source = Object.values(parts).find(p => nettoyer(p.auteur) === nettoyer(p.auteur_note));
    if (!source) continue;
    const auteur = nettoyer(source.auteur_note), modeEquipe = estModeTous(source.modifiable_par);
    try {
      let note = noteEquipe(id);
      if (!note) {
        if (auteur === cfg.responsable) continue;   // votre note, retirée de votre coffre : pas recréée
        const chemin = await creerDossiers(dossierNotesEquipe()) + "/" + nettoyer(source.nom) + ".md";
        if (trouver(chemin)) { console.warn("Portulan : une note porte déjà le nom de la note commune « " + source.nom + " »."); continue; }
        note = await app.vault.create(chemin, ["---", "type: " + TYPE_EQUIPE, "equipe_id: " + id, "auteur: " + JSON.stringify(auteur),
          "modifiable_par: " + JSON.stringify(nfc(texte(source.modifiable_par))), "---",
          modeEquipe ? BLOC_PARTAGER + "\n\n" : corpsLecture(auteur, source.fichier)].join("\n"));
        S.marquerNouveau(note);
      } else if (auteur !== cfg.responsable && nettoyer(source.nom) !== nettoyer(note.basename)) {
        // Note renommée par son auteur : elle suit chez les autres.
        const cible = note.parent.path + "/" + nettoyer(source.nom) + ".md";
        if (!trouver(cible)) await app.fileManager.renameFile(note, cible);
      }
      if (modeEquipe) {
        const recus = Object.keys(parts).filter(x => x !== cfg.responsable).sort((a, b) => a.localeCompare(b, "fr"))
          .map(x => [x, { envoye: parts[x].envoye, sections: sectionsDe(retirerVides(assainir(parts[x].texte || ""))) }]);
        if (!recus.length) continue;
        const avant = await app.vault.read(note), apres = placerRecuesMulti(avant, recus);
        if (apres === avant) continue;
        noterSectionsNouvelles(note.path, avant, apres);
        await app.vault.process(note, c => placerRecuesMulti(c, recus));
        S.marquerNouveau(note);
      } else if (auteur !== cfg.responsable) {
        const avant = await app.vault.read(note), voulu = enteteDe(avant) + corpsLecture(auteur, source.fichier);
        if (avant !== voulu) await app.vault.modify(note, voulu);
        const vu = lireMemoire("portulan.equipeVue." + id);
        if (vu !== source.envoye) { if (vu) S.marquerNouveau(note); ecrireMemoire("portulan.equipeVue." + id, source.envoye); }
      }
    } catch (e) { console.error("Portulan, note commune", e); }
  }
};
S.lireEquipe = () => {
  if (!S.lectureEquipe) S.lectureEquipe = lireEquipeUneFois().finally(() => { S.lectureEquipe = null; });
  return S.lectureEquipe;
};
if (S.minuterieEquipe) clearInterval(S.minuterieEquipe);
app.workspace.onLayoutReady(() => setTimeout(() => S.lireEquipe().catch(e => console.error("Portulan, notes communes", e)), 14000));
S.minuterieEquipe = setInterval(() => S.lireEquipe().catch(e => console.error("Portulan, notes communes", e)), 60 * 1000);
// Création (menu + → Note commune) : le nom, puis qui peut la modifier.
S.nouvelleNoteEquipe = async () => {
  const cfg = reglages();
  if (!cfg) { avis("inscrire vos prénom et nom dans la note Réglages, puis cocher suivi_actif.", 10000); return; }
  const dossier = dossierNotesEquipe();
  const pris = nom => trouver(dossier + "/" + nom + ".md")
    || [...S.partiesEquipe.values()].some(p => Object.values(p).some(x => nettoyer(texte(x.nom)).toLowerCase() === nom.toLowerCase()));
  const v = await dialogue({
    titre: "Créer une note commune", icone: IC.commune, bouton: "Créer",
    champs: [{ cle: "nom", type: "texte", libelle: "Nom", requis: true, indice: "Ex. Remue-méninges" },
             [{ cle: "mode", type: "liste", libelle: "Permission de modifier", valeur: MODE_EQUIPE,
               options: [ [MODE_EQUIPE, "Tous les utilisateurs"], [cfg.responsable, "Vous seulement"]] }]],
    verifier: x => !nettoyer(texte(x.nom)) ? { cle: "nom", message: "Inscrire le nom." }
      : pris(nettoyer(texte(x.nom))) ? { cle: "nom", message: "Une note commune porte déjà ce nom." } : null
  });
  if (!v) return;
  const nom = nettoyer(texte(v.nom)), mode = v.mode;
  const f = await app.vault.create(await creerDossiers(dossier) + "/" + nom + ".md", ["---", "type: " + TYPE_EQUIPE,
    "equipe_id: " + window.crypto.randomUUID(), "auteur: " + JSON.stringify(cfg.responsable), "modifiable_par: " + JSON.stringify(mode),
    "---", BLOC_PARTAGER, "", ""].join("\n"));
  await ouvrirPourEcrire(f);
};

// --- Créer un projet (icône du ruban, 2026-11-05) ---------------------------------------
// Avec un modèle de dossier pour les projets (configuration complète) : une note vide dans ce
// dossier, et Templater y applique le modèle Projet, qui demande le nom et renomme la note.
// Sinon (configuration minimale) : le modèle « Projet suivi », par Templater.
// Retourne les valeurs du formulaire, ou null (2026-11-29 : Passer au projet en a besoin). « avant » préremplit le formulaire.
S.nouveauProjet = async (avant = {}) => {
  const valeurs = await S.formulaireProjet(avant);
  if (!valeurs) return null;   // Annuler : aucune note
  S.valeursProjet = valeurs;
  const dossier = dossierProjets();
  const T = app.plugins?.plugins?.["templater-obsidian"]?.templater;
  if (dossier && trouver(dossier) instanceof OBS.TFolder) {
    let nom = dossier + "/Sans titre.md", i = 1;
    while (trouver(nom)) nom = dossier + "/Sans titre " + (++i) + ".md";
    const f = await app.vault.create(nom, "");
    await ouvrir(f);
    curseurPourEcrire(f);
    return valeurs;
  }
  const modele = trouver("Portulan/Machines/Projet suivi.md");
  if (!(modele instanceof OBS.TFile) || !T) { avis("modèle de projet introuvable.", 8000); return null; }
  await T.create_new_note_from_template(modele, app.fileManager.getNewFileParent("").path, "Sans titre", true);
  return valeurs;
};

// --- Classement d'une note « à classer » (2026-11-29) ---------------------------------------------------
// Une note de type « à classer » (modèle de « À classer », créée par « Nouvelle note ») déposée dans Projets, Dossiers,
// Ressources ou Contacts prend la mise en forme du dossier : la fenêtre de création du type, préremplie avec son nom,
// puis le modèle automatique du dossier (propriétés, sections, espaces de travail), appliqué par Templater
// (write_template_to_file). Le texte déjà écrit reste juste sous les propriétés, avant les sections du modèle. Annuler :
// la note retourne dans « À classer », avec son nom. Le nom est d'abord libéré (« nom (à classer) »), sinon la fenêtre
// le refuserait comme déjà pris. Les modèles lisent les valeurs de la fenêtre dans S.valeursProjet, S.valeursDossier, etc.
const DOSSIER_A_CLASSER = "À classer", TYPE_A_CLASSER = "à classer", MODELES_AUTO = "Portulan/Machines/Modèles automatiques/";
const CLASSEMENTS = {
  "1. Projets": { formulaire: nom => S.formulaireProjet({ nom }), valeurs: "valeursProjet", modele: "Projet.md", type: "projet ajouté" },
  "2. Dossiers": { formulaire: nom => S.formulaireDossier({ nom }), valeurs: "valeursDossier", modele: "Dossier.md", type: "dossier ajouté" },
  "3. Ressources": { formulaire: nom => S.formulaireRessource({ nom }), valeurs: "valeursRessource", modele: "Ressource de travail.md", type: "ressource ajoutée" },
  // Organisations avant Contacts (2026-12-01) : la première clé qui correspond au chemin de la note est retenue.
  "5. Contacts/Organisations": { formulaire: nom => S.formulaireOrganisation({ nom }), valeurs: "valeursOrganisation", modele: "Organisation.md", type: "organisation ajoutée" },
  "5. Contacts": { formulaire: nom => S.formulaireContact({ nom }), valeurs: "valeursContact", modele: "Contact.md", type: "contact ajouté" },
};
const ENTETE = /^---\r?\n[\s\S]*?\r?\n---\r?\n?/;
S.classerNote = async (f, cle) => {
  const c = CLASSEMENTS[cle], T = app.plugins?.plugins?.["templater-obsidian"]?.templater, modele = trouver(MODELES_AUTO + c.modele);
  if (!T?.write_template_to_file || !(modele instanceof OBS.TFile)) { avis("modèle introuvable : " + c.modele); return; }
  const nom = f.basename, dossier = f.parent?.path || cle;
  const corps = (await app.vault.read(f)).replace(ENTETE, "").trim();
  const chemin = suffixe => OBS.normalizePath(dossier + "/" + nom + suffixe + ".md");
  if (!trouver(chemin(" (à classer)"))) {
    try { await app.fileManager.renameFile(f, chemin(" (à classer)")); } catch (e) { console.error("Portulan, classement", e); }
  }
  const v = await c.formulaire(nom);
  if (!v) {
    const retour = OBS.normalizePath(DOSSIER_A_CLASSER + "/" + nom + ".md");
    try { await app.fileManager.renameFile(f, trouver(retour) ? OBS.normalizePath(DOSSIER_A_CLASSER + "/" + f.basename + ".md") : retour); }
    catch (e) { console.error("Portulan, classement", e); }
    avis("note retournée dans « " + DOSSIER_A_CLASSER + " ».", 0, f.path);
    return;
  }
  S[c.valeurs] = v;
  await app.vault.modify(f, "");
  await T.write_template_to_file(modele, f);
  if (corps) await app.vault.process(f, x => {
    const fm = (x.match(ENTETE) || [""])[0];
    // Deux lignes vides avant le texte (2026-11-29).
    return fm + "\n\n" + corps + "\n\n" + x.slice(fm.length).replace(/^\n+/, "");
  });
  avis(c.type + " : « " + f.basename + " ».");   // sans lien : la note est déjà ouverte (2026-11-29)
};
// Journal (2026-11-29, choix C) : le modèle de la note du jour met la note à la corbeille si on annule ou si le
// journal de la date existe; il ne convient donc pas à une note déjà écrite. Une fenêtre demande ce que devient la note :
// une rencontre (fenêtre « Créer une rencontre », modèle Rencontre, texte gardé sous les propriétés) ou du texte ajouté
// à la fin du journal d'une date (créé au besoin). Dans le second cas, la note vide est copiée dans « _à supprimer », à
// côté du coffre, s'il existe (archiver, jamais supprimer), puis mise à la corbeille du système.
const DOSSIER_JOURNAL_PARA = "0. Journal";
const retourAClasser = async (f, nom) => {
  const retour = OBS.normalizePath(DOSSIER_A_CLASSER + "/" + nom + ".md");
  try { await app.fileManager.renameFile(f, trouver(retour) ? OBS.normalizePath(DOSSIER_A_CLASSER + "/" + f.basename + ".md") : retour); }
  catch (e) { console.error("Portulan, classement", e); }
  avis("note retournée dans « " + DOSSIER_A_CLASSER + " ».", 0, f.path);
};
const archiverNoteVide = async f => {
  try {
    const base = app.vault.adapter?.basePath, path = nodeRequire?.("path"), fs = nodeRequire?.("fs");
    const dossier = base && path ? path.join(path.dirname(base), "_à supprimer") : "";
    if (dossier && fs.existsSync(dossier)) {
      let cible = path.join(dossier, f.name), i = 1;
      while (fs.existsSync(cible)) cible = path.join(dossier, f.basename + " " + (++i) + ".md");
      fs.copyFileSync(path.join(base, f.path), cible);
    }
  } catch (e) { console.error("Portulan, archivage de la note", e); }
  await app.fileManager.trashFile(f);
};
S.classerJournal = async f => {
  const T = app.plugins?.plugins?.["templater-obsidian"]?.templater;
  const nom = f.basename, dossier = f.parent?.path || DOSSIER_JOURNAL_PARA;
  const corps = (await app.vault.read(f)).replace(ENTETE, "").trim();
  const choix = await dialogue({ titre: "Classer dans le journal", icone: IC.jour, bouton: "Continuer",
    champs: [{ cle: "sorte", type: "liste", libelle: "La note devient", valeur: "rencontre",
      options: [["rencontre", "Une rencontre"], ["journal", "Du contenu à ajouter au journal d'une date"]] }] });
  if (!choix) return retourAClasser(f, nom);
  if (choix.sorte === "rencontre") {
    const modele = trouver(MODELE_RENCONTRE);
    if (!T?.write_template_to_file || !(modele instanceof OBS.TFile)) { avis("modèle introuvable : Rencontre"); return retourAClasser(f, nom); }
    const libre = OBS.normalizePath(dossier + "/" + nom + " (à classer).md");
    if (!trouver(libre)) { try { await app.fileManager.renameFile(f, libre); } catch (e) { console.error("Portulan, classement", e); } }
    const v = await S.formulaireRencontre({ titre: nom });
    if (!v) return retourAClasser(f, nom);
    S.valeursRencontre = v;
    await app.vault.modify(f, "");
    await T.write_template_to_file(modele, f);
    if (corps) await app.vault.process(f, x => {
      const fm = (x.match(ENTETE) || [""])[0];
      return fm + "\n\n" + corps + "\n\n" + x.slice(fm.length).replace(/^\n+/, "");
    });
    avis("rencontre ajoutée : « " + f.basename + " ».");
    return;
  }
  const jour = await S.formulaireJour({ bouton: "Ajouter" });
  if (!jour) return retourAClasser(f, nom);
  const opts = app.internalPlugins?.getPluginById?.("daily-notes")?.instance?.options || {};
  const chemin = OBS.normalizePath((opts.folder || DOSSIER_JOURNAL_PARA) + "/" + window.moment(jour, "YYYY-MM-DD").format(opts.format || "YYYY-MM-DD") + ".md");
  let journal = trouver(chemin);
  if (!(journal instanceof OBS.TFile)) {
    const parent = chemin.includes("/") ? chemin.slice(0, chemin.lastIndexOf("/")) : "";
    if (parent && !trouver(parent)) { try { await app.vault.createFolder(parent); } catch (e) { /* déjà là */ } }
    const modeleJ = trouver(MODELES_AUTO + "Journal quotidien.md"), nomJ = chemin.split("/").pop().replace(/\.md$/, "");
    journal = T?.create_new_note_from_template && modeleJ instanceof OBS.TFile
      ? await T.create_new_note_from_template(modeleJ, parent || "/", nomJ, false)
      : await app.vault.create(chemin, "");
  }
  if (!(journal instanceof OBS.TFile)) { avis("journal du « " + jour + " » introuvable. La note reste dans le journal."); return; }
  if (corps) await app.vault.process(journal, x => x.replace(/\s+$/, "") + "\n\n" + corps + "\n");
  await archiverNoteVide(f);
  avis("texte ajouté au journal : « " + jour + " ».", 0, journal.path);
};
S.refs.push([app.vault, app.vault.on("rename", (f, ancien) => {
  if (!(f instanceof OBS.TFile) || f.extension !== "md" || S.classementEnCours) return;
  if (!nfc(ancien).startsWith(nfc(DOSSIER_A_CLASSER + "/"))) return;
  const cle = [...Object.keys(CLASSEMENTS), DOSSIER_JOURNAL_PARA].find(d => nfc(f.path).startsWith(nfc(d + "/")));
  if (!cle || nfc(f.path).startsWith(nfc(DOSSIER_IDEES + "/"))) return;
  setTimeout(async () => {
    if (S.classementEnCours || app.metadataCache.getFileCache(f)?.frontmatter?.type !== TYPE_A_CLASSER) return;
    S.classementEnCours = true;
    try { await (cle === DOSSIER_JOURNAL_PARA ? S.classerJournal(f) : S.classerNote(f, cle)); }
    catch (e) { console.error("Portulan, classement", e); avis("classement impossible. " + e.message); }
    finally { S.classementEnCours = false; }
  }, 300);
})]);

// --- Idées (2026-11-29) ------------------------------------------------------------------------------------------
// Base Idées : celle du coffre de travail (2026-11-28); la vue Tableau en premier, celle qu'affiche la note Idées (2026-11-29). Le dossier, la note et la base sont créés à la première idée.
// Colonne Idée (2026-11-29) : le nom sans « (idée) », suffixe donné à l'idée passée au projet (passerAuProjet).
// file.asLink et replace : fonctions des bases d'Obsidian (obsidian.md/help/bases/functions).
// Colonnes du tableau (2026-12-02) : Idée, Type, État, Modifiée, puis Projet/Dossier, au bout parce qu'une idée n'est pas
// toujours liée à un projet ou à un dossier. La colonne Idée est la plus large (columnSize, en pixels).
const CONTENU_BASE_IDEES = `views:
  - type: table
    name: Tableau
    order:
      - formula.idee
      - categorie
      - etat
      - file.mtime
      - lien
    sort:
      - property: file.mtime
        direction: DESC
    columnSize:
      formula.idee: 440
      note.categorie: 140
      note.etat: 110
      file.mtime: 140
      note.lien: 220
  - type: list
    name: Liste
    order:
      - formula.idee
      - etat
    sort:
      - property: file.name
        direction: ASC
filters:
  and:
    - type == "idée"
formulas:
  idee: 'file.asLink(file.basename.replace(" (idée)", ""))'
properties:
  formula.idee:
    displayName: Idée
  note.categorie:
    displayName: Type
  note.etat:
    displayName: État
  note.lien:
    displayName: Projet/Dossier
  file.mtime:
    displayName: Modifiée
`;
const assurerIdees = async () => {
  if (!(trouver(DOSSIER_IDEES) instanceof OBS.TFolder)) await app.vault.createFolder(DOSSIER_IDEES).catch(() => {});
  const f = trouver(BASE_IDEES);
  return f instanceof OBS.TFile ? f : app.vault.create(BASE_IDEES, CONTENU_BASE_IDEES);
};
// Types d'idées (2026-12-02) : liste « types_idees » de la note Réglages. Le champ Type, facultatif, propose ces types
// et accepte un nouveau type, ajouté alors à la liste. La propriété de la note est « categorie » : « type » sert déjà à
// reconnaître la note d'idée.
S.typesIdees = () => liste(fmReglages().types_idees).map(x => nettoyer(texte(x))).filter(Boolean);
S.ajouterTypeIdee = async t => {
  const f = trouver(CHEMIN_REGLAGES);
  if (!t || !(f instanceof OBS.TFile)) return;
  const plat = x => nfc(x).toLowerCase();
  await app.fileManager.processFrontMatter(f, fm => {
    const l = liste(fm.types_idees).map(x => texte(x)).filter(Boolean);
    if (!l.some(x => plat(x) === plat(t))) fm.types_idees = [...l, t].sort((a, b) => a.localeCompare(b, "fr"));
  });
};
// Ajouter une idée : la note d'idée, créée sans quitter la note ouverte. Un texte sélectionné préremplit l'intitulé.
S.ajouterIdee = async (initial = "") => {
  if (!S.ideesActif()) { avis("activer d'abord idees_actif dans la note Réglages.", 8000); return; }
  // « Créer une idée » depuis le 2026-12-03 (« Ajouter une idée » avant), comme les autres fenêtres de création; sans
  // texte d'introduction. Sections Suivi et Classement, dans l'ordre de la fenêtre du projet.
  const v = await dialogue({ titre: "Créer une idée", icone: IC.idee, bouton: "Créer",
    champs: [{ cle: "titre", type: "texte", libelle: "Intitulé", requis: true, valeur: nettoyer(initial), indice: "Ex. Atelier sur les données ouvertes" },
             { cle: "description", type: "texte", multiligne: true, libelle: "Description" },
             { section: "Suivi", champs: [{ cle: "etat", type: "liste", libelle: "État", options: ETATS_IDEE.map(x => [x, x]), valeur: ETATS_IDEE[0] }] },
             { section: "Classement", champs: [{ cle: "categorie", type: "filtre", libelle: "Type", unique: true, libre: true, indice: "Rechercher ou ajouter",
               titreNouveau: "Nouveau type : il sera ajouté à la liste types_idees de la note Réglages",
               options: S.typesIdees().map(t => ({ valeur: t, libelle: t })), valeur: [] }] }],
    verifier: x => {
      const n = nfc(texte(x.titre)).replace(/\s+/g, " ").trim();
      if (!n) return { cle: "titre", message: "Inscrire l'intitulé." };
      if (n !== nettoyer(n)) return { cle: "titre", message: "Retirer les caractères \\ / : * ? \" < > | # ^ [ ]." };
      if (app.metadataCache.getFirstLinkpathDest(n, "")) return { cle: "titre", message: "Une note porte déjà ce nom. Choisir un autre intitulé." };
      return null;
    } });
  if (!v) return;
  const titre = nettoyer(texte(v.titre)), categorie = nettoyer(texte((v.categorie || [])[0] || ""));
  // Description sur plusieurs lignes (2026-12-02) : une puce par ligne.
  const description = texte(v.description).split("\n").map(l => l.trim().replace(/\s+/g, " ")).filter(Boolean);
  await assurerIdees();
  if (categorie) await S.ajouterTypeIdee(categorie);
  // Contenu non vide : Templater n'applique pas le modèle du dossier. Titre = intitulé; Description, Modalités.
  // categorie et lien, même vides (2026-12-02) : leurs menus s'ouvrent d'un clic dans le panneau des propriétés.
  await app.vault.create(DOSSIER_IDEES + "/" + titre + ".md", "---\ntype: " + TYPE_IDEE + "\ncategorie:" + (categorie ? " " + JSON.stringify(categorie) : "") +
    "\netat: " + v.etat + "\nlien:\ncreation: \"" + aujourdhui() + "\"\n---\n## Description\n" + description.map(l => "- " + l + "\n").join("") + "\n## Modalités\n");
  avis("idée créée : « " + titre + " ».", 0, DOSSIER_IDEES + "/" + titre + ".md");
};
// Entrée unique (clic droit dans le texte, palette) : préremplie avec la sélection.
S.ideeIci = (ed = app.workspace.activeEditor?.editor) => S.ajouterIdee(ed ? nfc(ed.getSelection()).trim().replace(/\s+/g, " ") : "");
// Transformer en projet (« Passer au projet » avant le 2026-11-29) : le formulaire du projet, prérempli avec le nom de l'idée. L'idée reste, à l'état Retenue.
// Nom de l'idée (2026-11-29, choix A) : deux notes du même nom rendraient le lien [[nom]]
// ambigu, et le projet devait donc prendre un autre nom. L'idée est renommée « nom (idée) » avant la fenêtre, pour que
// le projet garde le nom de l'idée; renameFile d'Obsidian met à jour les liens vers elle. Fenêtre annulée, ou projet
// nommé autrement : l'idée reprend son nom. Si « nom (idée) » existe déjà, rien n'est renommé et la fenêtre demande un
// autre nom, comme avant.
S.passerAuProjet = async f => {
  const nom = f.basename, dossier = f.parent?.path || DOSSIER_IDEES;
  const chemin = suffixe => OBS.normalizePath(dossier + "/" + nom + suffixe + ".md");
  let renommee = false;
  if (!/\(idée\)$/.test(nom) && !trouver(chemin(" (idée)"))) {
    try { await app.fileManager.renameFile(f, chemin(" (idée)")); renommee = true; }
    catch (e) { console.error("Portulan, renommer l'idée", e); }
  }
  const remettre = async () => {
    if (!renommee || trouver(chemin(""))) return;
    try { await app.fileManager.renameFile(f, chemin("")); } catch (e) { console.error("Portulan, renommer l'idée", e); }
  };
  const v = await S.nouveauProjet({ nom,
    intro: renommee ? "L'idée devient « " + nom + " (idée) » et reste dans « " + DOSSIER_IDEES + " », à l'état Retenue, avec le lien vers le projet."
      : "L'idée reste dans « " + DOSSIER_IDEES + " », à l'état Retenue, avec le lien vers le projet. Le projet a besoin d'un nom différent de celui de l'idée." });
  if (!v?.nom) { await remettre(); return; }
  if (nfc(v.nom) !== nfc(nom)) await remettre();
  await app.fileManager.processFrontMatter(f, fm => { fm.etat = "Retenue"; fm.lien = "[[" + v.nom + "]]"; });
  avis("Idée « Retenue », projet créé et liés.");   // 2026-11-29
};

// --- Inscription : menu Créer, menu contextuel, blocs (2026-11-08) -----------------------
// Chaque action a un seul accès.
//   Créer (icône + du ruban, et commande « Créer une note Portulan ») : note du jour, rencontre (réunion RCS et duo
//   dans sa fenêtre), évènement, projet | ressource, contact, dossier (2026-11-21)
//   Ajouter au suivi : clic droit sur une note, dans tout coffre
//   blocs portulan, protégés : ligne d'état, Activités de la journée, note commune en lecture seule, synchroniser (Réglages)
const MODULE = app.plugins?.plugins?.["templater-obsidian"];
const MODELE_RENCONTRE = "Portulan/Modèles/Rencontre.md", MODELE_EVENEMENT = "Portulan/Modèles/Évènement.md";
// Crée une note à partir d'un modèle Templater, directement dans son dossier final et sous son nom (2026-12-01).
// Templater attend 300 ms après la création d'une note, puis applique le modèle du dossier à une note vide qu'il ne
// reconnaît pas comme « en traitement ». Il la reconnaît par son chemin de création : une note déplacée par son
// modèle pendant ces 300 ms (rencontre vers 0. Journal, évènement vers 3. Ressources) recevait donc aussi le modèle
// de son nouveau dossier (Note du jour, Ressource de travail). Créée en place, la note n'est plus déplacée.
// Sans dossier : à la racine, et le modèle la range, comme avant.
const creerDepuisModele = async (chemin, { dossier = "", nom = "Sans titre" } = {}) => {
  const T = MODULE?.templater, modele = trouver(chemin);
  if (!T || !(modele instanceof OBS.TFile)) { avis("modèle introuvable : " + chemin, 8000); return; }
  if (!dossier) return T.create_new_note_from_template(modele, app.vault.getRoot(), nom, true);
  const morceaux = dossier.split("/");
  for (let i = 1; i <= morceaux.length; i++) {
    const d = morceaux.slice(0, i).join("/");
    if (!app.vault.getAbstractFileByPath(d)) await app.vault.createFolder(d);
  }
  // Nom déjà pris : « (2) », comme le faisaient les modèles.
  const libre = app.vault.getAbstractFileByPath(dossier + "/" + nom + ".md") ? nom + " (2)" : nom;
  return T.create_new_note_from_template(modele, dossier, libre, true);
};
// Activités de la journée, à droite du bouton créer : rencontres, évènements, duos, réunion RCS (les siennes).
const TYPES_DU_JOUR = ["rencontre", "évènement", "formation", TYPE_DUO, TYPE_REUNION, "partie de réunion", TYPE_POINT, TYPE_COMPTE_RENDU];
const notesDuJour = jour => {
  const moi = reglages()?.responsable || "";
  return app.vault.getMarkdownFiles().filter(f => {
    const fm = app.metadataCache.getFileCache(f)?.frontmatter;
    // Date de la rencontre (date) ou, pour un évènement, date de création (creation, 2026-11-06).
    // Séance d'un évènement (2026-12-01) avant sa création : un évènement créé depuis le journal d'une autre date y paraît.
    if (!fm || !TYPES_DU_JOUR.includes(texte(fm.type)) || (dateISO(fm.date) || dateISO(fm.seance) || dateISO(fm.creation)) !== jour) return false;
    if (["partie de réunion", TYPE_POINT, TYPE_COMPTE_RENDU].includes(texte(fm.type)) && nettoyer(texte(fm.auteur)) !== moi) return false;
    return true;
  }).sort((a, b) => a.stat.ctime - b.stat.ctime);
};
// Journal (2026-12-02, choix B) : la page Portulan/Tableaux/Journal.md, bloc ```portulan journal```, par laquelle on
// navigue dans les notes du dossier du journal (dossier masqué dans l'explorateur). Les années sont des onglets, comme
// UnderlineNav de Primer (année du jour d'abord sélectionnée, nombre de notes à côté); les mois, des sections titrées
// (« Décembre 2026 »), de la plus récente à la plus ancienne. Un mois de plus de huit notes en montre huit, puis
// « Afficher les N autres notes ». Chaque ligne : le pictogramme du type, celui de la Passerelle (Récents), le nom, puis
// le type et la date. La page se redessine quand une note du dossier est créée, supprimée ou renommée.
const TYPES_JOURNAL = { "": ["Note du jour", IC.noteJour], "rencontre": ["Rencontre", IC.rencontre], "rencontre en duo": ["Duo", IC.duo],
  "réunion interne": ["Réunion interne", IC.reunion], "évènement": ["Évènement", IC.evenement] };
// Abréviations des mois : celles de la Banque de dépannage linguistique de l'Office québécois de la langue française.
// Menu d'une note (2026-12-03 pour les pages Journal et Idées; menuNote le 2026-12-07) : le nom de la note en titre
// (événement file-menu : titre et Supprimer de Portulan, entrées des modules) et les ouvertures d'un lien d'Obsidian :
// nouvel onglet, vers la droite, nouvelle fenêtre, puis Renommer. Aussi pour les notes récentes de l'Accueil et les liens
// vers une note des blocs de Portulan (menus contextuels de Portulan, plus bas). Menu d'Obsidian plutôt que menu natif.
const nouveauMenu = () => { const m = new OBS.Menu(); if (typeof m.setUseNativeMenu === "function") m.setUseNativeMenu(false); return m; };
S.nouveauMenu = nouveauMenu;   // pour les autres modèles (menus des propriétés, 2026-12-08)
const menuNote = (f, ouvrir = ou => app.workspace.getLeaf(ou).openFile(f)) => {
  const m = nouveauMenu();
  m.addItem(i => i.setSection("open").setTitle("Ouvrir dans un nouvel onglet").setIcon(IC.nouvelOnglet).onClick(() => ouvrir("tab")));
  m.addItem(i => i.setSection("open").setTitle("Ouvrir vers la droite").setIcon(IC.versLaDroite).onClick(() => ouvrir("split")));
  m.addItem(i => i.setSection("open").setTitle("Ouvrir dans une nouvelle fenêtre").setIcon(IC.nouvelleFenetre).onClick(() => ouvrir("window")));
  if (typeof app.fileManager.promptForFileRename === "function")
    m.addItem(i => i.setSection("action").setTitle("Renommer…").setIcon(IC.modifier).onClick(() => app.fileManager.promptForFileRename(f)));
  app.workspace.trigger("file-menu", m, f, "link-context-menu");
  return m;
};
// Ligne d'une page Journal ou Idées (2026-12-03) : elle se comporte comme un lien vers sa note. Clic : la note
// s'ouvre dans l'onglet; ⌘ clic ou clic du milieu : dans un nouvel onglet (Keymap.isModEvent d'Obsidian). Clic droit :
// le menu de la note (menuNote), donné aux menus contextuels de Portulan par la propriété __portulanMenu (2026-12-07).
const ligneFichier = (ligne, f) => {
  const ouvrir = (ou = false) => app.workspace.getLeaf(ou).openFile(f);
  ligne.onclick = e => ouvrir(OBS.Keymap?.isModEvent?.(e) || false);
  ligne.onauxclick = e => { if (e.button === 1) { e.preventDefault(); ouvrir("tab"); } };
  ligne.onkeydown = e => { if (e.key === "Enter") ouvrir(OBS.Keymap?.isModEvent?.(e) || false); };
  ligne.__portulanMenu = () => menuNote(f, ouvrir);
};
let anneeJournal = null;
const blocJournal = (el, ctx) => {
  const enfant = new OBS.MarkdownRenderChild(el);
  ctx.addChild(enfant);
  const dossier = () => nfc(texte(app.internalPlugins?.getPluginById?.("daily-notes")?.instance?.options?.folder)) || "0. Journal";
  const deplies = new Set();
  const rendre = () => {
    el.empty();
    const d = dossier(), racine = el.createDiv({ cls: "portulan-page-journal" });
    const notes = app.vault.getMarkdownFiles().filter(f => nfc(f.path).startsWith(d + "/")).map(f => {
      const m = nfc(f.basename).match(/^(\d{4})-(\d{2})-(\d{2})(?:\s+(.*))?$/);
      if (!m) return null;
      const type = nfc(texte(app.metadataCache.getFileCache(f)?.frontmatter?.type)).toLowerCase();
      const [libelle, icone] = TYPES_JOURNAL[m[4] ? (TYPES_JOURNAL[type] ? type : "rencontre") : ""];
      const jour = m[1] + "-" + m[2] + "-" + m[3];
      return { f, jour, annee: m[1], mois: m[1] + "-" + m[2], nom: nfc(f.basename), libelle, icone, duJour: !m[4] };   // nom complet, date AAAA-MM-JJ comprise (2026-12-05)
    }).filter(Boolean).sort((a, b) => b.jour.localeCompare(a.jour) || (a.duJour ? -1 : b.duJour ? 1 : a.nom.localeCompare(b.nom, "fr")));
    if (!notes.length) { racine.createDiv({ cls: "portulan-journal-vide", text: "Aucune note dans le journal." }); return; }
    const annees = [...new Set(notes.map(n => n.annee))];
    if (!annees.includes(anneeJournal)) anneeJournal = annees.includes(aujourdhui().slice(0, 4)) ? aujourdhui().slice(0, 4) : annees[0];
    const onglets = racine.createDiv({ cls: "portulan-journal-onglets", attr: { role: "tablist" } });
    for (const a of annees) {
      const o = onglets.createEl("button", { cls: "portulan-journal-onglet" + (a === anneeJournal ? " is-active" : ""), attr: { role: "tab", "aria-selected": String(a === anneeJournal) } });
      o.createSpan({ text: a });
      o.createSpan({ cls: "portulan-journal-compte", text: String(notes.filter(n => n.annee === a).length) });
      o.onclick = () => { anneeJournal = a; rendre(); };
    }
    const deLAnnee = notes.filter(n => n.annee === anneeJournal);
    for (const mois of [...new Set(deLAnnee.map(n => n.mois))]) {
      const l = deLAnnee.filter(n => n.mois === mois), [an, mm] = mois.split("-");
      const t = racine.createDiv({ cls: "portulan-journal-mois" });
      t.createSpan({ text: majuscule(MOIS[Number(mm) - 1]) + " " + an });
      t.createSpan({ cls: "portulan-journal-filet" });
      const visibles = deplies.has(mois) ? l : l.slice(0, 8);
      for (const n of visibles) {
        const ligne = racine.createDiv({ cls: "portulan-journal-ligne", attr: { role: "link", tabindex: "0" } });
        OBS.setIcon(ligne.createSpan({ cls: "portulan-journal-icone" }), n.icone);
        ligne.createSpan({ cls: "portulan-journal-nom", text: n.nom });
        const m = window.moment(n.jour, "YYYY-MM-DD");
        ligne.createSpan({ cls: "portulan-journal-meta", text: n.libelle });   // type seulement : la date est dans le nom (2026-12-05)
        ligneFichier(ligne, n.f);
      }
      if (l.length > visibles.length) {
        const plus = racine.createEl("button", { cls: "portulan-journal-plus", text: "Afficher les " + (l.length - visibles.length) + " autres notes de " + MOIS[Number(mm) - 1] });
        plus.onclick = () => { deplies.add(mois); rendre(); };
      }
    }
  };
  let attente = null;
  const plusTard = f => { if (f && !nfc(f.path || "").startsWith(dossier() + "/")) return; clearTimeout(attente); attente = setTimeout(rendre, 300); };
  enfant.registerEvent(app.vault.on("create", plusTard));
  enfant.registerEvent(app.vault.on("delete", plusTard));
  enfant.registerEvent(app.vault.on("rename", (f, ancien) => { if (nfc(ancien).startsWith(dossier() + "/")) plusTard(); else plusTard(f); }));
  enfant.registerEvent(app.metadataCache.on("changed", plusTard));
  rendre();
};
// Idées (2026-12-03) : la page Portulan/Tableaux/Idées.md, bloc ```portulan idées```, ouverte par l'entrée Liste du menu
// Idées du ruban. Même allure que la page Journal, sans onglets ni sections : une ligne par idée, de la plus récemment
// modifiée à la plus ancienne. Chaque ligne : le pictogramme de l'idée, l'intitulé, puis le type, l'état et la date de
// modification (l'année seulement si ce n'est pas l'année en cours). La page se redessine quand une note change.
const assurerPageIdees = async () => {
  const f = trouver(CHEMIN_PAGE_IDEES);
  if (f instanceof OBS.TFile) return f;
  const d = CHEMIN_PAGE_IDEES.slice(0, CHEMIN_PAGE_IDEES.lastIndexOf("/"));
  if (!trouver(d)) await app.vault.createFolder(d).catch(() => {});
  return app.vault.create(CHEMIN_PAGE_IDEES, "```portulan\nidées\n```\n");
};
const blocIdees = (el, ctx) => {
  const enfant = new OBS.MarkdownRenderChild(el);
  ctx.addChild(enfant);
  const rendre = () => {
    el.empty();
    const racine = el.createDiv({ cls: "portulan-page-journal" });
    const idees = app.vault.getMarkdownFiles()
      .filter(f => nfc(texte(app.metadataCache.getFileCache(f)?.frontmatter?.type)).toLowerCase() === TYPE_IDEE)
      .sort((a, b) => b.stat.mtime - a.stat.mtime);
    if (!idees.length) { racine.createDiv({ cls: "portulan-journal-vide", text: "Aucune idée." }); return; }
    for (const f of idees) {
      const fm = app.metadataCache.getFileCache(f)?.frontmatter || {};
      const ligne = racine.createDiv({ cls: "portulan-journal-ligne", attr: { role: "link", tabindex: "0" } });
      OBS.setIcon(ligne.createSpan({ cls: "portulan-journal-icone" }), IC.idee);
      ligne.createSpan({ cls: "portulan-journal-nom", text: nfc(f.basename).replace(/ \(idée\)$/, "") });
      const date = window.moment(f.stat.mtime).format("YYYY-MM-DD");   // AAAA-MM-JJ partout (2026-12-06)
      const meta = [liste(fm.categorie).map(x => nettoyer(texte(x))).filter(Boolean).join(", "), nettoyer(texte(fm.etat)), date].filter(Boolean);
      ligne.createSpan({ cls: "portulan-journal-meta", text: meta.join(" · ") });
      ligneFichier(ligne, f);
    }
  };
  let attente = null;
  const plusTard = () => { clearTimeout(attente); attente = setTimeout(rendre, 300); };
  enfant.registerEvent(app.vault.on("create", plusTard));
  enfant.registerEvent(app.vault.on("delete", plusTard));
  enfant.registerEvent(app.vault.on("rename", plusTard));
  enfant.registerEvent(app.metadataCache.on("changed", plusTard));
  rendre();
};
// Tableau des raccourcis personnalisés (2026-11-21) : bloc ```portulan raccourcis```, dans l'aide-mémoire. Généré à
// partir de hotkeys.json à chaque affichage de la note : un raccourci changé dans les paramètres d'Obsidian y apparaît.
// Seules les commandes offertes dans le coffre sont listées. Noms des commandes tels que la palette les affiche
// (app.commands, partie non documentée d'Obsidian; à défaut, l'identifiant); « Templater : » est retiré des commandes
// de Portulan. Chiffres d'abord (position dans le menu +), puis lettres. Touches du système en cours (macOS ou Windows).
const blocRaccourcis = async el => {
  const tous = S.lireRaccourcis ? await S.lireRaccourcis() : {};
  const prefixe = (MODULE?.manifest?.id || "templater-obsidian") + ":";
  const estPortulan = id => id.startsWith(prefixe + "portulan") || id === prefixe + "modifier-propriete";
  const lignes = [];
  for (const [id, l] of Object.entries(tous)) {
    const c = app.commands?.commands?.[id];
    if (!c || !Array.isArray(l)) continue;
    const nom = estPortulan(id) ? String(c.name).replace(/^Templater\s*:\s*/, "") : String(c.name);
    for (const h of l) lignes.push({ nom, h });
  }
  const rang = h => (/^\d$/.test(String(h.key)) ? "0" : "1") + String(h.key).toUpperCase() + (h.modifiers || []).join("");
  lignes.sort((a, b) => rang(a.h).localeCompare(rang(b.h)) || a.nom.localeCompare(b.nom, "fr"));
  if (!lignes.length) { el.createEl("p", { text: "Aucun raccourci personnalisé." }); return; }
  const table = el.createEl("table", { cls: "portulan-raccourcis" });
  const entete = table.createEl("thead").createEl("tr");
  for (const x of ["Action", "Raccourci"]) entete.createEl("th", { text: x });
  const corps = table.createEl("tbody");
  for (const { nom, h } of lignes) {
    const r = corps.createEl("tr");
    r.createEl("td", { text: nom });
    r.createEl("td").createEl("code", { text: S.formatTouche(h) });
  }
};
const blocCreer = (el, ctx) => {
  // Note du jour (2026-11-08) : plus de bouton, la création passe par le menu Créer du ruban. Restent les
  // liens des activités de la journée, sur une ligne : « Activités de la journée : Réunion RCS · Duo avec Prénom ».
  const jour = (ctx.sourcePath.split("/").pop() || "").replace(/\.md$/, "");
  const liens = el.createDiv({ cls: "portulan-jour" });
  const dessiner = () => {
    liens.empty();
    const notes = /^\d{4}-\d{2}-\d{2}$/.test(jour) ? notesDuJour(jour) : [];
    el.toggleClass("portulan-vide", !notes.length);
    if (!notes.length) return;
    liens.createSpan({ text: "Activités de la journée :" });
    const cfg = reglages();
    notes.forEach((f, k) => {
      const fm = app.metadataCache.getFileCache(f)?.frontmatter || {}, type = texte(fm.type);
      const libelle = type === TYPE_REUNION ? "Réunion interne" : type === TYPE_DUO && cfg ? "Duo avec " + prenom(autreDe(cfg, fm))
        : f.basename.replace(/^\d{4}-\d{2}-\d{2} /, "");
      if (k) liens.createSpan({ text: "·", cls: "portulan-point" });
      const a = liens.createEl("a", { text: libelle, cls: "internal-link", href: f.path });
      a.onclick = e => { e.preventDefault(); app.workspace.openLinkText(f.path, ctx.sourcePath, OBS.Keymap.isModEvent(e)); };
    });
  };
  dessiner();
  const enfant = new OBS.MarkdownRenderChild(el);
  let minuterie = null;
  const plusTard = () => { clearTimeout(minuterie); minuterie = setTimeout(dessiner, 500); };
  enfant.registerEvent(app.metadataCache.on("changed", plusTard));
  enfant.registerEvent(app.vault.on("delete", plusTard));
  enfant.registerEvent(app.vault.on("rename", plusTard));
  ctx.addChild(enfant);
};
// Ajouter au suivi : seulement sur une note de projet (dossier des projets s'il existe).
const AUTRES_TYPES = ["rencontre", "évènement", "formation", TYPE_DUO, TYPE_COMMUNE, "réunion d'équipe", TYPE_REUNION, "partie de réunion",
                      TYPE_POINT, TYPE_COMPTE_RENDU, TYPE_EQUIPE, "réglages", "listes", "contact", "dossier", "ressource de travail", "référence", TYPE_IDEE];   // TYPE_IDEE : 2026-11-29
const estNoteDeProjet = fichier => {
  const p = nfc(fichier.path), dossier = dossierProjets();
  if (dossier) return p.startsWith(nfc(dossier) + "/");
  if (p.startsWith(nfc("0. Journal/"))) return false;
  return !AUTRES_TYPES.includes(texte(app.metadataCache.getFileCache(fichier)?.frontmatter?.type));
};
// Style des boutons de Portulan : fond inversé selon le thème, petite taille.
{
  // Style remplacé à chaque lancement du script (2026-11-05) : une nouvelle version s'applique sans redémarrer.
  let st = document.getElementById("portulan-style");
  if (!st) { st = document.createElement("style"); st.id = "portulan-style"; document.head.appendChild(st); }
  // Bouton par défaut de Primer, petite taille (2026-11-06) : fond neutre, bordure fine, coins de 6 px.
  st.textContent = ".portulan-bouton{height:28px;padding:0 12px;border:1px solid var(--background-modifier-border)!important;"
    + "border-radius:6px;background:var(--interactive-normal)!important;color:var(--text-normal)!important;box-shadow:none!important;"
    + "font-size:14px;font-weight:var(--font-medium,500);white-space:nowrap;display:inline-flex;align-items:center;gap:4px;cursor:pointer}"
    + ".portulan-bouton:hover{background:var(--interactive-hover)!important}"
    + ".portulan-caret{font-size:10px;color:var(--text-muted)}"
    + ".portulan-ligne{display:flex;align-items:flex-start;gap:16px;margin:4px 0}"
    // Passerelle (2026-12-01) : colonne de 480 px (largeur de la recherche), texte de 12 px partout (celui des boutons), logo
    // de 88 px, d'après Primer : champ de 40 px, boutons
    // « Ajouter un jalon » (28 px) qui se partagent la largeur, liste d'éléments de 32 px, titre de groupe de 12 px.
    + ".portulan-passerelle-hote>:not(.portulan-passerelle){display:none!important}"
    + ".portulan-passerelle-hote{display:block!important;overflow-y:auto}"
    + ".portulan-passerelle{width:480px;max-width:calc(100% - 32px);margin:0 auto;padding:96px 0 32px;display:flex;flex-direction:column}"
    + ".portulan-passerelle-logo{display:flex;justify-content:center;margin-bottom:40px}.portulan-passerelle-logo img{height:88px;max-width:100%}"
    + ".theme-dark .portulan-logo-clair,.theme-light .portulan-logo-sombre{display:none}"
    + ".portulan-passerelle-recherche{display:flex;align-items:center;gap:10px;width:100%;height:40px;padding:0 10px 0 12px;"
    + "border:1px solid var(--background-modifier-border)!important;border-radius:6px;background:var(--background-primary)!important;"
    + "box-shadow:none!important;color:var(--text-muted);font-size:14px;font-weight:400;cursor:text}"
    + ".portulan-passerelle-indice{flex:1;text-align:left}.portulan-passerelle-loupe,.portulan-passerelle-loupe svg{width:16px;height:16px;display:flex}"
    // Indice en gris, loupe dans la couleur du texte (2026-12-03), sans points de suspension, comme le champ de recherche
    // de GitHub. Le texte tapé et les résultats restent dans la couleur du texte.
    + ".portulan-passerelle-indice{color:var(--text-muted)!important}.portulan-passerelle-loupe{color:var(--text-normal)!important}"
    + ".portulan-passerelle-recherche kbd{font-size:14px;line-height:18px;padding:0 6px;border:1px solid var(--background-modifier-border);"
    + "border-radius:6px;background:transparent;box-shadow:none;color:var(--text-muted)}"
    + ".portulan-passerelle-boutons{display:flex;gap:8px;margin-top:12px}"
    + ".portulan-passerelle-boutons .portulan-bouton{flex:1;min-width:0;justify-content:center}"
    + ".portulan-passerelle-titre{margin:32px 0 4px 8px;font-size:14px;font-weight:600;color:var(--text-muted)}"
    + ".portulan-passerelle-element{display:flex;align-items:center;gap:10px;height:40px;padding:0 8px;border-radius:6px;font-size:14px;"
    + "color:var(--text-normal);cursor:pointer}.portulan-passerelle-element:hover{background:var(--background-modifier-hover)}"
    + ".portulan-passerelle-icone,.portulan-passerelle-icone svg{width:16px;height:16px;display:flex;color:var(--text-muted)}"
    + ".portulan-passerelle-nom{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}"
    + ".portulan-passerelle-meta{font-size:14px;color:var(--text-muted);white-space:nowrap}"
    // X des menus (2026-12-01) : gris, à droite du titre; plus foncé au survol.
    + ".portulan-menu-fermer{margin-left:auto;display:inline-flex;align-items:center;justify-content:center;width:20px;height:20px;"
    + "border-radius:4px;color:var(--text-faint);cursor:pointer;pointer-events:auto}"
    + ".portulan-menu-fermer:hover{color:var(--text-normal);background:var(--background-modifier-hover)}"
    + ".portulan-menu-fermer svg{width:14px;height:14px}"
    // Champ d'Omnisearch (2026-12-01) : loupe à gauche et X à droite, dans le champ, comme la Passerelle et GitHub.
    + ".portulan-omni-champ{position:relative}"
    + ".portulan-omni-loupe{position:absolute;left:12px;top:50%;transform:translateY(-50%);display:flex;color:var(--text-normal);pointer-events:none}"
    + ".portulan-omni-loupe svg{width:16px;height:16px}"
    + ".portulan-omni-fermer{position:absolute;right:10px;top:50%;transform:translateY(-50%);margin:0}"
    // Champ de recherche de la barre latérale (2026-12-02) : celui de la Passerelle, en 32 px depuis le 2026-12-08 (28 px
    // avant), la taille medium des contrôles de Primer (@primer/primitives : --control-medium-size 2rem, --control-medium-gap
    // 0.5rem, --control-medium-paddingInline-normal 0.75rem); loupe de 16 px; boutons voisins de 32 px. Ses dimensions dans
    // Omnisearch (portulan-omni-petit) sont dans github-primer.css.
    + ".portulan-explorateur-boite{padding:4px 8px 6px;display:flex;align-items:center;gap:4px}.portulan-explorateur-boite .portulan-explorateur-recherche{flex:1;min-width:0}"
    + ".portulan-explorateur-journal{flex:none;display:flex;align-items:center;justify-content:center;width:32px;height:32px;padding:0;margin:0;color:var(--icon-color);background:transparent;box-shadow:none;border:0}"
    + ".portulan-explorateur-journal:hover{color:var(--icon-color-hover);background:var(--background-modifier-hover)}.portulan-explorateur-journal svg{width:16px;height:16px}"
    // Icônes de 16 px (2026-12-08; 24 px quelques heures) : l'Octicon d'un IconButton de Primer de 32 px, comme les icônes
    // des notes; Tout réduire compris (fold et unfold d'Octicons, par github-primer.css).
    + ".portulan-explorateur-recherche{display:flex;align-items:center;gap:8px;width:100%;height:32px;padding:0 12px;"
    + "border:1px solid var(--background-modifier-border)!important;border-radius:6px;background:var(--background-primary)!important;"
    + "box-shadow:none!important;color:var(--text-muted);font-size:14px;font-weight:400;cursor:text}"
    + ".portulan-explorateur-recherche .portulan-passerelle-loupe,.portulan-explorateur-recherche .portulan-passerelle-loupe svg{width:16px;height:16px}"
    + ".portulan-omni-petit .portulan-omni-loupe{left:12px}.portulan-omni-petit .portulan-omni-loupe svg{width:16px;height:16px}"
    + ".portulan-omni-petit .portulan-omni-fermer{right:4px}"
    + ".portulan-liens{display:flex;flex-direction:column;gap:2px;font-size:var(--font-ui-small)}"
    + ".portulan-resultat{margin:4px 0 0;font-size:var(--font-ui-small);color:var(--text-muted)}"
    // Dialogues (2026-11-08), d'après Dialog et FormControl de Primer. Règles de contenu et de disposition des
    // fenêtres : README.md de portulan_pour_obsidian, section « Fenêtres de Portulan » (source unique, 2026-11-26).
    + ".portulan-dialogue{width:min(600px,92vw)}.portulan-dialogue .modal-title{font-size:var(--font-ui-large);font-weight:600;padding-bottom:0;border-bottom:none}"
    + ".portulan-intro{color:var(--text-muted);margin:0 0 4px}.portulan-corps{display:flex;flex-direction:column;gap:16px;margin-top:12px}.portulan-dialogue .modal-content{font-size:.875rem}"
    // Une colonne et sections titrées (2026-11-27). Tous les champs sur toute la largeur (Primer : « fill the width of
    // its parent »); des largeurs variables ont été jugées peu jolies. Titre de section d'après Subhead de Primer
    // (« Use Subhead as the start of a section ») : une ligne fine dessous. Le titre de la fenêtre est plus grand.
    + ".portulan-rangee{display:flex;flex-direction:column;gap:16px}.portulan-ligne{display:grid;gap:16px;align-items:start}"
    // Section sur deux colonnes (2026-12-01) : grille de deux colonnes égales. L'espace de 12 px entre les champs vient
    // de la règle commune des fenêtres, plus bas.
    + ".portulan-dialogue .portulan-pile.portulan-deux-colonnes{display:grid;grid-template-columns:repeat(2,minmax(0,1fr))}"
    // Cases d'une section sur deux colonnes (2026-12-01) : à la hauteur du champ voisin, et non de son
    // libellé. Une case seule descend au bas de sa rangée; un groupe de cases est centré sur 32 px, la hauteur d'un champ.
    + ".portulan-deux-colonnes>.portulan-champ:has(>.portulan-case){align-self:end;min-height:32px;display:flex;align-items:center}"
    + ".portulan-deux-colonnes .portulan-cases{min-height:32px;align-content:center;align-items:center}"
    // Date vide (2026-12-01) : « AAAA-MM-JJ » en majuscules, comme la notation des dates de Portulan,
    // au lieu de « aaaa-mm-jj », le gabarit du champ de date de Chromium en français. Les chiffres ne changent pas.
    + ".portulan-dialogue input[type=date]::-webkit-datetime-edit{text-transform:uppercase}"
    + ".portulan-section{display:flex;flex-direction:column;gap:10px;margin-top:8px}.portulan-section-titre{font-size:var(--font-ui-medium);font-weight:600;padding-bottom:0;border-bottom:none}"
    + ".portulan-dialogue{max-height:90vh;overflow-y:auto}"
    + ".portulan-libelle{font-weight:600;margin-bottom:6px}.portulan-requis{color:var(--text-error)}"
    + ".portulan-saisie,.portulan-liste{width:100%;height:32px}textarea.portulan-saisie{height:auto}.portulan-autre{margin-top:6px}"
    + ".portulan-aide{font-size:var(--font-ui-smaller);color:var(--text-muted);margin-top:4px}"
    + ".portulan-message{display:none;font-size:var(--font-ui-smaller);color:var(--text-error);margin-top:4px}"
    + ".portulan-erreur .portulan-message{display:block}.portulan-erreur .portulan-saisie{border-color:var(--text-error)!important}"
    + ".portulan-cases{display:grid;grid-template-columns:1fr 1fr;gap:6px 12px}.portulan-cases-colonne{grid-template-columns:1fr;gap:8px}.portulan-dialogue .portulan-case small{display:inline;margin:0 0 0 8px;line-height:inherit}.portulan-retrait{margin:-4px 0 0 24px}.portulan-inactif{opacity:.45}.portulan-inactif *{pointer-events:none}.portulan-pile{display:flex;flex-direction:column;gap:16px;min-width:0}.portulan-pile-groupe{gap:8px}.portulan-groupe-ligne{flex-direction:row;flex-wrap:wrap;gap:6px 12px;align-items:flex-start;min-height:32px}.portulan-groupe-ligne .portulan-retrait{flex:0 0 100%;margin:0}.portulan-cases{min-height:32px;align-items:start}.portulan-pile-groupe .portulan-case,.portulan-cases .portulan-case,.portulan-filtre-ligne{font-size:var(--font-ui-smaller)}.portulan-pile-groupe .portulan-retrait{margin-top:0}.portulan-sections{gap:16px}.portulan-separateur{display:none}"
    + ".portulan-case,.portulan-choix{display:flex;align-items:flex-start;gap:8px;cursor:pointer}"
    + ".portulan-case input,.portulan-choix input{margin:0;flex:none}.portulan-case>span,.portulan-choix>span{line-height:var(--checkbox-size,16px)}.portulan-case small,.portulan-choix small{line-height:1.3;margin-top:2px}.portulan-choix{margin-bottom:8px}"
    + ".portulan-choix small,.portulan-case small{display:block;font-size:var(--font-ui-smaller);color:var(--text-muted)}"
    // Calendrier d'une option (2026-11-11) et liste filtrable, d'après le SelectPanel de Primer.
    + ".portulan-choix .portulan-date{display:block;width:180px;margin-top:6px}"
    + ".portulan-choix-ligne{display:flex;flex-wrap:wrap;column-gap:20px}.portulan-choix-ligne>:not(.portulan-choix){flex-basis:100%}"
    // Page Journal (2026-12-02) : onglets des années (UnderlineNav de Primer : texte gris, onglet actif souligné de la
    // couleur des onglets d'Obsidian), titres de mois suivis d'un filet, lignes de 36 px; 14 px partout.
    + ".portulan-page-journal{max-width:720px;font-size:14px;font-family:var(--font-interface)}"
    + ".portulan-journal-onglets{display:flex;gap:8px;border-bottom:1px solid var(--background-modifier-border);margin-bottom:8px}"
    + ".portulan-journal-onglet{display:inline-flex;align-items:center;gap:6px;height:36px;padding:0 8px;margin:0;border:0!important;border-radius:0;"
    + "background:none!important;box-shadow:none!important;color:var(--text-muted);font-size:14px;font-weight:400;cursor:pointer}"
    + ".portulan-journal-onglet.is-active{color:var(--text-normal);font-weight:600;box-shadow:inset 0 -2px 0 0 var(--gh-underlineNav-borderColor-active,var(--interactive-accent))!important}"
    + ".portulan-journal-compte{min-width:20px;padding:0 6px;border-radius:999px;background:var(--background-modifier-hover);font-size:12px;line-height:18px;text-align:center}"
    + ".portulan-journal-mois{display:flex;align-items:center;gap:8px;margin:20px 0 4px;font-weight:600}"   // tels qu'écrits : 2026-12-07
    + ".portulan-journal-filet{flex:1;border-top:1px solid var(--background-modifier-border)}"
    + ".portulan-journal-ligne{display:flex;align-items:center;gap:10px;height:36px;padding:0 8px;border-radius:6px;cursor:pointer}"
    + ".portulan-journal-ligne:hover{background:var(--background-modifier-hover)}"
    + ".portulan-journal-icone,.portulan-journal-icone svg{width:16px;height:16px;display:flex;color:var(--text-muted)}"
    + ".portulan-journal-nom{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}"
    + ".portulan-journal-meta{color:var(--text-muted);white-space:nowrap}"
    // Type d'un document (2026-12-08) : étiquette grise après le nom, Label de Primer (bordure, coins ronds, 12 px).
    + ".portulan-avec-etiquette .portulan-journal-nom{flex:0 1 auto}.portulan-avec-etiquette .portulan-journal-meta{margin-left:auto}"
    + ".portulan-etiquette-type{flex:none;padding:0 8px;border:1px solid var(--gh-borderColor-default,var(--background-modifier-border));"
    + "border-radius:999px;font-size:12px;line-height:18px;color:var(--text-muted)}"
    // Blocs Avancement et Documents d'une note (2026-12-05) : les lignes de la page Journal, l'icône alignée sur le texte.
    + ".portulan-bloc-liste{font-size:14px;font-family:var(--font-interface);margin:4px 0}.portulan-bloc-liste .portulan-journal-ligne{margin:0 -8px}"
    + ".portulan-bloc-liste .portulan-bloc-inerte{cursor:default}.portulan-bloc-liste .portulan-journal-meta{max-width:50%;overflow:hidden;text-overflow:ellipsis}"
    // Dates alignées (2026-12-06) : Mona Sans a des chiffres proportionnels (le 1 est étroit); tnum les rend de largeur égale.
    // Toutes les listes (page Journal, Idées, Accueil, blocs Avancement et Documents) et la fenêtre Avancement.
    // Pas au tableau de bord : ces chiffres, plus larges, coupaient la colonne Jalons.
    + ".portulan-journal-ligne,.portulan-passerelle-meta,.portulan-dialogue .portulan-jalons-date{font-variant-numeric:tabular-nums}"
    + ".portulan-bloc-liste .portulan-bloc-done,.portulan-bloc-liste .portulan-bloc-done svg{color:var(--gh-fgColor-done)}"
    + ".portulan-bloc-liste .portulan-bloc-open,.portulan-bloc-liste .portulan-bloc-open svg{color:var(--gh-fgColor-success)}"
    + "body .portulan-bloc-liste button.portulan-bloc-bascule{all:unset;display:block;margin:6px 0 2px;font-size:14px;font-weight:600;color:var(--gh-fgColor-muted);cursor:pointer}"
    + "body .portulan-bloc-liste button.portulan-bloc-bascule:hover{color:var(--gh-fgColor-default);text-decoration:underline}"
    + "body .portulan-bloc-liste button.portulan-bloc-bascule:focus-visible{outline:2px solid var(--gh-focus-outlineColor);outline-offset:2px;border-radius:3px}"
    + ".portulan-journal-plus{margin:4px 0 0 34px;padding:0;height:auto;border:0!important;background:none!important;box-shadow:none!important;"
    + "color:var(--portulan-lien,var(--text-accent));font-size:14px;cursor:pointer}.portulan-journal-vide{color:var(--text-muted)}"
    // Liste de noms en pastilles (2026-11-27), d'après TextInputWithTokens et Token de Primer.
    + ".portulan-jetons{display:flex;flex-wrap:wrap;align-items:center;gap:4px;min-height:32px;padding:3px 6px;border:1px solid var(--background-modifier-border);border-radius:var(--radius-s);background:var(--background-modifier-form-field);cursor:text}"
    + ".portulan-jetons:focus-within{border-color:var(--gh-focus-outlineColor);outline:2px solid var(--gh-focus-outlineColor);outline-offset:-2px}.portulan-erreur .portulan-jetons{border-color:var(--text-error)}"
    + ".portulan-jetons input{flex:1 1 140px;min-width:140px;height:24px;padding:0 4px;border:0!important;box-shadow:none!important;background:transparent!important}"
    + ".portulan-jeton{display:inline-flex;align-items:center;gap:2px;height:24px;padding:0 2px 0 10px;border-radius:999px;border:1px solid var(--background-modifier-border);background:var(--background-secondary);font-size:var(--font-ui-smaller);white-space:nowrap;cursor:default}"
    + ".portulan-dialogue .portulan-jeton-retirer{display:inline-flex;align-items:center;justify-content:center;width:20px;height:20px;padding:0;margin:0;border:0;border-radius:50%;background:transparent;box-shadow:none;color:var(--text-muted);cursor:pointer}"
    + ".portulan-dialogue .portulan-jeton-retirer:hover{color:var(--text-normal);background:var(--background-modifier-hover)}.portulan-jeton-retirer svg{width:12px;height:12px}"
    + ".portulan-suggestions{margin-top:4px;padding:4px 0;max-height:200px;overflow-y:auto;border:1px solid var(--background-modifier-border);border-radius:var(--radius-s);background:var(--background-primary)}"
    + ".portulan-suggestion{display:flex;align-items:baseline;gap:6px;padding:4px 10px;cursor:pointer}.portulan-suggestion.is-active,.portulan-suggestion:hover{background:var(--background-modifier-hover)}"
    + ".portulan-suggestion small{font-size:var(--font-ui-smaller);color:var(--text-muted)}.portulan-suggestion-ajout{color:var(--text-muted)}.portulan-suggestion-vide{padding:4px 10px;color:var(--text-muted)}"
    // Typographie des fenêtres (2026-11-27, option A), d'après l'échelle de Primer, en rem : titre de la
    // fenêtre Title medium (1,25 rem, semi-gras); titre de section Title small (1 rem, semi-gras), couleur normale (gris
    // essayé puis écarté; depuis le 2026-12-03, voir plus bas : en gris, comme un titre de menu); libellé Body medium semi-gras (0,875 rem); texte saisi, choix et pastilles Body medium normal; aide et
    // messages Caption (0,75 rem). Graisses par variables (Primer : « Use weight CSS variables to set font-weight »).
    + ".portulan-dialogue .modal-title{font-size:1.25rem;font-weight:var(--font-semibold)}"
    + ".portulan-dialogue .modal-title{display:flex;align-items:center;gap:8px}.portulan-titre-icone{display:inline-flex;color:var(--text-muted)}"
    + ".portulan-titre-icone svg{width:16px;height:16px}"   // 16 px avec un titre de 14 px (2026-12-02)
    + ".portulan-dialogue .modal-content,.portulan-dialogue .portulan-intro{font-size:.875rem}"
    + ".portulan-dialogue .portulan-section-titre{font-size:1rem;font-weight:var(--font-semibold)}"
    + ".portulan-dialogue .portulan-libelle{font-size:.875rem;font-weight:var(--font-semibold);color:var(--text-normal)}"
    // Fenêtres sans filets (2026-12-03) : ni sous le titre ni sous les titres de section. Titre de section en gris,
    // semi-gras, 0,875 rem, comme le titre d'un menu du ruban (GroupHeading de Primer); libellés des champs dans la
    // couleur du texte. Un peu plus d'espace avant chaque section remplace le filet.
    + ".portulan-dialogue .portulan-section-titre{font-size:.875rem;line-height:18px;font-weight:var(--font-semibold);color:var(--text-muted)}"
    + ".portulan-dialogue .portulan-saisie,.portulan-dialogue select.portulan-liste,.portulan-dialogue .portulan-jetons input,.portulan-dialogue .portulan-jeton,"
    + ".portulan-dialogue .portulan-case,.portulan-dialogue .portulan-choix,.portulan-dialogue .portulan-suggestion{font-size:.875rem;font-weight:var(--font-normal)}"
    + ".portulan-dialogue .portulan-aide,.portulan-dialogue .portulan-message,.portulan-dialogue .portulan-case small,.portulan-dialogue .portulan-choix small,"
    + ".portulan-dialogue .portulan-suggestion small,.portulan-dialogue .portulan-suggestion-vide{font-size:.875rem;font-weight:var(--font-normal)}"
    // Champs uniformes (2026-11-27) : listes déroulantes, textes, dates et listes de noms ont le même fond,
    // la même bordure et les mêmes coins, comme Select et TextInput de Primer. La flèche de la liste reste.
    + ".portulan-dialogue select.portulan-liste,.portulan-dialogue select.portulan-liste:hover,.portulan-dialogue input.portulan-saisie,.portulan-dialogue .portulan-jetons{"
    + "background-color:var(--background-modifier-form-field);border:1px solid var(--background-modifier-border);border-radius:var(--radius-s);box-shadow:none}"
    + ".portulan-dialogue textarea.portulan-saisie{"
    + "background-color:var(--background-modifier-form-field);border:1px solid var(--background-modifier-border);border-radius:var(--radius-s);box-shadow:none}"
    // Focus des champs (2026-12-06) : le contour bleu des boutons et des listes (focus de Primer), au clavier comme à la
    // saisie; une liste, seulement au clavier, comme dans la règle générale de github-primer.css. Un champ de date garde
    // son contour quand le focus passe à son bouton de calendrier (:focus-within).
    + ".portulan-dialogue :is(input.portulan-saisie,textarea.portulan-saisie):is(:focus,:focus-within),.portulan-dialogue select.portulan-liste:focus-visible{border-color:var(--gh-focus-outlineColor);outline:2px solid var(--gh-focus-outlineColor);outline-offset:-2px}"
    // Zone de texte multiligne (2026-12-02) : même aspect qu'un champ d'une ligne (32 px au départ); sa hauteur suit
    // le texte (script), sans poignée de redimensionnement.
    + ".portulan-dialogue textarea.portulan-multiligne{height:auto;min-height:32px;resize:none;padding:5px 8px;line-height:1.45;overflow-y:hidden;display:block}"
    // Section repliable (2026-11-27) : titre en bouton, chevron, résumé en gris; espacement resserré (C) : 12 px entre
    // les champs au lieu de 16, moins d'espace avant un titre de section.
    + ".portulan-dialogue .portulan-section-bouton{display:flex;align-items:center;justify-content:flex-start;gap:6px;width:100%;height:auto;padding:0;margin:0;border:0;border-radius:0;"
    + "background:none;box-shadow:none;font:inherit;color:inherit;cursor:pointer;text-align:left}"
    + ".portulan-dialogue .portulan-section-bouton:hover{background:none}.portulan-chevron{display:inline-flex;color:var(--text-muted);transition:transform .1s}"
    + ".portulan-chevron svg{width:16px;height:16px}.portulan-section-repliable.is-ouvert .portulan-chevron{transform:rotate(90deg)}"
    + ".portulan-dialogue .portulan-section-resume{margin-left:auto;padding-left:12px;font-size:.875rem;font-weight:var(--font-normal);color:var(--text-muted);"
    + "white-space:nowrap;overflow:hidden;text-overflow:ellipsis;min-width:0}"
    + ".portulan-dialogue .portulan-corps,.portulan-dialogue .portulan-rangee,.portulan-dialogue .portulan-pile:not(.portulan-pile-groupe){gap:12px}"
    + ".portulan-dialogue .portulan-section{gap:8px;margin-top:12px}.portulan-dialogue .portulan-libelle{margin-bottom:4px}"
    + ".portulan-pied{display:flex;justify-content:flex-end;gap:8px;margin:8px calc(-1 * var(--size-4-4)) calc(-1 * var(--size-4-4));"
    + "padding:var(--size-4-4)}"
    // Ligne d'état (2026-11-08) : icône, puis compléments séparés par « · ».
    + ".portulan-etat{display:flex;flex-wrap:wrap;align-items:center;gap:6px;font-size:var(--font-ui-smaller);color:var(--text-muted)}"
    + ".portulan-etat-icone{display:inline-flex}.portulan-etat-icone svg{width:14px;height:14px}"
    + ".portulan-point{color:var(--text-faint)}"
    + ".portulan-jour{display:flex;flex-wrap:wrap;align-items:center;gap:6px;font-size:var(--font-ui-smaller);color:var(--text-muted)}"
    // Bouton partager, en haut de la note (2026-11-05) : peu d'espace sous les propriétés.
    // Espace au-dessus réduit (le reste vient de la zone des propriétés d'Obsidian, d'où la marge négative);
    // espace au-dessous comme entre deux paragraphes.
    + ".portulan-partager{margin:-12px 0 0;padding-bottom:16px}.portulan-partager .portulan-resultat{margin:0}"
    + ".portulan-partager.portulan-vide{display:none}"
    // Type « info » (icône et couleur d'Obsidian) avec la mention « portulan » : [!info|portulan].
    // Encadré d'une copie de projet : bannière Primer (« Flash », 2026-11-06). Fond bleu très pâle, bordure
    // bleue fine, coins arrondis; icône à gauche; texte en couleur normale, taille de l'interface, sur un
    // seul bloc. !important : le thème et l'aperçu en direct imposent leurs propres marges aux encadrés.
    + ".callout[data-callout-metadata='portulan']{display:grid!important;grid-template-columns:16px 1fr;column-gap:8px;align-items:start;"
    + "margin-top:16px!important;padding:12px 16px!important;border:1px solid rgba(var(--callout-color),0.4)!important;"
    + "border-radius:6px!important;background:rgba(var(--callout-color),0.1)!important;mix-blend-mode:normal;"
    + "font-size:var(--font-ui-small);line-height:1.5}"
    + ".callout[data-callout-metadata='portulan'] .callout-title{display:contents!important}"
    + ".callout[data-callout-metadata='portulan'] .callout-icon{grid-column:1;grid-row:1/span 2;color:rgb(var(--callout-color));margin-top:2px}"
    + ".callout[data-callout-metadata='portulan'] .callout-icon svg{width:16px;height:16px}"
    + ".callout[data-callout-metadata='portulan'] .callout-title-inner{grid-column:2;font-weight:var(--font-normal);color:var(--text-normal)}"
    + ".callout[data-callout-metadata='portulan'] .callout-title-inner strong{font-weight:var(--font-semibold)}"
    + ".callout[data-callout-metadata='portulan'] .callout-content{grid-column:2;padding:0!important;margin:0!important;color:var(--text-normal)}"
    + ".callout[data-callout-metadata='portulan'] .callout-content>*{margin:0!important}"
    + ".block-language-portulan{margin-block:0!important;padding-block:0!important}"
    // Bannière d'avertissement (2026-11-27), d'après Banner de Primer : icône, titre semi-gras, texte, × à droite.
    + ".portulan-banniere{display:flex;align-items:flex-start;gap:8px;margin:4px 0 8px;padding:8px 12px;border:1px solid rgba(var(--color-yellow-rgb),.4);"
    + "border-radius:6px;background:rgba(var(--color-yellow-rgb),.08);font-size:var(--font-ui-small);line-height:1.5}"
    + ".portulan-banniere-icone{display:inline-flex;color:rgb(var(--color-yellow-rgb));margin-top:2px}.portulan-banniere-icone svg{width:16px;height:16px}"
    + ".portulan-banniere-succes{border-color:rgba(var(--color-green-rgb),.4);background:rgba(var(--color-green-rgb),.08)}"
    + ".portulan-banniere-succes .portulan-banniere-icone{color:rgb(var(--color-green-rgb))}"
    + ".portulan-banniere-corps{flex:1;min-width:0}.portulan-banniere-titre{font-weight:var(--font-semibold)}.portulan-banniere-corps p{margin:0}"
    + ".portulan-banniere .portulan-banniere-fermer{display:inline-flex;align-items:center;justify-content:center;width:24px;height:24px;padding:0;margin:-2px -4px 0 0;"
    + "border:0;border-radius:6px;background:transparent;box-shadow:none;color:var(--text-muted);cursor:pointer}"
    + ".portulan-banniere .portulan-banniere-fermer:hover{color:var(--text-normal);background:var(--background-modifier-hover)}.portulan-banniere-fermer svg{width:16px;height:16px}"
    // Note de réunion RCS (2026-11-07) : sans propriétés ni bouton de code; le texte des parties comme du texte ordinaire.
    // Propriétés des réunions affichées (2026-11-30 : cohérence avec les autres notes); seul le bouton d'édition des blocs reste masqué.
    + ".portulan-reunion .edit-block-button{display:none!important}"
    // Blocs portulan (2026-11-08) : pas de bouton de code au survol, dans aucune note.
    + ".cm-embed-block:is(:has(.block-language-portulan),:has(.block-language-portulan-recu)) .edit-block-button{display:none!important}"
    // Ni cadre au survol (2026-12-06) : le thème GitHub Flavored Markdown encadre un bloc survolé (cm-embed-block:hover);
    // un bloc portulan, verrouillé, ne s'ouvre pas en code : le cadre laissait croire le contraire.
    + ".markdown-source-view.mod-cm6 .cm-embed-block:is(:has(.block-language-portulan),:has(.block-language-portulan-recu)):hover{box-shadow:none!important}"
    // Liens dans les listes Avancement et Documents (2026-12-06).
    + ".portulan-bloc-liste .portulan-journal-nom a{color:var(--link-color);text-decoration:none}.portulan-bloc-liste .portulan-journal-nom a:hover{text-decoration:underline}"
    // Notes communes (2026-11-08) : identifiants techniques masqués (les valeurs restent dans la note); libellé
    // « Modifiable par », selon le procédé de github-primer.css, qui ne se met pas à jour dans un coffre existant.
    + ".metadata-property[data-property-key='equipe_id'],.metadata-property[data-property-key='partage_id']{display:none!important}"
    + ".metadata-property[data-property-key='modifiable_par'] .metadata-property-key{position:relative}"
    + ".metadata-property[data-property-key='modifiable_par'] .metadata-property-key:not(:focus-within) .metadata-property-key-input{position:absolute;inset:0;opacity:0}"
    + ".metadata-property[data-property-key='modifiable_par'] .metadata-property-key:not(:focus-within)::after{content:'Modifiable par';display:block;"
    + "padding:0 var(--size-4-1);overflow:hidden;white-space:nowrap;text-overflow:ellipsis;color:var(--metadata-label-text-color,var(--text-muted));"
    + "font-size:var(--metadata-label-font-size,inherit);line-height:var(--input-height,30px);pointer-events:none}"
    + ".portulan-partie>:first-child{margin-top:0}.portulan-partie>:last-child{margin-bottom:0}"
    // Étiquette de nom (2026-11-30, variante C) : plus d'encadré. Le prénom, dans une pastille à bordure
    // (Label de Primer), précède le texte reçu, aligné sur celui de la note, dans un gris un peu plus doux.
    + ".portulan-recu{margin:10px 0 0;cursor:default}"
    + ".portulan-recu-entete{display:flex;align-items:center;margin-bottom:2px}"
    + ".portulan-recu-nom{display:inline-flex;align-items:center;height:20px;padding:0 8px;border:1px solid var(--background-modifier-border);"
    + "border-radius:999px;font-family:var(--font-interface);font-size:14px;font-weight:500;line-height:1;color:var(--text-muted)}"
    + ".portulan-recu-corps{color:color-mix(in srgb,var(--text-normal) 85%,var(--text-muted))}"
    + ".portulan-recu-point{display:inline-block;width:6px;height:6px;border-radius:3px;background:var(--interactive-accent);"
    + "margin-left:6px;vertical-align:middle}"
    + ".portulan-recu-corps>:first-child{margin-top:0}.portulan-recu-corps>:last-child{margin-bottom:0}"
    // Listes reçues alignées sur celles de la note (2026-11-30) : texte à
    // 22 px du bord, comme une liste en mode édition; sans encadré (2026-11-30), 22 px de retrait.
    + ".portulan-recu-corps :is(ul,ol)>li{margin-inline-start:22px}"
    + ".block-language-portulan-recu{margin-block:0!important;padding-block:0!important}"
    // Repères de partage (2026-11-30, variante C) : couche à part, à droite des titres de section des duos et des réunions.
    + ".portulan-a-reperes :is(.cm-sizer,.markdown-preview-sizer){position:relative}"
    + ".portulan-reperes{position:absolute;top:0;left:0;right:0;height:0;pointer-events:none;z-index:1}"
    + ".portulan-repere{position:absolute;display:flex;align-items:center;gap:6px;font-family:var(--font-interface);font-size:14px;"
    + "font-weight:400;line-height:1;color:var(--text-muted);white-space:nowrap}"
    + ".portulan-repere-icone{display:inline-flex}.portulan-repere-icone svg{width:14px;height:14px}"
    + ".portulan-a-reperes :is(.cm-line.HyperMD-header-2,.markdown-rendered h2){padding-inline-end:11rem}"
    // Duo et réunion interne : aucune propriété à ajouter (2026-11-30).
    + ".portulan-sans-ajout .metadata-container .metadata-add-button{display:none!important}"

    // Propriétés masquées (2026-11-05) : utiles au suivi et au partage, pas à l'utilisateur.
    + PROPRIETES_MASQUEES.map(k => ".metadata-property[data-property-key='" + k + "']").join(",") + "{display:none}"
    // Marqueur « nouveau » dans l'explorateur de fichiers (2026-11-05).
    + ".portulan-nouveau .nav-file-title-content::after,.portulan-nouveau .nav-folder-title-content::after{content:'';display:inline-block;"
    + "width:6px;height:6px;border-radius:3px;background:var(--interactive-accent);margin-left:6px;vertical-align:middle}"
    // Raccourci à droite d'une entrée du menu + (2026-11-21). L'extrait github-primer.css lui donne l'apparence du
    // KeybindingHint de Primer, comme dans la palette de commandes.
    + ".menu-item-title:has(>.portulan-touche){display:flex;align-items:center;gap:24px;flex:1 1 auto}"
    + ".portulan-touche{margin-left:auto;color:var(--text-faint);font-size:var(--font-ui-smaller);white-space:nowrap}";
}
if (MODULE && !S.interfaceInscrite) {
  S.interfaceInscrite = true;
  // Menu Créer (2026-11-08) : un seul point de création, comme « Create new… » de GitHub, le même dans les deux types
  // de coffre. Un type n'y paraît que si son modèle existe dans le coffre. Dans le ruban, et dans la palette de
  // commandes (« Créer une note Portulan »), qui ouvre le même menu près de l'icône.
  // Deux groupes séparés par un trait, sans titre (2026-11-21) : les créations les plus fréquentes d'abord (journal
  // quotidien, rencontre, évènement, projet), puis les fiches (ressource, contact, dossier). Réunion RCS et Duo se
  // choisissent dans la fenêtre « Créer une rencontre ». « Note commune » n'est plus dans le menu : S.nouvelleNoteEquipe
  // reste disponible pour les autres scripts.
  const dossierDuModele = re => {
    const e = (MODULE.settings?.folder_templates || []).find(x => re.test(texte(x.template)));
    return e ? texte(e.folder).replace(/^\/+|\/+$/g, "") : "";
  };
  // Note vide dans le dossier du type : Templater y applique le modèle du dossier, qui lit les valeurs.
  // Renvoie les valeurs saisies, ou null (2026-11-21) : les créations liées s'en servent pour lier la note.
  const creerDansDossier = async (dossier, cle, formulaire) => {
    const v = await formulaire();
    if (!v) return null;
    S[cle] = v;
    await creerDossiers(dossier);   // sous-dossiers de « 5. Contacts » (2026-12-01) : absents dans un coffre existant
    let nom = dossier + "/Sans titre.md", i = 1;
    while (trouver(nom)) nom = dossier + "/Sans titre " + (++i) + ".md";
    const f = await app.vault.create(nom, "");
    await ouvrir(f);
    curseurPourEcrire(f);
    return v;
  };
  // emplacement : valeurs → { dossier, nom } de la note (2026-12-01), voir creerDepuisModele.
  const avecValeurs = async (cle, formulaire, chemin, emplacement = () => ({})) => {
    const v = await formulaire();
    if (!v) return;
    S[cle] = v;
    curseurPourEcrire(await creerDepuisModele(chemin, emplacement(v)));
  };
  // Note ouverte (2026-11-21) : un projet ou une rencontre, dans l'onglet actif. Les fenêtres Contact, Ressource et
  // Dossier du menu + offrent de lier la nouvelle note à la note ouverte : le menu + reste le seul point de création, et
  // le lien ne demande plus de retour dans la note. Le lien est ajouté avec processFrontMatter (API publique), sans doublon.
  const sansCrochets = x => nfc(texte(x)).replace(/^\[\[|\]\]$/g, "").split("|")[0];
  const ajouterLien = (note, cle, nom) => app.fileManager.processFrontMatter(note, fm => {
    const l = liste(fm[cle]);
    if (!l.some(x => sansCrochets(x) === nfc(nom))) l.push("[[" + nom + "]]");
    fm[cle] = l;
  });
  const noteOuverte = () => {
    const f = app.workspace.getActiveFile();
    if (!(f instanceof OBS.TFile) || f.extension !== "md" || horsNotes(f.path)) return null;
    const fm = app.metadataCache.getFileCache(f)?.frontmatter || {}, type = texte(fm.type);
    return type === "projet" || type === "rencontre" ? { note: f, type, titre: nfc(f.basename), fm } : null;
  };
  // Lien ajouté seulement quand la nouvelle note porte son nom (2026-11-21) : le modèle la renomme après sa création.
  // Un lien écrit avant ce renommage s'affiche comme un lien vers une note absente (plus pâle). Sans la note après
  // 5 s (nom refusé par le modèle, par exemple), aucun lien n'est ajouté et un avis le dit.
  const attendreNote = async (nom, delai = 5000) => {
    for (const fin = Date.now() + delai; Date.now() < fin; await new Promise(r => setTimeout(r, 200)))
      if (app.metadataCache.getFirstLinkpathDest(nom, "")) return true;
    avis("la note « " + nom + " » est introuvable. Aucun lien n'a été ajouté.", 8000);
    return false;
  };
  const creerContact = async dossier => {
    const o = noteOuverte();
    const v = await creerDansDossier(dossier, "valeursContact", () => S.formulaireContact(o ? { [o.type]: o.titre } : {}));
    if (v && o && v.lier && await attendreNote(v.nom))
      await ajouterLien(o.note, o.type === "projet" ? v.role || "participants" : "participants", v.nom);
  };
  const creerRessource = dossier => {
    const o = noteOuverte();
    return creerDansDossier(dossier, "valeursRessource", () => S.formulaireRessource(o?.type === "projet" ? { projet: o.titre } : {}));
  };
  const creerDossier = async dossier => {
    const o = noteOuverte(), p = o?.type === "projet" ? o : null;
    const v = await creerDansDossier(dossier, "valeursDossier",
      () => S.formulaireDossier(p ? { projet: p.titre, actuel: liste(p.fm.dossier).map(sansCrochets)[0] || "" } : {}));
    if (v && p && v.ranger && await attendreNote(v.nom)) await app.fileManager.processFrontMatter(p.note, f => { f.dossier = ["[[" + v.nom + "]]"]; });
  };
  // Évènement : menu Créer et bouton de la note du jour (2026-12-01), créé dans 3. Ressources sous son nom.
  const creerEvenement = (date = "") => avecValeurs("valeursEvenement", () => S.formulaireEvenement({ date }), MODELE_EVENEMENT,
    v => ({ dossier: "3. Ressources", nom: v.nom }));
  // Rencontre, Réunion RCS ou Duo : une seule entrée du menu, la sorte se choisit dans la fenêtre (2026-11-21).
  // date : celle de la note du jour, pour son bouton « Créer une rencontre » (2026-12-01); sinon, aujourd'hui.
  const creerRencontre = async (jour = "") => {
    const v = await S.formulaireRencontre({ sortes: true, date: jour });
    if (!v) return;
    if (v.sorte === "rcs") return S.reunionRCS({ date: v.date });
    if (v.sorte === "duo") return S.nouvelleRencontre({ date: v.date, participant: v.participant });
    S.valeursRencontre = v;
    // Dossier de la note du jour de sa date, nom « AAAA-MM-JJ titre », comme dans le modèle Rencontre (2026-12-01).
    const date = v.date || aujourdhui();
    const nom = (date + " " + v.titre).replace(/[\\/:*?"<>|#^\[\]]/g, " ").replace(/\s+/g, " ").trim();
    curseurPourEcrire(await creerDepuisModele(MODELE_RENCONTRE, { dossier: dossierDuJour(date), nom }));
  };
  // Raccourcis du menu + (2026-11-21) : chaque entrée a sa commande, nommée comme le titre de sa fenêtre, pour recevoir
  // un raccourci. Raccourcis choisis : ⌥ ⌘ et la position dans le menu (1 à 7), dans hotkeys.json; ⌥ ⌘ J reste
  // aussi à la note du jour (commande daily-notes d'Obsidian). « commande » relie l'entrée à son raccourci.
  const idCommande = id => (MODULE.manifest?.id || "templater-obsidian") + ":" + id;
  const groupesCreer = () => {
    const modele = c => trouver(c) instanceof OBS.TFile;
    const dContact = dossierDuModele(/(^|\/)Contact\.md$/), dDossier = dossierDuModele(/(^|\/)Dossier\.md$/);
    const dRessource = dossierDuModele(/(^|\/)Ressource de travail\.md$/);
    // Sans modèle Rencontre dans le coffre, Réunion RCS et Duo gardent leurs propres entrées.
    const rencontres = modele(MODELE_RENCONTRE) ? [{ libelle: "Rencontre", icone: IC.rencontre, action: creerRencontre, commande: idCommande("portulan-rencontre") }]
      : [{ libelle: "Réunion interne", icone: IC.reunion, action: () => S.reunionRCS() }, { libelle: "Duo", icone: IC.duo, action: () => S.nouvelleRencontre() }];
    return [
      [ app.commands?.commands?.["daily-notes"] ? { libelle: "Note du jour", icone: IC.noteJourCreer, action: () => app.commands.executeCommandById("daily-notes"), commande: "daily-notes" } : null,
        ...rencontres,
        modele(MODELE_EVENEMENT) ? { libelle: "Évènement", icone: IC.evenement, action: () => creerEvenement(), commande: idCommande("portulan-evenement") } : null,
        ],
      // Second groupe (2026-11-26) : les notes classées, dans l'ordre des dossiers du coffre (1. Projets, 2. Dossiers,
      // 3. Ressources), puis Contact. Le premier groupe a les notes datées.
      [ { libelle: "Projet", icone: IC.projetCreer, action: () => S.nouveauProjet(), commande: idCommande("portulan-projet") },
        dDossier ? { libelle: "Dossier", icone: IC.dossier, action: () => creerDossier(dDossier), commande: idCommande("portulan-dossier") } : null,
        dRessource ? { libelle: "Ressource", icone: IC.ressource, action: () => creerRessource(dRessource), commande: idCommande("portulan-ressource") } : null,
        // Idée (2026-11-29) : retirée du menu Créer le 2026-12-03; elle se crée par le menu Idées du ruban et ⌃ ⌥ I.
        // Contact (2026-12-01) : une entrée qui déploie un sous-menu, Personne (⌥ ⌘ 7) et Organisation
        // (⌥ ⌘ 8), chacune dans son sous-dossier de « 5. Contacts ». Organisation seulement si son modèle existe.
        // Gestionnaire de contacts décoché (2026-12-02) : pas d'entrée Contact; le dossier « 5. Contacts » est masqué.
        dContact && S.contactsActif() ? { libelle: "Contact", icone: IC.contact, sous: [
          { libelle: "Personne", icone: IC.personne, action: () => creerContact(DOSSIER_CONTACTS), commande: idCommande("portulan-contact") },
          trouver(MODELES_AUTO + "Organisation.md") instanceof OBS.TFile ? { libelle: "Organisation", icone: IC.organisation,
            action: () => creerDansDossier(DOSSIER_ORGANISATIONS, "valeursOrganisation", () => S.formulaireOrganisation()).then(() => {}),
            commande: idCommande("portulan-organisation") } : null].filter(Boolean) } : null ]
    ].map(g => g.filter(Boolean)).filter(g => g.length);
  };
  const lancer = action => Promise.resolve().then(action).catch(e => avis("" + e.message, 8000));
  // Raccourci affiché à droite de chaque entrée (2026-11-21), comme dans les menus de macOS et dans Primer (raccourci en
  // fin d'élément de liste). Lu dans hotkeys.json à chaque ouverture du menu : un raccourci changé dans les réglages
  // d'Obsidian y apparaît. Le raccourci à chiffre passe en premier, puisqu'il suit la position dans le menu.
  const lireRaccourcis = async () => {
    try { return JSON.parse(await app.vault.adapter.read(app.vault.configDir + "/hotkeys.json")) || {}; } catch (e) { return {}; }
  };
  const formatTouche = (h, mac = OBS.Platform.isMacOS) => {
    const mods = h.modifiers || [];
    const ordre = mac ? ["Ctrl", "Alt", "Shift", "Mod", "Meta"] : ["Alt", "Ctrl", "Mod", "Shift", "Meta"];
    const noms = mac ? { Ctrl: "⌃", Alt: "⌥", Shift: "⇧", Mod: "⌘", Meta: "⌘" } : { Ctrl: "Ctrl", Alt: "Alt", Shift: "Shift", Mod: "Ctrl", Meta: "Win" };
    return [...new Set(ordre.filter(m => mods.includes(m)).map(m => noms[m]))].concat(String(h.key || "").toUpperCase()).join(" ");
  };
  const toucheDe = (raccourcis, commande) => {
    const l = Array.isArray(raccourcis[commande]) ? raccourcis[commande] : [];
    const h = l.find(k => /^\d$/.test(String(k.key))) || l[0];
    return h ? formatTouche(h) : "";
  };
  S.lireRaccourcis = lireRaccourcis; S.formatTouche = formatTouche;
  const titreAvecTouche = (libelle, touche) => {
    const f = document.createDocumentFragment();
    f.append(document.createTextNode(libelle));
    if (touche) { const s = document.createElement("span"); s.className = "portulan-touche"; s.textContent = touche; f.append(s); }
    return f;
  };
  // Titre des menus du ruban (2026-11-29) : le libellé de l'icône, celui qui paraît au passage de la
  // souris, en tête du menu. Entrée non cliquable (setIsLabel d'Obsidian, lu dans 1.15.1), en titre de groupe de Primer
  // (ActionList GroupHeading : 0,75 rem, semi-gras, gris; style dans github-primer.css).
  // X gris à droite du titre (2026-12-01) : ferme le menu.
  const boutonFermer = (i, menu) => {
    try {
      const x = i.dom?.createSpan?.({ cls: "portulan-menu-fermer", attr: { "aria-label": "Fermer" } });
      if (!x) return;
      OBS.setIcon(x, IC.fermer);
      x.addEventListener("click", e => { e.preventDefault(); e.stopPropagation(); menu.hide(); });
    } catch (e) { /* titre sans X */ }
  };
  const titreMenu = (m, titre) => m.addItem(i => {
    i.setTitle(titre);
    if (typeof i.setIsLabel === "function") i.setIsLabel(true); else i.setDisabled?.(true);
    i.dom?.addClass?.("portulan-menu-titre");
    boutonFermer(i, m);
  });
  S.titreMenu = titreMenu;   // pour les autres modèles (menus des propriétés, 2026-12-08)
  const menuCreer = async () => {
    // Menu d'Obsidian plutôt que menu natif de macOS (2026-11-26; nouveauMenu, comme tous les menus, le 2026-12-08) : le
    // menu natif réduit le titre à du texte et colle le raccourci au libellé. Le menu d'Obsidian affiche le raccourci à
    // droite, en gris.
    const m = nouveauMenu(), raccourcis = await lireRaccourcis();
    titreMenu(m, "Créer");
    // Sans filet entre les groupes (2026-12-03) : un espace de 8 px au-dessus du premier élément de chaque groupe suivant
    // (classe portulan-menu-espace, github-primer.css).
    groupesCreer().forEach((g, n) => {
      let premier = n > 0;
      const espacer = i => { if (premier) { i.dom?.addClass?.("portulan-menu-espace"); premier = false; } };
      const entree = (menu, x) => menu.addItem(i => { espacer(i); i.setTitle(titreAvecTouche(x.libelle, x.commande ? toucheDe(raccourcis, x.commande) : "")).setIcon(x.icone).onClick(() => lancer(x.action)); });
      for (const x of g) {
        // Sous-menu (2026-12-01) : MenuItem.setSubmenu d'Obsidian. Sans cette fonction, les entrées du sous-menu
        // prennent la place de l'entrée, dans le menu principal.
        if (!x.sous) { entree(m, x); continue; }
        let sous = null;
        m.addItem(i => { espacer(i); i.setTitle(x.libelle).setIcon(x.icone); if (typeof i.setSubmenu === "function") sous = i.setSubmenu(); });
        if (sous) { if (typeof sous.setUseNativeMenu === "function") sous.setUseNativeMenu(false); x.sous.forEach(y => entree(sous, y)); }
        else { m.items?.pop?.(); x.sous.forEach(y => entree(m, y)); }
      }
    });
    return m;
  };
  // Marque (2026-11-28) : pictogramme de Portulan en une couleur, celle du texte, comme le logo de
  // GitHub dans son en-tête. Depuis le 2026-11-29 (l'Accueil sert peu après quelques usages), en tête
  // du ruban, le pictogramme avec un petit + ouvre le menu Créer; dans la barre d'état, avec la version, il ouvre un
  // menu : Accueil, Journal des modifications ou Réglages (2026-11-28, choix C; Accueil ajouté le 2026-11-29). Le rouge de la marque reste dans le logo et la bannière : dans l'interface, il se confondrait avec le
  // rouge « danger » de Primer.
  OBS.addIcon("portulan", ICONE_PORTULAN);
  const ouvrirNote = async chemin => {
    const f = trouver(chemin);
    if (f instanceof OBS.TFile) await app.workspace.getLeaf(false).openFile(f);
    else avis("note introuvable : " + chemin, 6000);
  };
  // Synchroniser (2026-11-29, essai 7) : le bouton, en bas de la note Réglages, était peu pratique.
  // Une icône du ruban, en bas (2026-11-29; d'abord sous l'icône Créer), et une commande avec raccourci
  // (⌥ ⌘ S, hotkeys.json) le remplacent.
  // Le résultat s'affiche dans une notification.
  const synchroniser = async () => {
    const enCours = avis("synchronisation en cours…");   // retirée à la fin : les notifications restent jusqu'à fermeture
    try { await S.resynchroniser(); }
    catch (e) { console.error("Portulan, synchronisation", e); avis("la synchronisation a échoué. Le détail est dans la console.", 10000); }
    finally { enCours?.hide?.(); }
  };
  const iconeSynchroniser = MODULE.addRibbonIcon(IC.synchroniser, "Synchroniser", synchroniser);
  // Consulter (2026-12-03; Suivre, Explorer et Tableaux avant) : icône du ruban, sous Créer. Son menu ouvre chaque tableau de Portulan/Tableaux (.base et .md) et, si
  // idees_actif, la note Idées (À trier et la base des idées), dans l'ordre alphabétique.
  const menuTableaux = () => {
    const m = nouveauMenu(), d = trouver(DOSSIER_PORTULAN + "/Tableaux");   // menu d'Obsidian (2026-12-08), comme Créer
    const x = (d instanceof OBS.TFolder ? d.children : []).filter(f => f instanceof OBS.TFile && ["base", "md"].includes(f.extension))
      .map(f => ({ titre: f.basename, icone: ({ "Projets": IC.projet, "Échéances": IC.echeances })[nfc(f.basename)] || (f.extension === "base" ? IC.tableau : IC.page), ouvrir: () => ouvrirNote(f.path) }));
    // Icônes du menu Consulter (2026-12-03; Octicons depuis le 2026-12-08) : Projets, project; Échéances, un chronomètre
    // (stopwatch); les autres tableaux, un tableau (table) ou une page (file).
    // Depuis le 2026-12-02 : Idées et Journal ont leur icône dans le ruban et sortent de ce menu.
    x.splice(0, x.length, ...x.filter(e => !["Journal", "Idées"].includes(nfc(e.titre))));
    x.sort((a, b) => a.titre.localeCompare(b.titre, "fr"));
    titreMenu(m, "Consulter");
    // Icône des Projets communs (2026-11-29) : des personnes, pour l'équipe. Les autres tableaux gardent
    // l'icône de leur type de fichier.
    for (const e of x) if (e.titre === "Projets communs") e.icone = IC.reunion;
    for (const e of x) m.addItem(i => i.setTitle(e.titre).setIcon(e.icone).onClick(() => lancer(e.ouvrir)));
    return m;
  };
  const iconeTableaux = MODULE.addRibbonIcon(IC.consulter, "Consulter", evt => menuTableaux().showAtMouseEvent(evt));
  // Idées (2026-12-02) : icône du ruban, sous Consulter, si idees_actif. Depuis le 2026-12-03, elle ouvre un menu : Créer
  // (la fenêtre Créer une idée) et Liste (la page Idées, créée au besoin). Le tableau Idées.base reste dans le dossier
  // des idées.
  const menuIdees = async () => {
    const m = nouveauMenu(), raccourcis = await lireRaccourcis();
    titreMenu(m, "Idées");
    m.addItem(i => i.setTitle(titreAvecTouche("Créer", toucheDe(raccourcis, idCommande("portulan-idee")))).setIcon(IC.ideeCreer).onClick(() => lancer(() => S.ajouterIdee())));
    m.addItem(i => i.setTitle("Liste").setIcon(IC.liste).onClick(() => lancer(async () => { const f = await assurerPageIdees(); await ouvrirEnHaut(f); })));
    return m;
  };
  const iconeIdees = MODULE.addRibbonIcon(IC.idee, "Idées", evt => menuIdees().then(m => m.showAtMouseEvent(evt)).catch(e => avis("" + e.message, 8000)));
  const afficherIdees = () => { try { iconeIdees.style.display = S.ideesActif() ? "" : "none"; } catch (e) {} };
  afficherIdees();
  MODULE.registerEvent(app.metadataCache.on("changed", f => { if (nfc(f.path) === nfc(CHEMIN_REGLAGES)) afficherIdees(); }));
  MODULE.addCommand({ id: "portulan-synchroniser", name: "Synchroniser", callback: synchroniser });
  app.workspace.onLayoutReady(() => setTimeout(() => {
    // Place des icônes de Portulan (2026-11-29) : Créer en tête, Consulter dessous, Synchroniser en bas du ruban, dans la
    // zone side-dock-settings d'Obsidian (sans elle, sous Consulter). Obsidian redessine la liste du ruban quand un module
    // ajoute ou masque une icône (setChildrenInPlace dans Ribbon.onChange, lu dans 1.15.1), ce qui ramenait Synchroniser
    // en haut : un observateur replace les icônes après chaque nouveau dessin. Rien ne bouge si l'ordre est déjà bon.
    const placerRuban = () => {
      try {
        const ruban = iconeCreer?.closest?.(".workspace-ribbon"), haut = ruban?.querySelector(".side-dock-actions");
        if (!haut) return;
        const bas = ruban.querySelector(".side-dock-settings");
        // Logo fixe (2026-12-02) : le pictogramme de Portulan en couleur, sans le +, dans le coin du haut du ruban. Ce n'est
        // pas un bouton : aucun clic, aucun survol (github-primer.css, .portulan-ruban-logo). Les boutons suivent, plus bas.
        if (!ruban.querySelector(":scope > .portulan-ruban-logo")) {
          const logo = document.createElement("div");
          logo.className = "portulan-ruban-logo";
          logo.setAttribute("aria-label", "Portulan");
          OBS.setIcon(logo, "portulan");
          ruban.insertBefore(logo, haut);
        }
        if (haut.firstElementChild !== iconeCreer) haut.prepend(iconeCreer);
        // Ordre (2026-12-02) : Créer, Journal (variable iconePasserelle, gardée; null depuis le 2026-12-03), Consulter, Idées.
        const ordre = [iconeCreer, iconePasserelle, iconeTableaux, iconeIdees].filter(Boolean);
        for (let k = 1; k < ordre.length; k++) if (ordre[k - 1].nextElementSibling !== ordre[k]) ordre[k - 1].after(ordre[k]);
        if (bas) { if (iconeSynchroniser.parentElement !== bas) bas.appendChild(iconeSynchroniser); }
        else { const d = ordre[ordre.length - 1]; if (d.nextElementSibling !== iconeSynchroniser) d.after(iconeSynchroniser); }
      } catch (e) { /* ruban absent */ }
    };
    placerRuban();
    // Alignement du ruban sur l'explorateur (2026-12-03, repères de l'essai du 2026-12-02) : le centre du logo (28 px) sur
    // le centre du champ « Rechercher… » de l'explorateur (32 px depuis le 2026-12-08; avant, les hauts, tous deux de
    // 28 px), et le centre du premier
    // bouton (Créer) sur le centre de l'icône de dossier de la première ligne de l'arborescence, « À classer » (boutons de 28 px, lignes de
    // 27 px, 32 px depuis le 2026-12-08). Mesuré à chaque changement de disposition et de taille de la fenêtre. Explorateur fermé ou caché :
    // marges par défaut (github-primer.css). Avant le 2026-12-03, centrage avec des marges jamais négatives : le logo et
    // Créer restaient de 3 à 5 px trop bas (marge du haut du ruban plus grande que l'écart à combler).
    const alignerRuban = () => {
      try {
        const ruban = iconeCreer?.closest?.(".workspace-ribbon"), logo = ruban?.querySelector(":scope > .portulan-ruban-logo");
        if (!logo) return;
        const champ = partout(".portulan-explorateur-recherche").find(x => x.getBoundingClientRect().height > 0);
        // Première ligne visible de l'arborescence (la racine du coffre et les dossiers masqués n'ont pas de hauteur) : la
        // plus haute à l'écran, pas la première dans la page (2026-12-03 : « À classer », placé en tête par order, était la
        // dernière dans la page; en tête dans l'ordre d'Obsidian depuis le 2026-12-08, aClasserEnTete).
        const bas = champ ? champ.getBoundingClientRect().bottom : 0;
        const ligne = champ && [...(champ.closest(".workspace-leaf-content")?.querySelectorAll(".nav-files-container .tree-item-self") || [])]
          .map(x => [x, x.getBoundingClientRect()]).filter(([, r]) => r.height > 0 && r.top >= bas)
          .sort((a, b) => a[1].top - b[1].top).map(([x]) => x)[0];
        if (!champ || !ligne) { logo.style.marginTop = ""; logo.style.marginBottom = ""; return; }
        const texte = ligne.querySelector(".tree-item-inner, .nav-folder-title-content, .nav-file-title-content") || ligne;
        logo.style.marginTop = "0px";
        logo.style.marginBottom = "0px";
        const centre = el => { const r = el.getBoundingClientRect(); return r.top + r.height / 2; };
        for (let n = 0; n < 3; n++) {
          const dl = centre(champ) - centre(logo);
          if (Math.abs(dl) >= 0.25) logo.style.marginTop = Math.max(-20, parseFloat(logo.style.marginTop) + dl) + "px";
          // Créer : le centre de son pictogramme sur le centre de l'icône de dossier de la ligne, 1 px sous le centre du
          // texte (mesuré le 2026-12-03 : centré sur le texte, le pictogramme paraissait plus haut que « À classer »).
          const db = centre(texte) + 1 - centre(iconeCreer.querySelector("svg") || iconeCreer);
          if (Math.abs(db) >= 0.25) logo.style.marginBottom = Math.max(0, parseFloat(logo.style.marginBottom) + db) + "px";
        }
      } catch (e) { /* disposition inconnue : marges par défaut */ }
    };
    // Deux passes : l'explorateur et ses lignes finissent parfois de se placer après le premier dessin.
    const alignerPlusTard = () => { setTimeout(alignerRuban, 50); setTimeout(alignerRuban, 600); };
    alignerPlusTard();
    MODULE.registerEvent(app.workspace.on("layout-change", alignerPlusTard));
    MODULE.registerEvent(app.workspace.on("resize", alignerPlusTard));
    try {
      const haut = iconeCreer?.closest?.(".workspace-ribbon")?.querySelector(".side-dock-actions");
      if (haut) {
        const observateur = new MutationObserver(() => placerRuban());
        observateur.observe(haut, { childList: true });
        MODULE.register?.(() => observateur.disconnect());
      }
    } catch (e) { /* ruban absent */ }
  }, 500));
  // Bannière des notes gérées par Portulan (2026-11-29, variante D; Banner de Primer, aux couleurs de la marque :
  // le vrai pictogramme, voile et gomme rouges). Ajoutée à l'affichage, au-dessus du titre, sans rien écrire dans le
  // fichier : elle ne peut pas être effacée par erreur. Remplace la marque devant le titre (variante 1, même jour) et
  // l'encadré des fiches. Ni l'Accueil ni Démarrage. Réglages : ses propriétés sont à l'utilisateur.
  const NOTES_GEREES = {
    // Journal des modifications : plus de bannière « Fichier géré » (2026-12-06) : une seule bannière par page (Primer),
    // et l'encadré de mise à jour en tient lieu.
    [nfc(DOSSIER_PORTULAN + "/Tableaux/Échéances.md")]: "geree",
    [nfc(DOSSIER_DEPOT + "/Réglages communs.md")]: "geree",
    [nfc(CHEMIN_REGLAGES)]: "reglages",
  };
  const TEXTES_GEREES = {
    geree: ["Fichier géré par Portulan.", " Ne pas modifier."],
    reglages: ["Fichier utilisé par Portulan.", " Permet de modifier les réglages."]   // 2026-11-29
  };
  const genreGeree = f => {
    if (!(f instanceof OBS.TFile)) return null;
    const p = nfc(f.path);
    if (NOTES_GEREES[p]) return NOTES_GEREES[p];
    return app.metadataCache.getFileCache(f)?.frontmatter?.type === TYPE_FICHE ? "fiche" : null;
  };
  // Titre sans pictogramme (2026-12-05; marque de Portulan devant le titre de toutes les notes du 2026-11-29 au 2026-12-04).
  // Actions d'une note (2026-11-29), dans l'ordre d'affichage :
  // - note d'idée (idees_actif) : Transformer en projet, tant que l'idée n'est pas passée au projet (Retenue avec un lien);
  // - projet de « 4. Archives » (archivage_actif) : Réactiver le projet seulement;
  // - projet terminé ou annulé : Archiver le projet seulement, s'il est encore dans « 1. Projets » et si archivage_actif
  //   (la même fenêtre que celle du changement d'état). Les autres actions ne servent plus à un projet clos;
  // - autre projet : Documents et Avancement (2026-12-04). Ajouter un jalon
  //   n'est plus un bouton (2026-12-04) : Avancement inscrit les jalons. Un bouton sert à une action fréquente (2026-12-04) : Ajouter au suivi n'en est plus un, et reste une
  //   commande de la palette. Créer la
  //   collection Zotero reste une commande de la palette (2026-11-29) : aucun projet n'en avait, le bouton aurait
  //   paru sur tous.
  // Un projet : type projet, ou note du dossier des projets (une note créée avant Portulan n'a pas toujours son type).
  // - note du jour (2026-12-01) : Créer une rencontre et Créer un évènement, à la date du journal.
  //   Un journal : nom AAAA-MM-JJ, à l'emplacement que donne le module Notes quotidiennes (dossierDuJour). Les entrées
  //   du menu Créer restent : elles servent hors du journal.
  // - fiche de contact ou d'organisation (2026-12-07) : Modifier (S.modifierFiche).
  const actionsDe = f => {
    if (!(f instanceof OBS.TFile) || f.extension !== "md" || horsNotes(f.path)) return [];
    const jour = /^\d{4}-\d{2}-\d{2}$/.test(f.basename) && nfc(f.path) === nfc(dossierDuJour(f.basename) + "/" + f.basename + ".md") ? f.basename : "";
    if (jour) return [
      trouver(MODELE_RENCONTRE) instanceof OBS.TFile ? { titre: "Créer une rencontre", action: () => creerRencontre(jour) } : null,
      trouver(MODELE_EVENEMENT) instanceof OBS.TFile ? { titre: "Créer un évènement", action: () => creerEvenement(jour) } : null
    ].filter(Boolean);
    const cache = app.metadataCache.getFileCache(f), fm = cache?.frontmatter || {}, type = texte(fm.type);
    if (type === TYPE_IDEE) return S.ideesActif() && !(texte(fm.etat) === "Retenue" && fm.lien)
      ? [{ titre: "Transformer en projet", action: () => S.passerAuProjet(f) }] : [];
    if (type === "contact" || type === "organisation") return [{ titre: "Modifier", action: () => S.modifierFiche(f) }];
    if (type !== "projet" && !(dossierProjets() && estNoteDeProjet(f))) return [];
    // Projet archivé (2026-11-29) : seulement Réactiver le projet.
    if (estProjetArchive(f)) return archivageActif() ? [{ titre: "Réactiver le projet", action: () => S.reactiverProjet(f) }] : [];
    const etat = etatDe(f);
    if (ETATS_FIN[etat]) return archivageActif() && estProjetActif(f)
      ? [{ titre: "Archiver le projet", action: () => S.proposerArchivage(f, etat) }] : [];
    return [
      { titre: "Avancement", action: () => S.avancement(f) },   // Avancement d'abord (2026-12-05)
      { titre: "Documents", action: () => S.ajouterDocument(f) },
      { titre: "Espaces", action: () => S.espaces(f) }   // 2026-12-07
    ].filter(Boolean);
  };
  // Tableau de bord d'une note de projet (2026-12-04, maquettes A2c et B) : sous le titre, des colonnes séparées par un filet
  // vertical (État, Échéance, Priorité, Jalons, Attente), puis les liens à gauche (OneDrive, Teams, Infonuagique, Things, Zotero,
  // GitHub, Code, ceux qui existent; nommés d'après leur service depuis le 2026-12-07) et les actions à droite, en texte
  // (actionsDe : Avancement, Documents, Espaces; puis Propriétés). Affiché seulement :
  // rien n'est écrit dans la note. Colonnes verrouillées (2026-12-05) : sans clic; on modifie par l'action Avancement. Sauf
  // État (projet, idée) et Évaluation (ressource) (2026-12-06) : un clic ouvre le menu de leurs valeurs, celui des menus des
  // propriétés (window.__portulanModifierUne, script « Démarrage — modifier une propriété »).
  // Jalons : le prochain jalon du tableau Avancement (premier sans ✓) et le nombre des suivants (+2), dont la liste est
  // dans la section Avancement de la note; « Aucun » sans jalon à venir. Attente : les attentes du prochain jalon
  // (propriété attentes), une par ligne; masquée s'il n'y en a pas. Aucune bulle (2026-12-08) : le Tooltip de Primer est
  // réservé aux éléments interactifs, et Primer préfère un contenu toujours visible; les valeurs longues vont à la ligne. État, Échéance et Priorité sont toujours là (« Aucune » en gris). Le panneau des
  // propriétés est masqué (classe portulan-tdb-actif, github-primer.css); Propriétés l'affiche jusqu'à l'ouverture d'une
  // autre note dans l'onglet. Les jalons, lus dans le texte, sont gardés par note (S.jalons) : le tableau se redessine
  // sans attendre la lecture.
  S.jalons = S.jalons || new Map();
  // États (2026-12-05) : pictogramme et couleur de StateLabel de Primer; un état inconnu prend circle, en gris.
  const ETATS_TDB = { "À commencer": ["issue-draft", "neutre"], "En cours": ["issue-opened", "open"], "En attente": ["clock", "attention"],
    "Terminé": ["issue-closed", "done"], "Annulé": ["skip", "neutre"] };
  const resumeJalons = t => {
    const l = lireAvancement(t);
    if (!l) return null;
    const p = prochainJalon(l);
    const venir = trierJalons(l).filter(x => !x.fait);
    return p ? { jalon: p.jalon, date: p.date, reste: venir.length - 1 } : null;
  };
  const estProjetTdb = f => {
    if (!(f instanceof OBS.TFile) || f.extension !== "md" || horsNotes(f.path)) return false;
    const type = texte(app.metadataCache.getFileCache(f)?.frontmatter?.type);
    return type === "projet" || (type !== TYPE_IDEE && !!dossierProjets() && estNoteDeProjet(f));
  };
  // Tableau de bord des autres notes (2026-12-05, maquettes « Tableau de bord dans tous les types de notes ») : même
  // disposition et même comportement que celui des projets; seules les colonnes, les liens et les actions changent.
  // tdbDe donne, pour une note qui n'est pas un projet, ses colonnes ([libellé, valeur ou liste de valeurs, large,
  // pictogramme d'état]) et ses liens ([titre, adresses]); null pour une note sans tableau de bord (sans type connu).
  // Les actions viennent de actionsDe (note du jour : Créer une rencontre, Créer un évènement; idée : Transformer en
  // projet), puis Propriétés. Une valeur [[Lien|Alias]] s'affiche sans crochets.
  const ETATS_IDEE_TDB = { "À explorer": ["issue-draft", "neutre"], "En réflexion": ["clock", "attention"], "Retenue": ["issue-closed", "done"],
    "Abandonnée": ["skip", "neutre"] };
  const sansLien = x => nfc(texte(x)).replace(/^\[\[(?:[^\]|]*\/)?([^\]|]*)(?:\|([^\]]*))?\]\]$/, (m, a, b) => b || a);
  const noms = x => liste(x).map(sansLien).filter(Boolean);
  // Poste et unité d'une personne (2026-12-07) : « Poste, Unité » (ou ce qui en est rempli), d'après sa fiche de contact
  // (type contact); vide sans fiche. v : un nom, un lien [[Nom]] ou [[Nom|Alias]], ou le chemin d'une note.
  const ficheContact = (v, source = "") => {
    const s = nfc(texte(v)), m = s.match(/^\[\[([^\]|#]*)/), cible = (m ? m[1] : s).replace(/#.*$/, "").trim();
    if (!cible) return null;
    const g = app.vault.getAbstractFileByPath(cible) || app.metadataCache.getFirstLinkpathDest(cible.replace(/\.md$/i, ""), source);
    return g instanceof OBS.TFile && nfc(texte(app.metadataCache.getFileCache(g)?.frontmatter?.type)) === "contact" ? g : null;
  };
  const posteDe = (v, source = "") => {
    const g = ficheContact(v, source), p = g ? app.metadataCache.getFileCache(g)?.frontmatter : null;
    return p ? [sansLien(p.poste), sansLien(p.unite)].filter(Boolean).join(", ") : "";
  };
  // Colonne de personnes du tableau de bord (2026-12-07) : les noms affichés, puis les valeurs d'origine, lues par ficheContact.
  const gens = x => liste(x).filter(p => sansLien(p));
  const colGens = (libelle, x, large = false) => [libelle, noms(x), large, null, null, gens(x)];
  // Modifier une fiche (2026-12-07) : l'action Modifier du tableau de bord d'une fiche de contact ou d'organisation ouvre
  // une fenêtre préremplie avec ses propriétés de base, sans les chercher dans la liste de toutes les propriétés du coffre
  // (« Ajouter une propriété »). Personne : poste, unité, organisation, courriel, téléphone; organisation : adresse. Une
  // valeur inchangée reste telle quelle (un lien reste un lien); une valeur vidée retire la propriété; une liste reste une
  // liste (valeurs séparées par des virgules). Le lien Teams suit le premier courriel. Le nom ne change pas ici : on
  // renomme la note, ce qui met ses liens à jour. Propriétés remises dans l'ordre des modèles.
  const ORDRE_FICHE_CONTACT = ["type", "poste", "unite", "organisation", "courriel", "teams", "telephone", "*", "creation", "maj", "nouveau"];
  const ORDRE_FICHE_ORGANISATION = ["type", "adresse", "responsables", "membres", "*", "creation", "maj"];
  S.modifierFiche = async f => {
    if (!(f instanceof OBS.TFile)) return;
    const fm = app.metadataCache.getFileCache(f)?.frontmatter || {}, orga = nfc(texte(fm.type)) === "organisation";
    const affiche = cle => liste(fm[cle]).map(sansLien).filter(Boolean).join(", ");
    const champ = (cle, libelle, indice, plus = {}) => ({ cle, type: "texte", libelle, indice, valeur: affiche(cle), ...plus });
    const v = await dialogue({ titre: "Modifier la fiche", intro: f.basename, icone: orga ? IC.organisation : IC.contact, bouton: "Mettre à jour",
      champs: orga ? [champ("adresse", "Adresse", "Ex. 3101, chemin de la Tour, Montréal (Québec)", { multiligne: true })]
        : [[champ("poste", "Poste", "Ex. Bibliothécaire"), champ("unite", "Unité", "Ex. Faculté de droit")],
           [champ("organisation", "Organisation", "Ex. " + ORGANISATION_DEFAUT), champ("courriel", "Courriel", "Ex. prenom.nom@umontreal.ca")],
           champ("telephone", "Téléphone", "Ex. 514 343-6111")],
      verifier: x => texte(x.courriel).split(",").map(a => a.trim()).filter(Boolean).every(a => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(a))
        ? null : { cle: "courriel", message: "Vérifier l'adresse courriel." } });
    if (!v) return;
    // Adresse sur plusieurs lignes (Maj + Entrée) : une ligne, comme à la création de l'organisation.
    const nouvelle = cle => { const x = texte(v[cle]).trim(); return cle === "adresse" ? x.replace(/\s*\n\s*/g, ", ").replace(/,(\s*,)+/g, ",") : x; };
    const changees = Object.keys(v).filter(cle => nouvelle(cle) !== affiche(cle));
    if (!changees.length) return;
    await app.fileManager.processFrontMatter(f, p => {
      for (const cle of changees) {
        const x = nouvelle(cle);
        if (!x) delete p[cle];
        else p[cle] = Array.isArray(p[cle]) || (cle === "courriel" && x.includes(",")) ? x.split(",").map(s => s.trim()).filter(Boolean) : x;
        if (cle === "courriel") {
          const a = liste(p.courriel).map(texte).filter(Boolean)[0];
          if (a) p.teams = "https://teams.microsoft.com/l/chat/0/0?users=" + a.replace(/^mailto:/i, ""); else delete p.teams;
        }
      }
      ordonner(p, orga ? ORDRE_FICHE_ORGANISATION : ORDRE_FICHE_CONTACT);
    });
  };
  const tdbDe = f => {
    if (!(f instanceof OBS.TFile) || f.extension !== "md" || horsNotes(f.path)) return null;
    const jour = /^\d{4}-\d{2}-\d{2}$/.test(f.basename) && nfc(f.path) === nfc(dossierDuJour(f.basename) + "/" + f.basename + ".md") ? f.basename : "";
    if (jour) return { colonnes: [["Date", jour]], liens: [] };
    const fm = app.metadataCache.getFileCache(f)?.frontmatter || {}, type = nfc(texte(fm.type)), date = dateISO(fm.date), creation = dateISO(fm.creation);
    switch (type) {
      case "rencontre": return { colonnes: [["Date", date], colGens("Participants", fm.participants, true)], liens: [] };
      case TYPE_DUO: case TYPE_COMMUNE:
        return { colonnes: [["Date", date], colGens("Avec", fm.avec), ["Partage", dateISO(fm.partage) || texte(fm.partage)]], liens: [] };
      case TYPE_REUNION: return { colonnes: [["Date", date], colGens("Participants", fm.participants, true)], liens: [] };
      case "évènement": return { colonnes: [["Date", date || dateISO(fm.seance)], ["Catégorie", sansLien(fm.categorie)], colGens("Organisateur", fm.organisateur, true)], liens: [] };
      case "contact": return { colonnes: [["Poste", sansLien(fm.poste)], ["Unité", sansLien(fm.unite), true], ["Organisation", noms(fm.organisation), true]],
        liens: [["Courriel", liste(fm.courriel).map(texte).filter(Boolean).map(x => /^mailto:/i.test(x) ? x : "mailto:" + x)], ["Teams", fm.teams]] };
      case "organisation": return { colonnes: [["Adresse", texte(fm.adresse), true]], liens: [] };
      case "dossier": return { colonnes: [["Création", creation]], liens: [["Things", fm.taches]] };
      case "ressource de travail": return { colonnes: [["Évaluation", sansLien(fm.evaluation), false, null, "evaluation"], ["Création", creation]], liens: [] };
      case TYPE_IDEE: { const etat = nfc(texte(fm.etat));
        return { colonnes: [["Type", sansLien(fm.categorie)], ["État", etat, false, ETATS_IDEE_TDB[etat] || (etat ? ["circle", "neutre"] : null), "etat"], ["Projet", noms(fm.lien), true]], liens: [] }; }
      case TYPE_A_CLASSER: return { colonnes: [["Création", creation]], liens: [] };
      default: return null;
    }
  };
  // ouvrirLien (2026-12-07), plus haut : les liens Teams passent par l'application. Option-clic : le Web.
  const ouvrirAdresse = ouvrirLien;
  const tableauDeBord = (v, f, actions, cfg = null) => {
    const fm = app.metadataCache.getFileCache(f)?.frontmatter || {};
    const tdb = createDiv({ cls: "portulan-tdb" }), cols = tdb.createDiv({ cls: "portulan-tdb-colonnes" });
    tdb.addEventListener("contextmenu", e => menuContextuel(e));   // menus contextuels (2026-12-07, lot avC91)
    const colonne = (libelle, large = false, cle = null) => {
      const menu = cle && typeof window.__portulanModifierUne === "function";
      const c = menu ? cols.createEl("button", { cls: "portulan-tdb-colonne" + (large ? " portulan-tdb-large" : ""), attr: { type: "button", "aria-haspopup": "menu" } })
        : cols.createDiv({ cls: "portulan-tdb-colonne portulan-tdb-fixe" + (large ? " portulan-tdb-large" : "") });
      if (menu) c.addEventListener("click", () => window.__portulanModifierUne(f, cle, c));
      // Clic droit (2026-12-07) : le même menu que le clic (Primer, « Action menu »).
      if (menu) c.__portulanMenu = () => { window.__portulanModifierUne(f, cle, c); return null; };
      c.createSpan({ cls: "portulan-tdb-libelle", text: libelle });
      return c.createSpan({ cls: "portulan-tdb-valeur" });
    };
    // Valeur vide (2026-12-07) : « Aucun » pour un libellé masculin (Poste, Participants…), « Aucune » sinon.
    const MASCULINS_TDB = ["Poste", "Participants", "Avec", "Organisateur", "Partage", "Type", "État", "Projet"];
    const videDe = libelle => MASCULINS_TDB.includes(libelle) ? "Aucun" : "Aucune";
    const valeur = (val, x, vide = "Aucune") => { const s = val.createSpan({ text: x || vide }); if (!x) s.addClass("portulan-tdb-vide"); return s; };
    const plus = (val, n) => { if (n > 0) val.createSpan({ cls: "portulan-tdb-vide", text: " +" + n }); };
    const pictogramme = (val, [ic, coul]) => OBS.setIcon(val.createSpan({ cls: "portulan-tdb-etat portulan-tdb-" + coul }), "octicon-" + ic);
    // Clic droit (2026-12-07, option A) : un lien offre Ouvrir, Ouvrir sur le Web (lien Teams) et Copier l'adresse (plusieurs
    // adresses : chacune, puis Copier les adresses), et Espaces pour OneDrive, Teams, Infonuagique, GitHub et Code.
    // Échéance, Priorité, Jalons et Attente : « Modifier », qui ouvre Avancement sur ce champ, si l'action est offerte. Le
    // titre du menu nomme la colonne : l'entrée ne le répète pas (2026-12-07, lot avC92). Jalon (2026-12-08) : le menu du
    // prochain jalon, celui de la liste Avancement de la note (menuJalon : son nom en titre, Terminer, Modifier, Retirer);
    // « Modifier » seul sans jalon à venir.
    const espaces = actions.find(x => x.titre === "Espaces"), avecAvancementTdb = actions.some(x => x.titre === "Avancement");
    const menuAvancement = (val, titre, champ = "") => {   // titre : celui du menu, à défaut du libellé de la colonne
      const c = val?.closest?.(".portulan-tdb-colonne");
      if (!c || !avecAvancementTdb) return;
      c.__portulanMenu = () => {
        const m = nouveauMenu();
        titreContexte(m, c.querySelector(".portulan-tdb-libelle")?.textContent || titre);
        m.addItem(i => i.setSection("action").setTitle("Modifier").setIcon(IC.modifier).onClick(() => S.avancement(f, champ).catch(e => console.error("Portulan, avancement", e))));
        return m;
      };
    };
    const menuLiens = (titre, l) => {
      const m = nouveauMenu();
      if (l.length === 1) menuAdresse(l[0], titre, m);
      else {
        titreContexte(m, titre);
        for (const x of l) m.addItem(i => i.setSection("open").setTitle(decoder(x).replace(/\/+$/, "").replace(/^.*\//, "") || x).setIcon(IC.ouvrir)
          .onClick(evt => ouvrirAdresse(x, evt)));
        m.addItem(i => i.setSection("open").setTitle("Copier les adresses").setIcon(IC.copier).onClick(() => copierTexte(l.join("\n"), "adresses copiées.")));
      }
      if (espaces && ["OneDrive", "Teams", "Infonuagique", "GitHub", "Code"].includes(titre))
        m.addItem(i => i.setSection("action").setTitle("Espaces").setIcon(IC.modifier).onClick(() => espaces.action()));
      return m;
    };
    if (cfg) for (const [libelle, x, large = false, picto = null, cle = null, bruts = null] of cfg.colonnes) {
      // Autres notes (2026-12-08) : une liste montre toutes ses valeurs, séparées par des virgules (la première et « +N »
      // avant, la liste dans une bulle au survol).
      const val = colonne(libelle, large, cle), l = Array.isArray(x) ? x : [x].filter(Boolean);
      if (picto && l.length) pictogramme(val, picto);
      if (!l.length) { valeur(val, "", videDe(libelle)); continue; }
      // Personnes (2026-12-07, colGens; toutes depuis le 2026-12-08) : chacune est un lien vers sa fiche (Link de Primer),
      // qui porte la bulle « Poste, Unité » des liens, au survol et au focus du clavier; sans fiche, son nom seul. Primer,
      // Tooltip : « A Tooltip may only be used on an element that is interactive ». bruts et l ont le même ordre (gens, noms).
      l.forEach((nom, i) => {
        if (i) val.appendText(", ");
        const fiche = bruts ? ficheContact(bruts[i], f.path) : null;
        if (!fiche) return valeur(val, nom);
        const a = val.createEl("a", { cls: "internal-link", text: nom, href: fiche.path, attr: { "data-href": fiche.path } });
        a.addEventListener("click", e => { e.preventDefault(); e.stopPropagation(); app.workspace.openLinkText(fiche.path, f.path, OBS.Keymap.isModEvent(e)); });
      });
    }
    if (!cfg) {
    // En retard (2026-12-06) : état affiché seulement, jamais écrit ni proposé dans les listes. Il remplace l'état inscrit
    // quand l'échéance est passée et que le projet n'est ni Terminé ni Annulé : pictogramme alert, rouge (fgColor-danger,
    // comme un jalon en retard sur GitHub). L'état inscrit suit, en gris (2026-12-08; dans une bulle au survol avant);
    // l'échéance dépassée est dans sa colonne, en rouge.
    const etat = nfc(texte(fm.etat)), ech = dateISO(fm.echeance), e = colonne("État", false, "etat");
    if (ech && ech < aujourdhui() && !["Terminé", "Annulé"].includes(etat)) {
      pictogramme(e, ["alert", "danger"]);
      valeur(e, "En retard");
      if (etat) e.createSpan({ cls: "portulan-tdb-vide", text: "· " + etat });
    } else {
      if (etat) pictogramme(e, ETATS_TDB[etat] || ["circle", "neutre"]);
      valeur(e, etat, videDe("État"));
    }
    // Échéance (2026-12-06) : en rouge une fois dépassée, en jaune le jour même, comme dans les tableaux Projets et
    // Projets communs; sans couleur pour un projet Terminé ou Annulé.
    const couleurEch = ech && !["Terminé", "Annulé"].includes(etat) ? (ech < aujourdhui() ? "danger" : ech === aujourdhui() ? "attention" : "") : "";
    const valEch = valeur(colonne("Échéance"), ech);
    menuAvancement(valEch, "Échéance", "echeance");
    if (couleurEch) valEch.addClass("portulan-tdb-" + couleurEch);
    menuAvancement(valeur(colonne("Priorité"), texte(fm.priorite)), "Priorité", "priorite");
    const jalon = S.jalons.get(f.path);
    // Singulier pour un ou aucun jalon à venir, pluriel à partir de deux (2026-12-06), comme « Complété(s) » dans Avancement.
    const cj = colonne(jalon && jalon.reste > 0 ? "Jalons" : "Jalon", true);
    // Liens du jalon et des attentes (2026-12-08) : comme dans la liste Avancement de la note (texteAvecLiens), [[Note]]
    // et [texte](adresse) deviennent des liens, sans crochets.
    if (jalon) texteAvecLiens(cj.createSpan(), jalon.jalon, f.path); else valeur(cj, "", "Aucun");
    if (jalon) { const c = cj.closest(".portulan-tdb-colonne"); if (c) c.__portulanMenu = () => menuJalon(f, { jalon: jalon.jalon, date: jalon.date, fait: false }, true); }
    else menuAvancement(cj, "Jalons");
    if (jalon) plus(cj, jalon.reste);
    const attentes = liste(fm.attentes).map(texte).filter(Boolean);
    if (attentes.length) { const ca = colonne(attentes.length > 1 ? "Attentes" : "Attente", true); for (const a of attentes) texteAvecLiens(ca.createDiv(), a, f.path);
      menuAvancement(ca, attentes.length > 1 ? "Attentes" : "Attente"); }
    app.vault.cachedRead(f).then(t => {
      const d = resumeJalons(t);
      if (JSON.stringify(d) === JSON.stringify(jalon ?? null)) return;
      if (d) S.jalons.set(f.path, d); else S.jalons.delete(f.path);
      bannieresGerees();
    }).catch(() => {});
    }
    const bas = tdb.createDiv({ cls: "portulan-tdb-bas" }), liens = bas.createDiv({ cls: "portulan-tdb-liens" });
    const lien = (titre, adresses) => {
      const l = liste(adresses).map(texte).filter(Boolean);
      if (!l.length) return;
      const a = liens.createEl("a", { cls: "portulan-tdb-lien", text: titre, href: l[0] });
      a.__portulanMenu = () => menuLiens(titre, l);
      a.addEventListener("click", ev => {
        ev.preventDefault();
        if (l.length === 1) return ouvrirAdresse(l[0], ev);
        menuLiens(titre, l).showAtMouseEvent(ev);   // plusieurs adresses : le menu du clic droit (2026-12-08)
      });
    };
    if (cfg) for (const [titre, adresses] of cfg.liens) lien(titre, adresses);
    else {
      // Liens nommés d'après leur service (2026-12-07) : OneDrive, Teams (propriété teams et adresses Teams), GitHub. Une
      // adresse d'un autre service reste sous Infonuagique, une adresse de code ailleurs que sur GitHub sous Code.
      const enLigne = liste(fm.dossiers_en_ligne).map(texte).filter(Boolean), code = liste(fm.code).map(texte).filter(Boolean);
      lien("OneDrive", enLigne.filter(x => serviceEnLigne(x) === "onedrive"));
      lien("Teams", teamsDe(fm));
      lien("Infonuagique", enLigne.filter(x => !["onedrive", "teams"].includes(serviceEnLigne(x))));
      lien("Things", fm.taches);
      lien("Zotero", fm.zotero);
      lien("GitHub", code.filter(x => serviceEnLigne(x) === "github"));
      lien("Code", code.filter(x => serviceEnLigne(x) !== "github"));
    }
    const acts = bas.createDiv({ cls: "portulan-tdb-actions" });
    for (const x of actions) acts.createEl("button", { cls: "portulan-tdb-action", text: x.titre, attr: { type: "button" } })
      .addEventListener("click", () => Promise.resolve().then(x.action)
        .catch(err => { console.error("Portulan, " + x.titre, err); avis(x.titre.toLowerCase() + " : échec. Le détail est dans la console.", 8000); }));
    const ouvert = v.__portulanProprietes === f.path;
    acts.createEl("button", { cls: "portulan-tdb-action", text: ouvert ? "Masquer les propriétés" : "Propriétés", attr: { type: "button" } })
      .addEventListener("click", () => { v.__portulanProprietes = ouvert ? null : f.path; bannieresGerees(); });
    return tdb;
  };
  // Panneau des propriétés modifiable (2026-12-05; verrouillé quelques heures le même jour) : seul le tableau de bord est
  // verrouillé. Retrait de l'écouteur de ce verrou, s'il reste d'un chargement précédent du script.
  document.removeEventListener("focusin", window.__portulanVerrou, true);
  // Réglages (2026-12-06) : un bouton ⓘ au bout de chaque réglage montre l'effet du réglage dans une bulle (bulle de Portulan,
  // comme le tableau de bord), au survol, au clavier et d'un clic. Tooltip de Primer : une bulle seulement sur un élément
  // interactif; la bulle au survol du libellé (2026-12-06) est retirée. Une phrase, sans le nom de la propriété. Le détail est
  // dans la documentation (02 Fonctionnalités, « Réglages »). Les boutons sont posés par un observateur, remplacé à chaque
  // chargement.
  const BULLES_REGLAGES = {
    responsable: "Votre prénom et votre nom, proposés comme responsable de vos projets; ils nomment aussi votre dossier dans le répertoire commun.",
    suivi_actif: "Envoie les métadonnées de vos notes de projet au tableau de suivi commun.",
    taches_actives: "Ajoute une section Tâches aux nouvelles notes de projet et les listes de tâches aux notes du jour.",
    contacts_actif: "Les champs de personnes proposent vos contacts, et un nouveau nom reçoit sa fiche dans le dossier Contacts.",
    idees_actif: "Ajoute l'icône Idées au ruban, pour créer et consulter vos idées.",
    menus_proprietes: "Un clic sur l'état, la priorité, le volet, le secteur ou les personnes ouvre la liste des choix.",
    journal_quotidien_au_demarrage: "Ouvre la note du jour au démarrage d'Obsidian, et la crée au besoin.",
    dev: "Sur Mac : créer, archiver ou supprimer un projet traite aussi son dossier de code et son répertoire GitHub.",
    dossier_developer: "Dossier de vos projets de code sur ce Mac, par exemple ~/Developer.",
    github_proprietaire: "Compte ou organisation GitHub des nouveaux répertoires privés; vide, seul le dossier de code est créé.",
    roles: "Rôles proposés par le menu du rôle des notes de projet, dans l'ordre de la liste.",
    types_idees: "Types proposés pour vos idées; un nouveau type inscrit dans une fenêtre s'y ajoute.",
    onedrive_actif: "La création d'un projet ou d'un dossier crée son dossier OneDrive, déplacé à l'archivage.",
    dossier_onedrive: "Dossier OneDrive sur cet ordinateur, où sont créés les dossiers des projets.",
    adresse_onedrive: "Adresse web de vos Documents OneDrive, jusqu'à Documents; la note reçoit le lien du dossier créé.",
    teams_application: "Les liens Teams ouverts par Portulan, dans les documents et le tableau de bord, s'ouvrent dans l'application Teams plutôt que sur le Web.",
    things_actif: "Sur Mac : la création d'un projet crée son projet Things, avec un lien vers la note; Avancement en met à jour l'échéance.",
    zotero_actif: "La création d'un projet offre de créer sa collection Zotero (Zotero 10 ou plus récent).",
    archivage_actif: "Quand un projet passe à Terminé ou Annulé, Portulan propose d'archiver sa note et ses espaces.",
    suppression_active: "Sur Mac : la suppression d'une note de projet offre de supprimer aussi son projet Things, son dossier de code et son répertoire GitHub.",
    suppression_onedrive: "La suppression d'une note de projet offre de supprimer aussi son dossier OneDrive.",
    suppression_zotero: "La suppression d'une note de projet offre de supprimer aussi sa collection Zotero.",
  };
  document.removeEventListener("mouseover", window.__portulanBulleReglages, true);   // bulle du 2026-12-06
  // Nom du réglage pour le bouton ⓘ (2026-12-06) : Primer réserve au Tooltip d'un bouton à pictogramme un libellé court
  // (« label »); la phrase va dans la description. Le libellé en français vient de github-primer.css; à défaut, la clé.
  const nomReglage = p => {
    try {
      const c = styleDe(p.querySelector(".metadata-property-key"), "::after").content;
      if (c && c !== "none" && c !== "normal") return c.replace(/^["']|["']$/g, "");
    } catch (e) { /* libellé introuvable : la clé */ }
    return p.dataset.propertyKey;
  };
  const aidesReglages = () => partout(".portulan-reglages .metadata-property[data-property-key]").forEach(p => {
    const texteBulle = BULLES_REGLAGES[p.dataset.propertyKey];
    if (!texteBulle || p.querySelector(":scope > .portulan-reglage-aide")) return;
    const bouton = p.createEl("button", { cls: "portulan-reglage-aide", attr: { type: "button", "aria-label": "Description" + N_ESP + ": " + nomReglage(p), "aria-description": texteBulle } });
    OBS.setIcon(bouton, IC.info);
    let bulle = null;
    const cacher = () => { bulle?.remove(); bulle = null; };
    const montrer = () => {   // dans la page du bouton (fenêtre séparée comprise)
      retirerBulles();
      const page = bouton.ownerDocument || document, vue = page.defaultView || window;
      bulle = page.body.createDiv({ cls: "portulan-bulle", text: texteBulle });
      const r = bouton.getBoundingClientRect();
      bulle.style.left = Math.max(8, Math.min(r.right - bulle.offsetWidth, vue.innerWidth - bulle.offsetWidth - 8)) + "px";
      bulle.style.top = (r.bottom + 6) + "px";
      vue.addEventListener("scroll", cacher, { capture: true, once: true });
    };
    // Le clic n'ouvre pas l'éditeur de la propriété; le focus à la souris ne double pas la bulle du survol.
    for (const t of ["mousedown", "pointerdown"]) bouton.addEventListener(t, e => e.stopPropagation());
    bouton.addEventListener("click", e => { e.preventDefault(); e.stopPropagation(); if (!bulle) montrer(); });
    bouton.addEventListener("mouseenter", montrer);
    bouton.addEventListener("mouseleave", cacher);
    bouton.addEventListener("focus", () => { if (bouton.matches(":focus-visible")) montrer(); });
    bouton.addEventListener("blur", cacher);
    bouton.addEventListener("keydown", e => { if (e.key === "Escape" && bulle) { e.stopPropagation(); cacher(); } });
  });
  // Nom d'un tableau Bases (2026-12-06) : un clic dans la cellule ouvre la note; ⌘-clic (Ctrl-clic), dans un nouvel onglet.
  // Projets communs : la colonne Nom est la formule projet (la note du projet, sinon sa fiche).
  document.removeEventListener("click", window.__portulanNomTableau, true);   // version précédente, page principale seulement
  window.__portulanNomTableau = e => {
    if (e.button > 0) return;
    const td = estElement(e.target) ? e.target.closest('.bases-view :is(.bases-td[data-property="file.name"], .bases-td[data-property="formula.projet"])') : null;
    const lien = td?.querySelector(".internal-link[data-href]")?.getAttribute("data-href");
    if (!lien) return;
    const note = app.vault.getAbstractFileByPath(lien) || app.metadataCache.getFirstLinkpathDest(lien.replace(/\.md$/, ""), "");
    if (!(note instanceof OBS.TFile)) return;
    e.preventDefault(); e.stopPropagation();
    if (e.metaKey || e.ctrlKey) app.workspace.getLeaf("tab").openFile(note); else ouvrirNote(note.path);
  };
  surChaquePage("nom-tableau", page => ecouterPage(page, ["click"], window.__portulanNomTableau));
  // Poste au survol d'un nom (2026-12-07) : le pointeur posé une demi-seconde sur un lien vers une fiche de contact montre
  // une bulle « Poste, Unité » (bulle de Portulan, sous le lien), partout où le nom renvoie à la fiche : texte de la note,
  // en lecture comme en édition, propriétés, tableaux Bases, tableau de bord. Deux sources : l'évènement hover-link
  // d'Obsidian, celui de l'aperçu des pages (API : HoverLinkSource), qui donne la cible exacte du lien; à défaut, le survol
  // d'un élément de lien (.internal-link, lien de l'éditeur, pastille de propriété), résolu par son texte. Rien sans poste
  // ni unité, ni pour une autre note. Comme le Tooltip de Primer (« appear on mouse hover or keyboard focus »), la bulle
  // paraît aussi, sans attendre, quand le lien reçoit le focus au clavier, et le lien la décrit (role tooltip,
  // aria-describedby). Elle part quand le pointeur ou le focus quitte le lien, au clic, au clavier (Échap compris) et au
  // défilement. Dans chaque page, fenêtres séparées comprises (2026-12-08, surChaquePage).
  window.__portulanBulleNom?.();   // retrait des écouteurs d'une version précédente (page principale seulement)
  {
    const SELECTEUR_NOM = ".internal-link, .cm-hmd-internal-link, .multi-select-pill-content";
    const etat = { el: null, lien: "", source: "", minuterie: 0, bulle: null };
    const annuler = () => {
      clearTimeout(etat.minuterie);
      etat.bulle?.remove();
      if (etat.bulle && etat.el?.getAttribute("aria-describedby") === etat.bulle.id) etat.el.removeAttribute("aria-describedby");
      Object.assign(etat, { el: null, lien: "", source: "", minuterie: 0, bulle: null });
    };
    const montrer = () => {
      const el = etat.el;
      if (!el?.isConnected) return annuler();
      const texteBulle = posteDe(etat.lien, etat.source);
      if (!texteBulle) return;
      retirerBulles();
      const page = el.ownerDocument || document, vue = page.defaultView || window;
      const b = etat.bulle = page.body.createDiv({ cls: "portulan-bulle", text: texteBulle, attr: { id: "portulan-bulle-nom", role: "tooltip" } });
      if (!el.hasAttribute("aria-describedby")) el.setAttribute("aria-describedby", b.id);
      const r = el.getBoundingClientRect();
      b.style.left = Math.max(8, Math.min(r.left, vue.innerWidth - b.offsetWidth - 8)) + "px";
      b.style.top = (r.bottom + 6 + b.offsetHeight > vue.innerHeight - 8 ? r.top - b.offsetHeight - 6 : r.bottom + 6) + "px";
    };
    const prevoir = (el, lien, source, exact, delai = 500) => {
      if (!estElement(el) || !lien) return;
      if (etat.el && (etat.el === el || etat.el.contains(el) || el.contains(etat.el))) {
        if (exact) Object.assign(etat, { lien, source });
        return;
      }
      annuler();
      Object.assign(etat, { el, lien, source, minuterie: setTimeout(montrer, delai) });
    };
    const lienDe = el => texte(el.getAttribute("data-href") || el.getAttribute("href") || el.textContent);
    const surNom = e => {
      const el = estElement(e.target) ? e.target.closest(SELECTEUR_NOM) : null;
      if (el) prevoir(el, lienDe(el), app.workspace.getActiveFile()?.path || "", false);
    };
    const horsNom = e => {
      if (etat.el && estNoeud(e.target) && etat.el.contains(e.target) && !(estNoeud(e.relatedTarget) && etat.el.contains(e.relatedTarget))) annuler();
    };
    const surFocus = e => {
      const el = estElement(e.target) ? e.target.closest(SELECTEUR_NOM) : null;
      if (el && e.target.matches(":focus-visible")) prevoir(el, lienDe(el), app.workspace.getActiveFile()?.path || "", false, 0);
    };
    const horsFocus = e => { if (etat.el && estNoeud(e.target) && etat.el.contains(e.target)) annuler(); };
    surChaquePage("bulle-nom", page => {
      const ecouteurs = [[page, "mouseover", surNom], [page, "mouseout", horsNom], [page, "focusin", surFocus], [page, "focusout", horsFocus],
        [page, "mousedown", annuler], [page, "keydown", annuler], [page.defaultView, "scroll", annuler]].filter(([cible]) => cible);
      for (const [cible, t, fn] of ecouteurs) cible.addEventListener(t, fn, true);
      return () => { annuler(); for (const [cible, t, fn] of ecouteurs) cible.removeEventListener(t, fn, true); };
    });
    S.refs.push([app.workspace, app.workspace.on("hover-link", d => prevoir(d?.targetEl || d?.event?.target, texte(d?.linktext), texte(d?.sourcePath), true))]);
  }
  // Nouveau, dans la barre d'outils des tableaux Projets et Projets communs (2026-12-06) : ouvre la fenêtre Créer un projet de Portulan, au lieu
  // d'une note « Sans titre » créée par Bases. Le bouton : un élément .bases-toolbar-item avec le pictogramme plus; le
  // tableau : le fichier de l'onglet. Les autres tableaux gardent le Nouveau de Bases.
  const estNouveauProjets = cible => {
    const item = estElement(cible) ? cible.closest(".bases-toolbar-item") : null;
    if (!item || !item.querySelector("svg.lucide-plus")) return false;
    let chemin = null;
    app.workspace.iterateAllLeaves(l => { if (chemin === null && l.view?.containerEl?.contains(item)) chemin = l.view?.file?.path || ""; });
    return [DOSSIER_PORTULAN + "/Tableaux/Projets.base", DOSSIER_PORTULAN + "/Tableaux/Projets communs.base"].map(nfc).includes(nfc(chemin || ""));
  };
  for (const t of ["pointerdown", "mousedown", "click"]) document.removeEventListener(t, window.__portulanNouveauProjet, true);
  window.__portulanNouveauProjet = e => {
    if (e.button > 0 || !estNouveauProjets(e.target)) return;
    e.preventDefault(); e.stopPropagation();
    if (e.type === "click") app.commands.executeCommandById(idCommande("portulan-projet"));
  };
  surChaquePage("nouveau-projet", page => ecouterPage(page, ["pointerdown", "mousedown", "click"], window.__portulanNouveauProjet));
  // Projets communs (2026-12-06) : les fiches des collègues se lisent seulement; ses propres projets se modifient, mais dans
  // leur note, que la fiche suit (sens unique note → fiche). Rangée à soi : le lien de la colonne Nom mène à une note de type
  // projet. Dans ses rangées, l'état, la priorité, le volet, le secteur, le rôle et les collaborateurs ouvrent les menus de
  // Portulan (case Menus des propriétés; modèle « Démarrage — modifier une propriété »), l'échéance ouvre une fenêtre de date
  // et la case Statistiques internes coche la note. Toute autre saisie, et toute saisie dans la rangée d'un collègue, est
  // refusée : clic, clavier, collage, glisser-déposer, menu contextuel. La colonne Nom et les en-têtes restent libres.
  const TABLEAU_COMMUN = nfc(DOSSIER_PORTULAN + "/Tableaux/Projets communs.base");
  const MENUS_COMMUNS = ["formula.etat_label", "note.priorite", "note.volet", "note.secteur", "note.role", "note.collaborateurs_rcs"];
  const EVENEMENTS_COMMUN = ["pointerdown", "mousedown", "click", "dblclick", "contextmenu", "keydown", "beforeinput", "paste", "drop", "focusin"];
  const fichierDeVue = el => { let p = null; app.workspace.iterateAllLeaves(l => { if (p === null && l.view?.containerEl?.contains(el)) p = l.view?.file?.path || ""; }); return nfc(p || ""); };
  const projetDeRangee = td => {
    const lien = td.closest(".bases-tr")?.querySelector('.bases-td:is([data-property="file.name"], [data-property="formula.projet"]) .internal-link[data-href]')?.getAttribute("data-href");
    const x = lien ? (app.vault.getAbstractFileByPath(lien) || app.metadataCache.getFirstLinkpathDest(lien.replace(/\.md$/, ""), "")) : null;
    return x instanceof OBS.TFile && nfc(texte(app.metadataCache.getFileCache(x)?.frontmatter?.type)) === "projet" ? x : null;
  };
  const menusDesProprietes = () => { const r = trouver(CHEMIN_REGLAGES); return r instanceof OBS.TFile && app.metadataCache.getFileCache(r)?.frontmatter?.menus_proprietes === true; };
  for (const t of EVENEMENTS_COMMUN) document.removeEventListener(t, window.__portulanCommunLecture, true);
  window.__portulanCommunLecture = e => {
    const td = estElement(e.target) ? e.target.closest(".bases-view .bases-tbody .bases-td[data-property]") : null;
    if (!td) return;
    const prop = td.getAttribute("data-property");
    if (prop === "file.name" || prop === "formula.projet" || fichierDeVue(td) !== TABLEAU_COMMUN) return;
    const note = projetDeRangee(td);
    if (note && MENUS_COMMUNS.includes(prop) && menusDesProprietes()) return;   // le menu de Portulan s'en charge
    if (e.type === "focusin") { e.target.blur?.(); return; }
    e.preventDefault(); e.stopPropagation();
    if (!note || e.type !== "click" || e.button > 0) return;
    if (prop === "formula.echeance_etat") {
      const fm = app.metadataCache.getFileCache(note)?.frontmatter || {};
      dialogue({ titre: "Échéance", intro: note.basename, icone: IC.echeances, bouton: "Enregistrer",
        champs: [{ cle: "echeance", type: "date", libelle: "Échéance", valeur: dateISO(fm.echeance) }] })
        .then(v => v && app.fileManager.processFrontMatter(note, x => { if (v.echeance) x.echeance = v.echeance; else delete x.echeance; }))
        .catch(err => console.error("Portulan, échéance (Projets communs)", err));
    } else if (prop === "note.stats_rcs") {
      app.fileManager.processFrontMatter(note, x => { x.stats_rcs = x.stats_rcs !== true; })
        .catch(err => console.error("Portulan, statistiques internes (Projets communs)", err));
    }
  };
  surChaquePage("commun-lecture", page => ecouterPage(page, EVENEMENTS_COMMUN, window.__portulanCommunLecture));
  // Tableau Projets (2026-12-06) : Projets.base est conservé à la mise à jour. Quand sa formule portulan_disposition
  // n'est pas DISPOSITION_PROJETS, le script y remet la disposition de Portulan : « Priorité », formules de l'état
  // (pictogramme, « En retard ») et de l'échéance, ordre et largeur des colonnes des vues de Portulan (Nom, État,
  // Échéance, Priorité, puis les autres). Filtres, tris et vues ajoutées restent. Une nouvelle disposition change
  // DISPOSITION_PROJETS. L'ancien fichier est dans la copie de sécurité de la mise à jour.
  const DISPOSITION_PROJETS = "2026120701";
  const FORMULES_PROJETS = {"statut": "if(!etat, \"\", if(etat == \"En cours\", \"open\", if(etat == \"Terminé\", \"done\", if(etat == \"En attente\", \"queued\", if(etat == \"Annulé\", \"notplanned\", if(etat == \"À commencer\", \"draft\", \"autre\"))))))", "retard": "if(!echeance, \"\", if(etat != \"Terminé\" && etat != \"Annulé\" && echeance < today(), \"oui\", \"\"))", "etat_label": "if(!etat, \"\", html(\"<span class='portulan-statut portulan-statut-\" + if(formula.retard, \"retard\", formula.statut) + if(!echeance, \"\", if(etat != \"Terminé\" && etat != \"Annulé\" && echeance.format(\"YYYY-MM-DD\") == today().format(\"YYYY-MM-DD\"), \" portulan-echeance-jour\", \"\")) + \"'>\" + escapeHTML(if(formula.retard, \"En retard\", etat)) + \"</span>\"))", "echeance_etat": "if(!echeance, \"\", html(\"<span class='gh-echeance\" + if(formula.retard, \" gh-echeance-retard\", if(etat != \"Terminé\" && etat != \"Annulé\" && echeance.format(\"YYYY-MM-DD\") == today().format(\"YYYY-MM-DD\"), \" gh-echeance-aujourdhui\", \"\")) + \"'>\" + echeance.format(\"YYYY-MM-DD\") + \"</span>\"))", "portulan_disposition": "2026120701"};
  const LARGEURS_PROJETS = {"file.name": 260, "formula.etat_label": 160, "note.echeance": 130, "note.priorite": 100, "note.demandeur": 180, "note.responsable": 180, "note.objectif": 300, "note.volet": 200, "note.secteur": 200};
  const VUES_PROJETS = {"Actifs seulement": ["file.name", "formula.etat_label", "echeance", "priorite", "demandeur"], "Par priorité": ["file.name", "formula.etat_label", "echeance", "priorite", "demandeur", "responsable"], "Par rôle": ["file.name", "formula.etat_label", "echeance", "priorite"], "Par état": ["file.name", "formula.etat_label", "echeance", "priorite"], "Échéances à venir": ["file.name", "formula.etat_label", "echeance", "priorite"], "À compléter": ["file.name", "formula.etat_label", "echeance", "priorite", "objectif", "volet", "secteur", "demandeur"], "Terminés à archiver": ["file.name", "formula.etat_label", "echeance", "demandeur"]};
  app.workspace.onLayoutReady(() => setTimeout(async () => {
    try {
      const f = trouver(DOSSIER_PORTULAN + "/Tableaux/Projets.base");
      if (!(f instanceof OBS.TFile)) return;
      let fait = false;
      await app.vault.process(f, t => {
        const b = OBS.parseYaml(t);
        if (!b || String(b.formulas?.portulan_disposition ?? "") === DISPOSITION_PROJETS) return t;
        b.formulas = { ...(b.formulas || {}), ...FORMULES_PROJETS };
        b.properties = b.properties || {};
        for (const [k, nom] of [["note.priorite", "Priorité"], ["formula.etat_label", "État"], ["note.echeance", "Échéance"]])
          b.properties[k] = { ...(b.properties[k] || {}), displayName: nom };
        for (const v of b.views || []) {
          const ordre = VUES_PROJETS[v.name];
          if (!ordre) continue;
          v.order = [...ordre];
          v.columnSize = Object.fromEntries(ordre.map(x => x.includes(".") ? x : "note." + x).map(k => [k, LARGEURS_PROJETS[k]]));
        }
        fait = true;
        return OBS.stringifyYaml(b);
      });
      if (fait) avis("Tableau Projets : colonnes Nom, État, Échéance et Priorité.", 8000);
    } catch (e) { console.warn("Portulan, Projets.base", e); }
  }, 7000));
  let aidesPrevues = false;
  window.__portulanAidesReglages?.disconnect?.();
  const aidesObs = window.__portulanAidesReglages = new MutationObserver(() => {
    if (aidesPrevues) return;
    aidesPrevues = true;
    requestAnimationFrame(() => { aidesPrevues = false; aidesReglages(); });
  });
  // Chaque page (surChaquePage) : l'espace de travail de la page principale, le corps d'une fenêtre séparée.
  app.workspace.onLayoutReady(() => surChaquePage("aides-reglages", page => {
    aidesObs.observe(page === document ? app.workspace.containerEl : page.body, { childList: true, subtree: true });
    aidesReglages();
  }));
  MODULE.register?.(() => { aidesObs.disconnect(); partout(".portulan-reglage-aide, .portulan-bulle").forEach(x => x.remove()); });
  const bannieresGerees = () => app.workspace.getLeavesOfType("markdown").forEach(l => {
    try {
      const v = l.view, genre = genreGeree(v.file);
      v.containerEl.querySelectorAll(".portulan-geree").forEach(e => e.remove());
      v.containerEl.toggleClass("portulan-fiche", genre === "fiche");
      v.containerEl.toggleClass("portulan-reglages", genre === "reglages");   // libellés et bouton masqué (github-primer.css)
      // Note à classer (2026-11-29) : pas de propriété ajoutée, le modèle du dossier PARA les remplacerait au classement.
      v.containerEl.toggleClass("portulan-a-classer", !!v.file && texte(app.metadataCache.getFileCache(v.file)?.frontmatter?.type) === TYPE_A_CLASSER);
      // Fiche de contact ou d'organisation (2026-12-07) : son tableau Historique prend le style des tableaux Bases (github-primer.css).
      v.containerEl.toggleClass("portulan-vue-contact", !!v.file && ["contact", "organisation"].includes(nfc(texte(app.metadataCache.getFileCache(v.file)?.frontmatter?.type))));
      v.containerEl.removeClass("portulan-marque");
      // Barre d'actions sous les propriétés (2026-11-29 : « Transformer en projet », puis les boutons des
      // projets). Boutons par défaut de Primer, de taille moyenne, ajoutés à l'affichage : rien n'est écrit dans la note.
      // Un bouton paraît seulement dans le type de note et au moment où son action a du sens, et remplace l'entrée de menu
      // de la même action (les commandes de la palette et leurs raccourcis restent). actionsDe donne la logique.
      v.containerEl.querySelectorAll(".portulan-actions, .portulan-tdb").forEach(x => x.remove());
      retirerBulles();   // bulle « Poste, Unité » d'un lien du tableau de bord redessiné
      // Note de projet (2026-12-04) : le tableau de bord, avec ses actions, remplace la barre de boutons.
      // Toute note d'un type connu (2026-12-05) : son tableau de bord (tdbDe), à la place de la barre de boutons.
      const projet = !genre && estProjetTdb(v.file), cfgTdb = !genre && !projet ? tdbDe(v.file) : null, avecTdb = projet || !!cfgTdb;
      v.containerEl.toggleClass("portulan-tdb-actif", avecTdb);
      v.containerEl.toggleClass("portulan-tdb-proprietes", avecTdb && v.__portulanProprietes === v.file.path);
      if (avecTdb) v.containerEl.querySelectorAll(".inline-title").forEach(titre =>
        (titre.parentElement?.querySelector(":scope > .metadata-container") || titre).after(tableauDeBord(v, v.file, actionsDe(v.file), cfgTdb)));
      const actions = genre || avecTdb ? [] : actionsDe(v.file);
      if (actions.length) v.containerEl.querySelectorAll(".inline-title").forEach(titre => {
        const barre = createDiv({ cls: "portulan-actions" });
        for (const x of actions) {
          const bouton = barre.createEl("button", { cls: "portulan-bouton" });
          // Même règle que les fenêtres : une action qui crée ou ajoute prend le pictogramme avec le +.
          OBS.setIcon(bouton.createSpan({ cls: "portulan-bouton-icone" }), /^(Créer|Ajouter|Importer)\b/.test(x.titre) ? "portulan-creer" : "portulan");
          bouton.appendText(x.titre);
          bouton.addEventListener("click", () => Promise.resolve().then(x.action)
            .catch(err => { console.error("Portulan, " + x.titre, err); avis(x.titre.toLowerCase() + " : échec. Le détail est dans la console.", 8000); }));
        }
        (titre.parentElement?.querySelector(":scope > .metadata-container") || titre).after(barre);
      });
      if (!genre) return;
      const [fort, suite] = TEXTES_GEREES[genre === "fiche" ? "geree" : genre];
      const source = genre === "fiche" ? texte(app.metadataCache.getFileCache(v.file)?.frontmatter?.source) : "";
      v.containerEl.querySelectorAll(".inline-title").forEach(titre => {
        const b = createDiv({ cls: "portulan-geree" });
        OBS.setIcon(b.createSpan({ cls: "portulan-geree-marque" }), "portulan");
        const t = b.createSpan({ cls: "portulan-geree-texte" });
        t.createEl("strong", { text: fort });
        t.appendText(suite);
        if (source) {
          // Fiche : lien vers la note source si elle est dans ce coffre (fiche de l'utilisateur), sinon son nom.
          const nom = source.replace(/^.*\//, "").replace(/\.md$/i, "");
          const s = b.createSpan({ cls: "portulan-geree-source", text: "Source\u00a0: " });
          if (trouver(source) instanceof OBS.TFile) {
            const lienSource = s.createEl("a", { text: nom, href: "#" });
            lienSource.addEventListener("click", e => { e.preventDefault(); app.workspace.openLinkText(source, v.file.path); });
          } else s.appendText(nom);
        }
        titre.before(b);
      });
    } catch (e) { /* vue sans fichier ou sans titre */ }
  });
  S.refs.push([app.workspace, app.workspace.on("layout-change", () => setTimeout(bannieresGerees, 0))]);
  S.refs.push([app.workspace, app.workspace.on("file-open", () => setTimeout(bannieresGerees, 0))]);
  S.refs.push([app.metadataCache, app.metadataCache.on("changed", () => setTimeout(bannieresGerees, 0))]);
  app.workspace.onLayoutReady(() => setTimeout(bannieresGerees, 600));
  // Démarrage (2026-11-29) : la note ne servait qu'à l'installation; l'installateur ne l'écrit plus depuis le 2026-11-30,
  // et ce code retire celle d'une installation antérieure. Au démarrage d'Obsidian, si Templater
  // applique les modèles aux nouvelles notes (« Trigger Templater on new file creation »), les étapes sont faites (ce
  // script tourne déjà comme modèle de démarrage) : la note va à la corbeille du système, et l'Accueil s'ouvre.
  app.workspace.onLayoutReady(() => setTimeout(async () => {
    try {
      const demarrage = trouver(DOSSIER_PORTULAN + "/Démarrage.md");
      if (!(demarrage instanceof OBS.TFile)) return;
      // Templater 2.27.0 (2026-11-30) : ce réglage est propre à l'appareil, dans le stockage local d'Obsidian (clé
      // « templater-local-settings »), et n'est plus dans settings. Les versions antérieures le gardent dans settings.
      const local = app.loadLocalStorage?.("templater-local-settings");
      const declencheur = local && "trigger_on_file_creation" in local ? local.trigger_on_file_creation
        : app.plugins?.plugins?.["templater-obsidian"]?.settings?.trigger_on_file_creation;
      if (!declencheur) return;
      await app.vault.trash(demarrage, true);
      const accueil = trouver(CHEMIN_ACCUEIL);
      if (accueil instanceof OBS.TFile) await app.workspace.getLeaf(false).openFile(accueil);
      avis("Installation terminée. La note Démarrage est retirée.", 8000);
    } catch (e) { console.warn("Portulan, note Démarrage :", e); }
  }, 3000));
  // Ancienne note Accueil (2026-12-02) : devenue Lisez-moi. Une installation ajoute Lisez-moi.md sans retirer
  // Accueil.md; l'ancienne va dans la corbeille d'Obsidian (.trash du coffre), d'où elle peut être récupérée.
  app.workspace.onLayoutReady(() => setTimeout(() => {
    const ancienne = trouver(DOSSIER_PORTULAN + "/Accueil.md");
    if (ancienne instanceof OBS.TFile && trouver(CHEMIN_ACCUEIL) instanceof OBS.TFile)
      app.vault.trash(ancienne, false).catch(e => console.warn("Portulan, ancienne note Accueil", e));
  }, 4000));
  // « + À classer » devient « À classer » (2026-12-03) : le + ne servait qu'à placer le dossier en tête de l'explorateur;
  // github-primer.css l'y place maintenant. Le dossier est renommé par Obsidian (les liens suivent), puis le dossier des
  // nouvelles notes (newFileFolderPath) et le modèle de dossier de Templater suivent aussi. Rien n'est fait si « À classer »
  // existe déjà.
  app.workspace.onLayoutReady(() => setTimeout(async () => {
    try {
      const ANCIEN = "+ À classer";
      const ancien = trouver(ANCIEN) || trouver(ANCIEN.normalize("NFD"));
      if (ancien instanceof OBS.TFolder && !trouver(DOSSIER_A_CLASSER) && !trouver(DOSSIER_A_CLASSER.normalize("NFD")))
        await app.fileManager.renameFile(ancien, DOSSIER_A_CLASSER);
      if (nfc(app.vault.getConfig?.("newFileFolderPath") || "") === ANCIEN) app.vault.setConfig?.("newFileFolderPath", DOSSIER_A_CLASSER);
      const reglages = MODULE?.settings, anciens = (reglages?.folder_templates || []).filter(x => nfc(x.folder || "") === ANCIEN);
      if (anciens.length) {
        anciens.forEach(x => { x.folder = DOSSIER_A_CLASSER; });
        await (typeof MODULE.save_settings === "function" ? MODULE.save_settings() : MODULE.saveData(reglages));
      }
    } catch (e) { console.warn("Portulan, dossier À classer", e); }
  }, 4000));
  // « documents » devient « dossiers_en_ligne » (2026-12-04) : à chaque démarrage, la propriété est renommée dans les notes
  // qui l'ont encore (hors du dossier Portulan), à la même place; une note qui a les deux garde toutes les adresses, sans
  // doublon. La colonne note.documents de Portulan/Tableaux/Projets.base, que l'installateur conserve, suit aussi.
  app.workspace.onLayoutReady(() => setTimeout(async () => {
    try {
      let n = 0;
      for (const f of app.vault.getMarkdownFiles()) {
        if (horsNotes(f.path)) continue;
        const fm = app.metadataCache.getFileCache(f)?.frontmatter;
        if (!fm || !Object.prototype.hasOwnProperty.call(fm, "documents")) continue;
        await app.fileManager.processFrontMatter(f, x => {
          const tous = [...new Set([...liste(x.dossiers_en_ligne), ...liste(x.documents)].map(texte).filter(Boolean))];
          const v = { ...x };
          for (const k of Object.keys(x)) delete x[k];
          for (const [k, val] of Object.entries(v)) {
            if (k === "documents") { if (!("dossiers_en_ligne" in v)) x.dossiers_en_ligne = tous.length ? tous : null; }
            else if (k === "dossiers_en_ligne") x[k] = tous.length ? tous : null;
            else x[k] = val;
          }
        });
        n++;
      }
      const base = trouver(DOSSIER_PORTULAN + "/Tableaux/Projets.base");
      if (base instanceof OBS.TFile) await app.vault.process(base, t => !/\bdocuments\b/.test(t) ? t : t
        .replace(/displayName: Documents\b/g, "displayName: Infonuagique")
        .replace(/\bnote\.documents\b/g, "note.dossiers_en_ligne").replace(/^(\s+- )documents\s*$/gm, "$1dossiers_en_ligne"));
      if (n) avis("« documents » devient « Infonuagique » dans " + n + (n > 1 ? " notes." : " note."), 8000);
    } catch (e) { console.warn("Portulan, dossiers_en_ligne", e); }
  }, 5000));
  // Avancement et Documents en blocs (2026-12-04, option B; blocs le 2026-12-05) : au démarrage, dans les notes de projet
  // (hors du dossier Portulan), l'« Historique » en tableau et le tableau « Avancement » deviennent le bloc « avancement »,
  // et la liste de liens de « Documents », le bloc « documents ». Une section rédigée autrement, ou une note partagée,
  // reste telle quelle.
  app.workspace.onLayoutReady(() => setTimeout(async () => {
    try {
      let n = 0;
      for (const f of app.vault.getMarkdownFiles()) {
        const cache = app.metadataCache.getFileCache(f);
        if (horsNotes(f.path) || texte(cache?.frontmatter?.type) !== "projet" || notePartagee(f)) continue;
        if (!(cache?.headings || []).some(h => h.level === 2 && ["Historique", "Avancement", "Documents"].includes(nfc(h.heading)))) continue;
        let change = false;
        await app.vault.process(f, t => {
          let x = convertirHistorique(t) ?? convertirAvancement(t) ?? t;
          x = convertirDocuments(x) ?? x;
          if (x === t) return t;
          change = true;
          return x;
        });
        if (change) n++;
      }
      if (n) avis("Avancement et Documents : " + n + (n > 1 ? " notes de projet mises" : " note de projet mise") + " en liste.", 8000);
    } catch (e) { console.warn("Portulan, Avancement", e); }
  }, 6000));
  // Noms des réunions internes et des duos (2026-12-05) : au démarrage, une note nommée à l'ancienne, « AAAA-MM-JJ réunion
  // interne » ou « AAAA-MM-JJ duo avec ‹Prénom› », devient « AAAA-MM-JJ ‹nom de l'équipe› » ou « AAAA-MM-JJ ‹Prénom› ».
  // Renommée par Obsidian : les liens suivent. Les notes sont retrouvées par leur type et leur date, jamais par leur nom.
  // Un nom déjà pris laisse la note telle quelle.
  app.workspace.onLayoutReady(() => setTimeout(async () => {
    try {
      let n = 0;
      for (const f of app.vault.getMarkdownFiles()) {
        if (horsNotes(f.path)) continue;
        const type = texte(app.metadataCache.getFileCache(f)?.frontmatter?.type), b = nfc(f.basename);
        let m, nouveau = "";
        if (type === TYPE_REUNION && (m = b.match(/^(\d{4}-\d{2}-\d{2}) réunion interne$/))) nouveau = m[1] + " " + nomReunion();
        else if (type === TYPE_DUO && (m = b.match(/^(\d{4}-\d{2}-\d{2}) duo avec (.+)$/))) nouveau = m[1] + " " + m[2];
        if (!nouveau || nouveau === b) continue;
        const chemin = (f.parent && f.parent.path !== "/" ? f.parent.path + "/" : "") + nouveau + ".md";
        if (app.vault.getAbstractFileByPath(chemin)) continue;
        await app.fileManager.renameFile(f, chemin);
        n++;
      }
      if (n) avis(n + (n > 1 ? " notes de réunion interne ou de duo renommées" : " note de réunion interne ou de duo renommée") + " : la date, puis l'équipe ou le prénom.", 8000);
    } catch (e) { console.warn("Portulan, noms des réunions et des duos", e); }
  }, 7000));
  const etatPortulan = MODULE.addStatusBarItem();
  etatPortulan.addClass("portulan-etat");
  etatPortulan.setAttr("aria-label", "Portulan : accueil, journal des modifications et réglages");
  OBS.setIcon(etatPortulan.createSpan({ cls: "portulan-etat-icone" }), "portulan");
  const versionPortulan = etatPortulan.createSpan({ cls: "portulan-etat-version" });
  const afficherVersion = () => {
    const v = trouver(DOSSIER_MACHINES + "/Version.md");
    const fm = (v && app.metadataCache.getFileCache(v)?.frontmatter) || {};
    versionPortulan.setText(String(fm.version || ""));
    // Date de la version dans l'infobulle (2026-11-29) : le numéro AAAA.M.CORRECTIF ressemble à une date sans en être une.
    if (fm.version) etatPortulan.setAttr("aria-label", "Portulan " + fm.version + (fm.date ? " (" + texte(fm.date).slice(0, 10) + ")" : "") +
      " : accueil, journal des modifications, réglages, dossier Portulan");
  };
  app.workspace.onLayoutReady(() => setTimeout(afficherVersion, 1500));
  // Mise à jour disponible (2026-12-06) : point vert après le numéro (github-primer.css), version dans l'infobulle.
  majPortulan.signaler = () => {
    const v = majDisponible();
    etatPortulan.toggleClass("portulan-etat-maj", !!v);
    if (v) etatPortulan.setAttr("aria-label", "Portulan " + versionInstallee() + " : la version " + v + " est disponible");
  };
  app.workspace.onLayoutReady(() => setTimeout(() => majPortulan.signaler(), 1600));
  // Dossier Portulan masqué dans l'explorateur (2026-11-29, choix A) : classe portulan-masque sur le
  // corps de la page, lue par github-primer.css. Propriété portulan_visible de Réglages : absente ou décochée, masqué.
  // Le dossier et ses fichiers restent dans le coffre. Le menu de la version l'affiche ou le masque.
  const portulanVisible = () => fmReglages().portulan_visible === true;
  // Dossier « 5. Contacts » masqué quand le gestionnaire de contacts est décoché (2026-12-02), même classe de corps.
  const appliquerVisibilite = (v = portulanVisible()) => {
    document.body.toggleClass("portulan-masque", !v);
    document.body.toggleClass("portulan-sans-contacts", !S.contactsActif());
  };
  appliquerVisibilite();
  app.workspace.onLayoutReady(() => appliquerVisibilite());
  MODULE.registerEvent(app.metadataCache.on("changed", f => { if (nfc(f.path) === nfc(CHEMIN_REGLAGES)) appliquerVisibilite(); }));
  // Réglages en groupes (2026-12-02) : Identité, Fonctionnalités (dont Développement et ses deux champs), Listes
  // personnalisables, Intégrations (OneDrive et ses deux champs, Teams, Things, Zotero), Clôture des projets. Les titres des
  // groupes et les champs dépendants sont dans github-primer.css; l'ordre des propriétés, ici. Au démarrage, la note
  // Réglages est remise dans cet ordre, et la case onedrive_actif est ajoutée, cochée si le dossier OneDrive est rempli;
  // la case teams_application (2026-12-07), cochée.
  // Une propriété inconnue de Portulan va avant portulan_visible; elle est masquée dans la note.
  const ORDRE_REGLAGES = ["type", "responsable", "suivi_actif", "taches_actives", "contacts_actif", "idees_actif", "menus_proprietes",
    "journal_quotidien_au_demarrage", "dev", "dossier_developer", "github_proprietaire", "roles", "types_idees", "onedrive_actif",
    "dossier_onedrive", "adresse_onedrive", "teams_application", "things_actif", "zotero_actif", "archivage_actif",
    "suppression_active", "suppression_onedrive", "suppression_zotero", "*", "portulan_visible", "creation", "maj"];
  const rangerReglages = async () => {
    const f = trouver(CHEMIN_REGLAGES);
    if (!(f instanceof OBS.TFile)) return;
    const fm = app.metadataCache.getFileCache(f)?.frontmatter;
    if (!fm || fm.type !== "réglages") return;
    const cles = Object.keys(fm);
    if ("onedrive_actif" in fm && "teams_application" in fm && ordreVoulu(cles, ORDRE_REGLAGES).join("|") === cles.join("|")) return;
    await app.fileManager.processFrontMatter(f, x => {
      if (!("onedrive_actif" in x)) x.onedrive_actif = !!texte(x.dossier_onedrive);
      if (!("teams_application" in x)) x.teams_application = true;
      ordonner(x, ORDRE_REGLAGES);
    });
  };
  app.workspace.onLayoutReady(() => setTimeout(() => rangerReglages().catch(e => console.warn("Portulan, ordre des réglages", e)), 2500));
  // Configuration à la case (2026-12-02) : cocher OneDrive ou Développement dans Réglages ouvre une fenêtre qui
  // demande les champs requis. Annuler décoche la case. Seulement sur l'appareil où la note Réglages est ouverte :
  // une case cochée sur l'autre appareil arrive par Obsidian Sync sans ouvrir de fenêtre ici.
  const cheminVersAbsolu = brut => brut.startsWith("~") && nodeRequire ? nodeRequire("os").homedir() + brut.slice(1) : brut;
  const existe = brut => !!brut && !!nodeRequire && nodeRequire("fs").existsSync(cheminVersAbsolu(brut));
  const versTilde = chemin => { const h = nodeRequire ? nodeRequire("os").homedir() : ""; return h && chemin.startsWith(h) ? "~" + chemin.slice(h.length) : chemin; };
  // Dossier OneDrive proposé : sur Mac, le dossier OneDrive-… de ~/Library/CloudStorage (celui de l'Université s'il y
  // en a plusieurs); sous Windows, la variable OneDriveCommercial, ou OneDrive.
  const oneDrivePropose = () => {
    try {
      if (!nodeRequire) return "";
      const fs = nodeRequire("fs"), path = nodeRequire("path"), os = nodeRequire("os");
      if (OBS.Platform?.isMacOS) {
        const racine = path.join(os.homedir(), "Library", "CloudStorage");
        const l = fs.existsSync(racine) ? fs.readdirSync(racine).filter(n => /^OneDrive-/.test(n)) : [];
        const n = l.find(x => /Universit/i.test(x)) || l[0];
        return n ? versTilde(path.join(racine, n)) : "";
      }
      const w = window.process?.env?.OneDriveCommercial || window.process?.env?.OneDrive || "";
      return w && fs.existsSync(w) ? w.replace(/\\/g, "/") : "";
    } catch (e) { return ""; }
  };
  const decocher = cle => { const f = trouver(CHEMIN_REGLAGES); if (f instanceof OBS.TFile) return app.fileManager.processFrontMatter(f, x => { x[cle] = false; }); };
  const configurerOneDrive = async () => {
    const R = fmReglages();
    const v = await dialogue({ titre: "Configurer OneDrive", icone: IC.nuage, bouton: "Activer",
      intro: "La création d'un projet ou d'un dossier créera le dossier OneDrive du même nom, et la note recevra son adresse.",
      champs: [{ cle: "dossier", type: "texte", libelle: "Dossier OneDrive sur cet ordinateur", requis: true, valeur: texte(R.dossier_onedrive) || oneDrivePropose(),
                 indice: "Ex. ~/Library/CloudStorage/OneDrive-…", aide: "Sur Mac, ~ désigne votre dossier personnel." },
               { cle: "adresse", type: "texte", libelle: "Adresse web des Documents OneDrive", requis: true, valeur: texte(R.adresse_onedrive),
                 indice: "Adresse URL", aide: "Début de l'adresse web de vos fichiers OneDrive, jusqu'à « Documents »." }],
      verifier: x => !existe(texte(x.dossier).trim()) ? { cle: "dossier", message: "Choisir un dossier qui existe sur cet ordinateur." }
        : !/^https:\/\/\S+$/.test(texte(x.adresse).trim()) ? { cle: "adresse", message: "Inscrire une adresse URL qui commence par https://." } : null });
    const f = trouver(CHEMIN_REGLAGES);
    if (!v) return decocher("onedrive_actif");
    if (f instanceof OBS.TFile) await app.fileManager.processFrontMatter(f, x => {
      x.dossier_onedrive = texte(v.dossier).trim(); x.adresse_onedrive = texte(v.adresse).trim().replace(/\/+$/, ""); });
  };
  const configurerDeveloppement = async () => {
    const R = fmReglages();
    const propose = texte(R.dossier_developer) || (existe("~/Developer") ? "~/Developer" : "");
    const v = await dialogue({ titre: "Configurer le développement", icone: IC.code, bouton: "Activer",
      intro: "La fenêtre « Créer un projet » offrira la création du dossier de code et, avec un compte GitHub, du répertoire GitHub privé.",
      champs: [{ cle: "dossier", type: "texte", libelle: "Dossier de développement", requis: true, valeur: propose, indice: "Ex. ~/Developer",
                 aide: "Dossier des projets de code sur cet ordinateur. ~ désigne votre dossier personnel." },
               { cle: "compte", type: "texte", libelle: "Compte GitHub", valeur: texte(R.github_proprietaire), indice: "",
                 aide: "Compte ou organisation qui reçoit les nouveaux répertoires. Vide : seul le dossier local est créé." }],
      verifier: x => !existe(texte(x.dossier).trim()) ? { cle: "dossier", message: "Choisir un dossier qui existe sur cet ordinateur." } : null });
    const f = trouver(CHEMIN_REGLAGES);
    if (!v) return decocher("dev");
    if (f instanceof OBS.TFile) await app.fileManager.processFrontMatter(f, x => {
      x.dossier_developer = texte(v.dossier).trim(); x.github_proprietaire = texte(v.compte).trim() || null; });
  };
  let casesAvant = null, configEnCours = false;
  const surReglages = () => {
    const R = fmReglages(), avant = casesAvant;
    casesAvant = { onedrive: R.onedrive_actif === true, dev: R.dev === true };
    if (!avant || configEnCours || nfc(app.workspace.getActiveFile()?.path || "") !== nfc(CHEMIN_REGLAGES)) return;
    const lancer = async fn => { configEnCours = true; try { await fn(); } catch (e) { console.error("Portulan, configuration", e); } finally { configEnCours = false; casesAvant = null; surReglages(); } };
    if (!avant.onedrive && casesAvant.onedrive && !(existe(texte(R.dossier_onedrive)) && texte(R.adresse_onedrive))) lancer(configurerOneDrive);
    else if (!avant.dev && casesAvant.dev && !existe(texte(R.dossier_developer))) lancer(configurerDeveloppement);
  };
  app.workspace.onLayoutReady(surReglages);
  MODULE.registerEvent(app.metadataCache.on("changed", f => { if (nfc(f.path) === nfc(CHEMIN_REGLAGES)) surReglages(); }));
  etatPortulan.addEventListener("click", evt => {
    const m = nouveauMenu(), visible = portulanVisible();
    // Titre gris et menu d'Obsidian (2026-12-01), comme les menus Créer et Explorer. Accueil : le phare.
    titreMenu(m, "Portulan");
    m.addItem(i => i.setTitle("Lisez-moi").setIcon(IC.lisezMoi).onClick(() => ouvrirNote(CHEMIN_ACCUEIL)));
    // « Mises à jour » (2026-12-06) : le journal des modifications, avec l'état de la mise à jour en haut.
    m.addItem(i => i.setTitle("Mises à jour").setIcon(IC.historique).onClick(() => ouvrirNote(JOURNAL)));
    m.addItem(i => i.setTitle("Réglages").setIcon(IC.reglages).onClick(() => ouvrirNote(CHEMIN_REGLAGES)));
    // Installer (2026-12-06), sur ordinateur, seulement quand une version plus récente est connue; sinon, la recherche se
    // fait dans « Mises à jour ».
    const v = OBS.Platform.isDesktopApp ? majDisponible() : "";
    if (v) m.addItem(i => i.setTitle("Installer la version " + v).setIcon(IC.installer).onClick(() =>
      (majPortulan.derniere?.version === v ? Promise.resolve(majPortulan.derniere) : chercherMiseAJour())
        .then(proposerMiseAJour).catch(e => { console.error("Portulan, mise à jour", e); avis("le serveur ne répond pas\u00a0: réessayez plus tard."); })));
    // Séparateur, puis Afficher ou Masquer le dossier Portulan (2026-11-29). Libellés sans « Portulan », déjà le titre du
    // menu (2026-12-07, lot avC92), comme « Installer la version ‹v› ».
    m.addSeparator();
    m.addItem(i => i.setTitle(visible ? "Masquer le dossier" : "Afficher le dossier").setIcon(IC.dossier).onClick(() => {
      appliquerVisibilite(!visible);
      const f = trouver(CHEMIN_REGLAGES);
      if (f instanceof OBS.TFile) app.fileManager.processFrontMatter(f, fm => { fm.portulan_visible = !visible; })
        .catch(e => console.error("Portulan, visibilité du dossier", e));
    }));
    m.showAtMouseEvent(evt);
  });
  // Ruban : pictogramme avec le grand + (2026-11-29, retour à la variante 3, ruban élargi). Avant :
  // pictogramme entier, jugé trop réduit dans la barre latérale :
  // le petit + reste dans les fenêtres et le clic droit.
  // Créer (2026-12-02) : un pictogramme comme les autres icônes du ruban (plus-circle d'Octicons depuis le 2026-12-08;
  // page-edit d'Iconoir avant). Le pictogramme de Portulan,
  // en couleur, est maintenant le logo fixe du haut du ruban (placerRuban), et non un bouton.
  const iconeCreer = MODULE.addRibbonIcon(IC.creer, "Créer", evt => menuCreer().then(m => m.showAtMouseEvent(evt)));
  // Passerelle (2026-12-01, maquette C2 revue) : la page « Nouvel onglet » d'Obsidian (vue « empty ») reçoit le logo, une
  // recherche, trois boutons et les notes récentes, tous de la largeur de la recherche; son titre devient « Passerelle ».
  // Obsidian n'offre pas d'API pour cette page : le script ajoute son contenu dans la vue (contentEl, structure lue dans
  // Obsidian 1.15.1) et masque celui d'Obsidian (style portulan-style). Si la structure change, la page d'Obsidian reste.
  // Recherche : Omnisearch s'il est actif (commande omnisearch:show-modal), sinon le sélecteur rapide d'Obsidian.
  // Nouvel onglet à côté de l'onglet actif (2026-12-01) : getLeaf("tab") réutilise un onglet vide actif, donc la
  // Passerelle elle-même; createLeafInParent (API d'Obsidian) crée toujours un onglet de plus, non épinglé.
  const nouvelOnglet = () => {
    try {
      const actif = app.workspace.getMostRecentLeaf?.(), parent = actif?.parent;
      if (parent && typeof app.workspace.createLeafInParent === "function") {
        const n = Array.isArray(parent.children) ? parent.children.indexOf(actif) + 1 : 0;
        return app.workspace.createLeafInParent(parent, Math.max(n, 0));
      }
    } catch (e) { /* onglet d'Obsidian */ }
    return app.workspace.getLeaf("tab");
  };
  // Note déjà ouverte (2026-12-01) : son onglet est ramené devant, sans ouvrir la même note une deuxième fois.
  const revelerSiOuvert = f => {
    let trouve = null;
    app.workspace.iterateRootLeaves(l => { if (!trouve && l.view?.file && nfc(l.view.file.path) === nfc(f.path)) trouve = l; });
    if (trouve) app.workspace.setActiveLeaf(trouve, { focus: true });
    return !!trouve;
  };
  const ouvrirDansNouvelOnglet = async f => {
    if (revelerSiOuvert(f)) return;
    const l = nouvelOnglet();
    await l.openFile(f);
    app.workspace.setActiveLeaf(l, { focus: true });
  };
  const LOGOS_PASSERELLE = [["clair", DOSSIER_PORTULAN + "/Machines/portulan-logo-clair.svg"],
    ["sombre", DOSSIER_PORTULAN + "/Machines/portulan-logo-sombre.svg"]];
  // Calendrier réservé à la note du jour (2026-12-02); une rencontre : deux bulles de conversation.
  const ICONES_RECENTS = { "projet": IC.projet, "rencontre": IC.rencontre, "évènement": IC.evenement, "dossier": IC.dossier,
    "ressource de travail": IC.ressource, "référence": IC.ressource, "contact": IC.personne, "organisation": IC.organisation, "idée": IC.idee,
    "à classer": IC.aClasser, "rencontre en duo": IC.duo, "réunion interne": IC.reunion, "note commune": IC.commune, "journal": IC.noteJour };
  // AAAA-MM-JJ partout (2026-12-06; « aujourd'hui », « hier », « 5 déc. » avant).
  const dateRecente = ms => window.moment(ms).format("YYYY-MM-DD");
  const remplirPasserelle = async vue => {
    const hote = vue?.contentEl;
    if (!hote?.createDiv) return;
    try {   // titre de l'onglet : getDisplayText de la vue vide (son prototype seulement)
      const proto = Object.getPrototypeOf(vue);
      if (!proto.getDisplayText?.portulan) { const g = function () { return "Accueil"; }; g.portulan = true; proto.getDisplayText = g; }
      vue.leaf?.updateHeader?.();
      vue.titleEl?.setText?.("Accueil");   // titre de l'en-tête de la vue (view-header-title)
    } catch (e) { /* titre d'Obsidian */ }
    const raccourcis = await lireRaccourcis();
    hote.querySelectorAll(":scope > .portulan-passerelle").forEach(x => x.remove());
    hote.addClass("portulan-passerelle-hote");
    const p = hote.createDiv({ cls: "portulan-passerelle" });
    p.addEventListener("contextmenu", e => menuContextuel(e));   // menus contextuels (2026-12-07, lot avC91)
    const logo = p.createDiv({ cls: "portulan-passerelle-logo" });
    for (const [theme, chemin] of LOGOS_PASSERELLE) {
      const f = trouver(chemin);
      if (f instanceof OBS.TFile) logo.createEl("img", { cls: "portulan-logo-" + theme, attr: { src: app.vault.getResourcePath(f), alt: "Portulan" } });
    }
    const omni = !!app.commands?.commands?.["omnisearch:show-modal"], cmd = omni ? "omnisearch:show-modal" : "switcher:open";
    const rech = p.createEl("button", { cls: "portulan-passerelle-recherche" });
    OBS.setIcon(rech.createSpan({ cls: "portulan-passerelle-loupe" }), IC.chercher);
    rech.createSpan({ cls: "portulan-passerelle-indice", text: omni ? "Rechercher" : "Aller au fichier" });
    const touche = toucheDe(raccourcis, cmd) || (omni ? "" : formatTouche({ modifiers: ["Mod"], key: "O" }));   // ⌘ O : raccourci par défaut d'Obsidian
    if (touche) rech.createEl("kbd", { text: touche });
    rech.onclick = () => {
      if (omni) window.__portulanOmniCible = { r: rech.getBoundingClientRect(), t: Date.now() };   // fenêtre posée sur le champ
      app.commands.executeCommandById(cmd);
    };
    // Boutons Journal, Projet(s) et Explorer retirés (2026-12-02) : le ruban et le menu Créer y mènent déjà.
    const dossierJournal = nfc(texte(app.internalPlugins?.getPluginById?.("daily-notes")?.instance?.options?.folder));
    const recents = (app.workspace.getLastOpenFiles?.() || []).map(c => trouver(c))
      .filter(f => f instanceof OBS.TFile && !nfc(f.path).startsWith(nfc(DOSSIER_PORTULAN + "/Machines/"))
        && texte(app.metadataCache.getFileCache(f)?.frontmatter?.type) !== TYPE_FICHE).slice(0, 5);   // fiches de suivi exclues
    if (!recents.length) return;
    p.createDiv({ cls: "portulan-passerelle-titre", text: "Récents" });
    const liste = p.createDiv({ cls: "portulan-passerelle-liste" });
    for (const f of recents) {
      let type = texte(app.metadataCache.getFileCache(f)?.frontmatter?.type).toLowerCase();
      if (!type && dossierJournal && nfc(f.path).startsWith(dossierJournal + "/")) type = "journal";
      const el = liste.createDiv({ cls: "portulan-passerelle-element" });
      OBS.setIcon(el.createSpan({ cls: "portulan-passerelle-icone" }), nfc(f.path) === nfc(CHEMIN_ACCUEIL) ? IC.lisezMoi
        : ICONES_RECENTS[type] || (f.extension === "base" ? IC.tableau : IC.page));
      el.createSpan({ cls: "portulan-passerelle-nom", text: f.basename });
      el.createSpan({ cls: "portulan-passerelle-meta", text: [type ? majuscule(type) : "", dateRecente(f.stat.mtime)].filter(Boolean).join(" · ") });
      // Passerelle épinglée (celle du démarrage) : la note s'ouvre dans un nouvel onglet, la Passerelle reste.
      el.onclick = () => revelerSiOuvert(f) || (vue.leaf && !vue.leaf.getViewState?.()?.pinned ? vue.leaf.openFile(f) : ouvrirDansNouvelOnglet(f));
      el.__portulanMenu = () => menuNote(f);   // clic droit (2026-12-07) : le menu de la note, comme dans le Journal
    }
  };
  const passerelles = (forcer = false) => app.workspace.iterateAllLeaves(l => {
    if (l.view?.getViewType?.() !== "empty") return;
    if (!forcer && l.view.contentEl?.querySelector?.(":scope > .portulan-passerelle")) return;
    remplirPasserelle(l.view).catch(e => console.error("Portulan, passerelle", e));
  });
  MODULE.registerEvent(app.workspace.on("layout-change", () => passerelles()));
  // Omnisearch (2026-12-01) : sa fenêtre (omnisearch-modal, lue dans Omnisearch 1.32.0 : omnisearch-input-container >
  // omnisearch-input-field > prompt-input) s'ouvre comme la recherche de GitHub : le champ de la Passerelle semble se
  // déployer. La fenêtre se pose sur ce champ (son champ à la même place, même largeur) et les résultats se déroulent
  // dessous. Sans Passerelle visible (raccourci ailleurs), elle est centrée en haut (github-primer.css). Dans le champ :
  // la loupe à gauche, un X gris à droite qui efface le texte (2026-12-05), ou ferme la fenêtre si le champ est vide. La fenêtre est ajoutée au corps de la page; un
  // observateur des enfants directs du corps la repère.
  // Cible : { r, petit, large }. petit : champ de 28 px (barre latérale); large : largeur des résultats, plus grande
  // que celle du champ (2026-12-02).
  const champPasserelle = () => {
    const c = window.__portulanOmniCible;
    window.__portulanOmniCible = null;
    if (c && Date.now() - c.t < 2000) return c;
    const el = app.workspace.getMostRecentLeaf?.()?.view?.contentEl?.querySelector?.(".portulan-passerelle-recherche");
    const r = el?.getBoundingClientRect?.();
    return r && r.width ? { r } : null;
  };
  const amenagerOmni = fen => {
    const champ = fen.querySelector(".prompt-input");
    if (!champ) return false;
    champ.setAttribute("placeholder", "Rechercher");
    const boite = champ.closest(".omnisearch-input-field") || champ.parentElement;
    if (boite && !boite.querySelector(":scope > .portulan-omni-loupe")) {
      boite.addClass("portulan-omni-champ");
      OBS.setIcon(boite.createSpan({ cls: "portulan-omni-loupe" }), IC.chercher);
      const x = boite.createSpan({ cls: "portulan-menu-fermer portulan-omni-fermer", attr: { "aria-label": "Effacer" } });
      OBS.setIcon(x, IC.fermer);
      x.addEventListener("mousedown", e => e.preventDefault());   // le champ garde le curseur
      x.addEventListener("click", e => {
        e.preventDefault(); e.stopPropagation();
        if (champ.value) { champ.value = ""; champ.dispatchEvent(new Event("input", { bubbles: true })); champ.focus(); return; }
        const fond = fen.closest(".modal-container")?.querySelector(".modal-bg");
        if (fond) fond.click(); else champ.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true }));
      });
    }
    // Passer d'un champ de recherche à l'autre en un clic (2026-12-02) : la fenêtre d'Omnisearch couvre la page d'un fond
    // transparent; un clic sur ce fond la fermait seulement, et il fallait recliquer. Un clic sur le fond, au-dessus du
    // champ de la Passerelle ou de celui de la barre latérale, ferme la fenêtre et ouvre la recherche à ce champ.
    const conteneur = fen.closest(".modal-container");
    if (conteneur && !conteneur.__portulanPassage) {
      conteneur.__portulanPassage = true;
      conteneur.addEventListener("mousedown", e => {
        if (fen.contains(e.target)) return;
        const dessous = conteneur.ownerDocument.elementsFromPoint(e.clientX, e.clientY).find(el => !conteneur.contains(el));
        const autre = dessous?.closest?.(".portulan-passerelle-recherche, .portulan-explorateur-recherche");
        if (!autre) return;
        e.preventDefault(); e.stopPropagation();
        const fond = conteneur.querySelector(".modal-bg");
        if (fond) fond.click(); else champ.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true }));
        setTimeout(() => autre.click(), 60);
      }, true);
    }
    const cible = champPasserelle();
    if (cible) {
      const r = cible.r;
      fen.addClass("portulan-omni-ancre");
      if (cible.petit) fen.addClass("portulan-omni-petit");
      const f = fen.getBoundingClientRect(), i = champ.getBoundingClientRect();
      const dx = i.left - f.left, dy = i.top - f.top;
      // Résultats plus larges que le champ (barre latérale, 2026-12-02) : la fenêtre garde la largeur du champ, et le
      // menu des résultats prend la largeur demandée, sans dépasser l'écran (variable --portulan-omni-large,
      // github-primer.css). Essai du 2026-12-02 : élargir la fenêtre élargissait aussi le champ.
      if (cible.large) fen.style.setProperty("--portulan-omni-large", Math.max(r.width, Math.min(cible.large, (fen.ownerDocument.defaultView || window).innerWidth - r.left - 16)) + "px");
      Object.assign(fen.style, { left: (r.left - dx) + "px", top: (r.top - dy) + "px", width: (r.width + 2 * dx) + "px" });
      // Correction mesurée (2026-12-01) : le champ d'Omnisearch couvre exactement celui de la Passerelle, au pixel près.
      for (let n = 0; n < 2; n++) {
        const c = champ.getBoundingClientRect();
        if (Math.abs(c.width - r.width) < 0.5 && Math.abs(c.left - r.left) < 0.5 && Math.abs(c.top - r.top) < 0.5) break;
        fen.style.width = (parseFloat(fen.style.width) + r.width - c.width) + "px";
        fen.style.left = (parseFloat(fen.style.left) + r.left - c.left) + "px";
        fen.style.top = (parseFloat(fen.style.top) + r.top - c.top) + "px";
      }
    }
    return true;
  };
  // Champ de recherche de la barre latérale (2026-12-02, choix B) : en haut de l'explorateur de fichiers, au-dessus des
  // dossiers, avec l'apparence du champ de la Passerelle, en 28 px. Un clic ouvre Omnisearch : son champ se pose sur
  // celui-ci et les résultats se déroulent dessous, plus larges que la barre (560 px au plus). Remis à chaque
  // changement de disposition (l'explorateur peut être fermé puis rouvert). Sans Omnisearch, aucun champ.
  // Page ouverte en haut (2026-12-03) : la page Journal ou Idées s'ouvrait à la position de défilement gardée par Obsidian,
  // souvent en bas. Ouverture en mode lecture, défilement à 0, puis de nouveau une fois le bloc dessiné.
  const ouvrirEnHaut = async f => {
    const l = app.workspace.getLeaf(false);
    await l.openFile(f, { state: { mode: "preview" }, eState: { scroll: 0 } });
    const haut = () => { try { l.view?.previewMode?.applyScroll?.(0); l.view?.setEphemeralState?.({ scroll: 0 }); } catch (e) { /* vue d'un autre type */ } };
    haut(); setTimeout(haut, 80); setTimeout(haut, 400);
  };
  // Icône de la note du jour, dans l'explorateur : le calendrier (calendar d'Octicons, 2026-12-08; calendar-check et
  // calendar-plus d'Iconoir avant); le libellé dit si la note du jour existe. Chemin du
  // jour : réglages du module Note quotidienne (dossier et format), comme journalDuJour.
  const majNoteDuJour = () => {
    let existe = false;
    try {
      const o = app.internalPlugins?.getPluginById?.("daily-notes")?.instance?.options || {};
      existe = trouver(OBS.normalizePath((o.folder ? o.folder + "/" : "") + window.moment().format(o.format || "YYYY-MM-DD") + ".md")) instanceof OBS.TFile;
    } catch (e) { /* module absent */ }
    for (const b of partout(".portulan-explorateur-jour")) {
      if (b.dataset.existe === String(existe)) continue;
      b.dataset.existe = String(existe);
      b.empty(); OBS.setIcon(b, existe ? IC.noteJour : IC.noteJourCreer);
      b.setAttribute("aria-label", existe ? "Note du jour" : "Créer la note du jour");
    }
  };
  for (const ev of ["create", "delete", "rename"]) MODULE.registerEvent(app.vault.on(ev, () => setTimeout(majNoteDuJour, 50)));
  MODULE.registerInterval?.(window.setInterval(majNoteDuJour, 60000));
  // Tout réduire (2026-12-06) : le bouton d'Obsidian passe au bout de la rangée du champ Rechercher, au lieu de rester seul,
  // centré, dans la rangée d'icônes de l'explorateur (masquée quand il n'y est plus, github-primer.css). C'est le bouton
  // d'Obsidian lui-même, déplacé : il garde son action et passe de Tout réduire à Tout développer.
  const placerReduire = c => {
    const boite = c?.querySelector(".portulan-explorateur-boite");
    const r = c?.querySelector(".nav-buttons-container .nav-action-button:has(svg.lucide-chevrons-down-up, svg.lucide-chevrons-up-down)");
    if (!boite || !r) return;
    r.addClass("portulan-explorateur-journal");
    boite.appendChild(r);
  };
  const champsExplorateur = () => {
    if (!app.commands?.commands?.["omnisearch:show-modal"]) return;
    for (const l of app.workspace.getLeavesOfType("file-explorer")) {
      const c = l.view?.containerEl, dossiers = c?.querySelector(".nav-files-container");
      if (!dossiers?.parentElement) continue;
      if (c.querySelector(".portulan-explorateur-boite")) { placerReduire(c); continue; }
      const boite = document.createElement("div");
      boite.className = "portulan-explorateur-boite";
      dossiers.parentElement.insertBefore(boite, dossiers);
      const b = boite.createEl("button", { cls: "portulan-explorateur-recherche", attr: { "aria-label": "Rechercher" } });
      OBS.setIcon(b.createSpan({ cls: "portulan-passerelle-loupe" }), IC.chercher);
      b.createSpan({ cls: "portulan-passerelle-indice", text: "Rechercher" });
      b.onclick = () => {
        window.__portulanOmniCible = { r: b.getBoundingClientRect(), t: Date.now(), petit: true, large: 560 };
        app.commands.executeCommandById("omnisearch:show-modal");
      };
      // Journal (2026-12-03) : l'icône du parchemin (log d'Octicons depuis le 2026-12-08; un livre avant), à droite du champ,
      // remplace celle du ruban. Elle ouvre la page Journal;
      // sans cette page (configuration minimale), pas d'icône.
      // Note du jour (2026-12-03), à gauche de Journal : la commande d'Obsidian (daily-notes) l'ouvre ou la crée. Icône
      // calendar; libellé « Créer la note du jour » tant qu'elle n'existe pas (mise à jour par majNoteDuJour).
      if (app.commands?.commands?.["daily-notes"]) {
        const nj = boite.createEl("button", { cls: "portulan-explorateur-journal portulan-explorateur-jour clickable-icon", attr: { type: "button" } });
        nj.onclick = () => app.commands.executeCommandById("daily-notes");
        majNoteDuJour();
      }
      const cheminJournal = DOSSIER_PORTULAN + "/Tableaux/Journal.md";
      if (trouver(cheminJournal) instanceof OBS.TFile) {
        const j = boite.createEl("button", { cls: "portulan-explorateur-journal clickable-icon", attr: { "aria-label": "Journal", type: "button" } });
        OBS.setIcon(j, IC.jour);
        j.onclick = () => { const f = trouver(cheminJournal); if (f instanceof OBS.TFile) ouvrirEnHaut(f); else avis("page Journal introuvable.", 6000); };
      }
      placerReduire(c);
    }
  };
  // Numéros des dossiers masqués (2026-12-05) : « 1. Projets » s'affiche « projets » dans l'explorateur et dans le chemin
  // de l'en-tête; l'ordre reste celui des noms réels. Le nom sans numéro va dans data-portulan-nom, que le style affiche à
  // la place du texte (github-primer.css), à la taille du texte (--portulan-taille). Le texte d'Obsidian ne change pas : un
  // renommage montre et garde le nom entier.
  const RE_NUMERO = /^\d+\.\s+(.+)$/;
  const nomSansNumero = el => {
    const m = (el.textContent || "").match(RE_NUMERO);
    if (m) {
      if (el.dataset.portulanNom === undefined) el.style.setProperty("--portulan-taille", styleDe(el).fontSize);
      if (el.dataset.portulanNom !== m[1]) el.dataset.portulanNom = m[1];
    } else if (el.dataset.portulanNom !== undefined) delete el.dataset.portulanNom;
  };
  const numerosMasques = () => partout(".nav-folder-title-content, .view-header-breadcrumb").forEach(nomSansNumero);
  let numerosPrevus = false;
  window.__portulanNumeros?.disconnect?.();
  const numerosObs = window.__portulanNumeros = new MutationObserver(() => {
    if (numerosPrevus) return;
    numerosPrevus = true;
    requestAnimationFrame(() => { numerosPrevus = false; numerosMasques(); });
  });
  // Chaque page (surChaquePage) : l'espace de travail de la page principale, le corps d'une fenêtre séparée.
  app.workspace.onLayoutReady(() => surChaquePage("numeros", page => {
    numerosObs.observe(page === document ? app.workspace.containerEl : page.body, { childList: true, subtree: true, characterData: true });
    numerosMasques();
  }));
  MODULE.register?.(() => numerosObs.disconnect());
  app.workspace.onLayoutReady(champsExplorateur);
  MODULE.registerEvent(app.workspace.on("layout-change", champsExplorateur));
  MODULE.register?.(() => partout(".portulan-explorateur-boite").forEach(x => {
    // Tout réduire retourne dans la rangée d'icônes d'Obsidian avant que la rangée de Portulan soit retirée.
    const r = x.querySelector(".nav-action-button"), nav = x.closest(".workspace-leaf-content")?.querySelector(".nav-buttons-container");
    if (r && nav) { r.removeClass("portulan-explorateur-journal"); nav.appendChild(r); }
    x.remove();
  }));
  // Dossiers verrouillés (2026-12-06, choix A et B) : les dossiers de la structure, dont Portulan dépend, ne se déplacent
  // pas par erreur. A : dans l'explorateur, leur glisser-déposer est annulé (événement dragstart; norme HTML : l'opération
  // n'a alors pas lieu). B : un dossier déplacé ou renommé quand même (clic droit « Déplacer le dossier vers… », autre
  // appareil, iPad) est remis à sa place, avec un avis (événement rename d'Obsidian). Les notes, et les sous-dossiers créés
  // par l'utilisateur, restent libres. Le dossier des pièces jointes est lu dans les réglages d'Obsidian.
  const DOSSIERS_VERROUILLES = ["0. Journal", "1. Projets", "2. Dossiers", "3. Ressources", "3. Ressources/Idées", "4. Archives", "5. Contacts",
    "5. Contacts/Personnes", "5. Contacts/Organisations", DOSSIER_A_CLASSER, "Pièces jointes", DOSSIER_PORTULAN, DOSSIER_DEPOT,
    DOSSIER_PORTULAN + "/Machines", DOSSIER_PORTULAN + "/Modèles", DOSSIER_PORTULAN + "/Tableaux", "Système"].map(nfc);
  const dossierVerrouille = chemin => {
    const p = nfc(chemin || ""), pj = nfc(texte(app.vault.getConfig?.("attachmentFolderPath")));
    return !!p && (DOSSIERS_VERROUILLES.includes(p) || (!!pj && !pj.startsWith(".") && pj !== "/" && pj === p));
  };
  document.removeEventListener("dragstart", window.__portulanVerrouDossiers, true);
  window.__portulanVerrouDossiers = e => {
    const t = estElement(e.target) ? e.target.closest(".nav-folder-title[data-path]") : null;
    if (!t || !dossierVerrouille(t.getAttribute("data-path"))) return;
    e.preventDefault(); e.stopPropagation();
  };
  surChaquePage("verrou-dossiers", page => ecouterPage(page, ["dragstart"], window.__portulanVerrouDossiers));
  // « À classer » en tête de l'explorateur (2026-12-08) : Obsidian dessine l'explorateur en liste virtuelle (lu dans
  // app.js 1.15.1) : il place chaque élément d'après les hauteurs de ceux qui le précèdent dans son ordre, retire de la page
  // ceux qui sont hors de la zone visible, et mesure un élément jusqu'au suivant. L'ordre CSS (order, 2026-12-03) déplaçait
  // le dossier à l'écran seulement : des notes disparaissaient, avec un vide à leur place. Le dossier passe maintenant en
  // tête dans l'ordre même d'Obsidian : getSortedFolderItems de la vue de l'explorateur (méthode interne, lue dans
  // 1.15.1), enveloppée pour la racine du coffre, puis requestSort. Si elle change, le dossier reste à sa place
  // alphabétique, à la fin.
  const aClasserEnTete = () => {
    for (const l of app.workspace.getLeavesOfType("file-explorer")) {
      const v = l.view, trier = v?.getSortedFolderItems;
      if (typeof trier !== "function" || trier.portulan) continue;
      const g = function (dossier, ...a) {
        const r = trier.call(this, dossier, ...a);
        try {
          if (!dossier?.isRoot?.() || !Array.isArray(r)) return r;
          const k = r.findIndex(x => nfc(x?.file?.path || "") === nfc(DOSSIER_A_CLASSER));
          if (k > 0) r.unshift(r.splice(k, 1)[0]);
        } catch (e) { /* ordre d'Obsidian gardé */ }
        return r;
      };
      g.portulan = true;
      v.getSortedFolderItems = g;
      MODULE.register?.(() => { if (v.getSortedFolderItems === g) { delete v.getSortedFolderItems; v.requestSort?.(); } });
      v.requestSort?.();
    }
  };
  app.workspace.onLayoutReady(aClasserEnTete);
  MODULE.registerEvent(app.workspace.on("layout-change", aClasserEnTete));
  const dossiersARemettre = new Set();
  MODULE.registerEvent(app.vault.on("rename", (f, ancien) => {
    if (!(f instanceof OBS.TFolder) || !dossierVerrouille(ancien) || nfc(f.path) === nfc(ancien)) return;
    // Déplacé avec son parent (le parent a changé de place) : seul le parent est remis, le sous-dossier le suit.
    const parentAncien = ancien.includes("/") ? ancien.slice(0, ancien.lastIndexOf("/")) : "";
    if (parentAncien && !app.vault.getAbstractFileByPath(parentAncien)) return;
    const cle = nfc(ancien);
    if (dossiersARemettre.has(cle)) return;
    dossiersARemettre.add(cle);
    setTimeout(async () => {
      try {
        if (app.vault.getAbstractFileByPath(ancien)) { avis("Le dossier « " + ancien + " » est verrouillé, mais un autre dossier porte déjà ce nom : rien n'a été remis.", 0); return; }
        await app.fileManager.renameFile(f, ancien);
        avis("Le dossier « " + ancien + " » est verrouillé : il est remis à sa place.", 8000);
      } catch (e) {
        console.error("Portulan, dossier verrouillé", e);
        avis("Le dossier « " + ancien + " » n'a pas pu être remis à sa place.", 0);
      } finally { dossiersARemettre.delete(cle); }
    }, 0);
  }));
  window.__portulanOmni?.disconnect?.();
  const omniObs = window.__portulanOmni = new MutationObserver(ms => {
    for (const m of ms) for (const n of m.addedNodes) {
      if (!n?.classList?.contains?.("modal-container")) continue;
      let essais = 0;
      const essayer = () => {
        const fen = n.querySelector(".omnisearch-modal");
        if (fen && amenagerOmni(fen)) return;
        if (++essais < 10) setTimeout(essayer, 20);
      };
      essayer();
    }
  });
  surChaquePage("omnisearch", page => { if (page.body) omniObs.observe(page.body, { childList: true }); });   // fenêtres séparées comprises
  MODULE.register?.(() => omniObs.disconnect());
  // Recherche d'Obsidian retirée (2026-12-01) : Omnisearch la remplace (⇧ ⌘ O et ⇧ ⌘ F). Le module de base « Recherche »
  // (global-search) est désactivé dans core-plugins.json; ses onglets restés dans la disposition sont fermés.
  app.workspace.onLayoutReady(() => {
    try {
      if (app.internalPlugins?.getPluginById?.("global-search")?.enabled === false && app.commands?.commands?.["omnisearch:show-modal"])
        app.workspace.getLeavesOfType("search").forEach(l => l.detach());
    } catch (e) { /* disposition inchangée */ }
  });
  MODULE.registerEvent(app.workspace.on("active-leaf-change", l => {   // notes récentes à jour à chaque retour sur la page
    if (l?.view?.getViewType?.() === "empty") remplirPasserelle(l.view).catch(e => console.error("Portulan, passerelle", e));
  }));
  app.workspace.onLayoutReady(() => passerelles(true));
  // Bouton + des onglets (2026-12-01) : crée une note rapide dans « À classer » (le modèle du dossier s'applique) et
  // l'ouvre dans un nouvel onglet. ⌘ T ouvre toujours un onglet vide, la Passerelle. Sans ce dossier, le + garde son
  // rôle d'Obsidian. Le clic est intercepté avant Obsidian : écouteur du document en phase de capture, sur le bouton
  // workspace-tab-header-new-tab (lu dans Obsidian 1.15.1). Infobulle : « Nouvelle note à classer ».
  const noteRapide = async () => {
    const d = trouver(DOSSIER_A_CLASSER);
    if (!(d instanceof OBS.TFolder)) return;
    const f = await app.fileManager.createNewMarkdownFile(d, "Sans titre");
    await ouvrirDansNouvelOnglet(f);
  };
  surChaquePage("nouvel-onglet", page => ecouterPage(page, ["click"], evt => {   // fenêtres séparées comprises
    if (!evt.target?.closest?.(".workspace-tab-header-new-tab") || !(trouver(DOSSIER_A_CLASSER) instanceof OBS.TFolder)) return;
    evt.preventDefault(); evt.stopImmediatePropagation();
    noteRapide().catch(e => console.error("Portulan, note rapide", e));
  }));
  const infobullesPlus = () => {
    if (trouver(DOSSIER_A_CLASSER) instanceof OBS.TFolder)
      partout(".workspace-tab-header-new-tab").forEach(b => b.setAttribute("aria-label", "Nouvelle note à classer"));
  };
  MODULE.registerEvent(app.workspace.on("layout-change", infobullesPlus));
  app.workspace.onLayoutReady(infobullesPlus);
  // Passerelle au démarrage (2026-12-01) : un onglet Passerelle est ouvert et affiché à chaque lancement, sans épingle
  // (une Passerelle épinglée par une version d'essai est désépinglée). S'il en existe déjà un
  // (disposition restaurée), il est seulement ramené devant. L'icône du ruban et ⌥ ⌘ 0 (commande « Passerelle »,
  // hotkeys.json) y ramènent aussi.
  // Note du jour : réglages du module Note quotidienne (dossier et format).
  const journalDuJour = () => {
    try {
      const o = app.internalPlugins?.getPluginById?.("daily-notes")?.instance?.options || {};
      const f = trouver(OBS.normalizePath((o.folder ? o.folder + "/" : "") + window.moment().format(o.format || "YYYY-MM-DD") + ".md"));
      return f instanceof OBS.TFile ? f : null;
    } catch (e) { return null; }
  };
  const allerPasserelle = () => {
    try {
      const vides = [];
      app.workspace.iterateRootLeaves(l => { if (l.view?.getViewType?.() === "empty") vides.push(l); });
      vides.forEach(x => { if (x.getViewState?.()?.pinned) x.setPinned?.(false); });
      const l = vides[0] || nouvelOnglet();
      app.workspace.setActiveLeaf(l, { focus: true });
      if (l.view?.getViewType?.() === "empty") remplirPasserelle(l.view).catch(e => console.error("Portulan, passerelle", e));
    } catch (e) { console.error("Portulan, passerelle", e); }
  };
  S.allerPasserelle = allerPasserelle;
  // Une note n'est ouverte qu'une fois (2026-12-01) : quelle que soit la façon de l'ouvrir (explorateur, lien, « Ouvrir
  // dans un nouvel onglet », recherche, Passerelle, raccourci), si la note est déjà ouverte dans un onglet de la zone
  // principale, cet onglet revient devant; un onglet vide créé pour l'ouvrir est refermé (sauf la Passerelle épinglée).
  // Exception : les options choisies dans un menu, « Ouvrir dans un nouvel onglet », « Ouvrir vers la droite »,
  // « Ouvrir dans une nouvelle fenêtre » (clic droit sur une note ou un lien) ouvrent la note une deuxième fois, comme
  // dans Obsidian. Le clic sur l'une d'elles est repéré avant Obsidian (écouteur du document, phase de capture) et
  // laisse passer l'ouverture qui suit (S.ouvertureChoisie, 1,5 s).
  // Pas au lancement : la disposition restaurée reste telle quelle (S.unSeulOnglet, actif 1,5 s après l'ouverture).
  // Passe par openFile de WorkspaceLeaf (API d'Obsidian), remplacé; un module qui l'appelle autrement n'est pas touché.
  {
    const proto = OBS.WorkspaceLeaf?.prototype, ouvrir = proto?.openFile;
    if (typeof ouvrir === "function" && !ouvrir.portulan) {
      const g = async function (f, etat, ...a) {
        try {
          if (S.unSeulOnglet && f?.path && this.getRoot?.() === app.workspace.rootSplit && Date.now() - (S.ouvertureChoisie || 0) > 1500) {
            let deja = null;
            app.workspace.iterateRootLeaves(l => { if (!deja && l !== this && l.view?.file && nfc(l.view.file.path) === nfc(f.path)) deja = l; });
            if (deja) {
              if (this.view?.getViewType?.() === "empty" && !this.getViewState?.()?.pinned) this.detach();
              app.workspace.setActiveLeaf(deja, { focus: true });
              if (etat?.eState) deja.setEphemeralState?.(etat.eState);   // lien vers un titre ou une ligne
              return;
            }
          }
        } catch (e) { /* ouverture d'Obsidian */ }
        return ouvrir.call(this, f, etat, ...a);
      };
      g.portulan = true;
      proto.openFile = g;
      MODULE.register?.(() => { if (proto.openFile === g) proto.openFile = ouvrir; });
    }
    app.workspace.onLayoutReady(() => setTimeout(() => { S.unSeulOnglet = true; }, 1500));
    const OPTIONS_OUVERTURE = new Set(["Ouvrir dans un nouvel onglet", "Ouvrir vers la droite", "Ouvrir dans une nouvelle fenêtre",
      "Open in new tab", "Open to the right", "Open in new window"]);
    surChaquePage("ouverture", page => ecouterPage(page, ["click"], evt => {   // menus des fenêtres séparées compris
      const item = evt.target?.closest?.(".menu-item");
      const t = item?.querySelector?.(".menu-item-title")?.textContent;
      if (t && OPTIONS_OUVERTURE.has(nfc(t).trim())) S.ouvertureChoisie = Date.now();
    }));
  }
  // Au démarrage (2026-12-01) : la Passerelle passe devant la note du jour. Si la case journal_quotidien_au_demarrage
  // n'est pas décochée, le modèle « Démarrage — replier les sections » ouvre le journal; la Passerelle attend qu'il soit
  // ouvert (3 s au plus), puis s'ouvre dans un onglet à côté, devant lui.
  app.workspace.onLayoutReady(() => setTimeout(async () => {
    try {
      const reg = trouver(CHEMIN_REGLAGES);
      const avecJournal = app.internalPlugins?.getPluginById?.("daily-notes")?.enabled
        && (reg ? app.metadataCache.getFileCache(reg)?.frontmatter?.journal_quotidien_au_demarrage !== false : true);
      for (let n = 0; avecJournal && n < 30; n++) {
        const f = journalDuJour();
        let ouvert = false;
        if (f) app.workspace.iterateRootLeaves(l => { if (l.view?.file && nfc(l.view.file.path) === nfc(f.path)) ouvert = true; });
        if (ouvert) break;
        await new Promise(r => setTimeout(r, 100));
      }
    } catch (e) { /* Passerelle sans attente */ }
    allerPasserelle();
  }, 300));
  // Nom « Accueil » depuis le 2026-12-02 (« Passerelle » avant); l'identifiant reste, pour garder le raccourci ⌥ ⌘ 0.
  MODULE.addCommand({ id: "portulan-passerelle", name: "Accueil", icon: IC.accueil, callback: allerPasserelle });
  // Icône Journal du ruban (2026-12-02) : un calendrier, sous Explorer (placerRuban). Elle remplace celle de la Passerelle
  // (le gouvernail, 2026-12-01), qui reste au démarrage, dans un nouvel onglet et par ⌥ ⌘ 0. Elle ouvre la page
  // Journal, par laquelle on navigue dans les notes du journal.
  // Icône Journal du ruban retirée le 2026-12-03 : elle est maintenant à droite du champ « Rechercher » de l'explorateur
  // (champsExplorateur). La variable reste pour l'ordre du ruban (placerRuban).
  const iconePasserelle = null;
  // Note du jour sans doublon (2026-12-01) : si la note du jour est déjà ouverte, la commande d'Obsidian
  // (daily-notes : bouton Journal, menu Créer, ⌥ ⌘ 1) ramène son onglet devant au lieu d'en ouvrir un autre. Chemin du
  // jour : réglages du module Note quotidienne (dossier et format). Commande absente ou changée : rien ne change.
  {
    const cmd = app.commands?.commands?.["daily-notes"];
    const noteDuJour = journalDuJour;
    for (const cle of ["callback", "checkCallback"]) {
      const cb = cmd?.[cle];
      if (typeof cb !== "function" || cb.portulan) continue;
      const g = cle === "callback"
        ? function (...a) { const f = noteDuJour(); if (f && revelerSiOuvert(f)) return; return cb.apply(this, a); }
        : function (verif, ...a) { if (verif) return cb.call(this, verif, ...a); const f = noteDuJour(); if (f && revelerSiOuvert(f)) return true; return cb.call(this, verif, ...a); };
      g.portulan = true;
      cmd[cle] = g;
      MODULE.register?.(() => { if (cmd[cle] === g) cmd[cle] = cb; });
    }
  }
  // Au survol, le pictogramme de Créer prend les couleurs du logo (2026-12-01) : classe lue par github-primer.css.
  iconeCreer?.classList?.add("portulan-ruban-creer");
  MODULE.addCommand({ id: "portulan-creer", name: "Créer une note Portulan", callback: async () => {
    const b = iconeCreer?.getBoundingClientRect?.();
    (await menuCreer()).showAtPosition(b && b.width ? { x: b.right + 4, y: b.top } : { x: Math.round(window.innerWidth / 2) - 110, y: Math.round(window.innerHeight / 4) });
  } });
  // Une commande par entrée du menu + (2026-11-21). L'entrée est cherchée dans groupesCreer au moment de l'appel : la
  // commande suit les mêmes conditions que le menu (modèle présent dans le coffre).
  for (const [id, nom] of [["portulan-rencontre", "Créer une rencontre"], ["portulan-evenement", "Créer un évènement"], ["portulan-projet", "Créer un projet"],
                           ["portulan-ressource", "Créer une ressource"], ["portulan-contact", "Créer une personne"], ["portulan-dossier", "Créer un dossier"],
                           ["portulan-organisation", "Créer une organisation"]])   // personne et organisation : 2026-12-01
    MODULE.addCommand({ id, name: nom, callback: () => {
      const x = groupesCreer().flat().flatMap(e => e.sous || [e]).find(e => e.commande === idCommande(id));   // sous-menu : 2026-12-01
      if (x) lancer(x.action);
      else if (["portulan-contact", "portulan-organisation"].includes(id) && !S.contactsActif()) avis("cocher d'abord Gestionnaire de contacts dans la note Réglages.", 8000);
      else avis("« " + nom + " » n'est pas offert dans ce coffre (modèle introuvable).", 8000);
    } });
  // Collection Zotero d'une note de projet existante (2026-11-26) : pour un projet créé sans la case « Zotero », ou
  // créé pendant que Zotero était fermé. Une collection du même nom est reprise, non créée en double.
  // Collection Zotero de la note de projet (2026-11-29) : fonction de la commande de la palette.
  S.collectionZoteroPour = async f => {
    if (!S.zoteroActif()) { avis("cocher d'abord zotero_actif dans la note Réglages.", 8000); return; }
    const lien = await S.creerCollectionZotero(f.basename);
    if (!lien) return;
    await app.fileManager.processFrontMatter(f, x => { x.zotero = lien; });
    avis("collection Zotero « " + f.basename + " » créée.", 8000);
  };
  MODULE.addCommand({ id: "portulan-zotero", name: "Créer la collection Zotero", callback: async () => {
    const f = app.workspace.getActiveFile(), fm = f ? app.metadataCache.getFileCache(f)?.frontmatter : null;
    if (!f || !fm || fm.type !== "projet") { avis("ouvrir d'abord une note de projet.", 8000); return; }
    await S.collectionZoteroPour(f);
  } });
  // Liens de Things vers Obsidian des projets existants (2026-12-08) : les projets Things créés avant la 2026.12.12 n'ont
  // pas le lien obsidian:// de leur note. Commande à lancer une fois (Mac, things_actif) : pour chaque note de projet de
  // « 1. Projets » (estProjetActif), le lien va à la fin des notes du projet Things du même nom (AppleScript, propriété
  // notes), sans remplacer leur contenu. Noms et liens passent en arguments de « on run argv » : aucun échappement. Un
  // projet dont les notes contiennent déjà le lien ne change pas. Une note sans projet Things est ignorée, comme un projet
  // Things terminé, hors de portée de « project "…" ». À la fin : le nombre de projets mis à jour et la liste des notes
  // sans projet Things (aussi dans la console).
  const SCRIPT_LIENS_THINGS = ["on run argv", "set sortie to {}", 'tell application "Things3"',
    "repeat with i from 1 to (count argv) by 2", "set nom to item i of argv", "set lien to item (i + 1) of argv",
    "if exists project nom then", "set n to notes of project nom", 'if n is missing value then set n to ""',
    "if n contains lien then", 'set end of sortie to "deja"', "else",
    'if n is "" then', "set notes of project nom to lien", "else", "set notes of project nom to n & linefeed & lien", "end if",
    'set end of sortie to "ajoute"', "end if", "else", 'set end of sortie to "absent"', "end if", "end repeat", "end tell",
    "set AppleScript's text item delimiters to linefeed", "return sortie as text", "end run"];
  S.liensThings = async () => {
    const notes = app.vault.getMarkdownFiles().filter(estProjetActif).sort((a, b) => a.basename.localeCompare(b.basename, "fr"));
    if (!notes.length) return avis("aucune note de projet dans « " + DOSSIER_PROJETS + " ».", 6000);
    const r = await lancer1("osascript", [...SCRIPT_LIENS_THINGS.flatMap(x => ["-e", x]), ...notes.flatMap(f => [nfc(f.basename), lienObsidian(f.path)])], 120000);
    if (r.e) { console.error("Portulan, liens Things", r.e); throw new Error(r.e.killed ? "Things n'a pas répondu à temps." : "AppleScript n'a pas pu lire Things."); }
    const etats = r.sortie.split(/\r?\n/);
    if (etats.length !== notes.length) throw new Error("réponse inattendue de Things");
    const ajoutes = notes.filter((x, i) => etats[i] === "ajoute"), sans = notes.filter((x, i) => etats[i] === "absent");
    const deja = notes.length - ajoutes.length - sans.length, pl = n => n > 1 ? "s" : "";
    console.log("Portulan, liens Things", { ajoutes: ajoutes.map(x => x.basename), deja, sans: sans.map(x => x.basename) });
    avis("liens vers les notes : " + ajoutes.length + " projet" + pl(ajoutes.length) + " Things mis à jour"
      + (deja ? ", " + deja + " déjà à jour" : "") + "."
      + (sans.length ? " Sans projet Things (" + sans.length + ") : " + sans.map(x => x.basename).join(", ") + "." : ""), 0);
  };
  MODULE.addCommand({ id: "portulan-things-liens", name: "Ajouter le lien vers la note aux projets Things", checkCallback: verif => {
    if (!S.thingsActif()) return false;
    if (!verif) S.liensThings().catch(e => avis("liens Things non ajoutés. " + (e?.message || e), 10000));
    return true;
  } });
  // Contact depuis la sélection (2026-11-27, module Contacts, étape 4) : clic droit « Créer un contact »
  // et commande « Créer un contact depuis la sélection » (⌥ ⌘ C), offerts si contacts_actif, pour une sélection d'une
  // ligne, hors du dossier Système. La sélection devient [[Nom]] (crochets d'un lien et caractères interdits retirés).
  // Sans note de ce nom, la fiche est créée en silence, comme depuis les fenêtres; un avis confirme ici l'action, que
  // l'on a demandée soi-même. Une note du même nom existe : seul le lien est fait.
  // Liste (2026-11-27, outil 1) : plusieurs lignes, un point-virgule, une adresse ou plusieurs liens → lirePersonnes et
  // fenêtre d'aperçu.
  const estListe = t => /[\n;@]/.test(t) || (t.match(/\[\[/g) || []).length > 1;
  const nomSelection = ed => {
    const t = ed.getSelection();
    if (!t) return "";
    if (estListe(t)) return lirePersonnes(t).length ? t : "";
    return nettoyer(t.trim().replace(/^\[\[|\]\]$/g, "").split("|")[0]);
  };
  const selectionPermise = (ed, vue) => S.contactsActif() && !!nomSelection(ed) && !(vue?.file && horsNotes(vue.file.path));
  const contactsDepuisListe = async (ed, t, de, a) => {
    const moi = nfc(texte(reglages()?.responsable || fmReglages().responsable)).trim();
    const personnes = lirePersonnes(t).filter(x => !pareilCasse(x.nom, moi));
    if (!personnes.length) return;
    const existe = x => app.metadataCache.getFirstLinkpathDest(x.nom, "");
    // Fiche existante : aucun courriel n'y est proposé, seul un vrai courriel peut s'y ajouter.
    const aide = x => [x.courriel || (existe(x) ? "" : "courriel proposé : " + courrielPropose(x.nom)), existe(x) ? "fiche existante" : "",
      x.origine === "adresse" ? "nom tiré de l'adresse" : ""].filter(Boolean).join(" · ");
    const v = await dialogue({ titre: "Créer des contacts", icone: IC.contact, bouton: "Créer",
      intro: (personnes.length > 1 ? personnes.length + " contacts ont été détectés." : "1 contact a été détecté.")
        + " Sélectionner pour importer. Une fiche existante ne reçoit que l'information manquante.",
      champs: [{ cle: "choix", type: "cases", libelle: "Personnes", colonne: true, valeur: personnes.map(x => x.nom),
        options: personnes.map(x => ({ valeur: x.nom, libelle: x.nom, aide: aide(x) })) }] });
    if (!v) return;
    const choisies = personnes.filter(x => (v.choix || []).includes(x.nom));
    let crees = 0, completees = 0;
    for (const x of choisies) {
      const f = existe(x);
      try {
        if (f) {
          if (x.courriel && app.metadataCache.getFileCache(f)?.frontmatter?.type === "contact") {
            let change = false;
            await app.fileManager.processFrontMatter(f, fm => {
              if (!fm.courriel) { fm.courriel = x.courriel; change = true; }
              if (!fm.teams) { fm.teams = "https://teams.microsoft.com/l/chat/0/0?users=" + x.courriel; change = true; }
            });
            if (change) completees++;
          }
          continue;
        }
        if (x.origine === "nom") await creerFicheContact(x.nom, { courriel: courrielPropose(x.nom), organisation: ORGANISATION_DEFAUT, bloc: BLOC_A_VERIFIER });
        else await creerFicheContact(x.nom, { courriel: x.courriel, organisation: organisationDe(x.courriel), bloc: x.origine === "adresse" ? BLOC_A_VERIFIER_NOM : "" });
        crees++;
      } catch (e) { console.warn("Portulan, contact « " + x.nom + " »", e); }
    }
    // La sélection devient la liste des liens, dans l'ordre; les personnes décochées gardent leur texte d'origine.
    if (choisies.length) ed.replaceRange(choisies.map(x => "[" + "[" + (existe(x)?.basename || x.nom) + "]" + "]").join(", "), de, a);
    const pl = (n, s1, p1) => n + " " + (n > 1 ? p1 : s1);
    avis("" + pl(crees, "contact ajouté", "contacts ajoutés") + (completees ? ", " + pl(completees, "fiche complétée", "fiches complétées") : "") + ".", 6000);
  };
  // Nom et position lus au moment du clic droit (2026-11-27) : le menu peut faire perdre la sélection à l'éditeur
  // avant le clic sur l'entrée (l'entrée ne faisait rien, le raccourci fonctionnait).
  const contactDepuisSelection = async (ed, lu = null) => {
    const nom = lu ? lu.nom : nomSelection(ed);
    if (!nom) return;
    const de = lu ? lu.de : ed.getCursor("from"), a = lu ? lu.a : ed.getCursor("to");
    if (estListe(nom)) return contactsDepuisListe(ed, nom, de, a);
    const existe = app.metadataCache.getFirstLinkpathDest(nom, "");
    ed.replaceRange("[" + "[" + (existe ? existe.basename : nom) + "]" + "]", de, a);
    if (existe) { avis("« " + existe.basename + " » existe déjà. Lien ajouté.", 5000); return; }
    const creees = await S.creerFichesContacts([nom]);
    if (creees.length) avis("contact ajouté : « " + nom + " ».", 0, nom);
  };
  MODULE.addCommand({ id: "portulan-contact-selection", name: "Créer un contact depuis la sélection",
    editorCheckCallback: (verif, ed, vue) => {
      if (!selectionPermise(ed, vue)) return false;
      if (!verif) contactDepuisSelection(ed).catch(e => console.error("Portulan, contact depuis la sélection", e));
      return true;
    } });
  // Ajouter un jalon (2026-11-27) : commande de la palette (⌥ ⌘ H) pour la note ouverte, hors du
  // dossier Système; depuis le 2026-11-29, seulement dans une note de projet, comme au clic droit. Une fenêtre demande le jalon et sa date (aujourd'hui par défaut); la rangée va dans le tableau
  // « Date | Jalon » de la section « Historique », créée au besoin, à sa place chronologique.
  const noteJalon = () => {
    const f = app.workspace.getActiveFile();
    return f instanceof OBS.TFile && f.extension === "md" && !horsNotes(f.path) && estNoteDeProjet(f) ? f : null;
  };
  // Import vCard (2026-11-27) : commande de la palette, si contacts_actif.
  MODULE.addCommand({ id: "portulan-import-vcard", name: "Importer des contacts (vCard)", checkCallback: verif => {
    if (!S.contactsActif()) return false;
    if (!verif) S.importerVCard().catch(e => { console.error("Portulan, import vCard", e); avis("import interrompu. " + e.message, 10000); });
    return true;
  } });
  S.ajouterJalon = async f => {
      const v = await dialogue({ titre: "Ajouter un jalon", icone: IC.jalon, bouton: "Ajouter",
        intro: "Le jalon atteint s'ajoute à l'avancement de « " + f.basename + " ».",
        champs: [{ cle: "jalon", type: "texte", multiligne: true, libelle: "Jalon", requis: true, indice: "Ex. Rencontre de lancement" },
                 { cle: "date", type: "date", libelle: "Date", requis: true, valeur: aujourdhui() }],
        verifier: x => !texte(x.jalon).trim() ? { cle: "jalon", message: "Inscrire le jalon." }
          : !window.moment(texte(x.date), "YYYY-MM-DD", true).isValid() ? { cle: "date", message: "Choisir une date." } : null });
      if (!v) return;
      await app.vault.process(f, t => jalonProjet(t, texte(v.jalon).trim().replace(/\s+/g, " "), texte(v.date), !notePartagee(f)));
      avis("jalon ajouté à l'avancement.", 4000);
  };
  MODULE.addCommand({ id: "portulan-jalon", name: "Ajouter un jalon", checkCallback: verif => {
    const f = noteJalon();
    if (!f) return false;
    if (!verif) S.ajouterJalon(f).catch(e => console.error("Portulan, ajouter un jalon", e));
    return true;
  } });
  // Avancement (2026-12-04, maquette B; « Mettre à jour l'état » jusqu'au 2026-12-04) : action du tableau de bord de la
  // note de projet (actionsDe), commande de la palette (⌥ ⌘ A) et clic sur une colonne du tableau de bord (champ). Une
  // seule fenêtre : État, Échéance et Priorité sur une ligne, puis l'encadré « Jalons » : le prochain jalon (premier sans ✓
  // du tableau Avancement), avec « Terminer » (« Jalon atteint » jusqu'au 2026-12-05) et ses attentes (cases; cochée = reçue, gardée barrée jusqu'au jalon
  // atteint); les jalons suivants; l'encadré du bas pour ajouter ou modifier un jalon (date obligatoire) ou une attente (2026-12-08). Mettre à jour écrit l'état,
  // l'échéance, la priorité, maj, attentes et attentes_recues, et ajoute les nouveaux jalons au tableau. Jalon atteint fait
  // de même, puis marque le prochain jalon ✓, avec ses attentes entre parenthèses, et vide les attentes. Un passage à
  // Terminé ou Annulé ouvre ensuite la fenêtre d'archivage, comme une modification des propriétés.
  // Things (things_actif, Mac) : une échéance changée devient la date limite du projet Things (AppleScript). Un jalon n'est
  // pas une tâche (2026-12-08) : plus de tâche « Jalon : … » créée (things:///add) ni marquée faite par Terminer; les jalons
  // restent dans la section Avancement de la note, et Things contient seulement des tâches.
  const dateAppleScript = d => ["set d to current date", "set day of d to 1", "set year of d to " + Number(d.slice(0, 4)),
    "set month of d to " + Number(d.slice(5, 7)), "set day of d to " + Number(d.slice(8, 10))];
  const thingsAvancement = (nom, ancienne, nouvelle) => {
    if (!S.thingsActif()) return;
    const cp = nodeRequire("child_process"), p = projetThings(nom);
    const as = (lignes, message) => cp.execFile("osascript", ["-e", 'tell application "Things3"', ...lignes.flatMap(x => ["-e", x]), "-e", "end tell"],
      e => { if (e) avis(message + " " + e.message, 10000); });
    if (ancienne !== nouvelle) as(["if exists " + p + " then", ...(nouvelle ? [...dateAppleScript(nouvelle), "set due date of " + p + " to d"] : ["set due date of " + p + " to missing value"]), "end if"],
      "échéance Things non mise à jour.");
  };
  S.avancement = async (f, champ = "", aModifier = "") => {
    const fm = app.metadataCache.getFileCache(f)?.frontmatter || {}, L = listesCommunes();
    const etats = (Array.isArray(L.etats) && L.etats.length ? L.etats : ["À commencer", "En cours", "En attente", "Terminé", "Annulé"])
      .map(x => nfc(texte(x))).filter(Boolean);
    const actuel = nfc(texte(fm.etat));
    if (actuel && !etats.includes(actuel)) etats.unshift(actuel);
    // Priorité en chiffre seul (2026-12-06), comme le tableau de bord; le libellé de l'équipe reste dans Créer un projet
    // et dans le menu de la propriété.
    const prio = texte(fm.priorite);
    const priorites = [1, 2, 3, 4, 5, 6].map(n => [String(n), String(n)]);
    const jalons0 = lireAvancement(await app.vault.cachedRead(f)) || [];
    const prochain = prochainJalon(jalons0), suivants = trierJalons(jalons0).filter(j => !j.fait && j !== prochain);
    const J = { atteint: false, nouveaux: [], modifs: new Map(), retraits: new Set(), edition: null, brouillon: null, lignes: [],
      attentes: [...liste(fm.attentes).map(texte).filter(Boolean).map(x => ({ texte: x, recue: false })),
                 ...liste(fm.attentes_recues).map(texte).filter(Boolean).map(x => ({ texte: x, recue: true }))] };
    const court = s => texte(s).replace(/\s+/g, " ").trim();
    // Modifier, rouvrir, retirer (2026-12-06) : chaque jalon a un menu « ··· » au bout de sa ligne (Primer, ActionList :
    // action en fin de ligne). Les jalons terminés sont sous « Complétés », repliés. Tout s'applique à Mettre à jour (ou
    // Terminer); Annuler n'écrit rien. Un jalon est reconnu par son état, sa date et son texte d'avant (cleJalon). Things
    // n'est pas mis à jour pour un jalon modifié ou retiré. Les liens [[…]] s'affichent sans crochets.
    // Formulaire de la fenêtre Documents (2026-12-08, lot avC107) : un seul formulaire, un seul enregistrement (Primer,
    // Saving : « start with an explicit saving pattern »). L'encadré du bas, titré « Ajouter », reçoit un jalon (date et
    // texte) et, s'il y a un jalon courant, une attente. Modifier (menu « ··· », ou clic droit dans la note : aModifier)
    // y charge le jalon ou l'attente, titré « Modifier « … » »; sa ligne porte l'étiquette « En modification » et les
    // menus des autres lignes attendent. « Annuler la modification » revient à Ajouter, avec ce qui y était inscrit. Avant :
    // la modification sur la ligne, gardée par ✓, et l'ajout par + sur une ligne de saisie.
    // Menus « ··· » (2026-12-08) : ceux du clic droit dans la note (menuJalon) : titre gris, pictogrammes, Retirer en
    // rouge, à la fin. Un jalon complété rouvert porte l'étiquette « Rouvert »; son menu offre alors Terminer.
    const cleJalon = j => (j.fait ? "1" : "0") + "|" + j.date + "|" + j.jalon;
    const affiche = t => texte(t).replace(/\[\[(?:[^\]|]*\/)?([^\]|#]*)(?:#[^\]|]*)?(?:\|([^\]]*))?\]\]/g, (m, a, b) => b || a)
      .replace(/\[([^\]]+)\]\([^)\s]+\)/g, "$1");
    const jalonDe = k => J.modifs.get(k) || jalons0.find(j => cleJalon(j) === k);
    let valider0 = () => {}, blocJalons = null;
    const terminer = () => { J.atteint = true; valider0(); };
    // Encadré du bas : celui des champs Date, Jalon et Attente, dessiné par dialogue après la liste des jalons.
    const formulaire = () => {
      const sec = blocJalons?.closest(".portulan-corps")?.querySelector(".portulan-section-encadree");
      if (!sec) return null;
      const [d, n, a] = sec.querySelectorAll(".portulan-saisie");
      let annuler = sec.querySelector(".portulan-documents-annuler");
      if (!annuler) {
        annuler = (sec.querySelector(".portulan-pile") || sec).createEl("button", { cls: "portulan-documents-annuler", text: "Annuler la modification", attr: { type: "button" } });
        annuler.addEventListener("click", () => passer(null));
      }
      return { titre: sec.querySelector(".portulan-section-titre"), d, n, a, ligne: d?.closest(".portulan-ligne"), blocA: a?.closest(".portulan-champ"), annuler };
    };
    const remplir = (F, valeurs) => [F.d, F.n, F.a].forEach((i, x) => { if (i) { i.value = valeurs[x]; i.dispatchEvent(new Event("input", { bubbles: true })); } });
    // sel : null (Ajouter), { jalon: sa clé } ou { attente: l'attente, dans J.attentes }.
    const passer = sel => {
      const F = formulaire();
      if (!F || !F.d || !F.n) return;
      if (sel && !J.edition) J.brouillon = [F.d.value, F.n.value, F.a?.value || ""];
      J.edition = sel;
      F.ligne?.toggle(!sel || !!sel.jalon);
      F.blocA?.toggle(!sel || !!sel.attente);
      if (sel?.jalon) {
        const m = jalonDe(sel.jalon);
        F.titre.setText("Modifier « " + affiche(m.jalon) + " »");
        remplir(F, [m.date || "", m.jalon, ""]);
      } else if (sel?.attente) {
        F.titre.setText("Modifier « " + sel.attente.texte + " »");
        remplir(F, ["", "", sel.attente.texte]);
      } else {
        F.titre.setText("Ajouter");
        remplir(F, J.brouillon || ["", "", ""]);
        J.brouillon = null;
      }
      F.annuler.toggle(!!sel);
      for (const x of J.lignes) x();
      if (sel) (sel.jalon ? F.n : F.a)?.focus();
    };
    const rangee = (parent, j, fort = false) => {
      const r = parent.createDiv({ cls: "portulan-jalons-rangee" }), k = cleJalon(j);
      const dessiner = () => {
        if (J.retraits.has(k)) return;
        r.empty();
        const m = jalonDe(k), enCours = J.edition?.jalon === k;
        r.toggleClass("portulan-documents-en-cours", enCours);
        r.createSpan({ cls: "portulan-jalons-date", text: m.date || "" });
        r.createSpan({ cls: "portulan-jalons-nom" + (fort ? " portulan-jalons-fort" : ""), text: affiche(m.jalon) });
        if (enCours) { r.createSpan({ cls: "portulan-etiquette", text: "En modification" }); return; }
        if (j.fait && !m.fait) r.createSpan({ cls: "portulan-etiquette", text: "Rouvert" });
        if (fort) {
          const t = r.createEl("button", { cls: "portulan-jalons-action", text: "Terminer", attr: { type: "button" } });
          t.disabled = !!J.edition;
          t.addEventListener("click", terminer);
        }
        const menu = r.createEl("button", { cls: "portulan-jalons-menu", attr: { type: "button", "aria-label": "Actions du jalon" } });
        OBS.setIcon(menu, "octicon-kebab-horizontal");
        menu.disabled = !!J.edition;
        menu.addEventListener("click", e => {
          const mn = nouveauMenu();
          titreContexte(mn, affiche(m.jalon));
          if (fort) mn.addItem(i => i.setSection("action").setTitle("Terminer").setIcon(IC.ok).onClick(terminer));
          if (j.fait) mn.addItem(i => i.setSection("action").setTitle(m.fait ? "Rouvrir" : "Terminer").setIcon(m.fait ? IC.rouvrir : IC.ok)
            .onClick(() => { J.modifs.set(k, { ...m, fait: !m.fait }); dessiner(); }));
          mn.addItem(i => i.setSection("action").setTitle("Modifier").setIcon(IC.modifier).onClick(() => passer({ jalon: k })));
          mn.addItem(i => {
            i.setSection("danger").setTitle("Retirer").setIcon(IC.supprimer).onClick(() => { J.retraits.add(k); r.remove(); });
            if (typeof i.setWarning === "function") i.setWarning(true);
          });
          mn.showAtMouseEvent(e);
        });
      };
      J.lignes.push(dessiner);
      dessiner();
      if (aModifier && k === aModifier) setTimeout(() => passer({ jalon: k }), 50);   // après le premier champ de dialogue
      return r;
    };
    const v = await dialogue({ titre: "Avancement", icone: IC.projet, bouton: "Mettre à jour",
      focus: ({ etat: "etat", echeance: "echeance", priorite: "priorite" })[champ] || "",
      champs: [
        { cote: [
          { cle: "etat", type: "liste", libelle: "État", options: etats.map(x => [x, x]), valeur: actuel || etats[0] },
          { cle: "echeance", type: "date", libelle: "Échéance", valeur: dateISO(fm.echeance) },
          { cle: "priorite", type: "liste", libelle: "Priorité",
            options: [...(/^[1-6]$/.test(prio) ? [] : [["", "Choisir"]]), ...priorites], valeur: /^[1-6]$/.test(prio) ? prio : "" }],
          gabarit: "minmax(0, 1.4fr) minmax(0, 1fr) minmax(0, 0.7fr)" },
        { cle: "jalons", type: "rendu", rendu: (bloc, val, valider) => {
          val.jalons = J;
          valider0 = valider;
          blocJalons = bloc;
          const boite = bloc.createDiv({ cls: "portulan-jalons" });
          // Titres (2026-12-06) : « Courant » (le prochain jalon), « Suivant(s) », « Complété(s) ».
          boite.createDiv({ cls: "portulan-jalons-titre", text: "Courant" });
          if (prochain) {
            const p = boite.createDiv({ cls: "portulan-jalons-prochain" });
            rangee(p, prochain, true);
            const att = p.createDiv({ cls: "portulan-jalons-attentes" });
            att.createDiv({ cls: "portulan-jalons-libelle", text: "Attente" });
            const lst = att.createDiv({ cls: "portulan-jalons-liste" });
            // Attentes (2026-12-05) : une case à cocher (reçue) et un menu « ··· » (Modifier, Retirer), comme un jalon. Sans
            // attente, la rubrique est masquée : on en ajoute dans l'encadré du bas.
            const dessinerAttentes = () => {
              lst.empty();
              att.toggle(J.attentes.length > 0);
              for (const a of J.attentes) {
                const r = lst.createDiv({ cls: "portulan-jalons-attente-rangee" });
                if (J.edition?.attente === a) {
                  r.addClass("portulan-documents-en-cours");
                  r.createSpan({ cls: "portulan-jalons-nom", text: a.texte });
                  r.createSpan({ cls: "portulan-etiquette", text: "En modification" });
                  continue;
                }
                const l = r.createEl("label", { cls: "portulan-jalons-attente" + (a.recue ? " portulan-jalons-recue" : "") });
                const c = l.createEl("input", { type: "checkbox" });
                c.checked = a.recue;
                c.onchange = () => { a.recue = c.checked; l.toggleClass("portulan-jalons-recue", a.recue); };
                l.createSpan({ text: a.texte });
                const menu = r.createEl("button", { cls: "portulan-jalons-menu", attr: { type: "button", "aria-label": "Actions de l'attente" } });
                OBS.setIcon(menu, "octicon-kebab-horizontal");
                menu.disabled = !!J.edition;
                menu.addEventListener("click", e => {
                  const mn = nouveauMenu();
                  titreContexte(mn, a.texte);
                  mn.addItem(i => i.setSection("action").setTitle("Modifier").setIcon(IC.modifier).onClick(() => passer({ attente: a })));
                  mn.addItem(i => {
                    i.setSection("danger").setTitle("Retirer").setIcon(IC.supprimer).onClick(() => { J.attentes.splice(J.attentes.indexOf(a), 1); dessinerAttentes(); });
                    if (typeof i.setWarning === "function") i.setWarning(true);
                  });
                  mn.showAtMouseEvent(e);
                });
              }
            };
            J.lignes.push(dessinerAttentes);
            dessinerAttentes();
          } else boite.createDiv({ cls: "portulan-jalons-vide", text: "Aucun jalon à venir." });
          if (suivants.length) {
            boite.createDiv({ cls: "portulan-jalons-filet" });
            boite.createDiv({ cls: "portulan-jalons-titre", text: suivants.length > 1 ? "Suivants" : "Suivant" });
            const s = boite.createDiv({ cls: "portulan-jalons-suivants" });
            for (const j of suivants) rangee(s, j);
          }
          const faits = trierJalons(jalons0).filter(j => j.fait);
          if (faits.length) {
            // Titre sous un filet (2026-12-06), comme « Suivant »; un clic sur le titre déplie ou replie la liste.
            boite.createDiv({ cls: "portulan-jalons-filet" });
            const bascule = boite.createEl("button", { cls: "portulan-jalons-bascule portulan-jalons-titre", text: (faits.length > 1 ? "Complétés" : "Complété") + " (" + faits.length + ")",
              attr: { type: "button", "aria-expanded": "false" } });
            const lf = boite.createDiv({ cls: "portulan-jalons-suivants portulan-jalons-faits" });
            lf.hide();
            if (aModifier && faits.some(j => cleJalon(j) === aModifier)) { lf.show(); bascule.setAttr("aria-expanded", "true"); }
            for (const j of faits) rangee(lf, j);
            bascule.addEventListener("click", () => { const o = !lf.isShown(); lf.toggle(o); bascule.setAttr("aria-expanded", String(o)); });
          }
        } },
        // Encadré « Ajouter » (2026-12-08), ou « Modifier « … » » : la date est obligatoire (Things exige une date complète,
        // date limite AAAA-MM-JJ, 2026-12-05). L'attente va au jalon courant.
        { section: "Ajouter", encadre: true, champs: [
          { cote: [
            { cle: "date", type: "date", libelle: "Date" },
            { cle: "jalon", type: "texte", libelle: "Jalon", indice: "Ex. Dépôt dans Borealis" }],
            gabarit: "minmax(0, 1fr) minmax(0, 2fr)" },
          prochain ? { cle: "attente", type: "texte", libelle: "Attente", indice: "Ex. Approbation du comité" } : null] }],
      verifier: x => {
        const ed = J.edition, d = dateISO(x.date), n = court(x.jalon);
        const err = !/^[1-6]$/.test(texte(x.priorite)) ? { cle: "priorite", message: "Choisir la priorité." }
          : ed?.attente ? (court(x.attente) ? null : { cle: "attente", message: "Inscrire l'attente." })
          : n && !d ? { cle: "date", message: ed ? "Choisir la date du jalon." : "Choisir la date du jalon, ou effacer son texte." }
          : !n && (d || ed) ? { cle: "jalon", message: ed ? "Inscrire le jalon." : "Inscrire le jalon, ou effacer sa date." } : null;
        if (err) J.atteint = false;   // Terminer arrêté par une erreur : Mettre à jour, ensuite, ne termine pas le jalon
        return err;
      } });
    if (!v) return;
    // Le formulaire : la modification en cours, sinon un jalon et une attente à ajouter.
    const ed = J.edition, dateF = dateISO(v.date), jalonF = court(v.jalon), attenteF = court(v.attente);
    if (ed?.jalon) J.modifs.set(ed.jalon, { ...jalonDe(ed.jalon), jalon: jalonF, date: dateF });
    else if (ed?.attente) ed.attente.texte = attenteF;
    else {
      if (jalonF) J.nouveaux.push({ jalon: jalonF, date: dateF, fait: false });
      if (attenteF) J.attentes.push({ texte: attenteF, recue: false });
    }
    const atteint = J.atteint && prochain ? prochain : null;
    const ouvertes = J.attentes.filter(a => !a.recue).map(a => a.texte), recues = J.attentes.filter(a => a.recue).map(a => a.texte);
    await app.fileManager.processFrontMatter(f, x => {
      x.etat = v.etat;
      if (dateISO(v.echeance)) x.echeance = dateISO(v.echeance); else delete x.echeance;
      x.priorite = Number(v.priorite);
      if (!atteint && ouvertes.length) x.attentes = ouvertes; else delete x.attentes;
      if (!atteint && recues.length) x.attentes_recues = recues; else delete x.attentes_recues;
      delete x.attendu;
      delete x.prochaine_etape;
      x.maj = aujourdhui();
      ordonner(x, ORDRE_PROJET);
    });
    if (J.nouveaux.length || atteint || J.modifs.size || J.retraits.size) await app.vault.process(f, t => {
      if (!notePartagee(f)) t = convertirHistorique(t) ?? convertirAvancement(t) ?? t;
      const ka = atteint ? cleJalon(atteint) : "";
      const l = (lireAvancement(t) || []).flatMap(j => {
        const k = cleJalon(j);
        if (J.retraits.has(k)) return [];
        const x = { ...j, ...(J.modifs.get(k) || {}) };
        if (k === ka) {
          x.fait = true;
          if (J.attentes.length) x.jalon += " (attente" + N_ESP + ": " + J.attentes.map(a => a.texte).join(", ") + ")";
        }
        return [x];
      });
      return avecAvancement(t, [...l, ...J.nouveaux]);
    });
    thingsAvancement(f.basename, dateISO(fm.echeance), dateISO(v.echeance));
    avis(atteint ? "jalon terminé : « " + atteint.jalon + " »." : "avancement mis à jour.", 4000);
  };
  // Jalons depuis le clic droit d'une ligne du bloc Avancement (2026-12-07, option A) : les mêmes effets que la fenêtre.
  // Terminer : le jalon courant reçoit ✓, avec ses attentes entre parenthèses; les attentes quittent les propriétés et la
  // tâche Things du jalon est marquée faite. Rouvrir et Retirer : comme le menu « ··· » de la fenêtre, sans Things.
  // Retirer laisse Annuler dans l'avis, qui remet le jalon. La date de mise à jour (maj) devient celle du jour, comme
  // Mettre à jour. Un jalon est reconnu par son état, sa date et son texte (cleDeJalon, comme cleJalon de la fenêtre).
  const cleDeJalon = j => (j.fait ? "1" : "0") + "|" + j.date + "|" + j.jalon;
  const texteJalon = t => texte(t).replace(/\[\[(?:[^\]|]*\/)?([^\]|#]*)(?:#[^\]|]*)?(?:\|([^\]]*))?\]\]/g, (m, a, b) => b || a)
    .replace(/\[([^\]]+)\]\([^)\s]+\)/g, "$1");
  const changerJalons = async (f, changer) => {
    let r = null;
    await app.vault.process(f, t0 => {
      const t = notePartagee(f) ? t0 : convertirHistorique(t0) ?? convertirAvancement(t0) ?? t0;
      const l = lireAvancement(t) || [];
      r = changer(l);
      return r ? avecAvancement(t, l) : t0;
    });
    return r;
  };
  const majProjet = f => app.fileManager.processFrontMatter(f, x => { x.maj = aujourdhui(); ordonner(x, ORDRE_PROJET); });
  S.terminerJalon = async (f, cle) => {
    const fm = app.metadataCache.getFileCache(f)?.frontmatter || {};
    const attentes = [...liste(fm.attentes), ...liste(fm.attentes_recues)].map(texte).filter(Boolean);
    let avant = "";
    const fait = await changerJalons(f, l => {
      const p = prochainJalon(l);
      if (!p || cleDeJalon(p) !== cle) return null;
      avant = p.jalon;
      p.fait = true;
      if (attentes.length) p.jalon += " (attente" + N_ESP + ": " + attentes.join(", ") + ")";
      return p;
    });
    if (!fait) return avis("jalon introuvable : la note a changé.", 6000);
    await app.fileManager.processFrontMatter(f, x => {
      delete x.attentes; delete x.attentes_recues; delete x.attendu; delete x.prochaine_etape;
      x.maj = aujourdhui();
      ordonner(x, ORDRE_PROJET);
    });
    avis("jalon terminé : « " + texteJalon(avant) + " ».", 4000);
  };
  S.rouvrirJalon = async (f, cle) => {
    const j = await changerJalons(f, l => { const x = l.find(y => cleDeJalon(y) === cle); if (x) x.fait = false; return x || null; });
    if (!j) return avis("jalon introuvable : la note a changé.", 6000);
    await majProjet(f);
    avis("jalon rouvert : « " + texteJalon(j.jalon) + " ».", 4000);
  };
  S.retirerJalon = async (f, cle) => {
    let rang = -1;
    const j = await changerJalons(f, l => { rang = l.findIndex(y => cleDeJalon(y) === cle); return rang < 0 ? null : l.splice(rang, 1)[0]; });
    if (!j) return avis("jalon introuvable : la note a changé.", 6000);
    await majProjet(f);
    avis("jalon retiré : « " + texteJalon(j.jalon) + " ».", 0, null, { libelle: "Annuler", faire: () => changerJalons(f, l => {
      if (l.some(y => cleDeJalon(y) === cle)) return null;
      l.splice(Math.min(rang, l.length), 0, j);
      return j;
    }).then(x => { if (x) avis("jalon remis : « " + texteJalon(j.jalon) + " ».", 4000); }).catch(e => console.error("Portulan, remettre un jalon", e)) });
  };
  MODULE.addCommand({ id: "portulan-etat", name: "Avancement", checkCallback: verif => {
    const f = noteJalon();
    if (!f) return false;
    if (!verif) S.avancement(f).catch(e => console.error("Portulan, avancement", e));
    return true;
  } });
  // Documents (2026-12-04; « Ajouter un document » d'abord) : action du tableau de bord (actionsDe) et commande de la
  // palette (⌥ ⌘ D). Titre, adresse et description facultative (2026-12-05); la ligne « [Titre](adresse) — description »
  // s'ajoute au bloc « documents » de la section « Documents », créée au besoin avant « Avancement » (à la fin de la
  // note, sans Avancement). Une liste de liens d'avant le bloc est convertie; dans une note partagée, ou une section
  // rédigée autrement, le document s'ajoute plutôt en élément de liste. Crochets du titre échappés; espaces et
  // parenthèses de l'adresse encodés, pour garder le lien Markdown entier.
  const avecDocument = (t, doc, convertir) => {
    const l = t.split("\n"), b = bornesSection(l, RE_DOCUMENTS);
    if (b && !blocDans(l, b[0] + 1, b[1], "documents") && (!convertir || convertirDocuments(t) === null)
      && l.slice(b[0] + 1, b[1]).some(x => x.trim())) {
      let k = b[1];
      while (k > b[0] + 1 && !l[k - 1].trim()) k--;
      l.splice(k, 0, "- " + ligneDocument(doc));
      return l.join("\n");
    }
    return avecDocuments(t, [...(lireDocuments(t) || []), doc]);
  };
  // Glisser pour ordonner (2026-12-08, avC122) : fenêtre Documents et liste de la note. Remplace le glisser-déposer HTML
  // (avC119, avC120), saccadé et imprécis : les lignes bougeaient sous la souris et l'image fantôme du navigateur chevauchait
  // les titres. Événements de pointeur, avec capture (Pointer Events) : aucune ligne ne bouge pendant le glissement; la
  // ligne saisie reste teintée à sa place (position d'origine) et un trait montre la nouvelle position (Primer, Drag and
  // Drop : « provide visual cues for the moved item, its original position, and its new position »). La position se calcule
  // d'après le milieu des lignes, immobiles : plusieurs lignes d'un coup, sans va-et-vient. Échap annule. Au relâchement,
  // les lignes prennent le nouvel ordre et deposer(ordre) le reçoit. preventDefault du pointerdown : ni sélection de
  // texte ni événements de souris pour l'éditeur (norme Pointer Events, compatibility mouse events).
  const glisserPourOrdonner = (liste, poignee, ligne, { actif = () => true, deposer }) => {
    poignee.addEventListener("pointerdown", e => {
      if (e.button !== 0 || !actif()) return;
      const lignes = [...liste.children].filter(x => !x.hasClass("portulan-ordre-trait")), depart = lignes.indexOf(ligne);
      if (depart < 0 || lignes.length < 2) return;
      e.preventDefault();
      e.stopPropagation();
      const page = liste.ownerDocument, trait = liste.createDiv({ cls: "portulan-ordre-trait" });
      let cible = depart, fini = false;
      ligne.addClass("portulan-ordre-glisse");
      liste.addClass("portulan-ordre-en-cours");
      try { poignee.setPointerCapture(e.pointerId); } catch (x) { /* pointeur déjà relâché */ }
      const placer = y => {
        const b = lignes.map(x => x.getBoundingClientRect()), haut = liste.getBoundingClientRect().top, n = lignes.length;
        let i = b.findIndex(x => y < x.top + x.height / 2);
        if (i < 0) i = n;
        cible = i;
        const inutile = i === depart || i === depart + 1;
        trait.toggleClass("is-visible", !inutile);
        if (inutile) return;
        const yy = i === 0 ? b[0].top - 2 : i === n ? b[n - 1].bottom + 1 : (b[i - 1].bottom + b[i].top) / 2;
        trait.style.top = Math.round(yy - haut - 1) + "px";
      };
      const bouger = ev => { if (ev.pointerId !== e.pointerId) return; ev.preventDefault(); placer(ev.clientY); };
      const finir = valider => {
        if (fini) return;
        fini = true;
        poignee.removeEventListener("pointermove", bouger);
        poignee.removeEventListener("pointerup", lacher);
        poignee.removeEventListener("pointercancel", annuler);
        page.removeEventListener("keydown", touche, true);
        try { poignee.releasePointerCapture(e.pointerId); } catch (x) { /* déjà relâché */ }
        trait.remove();
        ligne.removeClass("portulan-ordre-glisse");
        liste.removeClass("portulan-ordre-en-cours");
        if (!valider || cible === depart || cible === depart + 1) return;
        const ordre = lignes.filter(x => x !== ligne);
        ordre.splice(cible > depart ? cible - 1 : cible, 0, ligne);
        ordre.forEach(x => liste.appendChild(x));
        deposer(ordre);
      };
      const lacher = ev => { if (ev.pointerId === e.pointerId) finir(true); };
      const annuler = () => finir(false);
      const touche = ev => { if (ev.key !== "Escape") return; ev.preventDefault(); ev.stopPropagation(); finir(false); };
      poignee.addEventListener("pointermove", bouger);
      poignee.addEventListener("pointerup", lacher);
      poignee.addEventListener("pointercancel", annuler);
      page.addEventListener("keydown", touche, true);
      placer(e.clientY);
    });
  };
  // Modifier et retirer (2026-12-06) : la fenêtre liste aussi les documents de la note (encadré « Joint » ou « Joints »), chacun
  // avec son menu « ··· » (Modifier, Retirer). Le bouton devient Enregistrer. Tout s'applique à l'enregistrement; Annuler
  // n'écrit rien. Seulement pour un bloc « documents », ou une liste de liens convertible (note non partagée). Un document
  // est reconnu par son titre et son adresse d'avant.
  // Modifier (2026-12-07, option A) : un seul formulaire, un seul enregistrement (Primer, Saving : « start with an explicit
  // saving pattern », sans en mélanger deux; Dialog : « Prefer single-column layouts »). Modifier charge le document dans
  // l'encadré du bas, titré « Modifier « … » » : titre, adresse et description en pleine largeur, la description en zone de
  // texte qui grandit. La ligne du document porte l'étiquette « En modification »; les menus des autres lignes attendent.
  // « Annuler la modification » revient à Ajouter, avec ce qui y était inscrit. Enregistrer applique la modification (et
  // les retraits). Avant : les trois champs côte à côte sur la ligne, gardés par un ✓ que Enregistrer ignorait.
  S.ajouterDocument = async (f, aModifier = "") => {
    const t0 = await app.vault.cachedRead(f);
    const s0 = lignesSection(t0, RE_DOCUMENTS, "documents", ligneListeDocument);
    const gerable = !!s0 && (s0.bloc || (!notePartagee(f) && convertirDocuments(t0) !== null));
    const docs0 = gerable ? (lireDocuments(t0) || []) : [];
    // Ordre manuel (2026-12-08, option A) : D.ordre suit les lignes de la fenêtre (glisser par la poignée, ou
    // Monter, Descendre, Mettre en tête au menu « ··· »); D.deplace, s'il diffère de l'ordre de la note.
    const D = { modifs: new Map(), retraits: new Set(), edition: null, brouillon: null, lignes: [], ordre: [], deplace: false };
    const cleDoc = d => d.titre + "|" + d.adresse;
    const titreBrut = t => texte(t).replace(/\\([\[\]])/g, "$1");
    const pourTitre = t => texte(t).replace(/\s+/g, " ").trim().replace(/([\[\]])/g, "\\$1");
    const pourAdresse = a => texte(a).trim().replace(/ /g, "%20").replace(/\(/g, "%28").replace(/\)/g, "%29");
    const docDe = k => D.modifs.get(k) || docs0.find(d => cleDoc(d) === k);
    const existants = docs0.length ? [{ cle: "existants", type: "rendu", rendu: bloc => {
      const boite = bloc.createDiv({ cls: "portulan-jalons" });
      boite.createDiv({ cls: "portulan-jalons-titre", text: docs0.length > 1 ? "Joints" : "Joint" });
      const l = boite.createDiv({ cls: "portulan-jalons-suivants" });
      // Encadré du bas : celui des champs Titre, Adresse et Description, dessiné par dialogue après cette liste.
      const formulaire = () => {
        const sec = bloc.closest(".portulan-corps")?.querySelector(".portulan-section-encadree");
        if (!sec) return null;
        const [ti, ad, de] = sec.querySelectorAll(".portulan-saisie");
        let annuler = sec.querySelector(".portulan-documents-annuler");
        if (!annuler) {
          annuler = (sec.querySelector(".portulan-pile") || sec).createEl("button", { cls: "portulan-documents-annuler", text: "Annuler la modification", attr: { type: "button" } });
          annuler.addEventListener("click", () => passer(null));
        }
        return { sec, titre: sec.querySelector(".portulan-section-titre"), ti, ad, de, annuler };
      };
      const remplir = (F, valeurs) => [F.ti, F.ad, F.de].forEach((i, n) => { i.value = valeurs[n]; i.dispatchEvent(new Event("input", { bubbles: true })); });
      const passer = k => {
        const F = formulaire();
        if (!F || !F.de) return;
        if (k && !D.edition) D.brouillon = [F.ti.value, F.ad.value, F.de.value];
        D.edition = k;
        if (k) {
          const m = docDe(k);
          F.titre.setText("Modifier « " + titreBrut(m.titre) + " »");
          remplir(F, [titreBrut(m.titre), decoder(m.adresse), m.description || ""]);
        } else {
          F.titre.setText("Ajouter");
          remplir(F, D.brouillon || ["", "", ""]);
          D.brouillon = null;
        }
        F.annuler.toggle(!!k);
        for (const x of D.lignes) x();
        (k ? F.ti : null)?.focus();
      };
      // Ordre des lignes (2026-12-08) : relu dans la fenêtre après chaque déplacement; une ligne retirée en sort.
      const ordre0 = docs0.map(cleDoc).join("\n");
      const majOrdre = () => { D.ordre = [...l.children].map(x => x.__portulanCle).filter(Boolean); D.deplace = D.ordre.join("\n") !== ordre0; };
      // Repère du document déplacé (Primer, Drag and Drop : « provide visual cues for the moved item »).
      const marquer = r => { r.addClass("portulan-documents-deplace"); setTimeout(() => r.removeClass("portulan-documents-deplace"), 1200); };
      const deplacer = (r, vers) => {
        const freres = [...l.children], i = freres.indexOf(r);
        if (vers === "tete") l.insertBefore(r, l.firstChild);
        else if (vers < 0 && i > 0) l.insertBefore(r, freres[i - 1]);
        else if (vers > 0 && i < freres.length - 1) l.insertBefore(r, freres[i + 1].nextSibling);
        majOrdre();
        marquer(r);
      };
      for (const d of docs0) {
        const k = cleDoc(d), r = l.createDiv({ cls: "portulan-jalons-rangee" });
        r.__portulanCle = k;
        const dessiner = () => {
          if (D.retraits.has(k)) return;
          r.empty();
          const m = D.modifs.get(k) || d, enCours = D.edition === k;
          r.toggleClass("portulan-documents-en-cours", enCours);
          r.toggleClass("portulan-documents-glissable", !D.edition);
          // Poignée (2026-12-08) : glisserPourOrdonner; pas pendant une modification. L'ordre s'applique à Enregistrer.
          const poignee = r.createSpan({ cls: "portulan-documents-poignee", attr: { "aria-hidden": "true" } });
          OBS.setIcon(poignee, IC.poignee);
          glisserPourOrdonner(l, poignee, r, { actif: () => !D.edition, deposer: () => { majOrdre(); marquer(r); } });
          // Type du document (2026-12-08, option C) : pictogramme en tête, étiquette après le titre, comme dans la note.
          const type = typeDocument(m.adresse);
          r.addClass("portulan-documents-ligne");
          OBS.setIcon(r.createSpan({ cls: "portulan-documents-icone" }), type.icone);
          r.createSpan({ cls: "portulan-jalons-nom", text: titreBrut(m.titre) });
          r.createSpan({ cls: "portulan-etiquette", text: type.libelle });
          if (enCours) { r.createSpan({ cls: "portulan-etiquette", text: "En modification" }); return; }
          r.createSpan({ cls: "portulan-documents-espace" });
          if (m.description) r.createSpan({ cls: "portulan-jalons-date portulan-documents-description", text: m.description });
          const menu = r.createEl("button", { cls: "portulan-jalons-menu", attr: { type: "button", "aria-label": "Actions du document" } });
          OBS.setIcon(menu, "octicon-kebab-horizontal");
          menu.disabled = !!D.edition;
          // Menu « ··· » (2026-12-08) : celui du clic droit dans la note (menuDocument) : Ouvrir, Ouvrir sur le Web, Copier
          // l'adresse, puis Modifier et Retirer, en rouge, à la fin; titre gris, pictogrammes.
          menu.addEventListener("click", e => {
            const mn = nouveauMenu();
            titreContexte(mn, titreBrut(m.titre));
            mn.addItem(i => i.setSection("open").setTitle("Ouvrir").setIcon(IC.ouvrir).onClick(() => ouvrirDocument(m.adresse, null)));
            if (/^https?:\/\//i.test(m.adresse) && (fichierLocal(m.adresse) || teamsEnApplication(m.adresse)))
              mn.addItem(i => i.setSection("open").setTitle("Ouvrir sur le Web").setIcon(IC.web).onClick(() => window.open(m.adresse)));
            mn.addItem(i => i.setSection("open").setTitle("Copier l'adresse").setIcon(IC.copier).onClick(() => copierTexte(m.adresse, "adresse copiée.")));
            // Ordre (2026-12-08) : seulement les déplacements possibles; groupe entre les liens et Modifier.
            const freres = [...l.children], rang = freres.indexOf(r);
            if (rang > 0) mn.addItem(i => i.setSection("ordre").setTitle("Monter").setIcon(IC.monter).onClick(() => deplacer(r, -1)));
            if (rang >= 0 && rang < freres.length - 1) mn.addItem(i => i.setSection("ordre").setTitle("Descendre").setIcon(IC.descendre).onClick(() => deplacer(r, 1)));
            if (rang > 1) mn.addItem(i => i.setSection("ordre").setTitle("Mettre en tête").setIcon(IC.enTete).onClick(() => deplacer(r, "tete")));
            mn.addItem(i => i.setSection("action").setTitle("Modifier").setIcon(IC.modifier).onClick(() => passer(k)));
            mn.addItem(i => {
              i.setSection("danger").setTitle("Retirer").setIcon(IC.supprimer).onClick(() => { D.retraits.add(k); r.remove(); majOrdre(); });
              if (typeof i.setWarning === "function") i.setWarning(true);
            });
            mn.showAtMouseEvent(e);
          });
        };
        D.lignes.push(dessiner);
        dessiner();
      }
      // Modifier depuis le clic droit d'un document (2026-12-07) : la fenêtre s'ouvre, ce document en modification.
      if (aModifier && docs0.some(d => cleDoc(d) === aModifier)) setTimeout(() => passer(aModifier), 50);
    } }] : [];
    const v = await dialogue({ titre: "Documents", icone: IC.page, bouton: docs0.length ? "Enregistrer" : "Ajouter",
      // Encadrés « Joint » (« Joints » à partir de deux) et « Ajouter » (2026-12-06), ou « Modifier « … » » (2026-12-07).
      champs: [...existants, { section: "Ajouter", encadre: true, champs: [
               { cle: "titre", type: "texte", libelle: "Titre", requis: !docs0.length, indice: "Ex. Plan de projet" },
               { cle: "adresse", type: "texte", libelle: "Adresse", requis: !docs0.length, indice: "Adresse URL" },
               { cle: "description", type: "texte", multiligne: true, libelle: "Description", indice: "Ex. Version soumise au comité" }] }],
      verifier: x => {
        const ti = texte(x.titre).trim(), ad = texte(x.adresse).trim();
        if (!D.edition && !ti && !ad && !texte(x.description).trim() && (D.modifs.size || D.retraits.size || D.deplace)) return null;
        return !ti ? { cle: "titre", message: "Inscrire le titre." }
          : !/^(https?|file):\/\/\S/i.test(ad) ? { cle: "adresse", message: "Inscrire une adresse URL qui commence par http ou file." } : null;
      } });
    if (!v) return;
    // Adresse inchangée : gardée telle qu'écrite dans la note (le champ la montre décodée).
    const avant = D.edition ? docDe(D.edition) : null;
    const saisi = { titre: pourTitre(v.titre), adresse: avant && texte(v.adresse).trim() === decoder(avant.adresse) ? avant.adresse : pourAdresse(v.adresse),
      description: texte(v.description).replace(/\s+/g, " ").trim() };
    if (D.edition) D.modifs.set(D.edition, saisi);
    const doc = !D.edition && texte(v.titre).trim() ? saisi : null;
    // Ordre de la fenêtre (2026-12-08) : appliqué aux documents de la note, relus à l'enregistrement; un document absent de
    // la fenêtre (ajouté ailleurs entre-temps) garde sa place relative, à la fin.
    const ordre = D.deplace ? D.ordre : null;
    if (D.modifs.size || D.retraits.size || ordre) await app.vault.process(f, t => {
      t = convertirDocuments(t) ?? t;
      let lus = lireDocuments(t) || [];
      if (ordre) {
        const rang = d => { const i = ordre.indexOf(cleDoc(d)); return i < 0 ? ordre.length : i; };
        lus = lus.map((d, i) => [d, i]).sort((a, b) => rang(a[0]) - rang(b[0]) || a[1] - b[1]).map(x => x[0]);
      }
      const docs = lus.flatMap(d => D.retraits.has(cleDoc(d)) ? [] : [D.modifs.get(cleDoc(d)) || d]);
      return avecDocuments(t, doc ? [...docs, doc] : docs);
    });
    else if (doc) await app.vault.process(f, t => avecDocument(t, doc, !notePartagee(f)));
    avis(doc && !D.modifs.size && !D.retraits.size && !ordre ? "document ajouté." : "documents mis à jour.", 4000);
  };
  // Retirer un document depuis le clic droit (2026-12-07, option A) : tout de suite; l'avis offre Annuler, qui le remet à sa
  // place. Un document est reconnu par son titre et son adresse (cleDocument, comme cleDoc de la fenêtre).
  const cleDocument = (titre, adresse) => titre + "|" + adresse;
  S.retirerDocument = async (f, cle) => {
    let rang = -1, retire = null;
    await app.vault.process(f, t0 => {
      const t = convertirDocuments(t0) ?? t0, docs = lireDocuments(t) || [];
      rang = docs.findIndex(d => cleDocument(d.titre, d.adresse) === cle);
      if (rang < 0) return t0;
      retire = docs.splice(rang, 1)[0];
      return avecDocuments(t, docs);
    });
    if (!retire) return avis("document introuvable : la note a changé.", 6000);
    const nom = retire.titre.replace(/\\([\[\]])/g, "$1");
    avis("document retiré : « " + nom + " ».", 0, null, { libelle: "Annuler", faire: () => app.vault.process(f, t => {
      const docs = lireDocuments(t) || [];
      if (docs.some(d => cleDocument(d.titre, d.adresse) === cle)) return t;
      docs.splice(Math.min(rang, docs.length), 0, retire);
      return avecDocuments(t, docs);
    }).then(() => avis("document remis : « " + nom + " ».", 4000)).catch(e => console.error("Portulan, remettre un document", e)) });
  };
  // Ordre dans la note (2026-12-08, ajout à l'option A) : Monter, Descendre, Mettre en tête au clic droit d'un document, et
  // glisser-déposer dans la liste de la note. L'ordre s'écrit tout de suite, comme Retirer. Un document est reconnu par son
  // titre et son adresse (cleDocument); un document absent de l'ordre demandé (ajouté ailleurs entre-temps) garde sa place
  // relative, à la fin. Rien n'est écrit si l'ordre ne change pas.
  const ordonnerDans = (f, calcul) => app.vault.process(f, t0 => {
    const t = convertirDocuments(t0) ?? t0, docs = lireDocuments(t) || [], cles = l => l.map(d => cleDocument(d.titre, d.adresse)).join("\n");
    const apres = calcul(docs);
    return !apres || cles(apres) === cles(docs) ? t0 : avecDocuments(t, apres);
  });
  S.deplacerDocument = (f, cle, vers) => ordonnerDans(f, docs => {
    const i = docs.findIndex(d => cleDocument(d.titre, d.adresse) === cle);
    if (i < 0) return null;
    const j = vers === "tete" ? 0 : Math.max(0, Math.min(docs.length - 1, i + vers)), l = [...docs];
    l.splice(j, 0, l.splice(i, 1)[0]);
    return l;
  });
  S.ordonnerDocuments = (f, cles) => ordonnerDans(f, docs => {
    const rang = d => { const i = cles.indexOf(cleDocument(d.titre, d.adresse)); return i < 0 ? cles.length : i; };
    return docs.map((d, i) => [d, i]).sort((a, b) => rang(a[0]) - rang(b[0]) || a[1] - b[1]).map(x => x[0]);
  });
  MODULE.addCommand({ id: "portulan-document", name: "Documents", checkCallback: verif => {
    const f = noteJalon();
    if (!f) return false;
    if (!verif) S.ajouterDocument(f).catch(e => console.error("Portulan, ajouter un document", e));
    return true;
  } });
  // Espaces (2026-12-07) : action du tableau de bord d'une note de projet (actionsDe) et commande de la palette. On coche
  // les espaces voulus, OneDrive, Teams ou GitHub, puis on donne l'adresse URL de chacun, dans un champ qui paraît sous sa
  // case (Primer, Forms : « use a checkbox or radio "checked" state to decide whether to show a related form control »).
  // Un espace déjà lié est coché, avec son adresse. Pour OneDrive et GitHub, quand l'automatisation est active et que
  // l'espace manque, deux options paraissent sous la case : créer le dossier, ou lier un espace existant. Adresses :
  // OneDrive, première adresse OneDrive de dossiers_en_ligne (les autres adresses restent); Teams, propriété teams;
  // GitHub, propriété code. Un dossier OneDrive trouvé à « 1. Projets/<nom> », sans adresse dans la note, est coché avec
  // l'adresse que Portulan calcule. Décocher un espace retire son lien de la note; rien n'est supprimé. Ce que
  // l'archivage fait de chaque espace : documentation 04, « Espaces ajoutés après la création ».
  S.espaces = async f => {
    const fm = app.metadataCache.getFileCache(f)?.frontmatter || {}, nom = f.basename, chemin = DOSSIER_PROJETS + "/" + nom;
    const od0 = liste(fm.dossiers_en_ligne).map(texte).filter(Boolean).find(x => serviceEnLigne(x) === "onedrive") || "";
    const teams0 = liste(fm.teams).map(texte).filter(Boolean)[0] || "", code0 = liste(fm.code).map(texte).filter(Boolean)[0] || "";
    const racine = S.dossierOneDrive();
    const odExiste = !!racine && nodeRequire("fs").existsSync(nodeRequire("path").join(racine, DOSSIER_PROJETS, nom));
    const odPropose = !od0 && odExiste ? adresseDossier(DOSSIER_PROJETS, nom) : "";
    const compte = texte(fmReglages().github_proprietaire);
    const creerOd = !!racine && !od0 && !odExiste, creerCode = !!S.dossierDeveloper() && !code0 && !S.dossierCode(f);
    // Champ d'adresse visible : espace coché et, s'il peut être créé, option « lier » choisie.
    const voit = {
      onedrive: x => x.avec_onedrive === true && (!creerOd || x.mode_onedrive === "lier"),
      teams: x => x.avec_teams === true,
      code: x => x.avec_code === true && (!creerCode || x.mode_code === "lier")
    };
    const adresse = (cle, libelle, valeur) => ({ cle, type: "texte", libelle, retrait: true, indice: "Adresse URL", valeur, si: voit[cle] });
    const v = await dialogue({ titre: "Espaces", icone: IC.nuage, bouton: "Enregistrer",
      champs: [
        { cle: "avec_onedrive", type: "case", libelle: "OneDrive", valeur: !!(od0 || odPropose) },
        creerOd ? { cle: "mode_onedrive", type: "choix", libelle: "Dossier OneDrive", retrait: true, valeur: "creer", si: x => x.avec_onedrive === true,
          options: [{ valeur: "creer", libelle: "Créer le dossier « " + chemin + " »" }, { valeur: "lier", libelle: "Lier un dossier existant" }] } : null,
        adresse("onedrive", "Dossier OneDrive", od0 || odPropose),
        { cle: "avec_teams", type: "case", libelle: "Teams", valeur: !!teams0 },
        adresse("teams", "Équipe ou canal Teams", teams0),
        { cle: "avec_code", type: "case", libelle: "GitHub", valeur: !!code0 },
        creerCode ? { cle: "mode_code", type: "choix", libelle: "Répertoire GitHub", retrait: true, valeur: "creer", si: x => x.avec_code === true,
          options: [{ valeur: "creer", libelle: compte ? "Créer le dossier de code et le répertoire" : "Créer le dossier de code" },
                    { valeur: "lier", libelle: "Lier un répertoire existant" }] } : null,
        adresse("code", "Répertoire GitHub", code0)
      ].filter(Boolean),
      verifier: x => {
        for (const cle of ["onedrive", "teams", "code"]) {
          if (!voit[cle](x)) continue;
          const a = texte(x[cle]).trim();
          if (!a) return { cle, message: "Inscrire l'adresse URL." };
          if (!/^https?:\/\/\S/i.test(a)) return { cle, message: "Inscrire une adresse URL qui commence par http." };
          if (cle === "onedrive" && serviceEnLigne(a) !== "onedrive") return { cle, message: "Inscrire l'adresse URL d'un dossier OneDrive." };
        }
        return null;
      } });
    if (!v) return;
    const faits = [];
    let od = voit.onedrive(v) ? texte(v.onedrive).trim() : "", code = voit.code(v) ? texte(v.code).trim() : "";
    const teams = voit.teams(v) ? texte(v.teams).trim() : "";
    if (v.avec_onedrive === true && creerOd && v.mode_onedrive !== "lier") {
      const a = S.creerDossierDocuments(DOSSIER_PROJETS, nom);
      if (a !== null) faits.push(a ? "dossier OneDrive créé" : "dossier OneDrive créé, sans lien : l'adresse web des Documents OneDrive manque dans les Réglages");
      if (a) od = a;
    }
    if (v.avec_code === true && creerCode && v.mode_code !== "lier") {
      const a = S.creerDossierCode(nom);
      if (a !== null) faits.push(a ? "dossier de code et répertoire GitHub créés" : "dossier de code créé");
      if (a) code = a;
    }
    if (od !== od0 || teams !== teams0 || code !== code0) await app.fileManager.processFrontMatter(f, p => {
      if (od !== od0) {
        const l = liste(p.dossiers_en_ligne).map(texte).filter(Boolean), i = l.findIndex(x => serviceEnLigne(x) === "onedrive");
        if (i >= 0) { if (od) l[i] = od; else l.splice(i, 1); } else if (od) l.unshift(od);
        if (l.length) p.dossiers_en_ligne = l; else delete p.dossiers_en_ligne;
      }
      if (teams !== teams0) { if (teams) p.teams = teams; else delete p.teams; }
      if (code !== code0) { if (code) p.code = code; else delete p.code; }
      ordonner(p, ORDRE_PROJET);
    });
    else if (!faits.length) return;
    avis(faits.length ? faits.join("; ") + "." : "espaces mis à jour.", 6000);
  };
  MODULE.addCommand({ id: "portulan-espaces", name: "Espaces", checkCallback: verif => {
    const f = noteJalon();
    if (!f) return false;
    if (!verif) S.espaces(f).catch(e => console.error("Portulan, espaces", e));
    return true;
  } });
  // Ajouter une idée (2026-11-29) : palette et ⌃ ⌥ I (hotkeys.json), si idees_actif.
  MODULE.addCommand({ id: "portulan-idee", name: "Créer une idée", checkCallback: verif => {
    if (!S.ideesActif()) return false;
    if (!verif) S.ideeIci().catch(e => console.error("Portulan, ajouter une idée", e));
    return true;
  } });
  MODULE.registerEvent(app.workspace.on("editor-menu", (menu, ed, vue) => {
    if (!selectionPermise(ed, vue)) return;
    const lu = { nom: nomSelection(ed), de: ed.getCursor("from"), a: ed.getCursor("to") };
    enTete(menu);   // 2026-11-29 : premier groupe du menu
    menu.addItem(i => i.setSection(SECTION_PORTULAN).setTitle(estListe(lu.nom) ? "Créer des contacts" : "Créer un contact").setIcon(IC.personne)   // pictogramme du type (2026-12-07), comme Créer → Contact → Personne
      .onClick(() => contactDepuisSelection(ed, lu).catch(e => console.error("Portulan, contact depuis la sélection", e))));
  }));
  // Témoin d'ouverture (2026-11-26) : tant qu'Obsidian est ouvert sur ce poste, le fichier
  // « .obsidian-ouvert_<coffre>.txt », à côté du dossier du coffre, existe et il est récrit toutes les 30 secondes.
  // Il est retiré à la fermeture. Un outil extérieur sait ainsi tout de suite si le coffre est ouvert : fichier absent,
  // ou vieux de plus de 90 secondes (fermeture forcée), le coffre est fermé. Le fichier est hors du coffre : Obsidian
  // Sync ne l'envoie pas, et chaque poste a le sien. Ordinateur seulement (Node.js).
  try {
    const fs = nodeRequire("fs"), path = nodeRequire("path"), os = nodeRequire("os");
    const base = app.vault.adapter.basePath;
    if (base) {
      const temoin = path.join(path.dirname(base), ".obsidian-ouvert_" + path.basename(base) + ".txt");
      const ecrireTemoin = () => { try { fs.writeFileSync(temoin, new Date().toISOString() + "\n" + os.hostname() + "\n"); } catch (e) {} };
      const retirerTemoin = () => { try { fs.unlinkSync(temoin); } catch (e) {} };
      ecrireTemoin();
      if (window.__portulanTemoin) window.clearInterval(window.__portulanTemoin);
      window.__portulanTemoin = window.setInterval(ecrireTemoin, 30000);
      if (!window.__portulanTemoinFin) {
        window.__portulanTemoinFin = true;
        window.addEventListener("beforeunload", retirerTemoin);
        app.workspace.on("quit", retirerTemoin);
      }
    }
  } catch (e) { console.warn("Portulan, témoin d'ouverture", e); }
  // Duo et Réunion RCS : icônes seulement si la note du jour n'a pas le bouton créer.
  // Le modèle du module Notes quotidiennes est lu, et non la présence d'un dossier « 0. Journal » :
  // un coffre existant peut avoir son propre journal, sans le bouton (2026-11-05).
  const modeleJour = app.internalPlugins?.getPluginById?.("daily-notes")?.instance?.options?.template || "";
  const fichierJour = modeleJour ? (trouver(modeleJour.replace(/\.md$/, "") + ".md")) : null;
  const avecCreer = fichierJour instanceof OBS.TFile && /```portulan\s*\n\s*créer/.test(nfc(await app.vault.cachedRead(fichierJour)));
  // Bouton créer toujours en haut de la note du jour (2026-11-06) : un journal créé d'avance, avant que
  // le modèle ait le bouton, le reçoit à l'ouverture. Note du jour d'aujourd'hui ou à venir seulement; jamais une note vide
  // ou créé depuis moins de 5 s (Templater l'écrit à ce moment).
  if (avecCreer) MODULE.registerEvent(app.workspace.on("file-open", async f => {
    try {
      if (!(f instanceof OBS.TFile) || f.extension !== "md" || !/^\d{4}-\d{2}-\d{2}$/.test(f.basename)) return;
      const opts = app.internalPlugins?.getPluginById?.("daily-notes")?.instance?.options || {};
      if (!nfc(f.path).startsWith(nfc((opts.folder || "0. Journal") + "/"))) return;
      if (f.basename < window.moment().format("YYYY-MM-DD") || Date.now() - f.stat.ctime < 5000 || !f.stat.size) return;
      await app.vault.process(f, c => {
        if (/```portulan\s*\n\s*créer/.test(nfc(c))) return c;
        const m = c.match(/^---\n[\s\S]*?\n---\n/);
        const i = m ? m[0].length : 0;
        return c.slice(0, i) + "```portulan\ncréer\n```\n" + c.slice(i);
      });
    } catch (e) { console.warn("Portulan, bouton de la note du jour", e); }
  }));
  // Ajouter au suivi (2026-11-05) : dans un nouveau coffre (modèle « Projet » appliqué à un dossier), clic droit
  // sur une note de ce dossier; dans un coffre existant (modèle « Projet suivi », avec ou sans dossier),
  // commande de la palette, sur la note ouverte :
  // seule la personne sait quelles notes sont des projets.
  // Clic droit dans les deux types de coffre (2026-11-08); plus de commande dans la palette.
  // Menus contextuels (2026-11-29, document « Portulan — menus contextuels ») : les entrées de
  // Portulan forment le premier groupe du menu, avec le pictogramme; quelques entrées d'Obsidian et de Linter sont
  // retirées (« Lier avec l'onglet... », « Ajouter des propriétés de fichier », « Ouvrir la vue liée », « Ouvrir avec
  // l'application par défaut », « Lint file », « Ignore file in Linter »). Obsidian n'offre d'API ni pour l'un ni pour
  // l'autre : le script passe par la structure interne de ses menus, lue dans Obsidian 1.15.1 (liste sections, dans
  // l'ordre des groupes; liste items, triée puis affichée par showAtPosition). Si elle change, les entrées de Portulan
  // vont à la fin du menu et les entrées retirées réapparaissent; rien d'autre ne change. Les entrées du module Git et
  // du composeur de notes (« Fusionner », « Extraire ») sont retirées par leurs réglages, sans code.
  const SECTION_PORTULAN = "portulan";
  const enTete = menu => {   // après le titre gris (SECTION_TITRE), s'il est déjà là (2026-12-08)
    try { if (Array.isArray(menu.sections) && !menu.sections.includes(SECTION_PORTULAN)) menu.sections.splice(menu.sections[0] === SECTION_TITRE ? 1 : 0, 0, SECTION_PORTULAN); }
    catch (e) { /* structure changée : entrées à la fin du menu */ }
  };
  // Titres en français et en anglais; Linter n'a pas de traduction française.
  const MENU_RETIREES = new Set(["Lier avec l'onglet...", "Link with tab...", "Ajouter des propriétés de fichier", "Add file property",
    "Ouvrir avec l'application par défaut", "Open in default app", "Lint file", "Ignore file in Linter",
    "Create new note from template"]);   // Templater, sans traduction française (2026-12-01)
  // Titre des menus du clic droit sur un fichier ou un dossier (2026-12-01) : le nom de l'élément en titre gris, comme
  // les menus Créer et Explorer; plusieurs éléments : leur nombre. Groupe placé en tête de la liste sections du menu
  // (structure interne lue dans Obsidian 1.15.1, comme enTete). Si elle change, le titre va à la fin du menu.
  const SECTION_TITRE = "portulan-titre";
  // Un seul titre par menu (2026-12-08) : le premier posé. Dans le texte, le lien sous le pointeur (file-menu, url-menu)
  // passe avant la note (editor-menu), qu'Obsidian annonce après. Le titre va toujours en tête, devant le groupe de
  // Portulan (enTete).
  const titreContexte = (menu, libelle) => {
    if (!libelle || menu.__portulanTitre) return;
    menu.__portulanTitre = true;
    try {
      if (Array.isArray(menu.sections)) {
        const k = menu.sections.indexOf(SECTION_TITRE);
        if (k !== 0) { if (k > 0) menu.sections.splice(k, 1); menu.sections.unshift(SECTION_TITRE); }
      }
    } catch (e) { /* structure changée */ }
    menu.addItem(i => {
      i.setSection(SECTION_TITRE).setTitle(libelle);
      if (typeof i.setIsLabel === "function") i.setIsLabel(true); else i.setDisabled?.(true);
      i.dom?.addClass?.("portulan-menu-titre");
      boutonFermer(i, menu);
    });
  };
  MODULE.registerEvent(app.workspace.on("file-menu", (menu, f) => {
    if (f && f.path !== "/" && f.name) titreContexte(menu, f instanceof OBS.TFile ? f.basename : f.name);
    // Supprimer (2026-12-02) : le menu d'une note reçoit « Supprimer » s'il ne l'a pas déjà, par exemple au clic droit
    // sur un lien dans une note ou dans un tableau. Ajouté au moment d'afficher le menu (showAtPosition, plus bas), une
    // fois connues les entrées d'Obsidian.
    if (f instanceof OBS.TFile) menu.__portulanSupprimer = f;
  }));
  MODULE.registerEvent(app.workspace.on("files-menu", (menu, fichiers) => {
    if (Array.isArray(fichiers) && fichiers.length > 1) titreContexte(menu, fichiers.length + " éléments");
  }));
  // Clic droit dans le texte d'une note et sur une adresse web (2026-12-08, passage de cohérence) : un titre gris, comme
  // tous les menus. Texte : « Texte sélectionné » s'il y a une sélection, sinon le nom de la note. Adresse : son domaine,
  // ou l'adresse d'un courriel. Évènements editor-menu et url-menu de l'API d'Obsidian.
  MODULE.registerEvent(app.workspace.on("url-menu", (menu, url) => {
    let t = texte(url);
    try { const u = new URL(t); t = u.protocol === "mailto:" ? decodeURIComponent(u.pathname) : u.hostname.replace(/^www\./, "") || t; } catch (e) { /* adresse telle quelle */ }
    titreContexte(menu, t);
  }));
  MODULE.registerEvent(app.workspace.on("editor-menu", (menu, ed, vue) => {
    titreContexte(menu, nfc(ed?.getSelection?.() || "").trim() ? "Texte sélectionné" : texte(vue?.file?.basename));
  }));
  // Menus contextuels de Portulan (2026-12-07, option A) : le clic droit sur un élément dessiné par Portulan (blocs des
  // notes, tableau de bord, Accueil) n'ouvre plus le menu de l'éditeur d'Obsidian (Formater, Paragraphe, Couper, Coller),
  // sans effet sur ces éléments. L'élément le plus proche qui a un menu (propriété __portulanMenu, une fonction qui rend
  // un menu, ou null) le donne : ligne d'une note (Journal, Idées, Récents de l'Accueil), d'un document ou d'un jalon,
  // lien ou colonne du tableau de bord. Un lien vers une note : le menu de la note (menuNote); une adresse web : Ouvrir,
  // Ouvrir sur le Web (lien Teams ouvert dans l'application), Copier l'adresse. Ailleurs : aucun menu, sauf Copier quand
  // du texte y est sélectionné. Apple, Human Interface Guidelines, « Context menus » : les commandes les plus probables
  // pour l'élément, peu nombreuses, offertes partout de la même façon et aussi ailleurs dans l'interface; celles qui
  // détruisent à la fin; une commande sans effet est masquée, pas grisée. Primer, « Action menu » : un menu peut s'ouvrir
  // d'un clic droit sur un élément de liste. Titre gris et × comme les autres menus de Portulan (titreContexte).
  // Écouteur menuContextuel, posé sur chaque zone de Portulan (lot avC91) : les processeurs des blocs « portulan » et
  // « portulan-recu », le tableau de bord et l'Accueil, en bouillonnement, comme les lignes du Journal (ligneFichier) :
  // il arrête le clic droit avant l'éditeur seulement. Du lot avC89 au lot avC90, un écouteur de la fenêtre, en capture,
  // arrêtait l'évènement avant tous les écouteurs d'Obsidian : après un clic droit, chaque clic suivant agissait comme
  // un clic droit. Son nom, window.__portulanMenusContextuels, est retiré s'il reste (window.__portulanMenus est le
  // drapeau du modèle « Démarrage — modifier une propriété »).
  const copierTexte = (t, message) => navigator.clipboard.writeText(t).then(() => avis(message, 3000), e => avis("copie impossible : " + e.message, 6000));
  const menuAdresse = (url, titre = "", m = nouveauMenu()) => {
    if (titre) titreContexte(m, titre);
    m.addItem(i => i.setSection("open").setTitle("Ouvrir").setIcon(IC.ouvrir).onClick(() => ouvrirLien(url)));
    if (teamsEnApplication(url)) m.addItem(i => i.setSection("open").setTitle("Ouvrir sur le Web").setIcon(IC.web).onClick(() => window.open(url)));
    m.addItem(i => i.setSection("open").setTitle("Copier l'adresse").setIcon(IC.copier).onClick(() => copierTexte(url, "adresse copiée.")));
    return m;
  };
  if (typeof window.__portulanMenusContextuels === "function") window.removeEventListener("contextmenu", window.__portulanMenusContextuels, true);
  delete window.__portulanMenusContextuels;
  const menuContextuel = e => {
    const zone = e.currentTarget;
    if (!zone?.contains) return;
    e.preventDefault();
    e.stopPropagation();
    let m = null;
    for (let x = e.target; x && x !== zone.parentElement; x = x.parentElement) {
      if (typeof x.__portulanMenu === "function") { m = x.__portulanMenu(e); break; }
      if (x.matches?.("a.internal-link")) {
        const lien = x.getAttribute("data-href") || x.getAttribute("href") || "";
        const n = trouver(lien) || app.metadataCache.getFirstLinkpathDest((OBS.getLinkpath || (s => s))(lien), app.workspace.getActiveFile()?.path || "");
        m = n instanceof OBS.TFile ? menuNote(n) : null;
        break;
      }
      const url = x.matches?.("a.external-link") ? x.getAttribute("href") || "" : "";
      if (/^[a-z][\w+.-]*:/i.test(url)) { m = menuAdresse(url, x.textContent.trim()); break; }
    }
    if (!m) {
      const sel = (zone.ownerDocument?.defaultView || window).getSelection?.(), t = sel ? String(sel) : "";
      if (t.trim() && sel.anchorNode && zone.contains(sel.anchorNode)) {
        m = nouveauMenu();
        titreContexte(m, "Texte sélectionné");
        m.addItem(i => i.setSection("action").setTitle("Copier").setIcon(IC.copier).onClick(() => copierTexte(t, "texte copié.")));
      }
    }
    if (m) m.showAtMouseEvent(e);
  };
  const titreEntree = i => { try { return nfc(String(i?.titleEl?.getText?.() ?? "")).replace(/…/g, "...").trim(); } catch (e) { return ""; } };
  const entreeRetiree = i => MENU_RETIREES.has(titreEntree(i)) || /^view\.linked(\.|$)/.test(String(i?.section ?? ""));
  // Entrée « Supprimer » déjà présente : titre d'Obsidian en français ou en anglais.
  const entreeSupprimer = i => /^(Supprimer|Delete)\b/.test(titreEntree(i));
  const ajouterSupprimer = menu => {
    const f = menu.__portulanSupprimer;
    if (!(f instanceof OBS.TFile) || !Array.isArray(menu.items) || menu.items.some(entreeSupprimer)) return;
    menu.addItem(i => {
      i.setSection("danger").setTitle("Supprimer").setIcon(IC.supprimer).onClick(() => app.fileManager.promptForDeletion(f));
      if (typeof i.setWarning === "function") i.setWarning(true);
    });
  };
  {
    const proto = OBS.Menu?.prototype, montrer = proto?.showAtPosition;
    if (typeof montrer === "function" && !montrer.portulan) {
      const g = function (...a) {
        try { ajouterSupprimer(this); } catch (e) { /* structure changée : pas d'entrée Supprimer */ }
        try { if (Array.isArray(this.items)) this.items = this.items.filter(i => !entreeRetiree(i)); } catch (e) { /* structure changée */ }
        return montrer.apply(this, a);
      };
      g.portulan = true;
      proto.showAtPosition = g;
    }
  }
  {
    // Fenêtre de suppression d'Obsidian (2026-11-29) : le nom du fichier passe dans le
    // titre, la question disparaît, « Le fichier sera déplacé… » et « Ne plus demander ». Ces textes viennent de la
    // traduction française d'Obsidian (i18next, espace « default », clés dialogue.*, lues dans 1.15.1). Portulan les remplace
    // le temps que promptForDeletion construise la fenêtre (avant son premier await), puis remet ceux d'Obsidian. En
    // français seulement; si la structure change, la fenêtre d'Obsidian reste telle quelle. Le paragraphe vidé est masqué
    // par github-primer.css.
    const fm = app.fileManager, supprimer = fm?.promptForDeletion, i18n = window.i18next;
    if (typeof supprimer === "function" && !supprimer.portulan && typeof i18n?.addResource === "function") {
      const g = function (f, ...a) {
        const langue = String(i18n.language || "");
        if (!/^fr\b/.test(langue) || !f?.name) return supprimer.call(this, f, ...a);
        const sujet = f instanceof OBS.TFolder ? "Le dossier" : "Le fichier", nom = "«\u00a0" + f.name + "\u00a0»";
        const textes = {
          "label-delete-file": "Supprimer " + nom,
          "label-delete-folder": "Supprimer " + nom,
          "label-confirm-deletion": "",
          "label-move-to-system-trash": sujet + " sera déplacé dans la corbeille du système.",
          "label-move-to-vault-trash": sujet + " sera déplacé dans la corbeille d'Obsidian, le dossier caché «\u00a0.trash\u00a0» du coffre.",
          "label-do-not-ask-again": "Ne plus demander",
        };
        const avant = {};
        try {
          for (const [k, x] of Object.entries(textes)) {
            const v = i18n.getResource(langue, "default", "dialogue." + k);
            if (typeof v !== "string") continue;   // clé absente : texte d'Obsidian
            avant[k] = v;
            i18n.addResource(langue, "default", "dialogue." + k, x);
          }
        } catch (e) { /* structure changée */ }
        try { return supprimer.call(this, f, ...a); }
        finally { try { for (const [k, v] of Object.entries(avant)) i18n.addResource(langue, "default", "dialogue." + k, v); } catch (e) {} }
      };
      g.portulan = true;
      fm.promptForDeletion = g;
    }
  }
  {
    // Commande « Ajouter une propriété de fichier » (markdown:add-metadata-property, raccourci ⌘ ;, lue dans 1.15.1)
    // désactivée dans une note à classer (2026-11-29 : bloquer toutes les portes) : le modèle du dossier PARA
    // remplacerait les propriétés ajoutées au classement. Commande absente ou changée : rien ne change.
    const cmd = app.commands?.commands?.["markdown:add-metadata-property"], cb = cmd?.checkCallback;
    if (typeof cb === "function" && !cb.portulan) {
      const g = function (verif) {
        const f = app.workspace.getActiveFile();
        if (f && [TYPE_A_CLASSER, TYPE_DUO, TYPE_REUNION].includes(texte(app.metadataCache.getFileCache(f)?.frontmatter?.type))) return false;   // duo et réunion : 2026-11-30
        return cb.call(this, verif);
      };
      g.portulan = true;
      cmd.checkCallback = g;
      MODULE.register?.(() => { if (cmd.checkCallback === g) cmd.checkCallback = cb; });
    }
  }
  {
    // Notifications d'Obsidian et des modules (2026-11-29) : même disposition que celles de Portulan, pictogramme et X compris, et affichées jusqu'à ce qu'on les
    // ferme (setAutoHide de Notice ramené à 0, lu dans 1.15.1; une notification retirée par son module, hide(), part
    // toujours). Les messages de Git pendant la synchronisation automatique ne s'affichent pas, sauf les erreurs : réglages
    // disablePopups (vrai) et showErrorNotices du module Git (data.json). Un clic dans une notification la ferme. Le
    // conteneur notice-container est ajouté au corps de la page à la première notification et retiré quand il est vide :
    // un observateur du corps (enfants directs seulement) le retrouve.
    window.__portulanNotices?.forEach?.(o => o.disconnect());
    const observateurs = window.__portulanNotices = [];
    const P = OBS.Notice?.prototype, cacherApres = P?.setAutoHide;
    if (typeof cacherApres === "function" && !cacherApres.portulan) {
      const garder = function () { return cacherApres.call(this, 0); };
      garder.portulan = true;
      P.setAutoHide = garder;
      MODULE.register?.(() => { if (P.setAutoHide === garder) P.setAutoHide = cacherApres; });
    }
    // Doublons écartés (2026-11-30) : un message déjà affiché ne s'affiche pas une deuxième fois (Git sans dépôt, par
    // exemple, en envoie deux chaque minute). Hors ligne, Git 2.44 affiche un seul avis puis se tait jusqu'au retour du réseau
    // (handleNoNetworkError, lu dans son main.js) : cet avis est remplacé par un avis en français.
    const texteAvis = x => (x.querySelector(".notice-message") || x).textContent.trim();
    const decorer = n => {
      if (!estElement(n) || !n.classList.contains("notice")) return;
      const message = n.querySelector(".notice-message");
      if (message && /Going into offline mode/.test(message.textContent)) message.setText("Hors ligne. La synchronisation reprendra d'elle-même.");
      if ([...(n.parentElement?.children || [])].some(o => o !== n && o.classList.contains("notice") && texteAvis(o) === texteAvis(n))) { n.remove(); return; }
      if (n.querySelector(".portulan-avis, .portulan-avis-fermer")) return;
      n.addClass("portulan-notice-externe");
      const marque = createSpan({ cls: "portulan-avis-marque" });
      try { OBS.setIcon(marque, "portulan"); } catch (e) { /* icône absente */ }
      n.prepend(marque);
      const x = n.createEl("button", { cls: "clickable-icon portulan-avis-fermer", attr: { type: "button", "aria-label": "Fermer" } });
      try { OBS.setIcon(x, IC.fermer); } catch (e) { x.setText("×"); }
    };
    const suivis = new WeakSet();
    const suivre = c => {
      if (!estElement(c) || !c.classList.contains("notice-container") || suivis.has(c)) return;
      suivis.add(c);
      [...c.children].forEach(decorer);
      const o = new MutationObserver(ms => ms.forEach(m => m.addedNodes.forEach(decorer)));
      o.observe(c, { childList: true });
      observateurs.push(o);
    };
    // Chaque fenêtre a son conteneur d'avis (Notice, lu dans Obsidian 1.15.1) : le corps de chaque page est suivi.
    const corps = new MutationObserver(ms => ms.forEach(m => m.addedNodes.forEach(suivre)));
    observateurs.push(corps);
    surChaquePage("avis", page => {
      if (!page.body) return;   // page sans corps
      page.body.querySelectorAll(":scope > .notice-container").forEach(suivre);
      corps.observe(page.body, { childList: true });
    });
    MODULE.register?.(() => observateurs.forEach(o => o.disconnect()));
  }
  {
    // Ajouter au suivi et Ajouter un jalon (2026-11-29) : boutons de la note de projet (actionsDe) jusqu'au 2026-12-04, et
    // non plus entrées du clic droit et du menu « ⋯ ». Depuis le 2026-12-04, Ajouter au suivi n'est plus un bouton : seulement cette commande, aussi pour une
    // note de projet que le bouton ne reconnaît pas (coffre sans dossier des projets, note sans type).
    MODULE.addCommand({ id: "portulan-suivi", name: "Ajouter au suivi", checkCallback: verif => {
      const f = app.workspace.getActiveFile();
      if (!(f instanceof OBS.TFile) || f.extension !== "md" || horsNotes(f.path) || !estNoteDeProjet(f) || estSuivie(app.metadataCache.getFileCache(f))) return false;
      if (!verif) Promise.resolve(S.ajouterAuSuivi(f)).catch(e => console.error("Portulan, ajouter au suivi", e));
      return true;
    } });
    // Idées (2026-11-29) : « Ajouter une idée » au clic droit dans le texte. « Transformer en projet » est un bouton de la
    // note d'idée, sous ses propriétés (bannieresGerees), et non plus une entrée de menu.
    // Seulement avec du texte sélectionné (2026-11-29) : sans sélection, l'entrée doublait Créer → Idée.
    MODULE.registerEvent(app.workspace.on("editor-menu", (menu, ed, vue) => {
      if (!S.ideesActif() || !nfc(ed.getSelection()).trim()) return;
      enTete(menu);
      menu.addItem(i => i.setSection(SECTION_PORTULAN).setTitle("Créer une idée").setIcon(IC.ideeCreer)   // pictogramme du type (2026-12-07), comme Créer du menu Idées
        .onClick(() => S.ideeIci(ed, vue?.file).catch(e => console.error("Portulan, ajouter une idée", e))));
    }));
  }
  // Suggestions de liens et sélecteur rapide (2026-11-11) : sans les fiches du tableau ni les modèles de Templater.
  // « Fichiers exclus » d'Obsidian les retirerait aussi des bases, donc du tableau. Les deux listes sont filtrées par
  // une partie non documentée d'Obsidian (editorSuggest, QuickSwitcherModal) : si elle change, rien n'est filtré et
  // rien d'autre ne change. La recherche montre toujours ces fichiers.
  const cheminsModeles = () => {
    const s = MODULE.settings || {}, dossier = texte(s.templates_folder).replace(/^\/+|\/+$/g, "");
    return { dossier: dossier ? nfc(dossier) + "/" : "",
      fichiers: new Set([...(s.folder_templates || []).map(x => texte(x.template)), ...(s.startup_templates || [])].filter(Boolean).map(x => nfc(x.replace(/\.md$/, "") + ".md"))) };
  };
  const masque = f => {
    if (!(f instanceof OBS.TFile)) return false;
    const p = nfc(f.path), m = cheminsModeles();
    return (m.dossier && p.startsWith(m.dossier)) || m.fichiers.has(p) || app.metadataCache.getFileCache(f)?.frontmatter?.type === TYPE_FICHE;
  };
  const sansMasques = r => Array.isArray(r) ? r.filter(x => !masque(x?.file)) : r;
  const envelopper = (objet, nom) => {
    const f = objet?.[nom];
    if (typeof f !== "function" || f.portulan) return;
    const g = function (...a) { const r = f.apply(this, a); return r && typeof r.then === "function" ? r.then(sansMasques) : sansMasques(r); };
    g.portulan = true;
    objet[nom] = g;
  };
  app.workspace.onLayoutReady(() => {
    try {
      for (const s of app.workspace.editorSuggest?.suggests || []) envelopper(s, "getSuggestions");
      envelopper(app.internalPlugins?.getPluginById?.("switcher")?.instance?.QuickSwitcherModal?.prototype, "getSuggestions");
    } catch (e) { console.warn("Portulan, suggestions", e); }
  });
  // À l'ouverture d'une note, l'éditeur place le curseur au début du texte : sur le bloc ```portulan``` du
  // note du jour, qui s'affiche alors en code (2026-11-05). Le curseur est déplacé hors du bloc (S.curseurHorsBloc).
  MODULE.registerEvent(app.workspace.on("file-open", fichier => setTimeout(() => S.curseurHorsBloc(fichier), 150)));
  // Note restée ouverte au lancement d'Obsidian (2026-12-01) : elle est ouverte avant que ce script s'inscrive, et
  // « file-open » ne vient pas. Le curseur est déplacé une fois, quand la disposition est prête.
  app.workspace.onLayoutReady(() => setTimeout(() => S.curseurHorsBloc(app.workspace.getActiveFile()), 500));
  // Blocs portulan protégés (2026-11-08) : ligne d'état, Activités de la journée, note commune en lecture seule, texte reçu
  // des autres (2026-11-11). Au clavier
  // (frappe, retour arrière, suppression, couper, coller), rien ne les modifie ni ne les efface, ni les sauts de
  // ligne qui les bordent. Un déplacement de lignes qui les touche est annulé. Le reste de la note se modifie
  // normalement. Avec les flèches, le curseur passe par-dessus : le code du bloc ne s'affiche pas. Filtres de
  // CodeMirror 6 (changeFilter, transactionFilter), pris sur un éditeur ouvert : Obsidian ne les expose pas
  // autrement. Les modifications de Portulan (vault.process) ne sont pas des gestes au clavier : elles passent.
  // Texte reçu des autres (2026-11-11) : protégé de la même façon (bloc portulan-recu, quatre accents graves).
  const RE_BLOC_PORTULAN = /^(?:````portulan-recu[ \t]*\n[\s\S]*?\n````|```portulan[ \t]*\n[\s\S]*?\n```)[ \t]*$/gm;
  const blocsPortulan = doc => [...doc.toString().matchAll(RE_BLOC_PORTULAN)].map(m => [m.index, m.index + m[0].length]);
  const auClavier = tr => ["input", "delete", "move"].some(u => tr.isUserEvent(u));
  // Lecture seule (2026-11-11) : une note commune modifiable par son auteur seulement, quand l'auteur est une autre
  // personne. Son texte est remplacé à chaque réception : ce qui y serait écrit se perdrait.
  const lectureSeule = doc => {
    const e = doc.sliceString(0, Math.min(doc.length, 4000)).match(/^---\n([\s\S]*?)\n---/);
    if (!e || !/^type:[ \t]*"?note (d'équipe|commune)"?[ \t]*$/m.test(nfc(e[1]))) return false;
    const val = cle => { const m = nfc(e[1]).match(new RegExp("^" + cle + ":[ \\t]*(.*)$", "m")); return m ? m[1].trim().replace(/^"(.*)"$/, "$1") : ""; };
    const moi = reglages()?.responsable || "";
    return !estModeTous(val("modifiable_par")) && nettoyer(val("auteur")) !== moi;
  };
  const protegerBlocs = () => {
    if (S.blocsProteges === MODULE) return;
    const ES = app.workspace.getLeavesOfType("markdown").map(l => l.view?.editor?.cm).find(Boolean)?.state?.constructor;
    if (!ES?.changeFilter || !ES?.transactionFilter) return;
    S.blocsProteges = MODULE;
    MODULE.registerEditorExtension([
      // Changements au clavier : aucun dans un bloc ni dans les sauts de ligne qui le bordent. Les zones se
      // touchent quand deux blocs se suivent : elles sont alors fusionnées.
      ES.changeFilter.of(tr => {
        if (!tr.docChanged || !auClavier(tr)) return true;
        if (lectureSeule(tr.startState.doc)) return false;
        const n = tr.startState.doc.length, zones = [];
        for (const [a, b] of blocsPortulan(tr.startState.doc)) {
          const d = Math.max(a - 1, 0), fin = Math.min(b + 1, n);
          if (zones.length && d <= zones[zones.length - 1]) zones[zones.length - 1] = Math.max(zones[zones.length - 1], fin);
          else zones.push(d, fin);
        }
        if (!zones.length) return true;
        // Déplacement (ligne, glisser-déposer) qui touche un bloc : annulé en entier, sinon la ligne déplacée
        // serait effacée sans être réinsérée.
        if (tr.isUserEvent("move")) {
          let touche = false;
          tr.changes.iterChanges((du, au) => {
            for (let i = 0; i < zones.length; i += 2)
              if (du === au ? du > zones[i] && du < zones[i + 1] : du < zones[i + 1] && au > zones[i]) touche = true;
          });
          return !touche;
        }
        return zones;
      }),
      // Curseur : par-dessus le bloc, dans le sens du déplacement. Juste sous les propriétés, il reste en place.
      ES.transactionFilter.of(tr => {
        if (!tr.selection || tr.docChanged || tr.selection.ranges.length > 1 || !tr.selection.main.empty) return tr;
        const doc = tr.newDoc, h = tr.selection.main.head, avant = tr.startState.selection.main.head;
        const bloc = blocsPortulan(doc).find(([a, b]) => h >= a && h <= b);
        if (!bloc) return tr;
        const [a, b] = bloc;
        if (avant > b) {
          const entete = (doc.sliceString(0, a).match(/^---\n[\s\S]*?\n---\n$/) || [""])[0].length;
          return [tr, { selection: a > entete ? { anchor: a - 1 } : tr.startState.selection }];
        }
        return b < doc.length ? [tr, { selection: { anchor: b + 1 } }] : tr;
      })
    ]);
    app.workspace.updateOptions();
  };
  MODULE.registerEvent(app.workspace.on("file-open", () => setTimeout(protegerBlocs, 0)));
  app.workspace.onLayoutReady(() => setTimeout(protegerBlocs, 0));
  // Bloc reçu (2026-11-06) : boîte en lecture seule, nom et date en tête, texte rendu en Markdown.
  // Le clic ne passe pas à l'éditeur : le bloc ne s'ouvre pas en code et ne se modifie pas.
  MODULE.registerMarkdownCodeBlockProcessor("portulan-recu", (source, el, ctx) => {
    for (const t of ["mousedown", "pointerdown", "mouseup", "click"]) el.addEventListener(t, e => e.stopPropagation());
    el.addEventListener("contextmenu", e => menuContextuel(e));   // menus contextuels (2026-12-07, lot avC91)
    const [tete, ...reste] = source.split("\n");
    const boite = el.createDiv({ cls: "portulan-recu" });
    const entete = boite.createDiv({ cls: "portulan-recu-entete" });
    // Le nom seul, en gris (2026-11-06); point bleu si ce bloc a changé depuis la dernière visite.
    const nom = tete.split(" · ")[0].trim();
    entete.createSpan({ text: prenom(nom), cls: "portulan-recu-nom" });
    const info = ctx.getSectionInfo(el);
    let titre = "";
    if (info) for (const l of info.text.split("\n").slice(0, info.lineStart)) { const m = l.match(/^## (.+)$/); if (m) titre = m[1].trim(); }
    if ((lireSectionsNouvelles()[ctx.sourcePath] || []).includes(titre + "|" + nom)) entete.createSpan({ cls: "portulan-recu-point", attr: { title: "Modifié depuis votre dernière visite", "aria-label": "Modifié depuis votre dernière visite" } });
    const corps = boite.createDiv({ cls: "portulan-recu-corps" });
    const enfant = new OBS.MarkdownRenderChild(corps);
    ctx.addChild(enfant);
    OBS.MarkdownRenderer.render(app, reste.join("\n"), corps, ctx.sourcePath, enfant);
  });
  // Blocs Avancement et Documents (2026-12-05) : une ligne par élément, comme la page Journal (36 px, icône grise, texte,
  // détail gris aligné à droite), pictogrammes d'Octicons. Avancement, aux couleurs de StateLabel de Primer (2026-12-05) :
  // issue-closed violet pour un jalon atteint, issue-opened vert pour le prochain, circle gris pour les suivants; date à droite;
  // un clic ouvre la fenêtre Avancement d'un projet en cours. Documents : file, titre, description à
  // droite; un clic ouvre l'adresse, montrée au survol.
  // Liens dans le texte d'une ligne (2026-12-06) : [[Note]], [[Note|Alias]] et [Texte](adresse) deviennent des liens;
  // un clic ouvre la note (⌘ : nouvel onglet) ou l'adresse, sans ouvrir la fenêtre de la ligne.
  const texteAvecLiens = (parent, t, source) => {
    const re = /\[\[([^\]|]+)(?:\|([^\]]+))?\]\]|\[([^\]]+)\]\(([^)\s]+)\)/g;
    let i = 0, m;
    while ((m = re.exec(t))) {
      if (m.index > i) parent.appendText(t.slice(i, m.index));
      const cible = m[1] ? m[1].trim() : "", url = m[4] || "";
      const a = parent.createEl("a", { text: cible ? (m[2] || cible.replace(/#.*$/, "").split("/").pop()) : m[3],
        cls: cible ? "internal-link" : "external-link", attr: { href: cible || url, ...(cible ? { "data-href": cible } : {}) } });
      a.addEventListener("click", e => {
        e.preventDefault(); e.stopPropagation();
        if (cible) app.workspace.openLinkText(cible, source || "", !!(e.metaKey || e.ctrlKey)); else ouvrirAdresse(url, e);
      });
      i = re.lastIndex;
    }
    if (i < t.length) parent.appendText(t.slice(i));
  };
  const ligneBloc = (racine, icone, nom, meta, action, titre = "", source = null, etiquette = "") => {
    const r = racine.createDiv({ cls: "portulan-journal-ligne", attr: { role: "link", tabindex: "0", ...(titre ? { title: titre } : {}) } });
    OBS.setIcon(r.createSpan({ cls: "portulan-journal-icone" }), icone);
    const s = r.createSpan({ cls: "portulan-journal-nom" });
    if (source !== null) texteAvecLiens(s, nom, source); else s.setText(nom);
    // Étiquette après le nom (2026-12-08) : le type d'un document (Label de Primer); le nom ne pousse plus le détail à droite.
    if (etiquette) { r.addClass("portulan-avec-etiquette"); r.createSpan({ cls: "portulan-etiquette-type", text: etiquette }); }
    // Détail à droite (2026-12-07) : ses liens aussi, avec une source (description d'un document).
    if (meta) { const d = r.createSpan({ cls: "portulan-journal-meta" }); if (source !== null) texteAvecLiens(d, meta, source); else d.setText(meta); }
    if (action) {
      r.addEventListener("click", action);
      r.addEventListener("keydown", e => { if (e.key === "Enter") { e.preventDefault(); action(e); } });
    } else r.addClass("portulan-bloc-inerte");
    return r;
  };
  // Menu d'un jalon (2026-12-07, option A) : au clic droit d'une ligne du bloc Avancement. Terminer (jalon courant),
  // Rouvrir (jalon complété), Modifier (la fenêtre Avancement, ce jalon en modification), puis Retirer, en rouge, à la fin.
  // Seulement quand l'action Avancement est offerte (projet actif, ni terminé ni annulé); sinon, aucun menu.
  const menuJalon = (f, j, courant) => {
    if (!(f instanceof OBS.TFile) || !actionsDe(f).some(a => a.titre === "Avancement")) return null;
    const m = nouveauMenu(), cle = cleDeJalon(j), erreur = e => console.error("Portulan, avancement", e);
    titreContexte(m, texteJalon(j.jalon));
    if (courant) m.addItem(i => i.setSection("action").setTitle("Terminer").setIcon(IC.ok).onClick(() => S.terminerJalon(f, cle).catch(erreur)));
    if (j.fait) m.addItem(i => i.setSection("action").setTitle("Rouvrir").setIcon(IC.rouvrir).onClick(() => S.rouvrirJalon(f, cle).catch(erreur)));
    m.addItem(i => i.setSection("action").setTitle("Modifier").setIcon(IC.modifier).onClick(() => S.avancement(f, "", cle).catch(erreur)));
    m.addItem(i => {
      i.setSection("danger").setTitle("Retirer").setIcon(IC.supprimer).onClick(() => S.retirerJalon(f, cle).catch(erreur));
      if (typeof i.setWarning === "function") i.setWarning(true);
    });
    return m;
  };
  // Jalons atteints repliés (2026-12-06) : au bas de la liste, sous « Complétés (n) », comme dans la fenêtre Avancement; un
  // clic sur ce titre les déplie. L'état déplié est gardé pour chaque note jusqu'au redémarrage.
  const avancementDeplie = new Set();
  const blocAvancement = (el, f, lignes) => {
    const racine = el.createDiv({ cls: "portulan-bloc-liste" });
    const jalons = trierJalons(lignes.filter(x => x.trim()).map(lireJalon).filter(j => j.jalon));
    if (!jalons.length) return racine.createDiv({ cls: "portulan-journal-vide", text: "Aucun jalon." });
    const action = estProjetActif(f) ? () => S.avancement(f).catch(e => console.error("Portulan, avancement", e)) : null;
    const aVenir = jalons.filter(j => !j.fait), faits = jalons.filter(j => j.fait), chemin = f?.path || "";
    for (const j of aVenir) {
      const r = ligneBloc(racine, j === aVenir[0] ? IC.prochain : IC.aVenir, j.jalon, j.date, action, "", chemin);
      r.__portulanMenu = () => menuJalon(f, j, j === aVenir[0]);
      r.querySelector(".portulan-journal-icone")?.addClass(j === aVenir[0] ? "portulan-bloc-open" : "portulan-bloc-neutre");
    }
    if (!aVenir.length) racine.createDiv({ cls: "portulan-journal-vide", text: "Aucun jalon à venir." });
    if (!faits.length) return;
    const deplie = avancementDeplie.has(chemin);
    const bascule = racine.createEl("button", { cls: "portulan-bloc-bascule", text: (faits.length > 1 ? "Complétés" : "Complété") + " (" + faits.length + ")",
      attr: { type: "button", "aria-expanded": String(deplie) } });
    const lf = racine.createDiv({ cls: "portulan-bloc-faits" });
    for (const j of faits) {
      const r = ligneBloc(lf, IC.fait, j.jalon, j.date, action, "", chemin);
      r.querySelector(".portulan-journal-icone")?.addClass("portulan-bloc-done");
      r.__portulanMenu = () => menuJalon(f, j, false);
    }
    lf.toggle(deplie);
    bascule.addEventListener("click", () => {
      const o = !lf.isShown();
      lf.toggle(o); bascule.setAttr("aria-expanded", String(o));
      if (o) avancementDeplie.add(chemin); else avancementDeplie.delete(chemin);
    });
  };
  // Document de son OneDrive (2026-12-07, choix A) : un clic ouvre le fichier synchronisé sur l'ordinateur dans son
  // application par défaut (shell.openPath d'Electron : « Open the given file in the desktop's default manner »), par exemple
  // un .drawio dans draw.io; ses modifications s'enregistrent dans OneDrive. Reconnu quand l'adresse commence comme
  // adresse_onedrive des Réglages (même serveur, même « /personal/<compte>/Documents », quelle que soit la lettre du lien :
  // « :f: », « :w: », « :p: »…) : le reste du chemin, décodé, est cherché dans dossier_onedrive (S.dossierOneDrive). Un lien
  // de partage sans chemin (« /:wb:/g/… »), une adresse d'un autre compte ou un fichier absent de l'ordinateur s'ouvrent
  // comme avant, dans le navigateur. Option-clic (Alt) : toujours la version web. Une adresse file:// s'ouvre aussi par
  // shell.openPath. La note garde l'adresse web : elle sert ailleurs (Windows, téléphone, collègues).
  const cheminOneDrive = u => {
    try {
      const x = new URL(texte(u));
      return { hote: x.hostname.toLowerCase(), chemin: decodeURIComponent(x.pathname).replace(/^\/:[a-z]+:\/[a-z](?=\/)/i, "").replace(/\/+$/, "") };
    } catch (e) { return null; }
  };
  const fichierLocal = adresse => {
    if (!nodeRequire) return null;
    const fs = nodeRequire("fs"), path = nodeRequire("path");
    try {
      if (/^file:\/\//i.test(adresse)) { const p = nodeRequire("url").fileURLToPath(adresse); return fs.existsSync(p) ? p : null; }
      const racine = S.dossierOneDrive(), base = cheminOneDrive(fmReglages().adresse_onedrive), doc = cheminOneDrive(adresse);
      if (!racine || !base || !doc || doc.hote !== base.hote || !nfc(doc.chemin).toLowerCase().startsWith(nfc(base.chemin).toLowerCase() + "/")) return null;
      const parties = doc.chemin.slice(base.chemin.length + 1).split("/").filter(Boolean);
      if (!parties.length || parties.some(x => x === ".." || x === ".")) return null;
      const p = path.join(racine, ...parties);
      return fs.existsSync(p) ? p : null;
    } catch (e) { return null; }
  };
  const ouvrirDocument = async (adresse, e) => {
    const local = e?.altKey ? null : fichierLocal(adresse);
    if (local) {
      const erreur = await nodeRequire("electron").shell.openPath(local).catch(err => err.message);
      if (!erreur) return;
      console.warn("Portulan, ouverture du fichier local", local, erreur);
    }
    if (/^file:\/\//i.test(adresse)) { avis("fichier introuvable sur cet ordinateur : « " + decoder(adresse).replace(/^.*\//, "") + " ».", 8000); return; }
    ouvrirAdresse(adresse, e);
  };
  // Menu d'un document (2026-12-07, option A) : au clic droit d'une ligne du bloc Documents. Ouvrir (comme le clic), Ouvrir
  // sur le Web (seulement si le clic ouvre une application : document OneDrive synchronisé, lien Teams), Copier l'adresse;
  // puis, si l'action Documents est offerte, Monter, Descendre et Mettre en tête (2026-12-08, selon le rang du document dans
  // la liste), Modifier (la fenêtre Documents, ce document en modification) et Retirer, en rouge, à la fin.
  const menuDocument = (f, titre, adresse, rang = -1, total = 0) => {
    const m = nouveauMenu();
    titreContexte(m, titre.replace(/\\([\[\]])/g, "$1"));
    m.addItem(i => i.setSection("open").setTitle("Ouvrir").setIcon(IC.ouvrir).onClick(() => ouvrirDocument(adresse, null)));
    if (/^https?:\/\//i.test(adresse) && (fichierLocal(adresse) || teamsEnApplication(adresse)))
      m.addItem(i => i.setSection("open").setTitle("Ouvrir sur le Web").setIcon(IC.web).onClick(() => window.open(adresse)));
    m.addItem(i => i.setSection("open").setTitle("Copier l'adresse").setIcon(IC.copier).onClick(() => copierTexte(adresse, "adresse copiée.")));
    if (f instanceof OBS.TFile && actionsDe(f).some(a => a.titre === "Documents")) {
      const cle = cleDocument(titre, adresse), erreur = e => console.error("Portulan, documents", e);
      if (rang > 0) m.addItem(i => i.setSection("ordre").setTitle("Monter").setIcon(IC.monter).onClick(() => S.deplacerDocument(f, cle, -1).catch(erreur)));
      if (rang >= 0 && rang < total - 1) m.addItem(i => i.setSection("ordre").setTitle("Descendre").setIcon(IC.descendre).onClick(() => S.deplacerDocument(f, cle, 1).catch(erreur)));
      if (rang > 1) m.addItem(i => i.setSection("ordre").setTitle("Mettre en tête").setIcon(IC.enTete).onClick(() => S.deplacerDocument(f, cle, "tete").catch(erreur)));
      m.addItem(i => i.setSection("action").setTitle("Modifier").setIcon(IC.modifier).onClick(() => S.ajouterDocument(f, cle).catch(erreur)));
      m.addItem(i => {
        i.setSection("danger").setTitle("Retirer").setIcon(IC.supprimer).onClick(() => S.retirerDocument(f, cle).catch(erreur));
        if (typeof i.setWarning === "function") i.setWarning(true);
      });
    }
    return m;
  };
  const blocDocuments = (el, lignes, source = "") => {
    const racine = el.createDiv({ cls: "portulan-bloc-liste" });
    const docs = lignes.map(x => x.trim().match(RE_DOCUMENT)).filter(Boolean);
    if (!docs.length) return racine.createDiv({ cls: "portulan-journal-vide", text: "Aucun document." });
    // Glisser dans la note (2026-12-08, ajout à l'option A; glisserPourOrdonner depuis avC122) : la poignée paraît au survol
    // d'un document, à gauche; l'ordre s'écrit au relâchement (S.ordonnerDocuments). Seulement si l'action Documents est
    // offerte, comme Modifier et Retirer, et à partir de deux documents.
    const note = trouver(source);
    const ordonnable = docs.length > 1 && note instanceof OBS.TFile && actionsDe(note).some(a => a.titre === "Documents");
    if (ordonnable) racine.addClass("portulan-documents-ordonnables");
    docs.forEach((m, rang) => {
      const type = typeDocument(m[2]);   // pictogramme et étiquette du type (2026-12-08, option C)
      const r = ligneBloc(racine, type.icone, m[1].replace(/\\([\[\]])/g, "$1"), m[3].trim(), e => ouvrirDocument(m[2], e), decoder(m[2]), source, type.libelle);
      r.__portulanMenu = () => menuDocument(trouver(source), m[1], m[2], rang, docs.length);
      if (!ordonnable) return;
      r.__portulanCle = cleDocument(m[1], m[2]);
      const poignee = r.createSpan({ cls: "portulan-documents-poignee", attr: { "aria-hidden": "true" } });
      OBS.setIcon(poignee, IC.poignee);
      poignee.addEventListener("click", e => { e.preventDefault(); e.stopPropagation(); });   // la poignée n'ouvre pas le document
      glisserPourOrdonner(racine, poignee, r, { deposer: ordre => S.ordonnerDocuments(note, ordre.map(x => x.__portulanCle))
        .catch(err => console.error("Portulan, ordre des documents", err)) });
    });
  };
  // Bloc ```portulan``` : « créer » (note du jour), « partager » (rencontre en duo), « synchroniser » (Réglages
  // d'avant le 2026-11-29, encore reconnu : la note Réglages d'un coffre est conservée à la mise à jour).
  MODULE.registerMarkdownCodeBlockProcessor("portulan", (source, el, ctx) => {
    // En mode d'édition (aperçu en direct), un clic dans le bloc déplace le curseur de l'éditeur, qui
    // affiche alors le code au lieu des boutons (2026-11-05). Le clic reste aux boutons et aux liens.
    for (const t of ["mousedown", "pointerdown", "mouseup", "click"]) el.addEventListener(t, e => e.stopPropagation());
    el.addEventListener("contextmenu", e => menuContextuel(e));   // menus contextuels (2026-12-07, lot avC91)
    const bouton = (parent, libelle, action) => { const b = parent.createEl("button", { text: libelle, cls: "portulan-bouton" }); b.onclick = action; return b; };
    const f = trouver(ctx.sourcePath);
    // Avancement et Documents (2026-12-05) : la première ligne nomme le bloc, les suivantes sont ses données.
    const lignesBloc = source.split("\n"), premiere = lignesBloc.findIndex(x => x.trim());
    const genreBloc = premiere < 0 ? "" : nfc(lignesBloc[premiere].trim());
    if (genreBloc === "avancement") return blocAvancement(el, f, lignesBloc.slice(premiere + 1));
    if (genreBloc === "documents") return blocDocuments(el, lignesBloc.slice(premiere + 1), ctx.sourcePath || "");
    for (const ligne of source.split("\n").map(x => nfc(x.trim())).filter(Boolean)) {
      if (ligne === "créer") blocCreer(el, ctx);
      else if (ligne === "raccourcis") blocRaccourcis(el);
      else if (ligne === "journal") blocJournal(el, ctx);
      else if (ligne === "idées") blocIdees(el, ctx);
      else if (ligne === "mise à jour") blocMiseAJour(el);   // journal des modifications (2026-12-06)
      else if (/^importée \d{4}-\d{2}-\d{2} .+/.test(ligne)) {
        // Bannière de provenance (2026-11-27) : verte (Banner de Primer, variante Success), avec un ×.
        // Le × la retire et inscrit la provenance dans l'historique, à la date de l'import.
        const [, jourImport, nomFichier] = ligne.match(/^importée (\d{4}-\d{2}-\d{2}) (.+)$/);
        const b = el.createDiv({ cls: "portulan-banniere portulan-banniere-succes" });
        OBS.setIcon(b.createSpan({ cls: "portulan-banniere-icone" }), IC.ok);
        b.createDiv({ cls: "portulan-banniere-corps", text: "Fiche importée le " + jourImport + " de « " + nomFichier + " »." });
        const x = b.createEl("button", { cls: "portulan-banniere-fermer", attr: { type: "button", "aria-label": "Fermer" } });
        OBS.setIcon(x, IC.fermer);
        x.onclick = () => {
          if (!(f instanceof OBS.TFile)) return;
          const re = new RegExp("^```portulan\\n" + ligne.replace(/[.*+?^${}()|[\]\\]/g, "\\$&") + "\\n```\\n?", "m");
          app.vault.process(f, c => re.test(c) ? avecJalon(c.replace(re, ""), "importée de « " + nomFichier + " »", jourImport) : c)
            .catch(e => console.warn("Portulan, bannière d'import", e));
        };
      }
      else if (ligne === "à vérifier" || ligne === "à vérifier nom" || ligne === "autre source") {
        // Bannières (2026-11-27), d'après Banner de Primer, variante Warning (« Alerts users to potential issues »).
        // « à vérifier » : fiche de contact créée par Portulan, avec un × qui retire la bannière. « autre source » :
        // ressource d'une autre source, sans ×; masquée quand evaluation vaut Vérifié.
        const enfant = new OBS.MarkdownRenderChild(el);
        ctx.addChild(enfant);
        const rendre = () => {
          el.empty();
          const fm = f instanceof OBS.TFile ? app.metadataCache.getFileCache(f)?.frontmatter || {} : {};
          const autre = ligne === "autre source";
          if (autre && nfc(texte(fm.evaluation)) === "Vérifié") return;
          const b = el.createDiv({ cls: "portulan-banniere" });
          OBS.setIcon(b.createSpan({ cls: "portulan-banniere-icone" }), IC.attention);
          const corps = b.createDiv({ cls: "portulan-banniere-corps" });
          corps.createDiv({ cls: "portulan-banniere-titre", text: autre ? "Contenu d'une autre source" : "À vérifier" });
          const t = corps.createDiv();
          OBS.MarkdownRenderer.render(app, autre ? TEXTE_AUTRE_SOURCE : ligne === "à vérifier nom" ? TEXTE_A_VERIFIER_NOM : TEXTE_A_VERIFIER, t, ctx.sourcePath, enfant);
          if (autre) return;
          const x = b.createEl("button", { cls: "portulan-banniere-fermer", attr: { type: "button", "aria-label": "Fermer : fiche vérifiée" } });
          OBS.setIcon(x, IC.fermer);
          x.onclick = () => {
            if (!(f instanceof OBS.TFile)) return;
            const re = ligne === "à vérifier nom" ? /^```portulan\nà vérifier nom\n```\n?/m : RE_BLOC_A_VERIFIER;
            app.vault.process(f, c => re.test(c) ? avecJalon(c.replace(re, ""), "fiche vérifiée") : c)
              .catch(e => console.warn("Portulan, fiche vérifiée", e));
          };
        };
        rendre();
        if (ligne === "autre source") enfant.registerEvent(app.metadataCache.on("changed", fichier => { if (fichier === f) rendre(); }));
      }
      else if (ligne === "partager") {
        // Ligne d'état seulement (« Partagée avec … »), juste sous les propriétés; elle se met à jour quand
        // les collaborateurs changent. Le partage est automatique (2026-11-07).
        el.addClass("portulan-partager");
        const rendre = () => {
          el.empty();
          const fm = f instanceof OBS.TFile ? app.metadataCache.getFileCache(f)?.frontmatter || {} : {};
          const e = etatPartage(reglages(), f, fm);
          el.toggleClass("portulan-vide", !e);
          if (!e) return;
          const ligneEtat = el.createDiv({ cls: "portulan-etat" });
          OBS.setIcon(ligneEtat.createSpan({ cls: "portulan-etat-icone" }), e.icone);
          const ajouter = (t, i) => { if (i) ligneEtat.createSpan({ text: "·", cls: "portulan-point" }); ligneEtat.createSpan({ text: t }); };
          e.parties.forEach(ajouter);
          // Membres dont la version de Portulan ne publie pas encore de clé : ils recevront la note plus tard.
          if (e.autres?.length) clesPubliques().then(cles => {
            const sans = e.autres.filter(m => !cles[m]);
            if (sans.length) ajouter(enListe(sans) + (sans.length > 1 ? " ne disposent pas encore d'un accès" : " ne dispose pas encore d'un accès"), 1);
          }).catch(() => {});
        };
        rendre();
        const enfant = new OBS.MarkdownRenderChild(el);
        enfant.registerEvent(app.metadataCache.on("changed", fichier => { if (fichier === f) rendre(); }));
        ctx.addChild(enfant);
      } else if (ligne.startsWith("commune ") || ligne.startsWith("équipe ")) {
        // Note commune gérée par une seule personne (2026-11-08) : son texte, en lecture seule et à jour.
        el.addClass("portulan-partie");
        const chemin = DOSSIER_EQUIPE + "/" + ligne.slice(ligne.indexOf(" ") + 1) + ".json";
        const enfant = new OBS.MarkdownRenderChild(el);
        ctx.addChild(enfant);
        const rendre = async () => {
          let t = "";
          try { t = JSON.parse(await app.vault.adapter.read(chemin)).texte || ""; } catch (e) { t = ""; }
          el.empty();
          await OBS.MarkdownRenderer.render(app, assainir(t), el, ctx.sourcePath, enfant);
        };
        rendre();
        enfant.registerEvent(app.vault.on("modify", fichier => { if (nfc(fichier.path) === nfc(chemin)) rendre(); }));
      } else if (ligne.startsWith("partie ")) {
        // Partie d'une réunion RCS (2026-11-07) : le texte de la personne, sous son nom, en lecture seule et à jour.
        el.addClass("portulan-partie");
        const jour = dateISO(f instanceof OBS.TFile ? app.metadataCache.getFileCache(f)?.frontmatter?.date : "");
        const cible = () => trouver(DOSSIER_DEPOT + "/" + DOSSIER_REUNIONS + "/" + jour + "/" + ligne.slice(7) + ".md");
        const enfant = new OBS.MarkdownRenderChild(el);
        ctx.addChild(enfant);
        const rendre = async () => {
          const p = cible();
          const t = (p instanceof OBS.TFile ? await corpsPartie(p) : "")
            .replace(/^(#{1,4}) /gm, (m, h) => "#".repeat(h.length + 2) + " ")   // sous le titre de la personne
            .replace(/^[ \t]*[-*+][ \t]*$/gm, "").replace(/\n{3,}/g, "\n\n")   // puces vides retirées
            .replace(/\n*^#+ Autres points\s*$(?![\s\S])/m, "");   // « Autres points » vide : retiré
          el.empty();
          await OBS.MarkdownRenderer.render(app, t, el, p instanceof OBS.TFile ? p.path : ctx.sourcePath, enfant);
        };
        rendre();
        enfant.registerEvent(app.metadataCache.on("changed", fichier => { if (fichier === cible()) rendre(); }));
      } else if (ligne === "synchroniser" || ligne === "resynchroniser") {
        const zone = el.createDiv({ cls: "portulan-ligne" });
        const res = el.createEl("p", { text: lireMemoire("portulan.resynchro") || "", cls: "portulan-resultat" });
        bouton(zone, "Synchroniser", async () => { res.setText("Synchronisation en cours…"); await S.resynchroniser(res); });
      }
    }
  });
}



S.version = "2026-11-05";
-%>
