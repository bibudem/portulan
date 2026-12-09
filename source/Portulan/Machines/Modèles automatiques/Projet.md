<%*
/* ------------------------------------------------------------------ *
 * Modèle : Projet (Portulan)
 * Une seule fenêtre (2026-11-08), dessinée par Portulan : nom, état, priorité,
 * responsable, dossier de rattachement, collaborateurs RCS, bibliothécaire
 * disciplinaire, volet, secteur, Stats RCS. Le modèle écrit ensuite l'entête,
 * avec la case metadonnees_partagees cochée : toute note de projet alimente le
 * tableau de suivi. Annuler : la note est mise à la corbeille.
 * La configuration minimale en dérive le modèle « Projet suivi ».
 * ------------------------------------------------------------------ */

// --- Formulaire (2026-11-08) -----------------------------------------
// Le menu Créer → Projet remplit le formulaire avant de créer la note. Une note créée autrement
// dans le dossier des projets l'ouvre ici.
const P = window.__suiviRCS || {};
// Case taches_actives (2026-11-12), lue directement dans Réglages depuis le 2026-11-30 : un appareil où le script de
// Portulan ne tourne pas (deuxième appareil, Templater pas encore prêt) respecte aussi le choix. Absente = cochée.
const taches = (f => !f || app.metadataCache.getFileCache(f)?.frontmatter?.taches_actives !== false)(app.vault.getAbstractFileByPath("Portulan/Réglages.md"));
const v = P.valeursProjet || (P.formulaireProjet ? await P.formulaireProjet() : null);
P.valeursProjet = null;
if (!v) { const cible = tp.config.target_file; setTimeout(() => app.fileManager.trashFile(cible).catch(() => {}), 1500); }
const p = v || {};
// Avis d'attente (2026-11-26) : la création du dossier OneDrive, du projet Things, du dossier de code, du répertoire
// GitHub et de la collection Zotero prend quelques secondes. L'avis reste affiché pendant ce travail, puis il est retiré.
// La courte pause laisse à Obsidian le temps d'afficher l'avis avant les commandes, qui bloquent l'affichage.
const avisCreation = v && p.nom ? (window.__suiviRCS?.avis || ((m, d) => new Notice(m, d)))("création du projet en cours…") : null;
if (avisCreation) await new Promise(r => setTimeout(r, 80));
if (p.nom) {
  try { await tp.file.rename(p.nom); }
  catch (e) { (window.__suiviRCS?.avis || ((m, d) => new Notice(m, d)))("Renommage impossible : " + e.message); }
}
const ligneListe = (cle, valeurs) => valeurs && valeurs.length ? cle + ":\n" + valeurs.map(x => "  - " + JSON.stringify(x)).join("\n") : cle + ":";
const ligneDossier = ligneListe("dossier", p.dossier ? [p.dossier] : []);
const etat = p.etat || "À commencer";
const priorite = p.priorite ?? "";
const ligneResponsable = "responsable:" + (p.responsable ? " " + JSON.stringify(p.responsable) : "");
const ligneCollaborateurs = ligneListe("collaborateurs_rcs", p.collaborateurs_rcs);
const ligneBibliothecaire = ligneListe("bibliothecaire_disciplinaire", p.bibliothecaire_disciplinaire);
const volet = p.volet || "";
const secteur = p.secteur || "";
const statsRcs = p.stats_rcs ? "oui" : "non";

const aujourdhui = tp.date.now("YYYY-MM-DD");

// --- Dossier OneDrive et projet Things (2026-11-21) -----------------
// Fonctions de Portulan, réglées dans Réglages (dossier_onedrive, adresse_onedrive, things_actif). Le dossier OneDrive
// est créé si la fenêtre a coché « OneDrive ». Le projet Things va dans le domaine du dossier de rattachement : le
// dossier de premier niveau de « 2. Dossiers » qui contient sa note (Guide Things).
const nomProjet = v && p.nom ? p.nom : "";
const adresseDocuments = nomProjet && p.dossiers_en_ligne === "onedrive" && P.creerDossierDocuments
  ? (P.creerDossierDocuments("1. Projets", nomProjet) || "") : "";
const nomDossier = (p.dossier || "").replace(/^\[\[|\]\]$/g, "");
const noteDossier = nomDossier ? app.metadataCache.getFirstLinkpathDest(nomDossier, "") : null;
const domaine = noteDossier && noteDossier.path.startsWith("2. Dossiers/") ? noteDossier.path.split("/")[1] : nomDossier;
// Lien de Things vers la note (2026-12-08) : le chemin de la note, renommée plus haut, va dans les notes du projet Things.
const things = nomProjet && P.creerProjetThings ? P.creerProjetThings(nomProjet, domaine, tp.config.target_file?.path || "") : false;
// Dossier de code (2026-11-26) : case de la fenêtre « Créer un projet ». Dossier dans dossier_developer, sous la forme
// technique du nom, et répertoire GitHub privé chez github_proprietaire (Réglages).
const adresseCode = nomProjet && p.code && P.creerDossierCode ? (P.creerDossierCode(nomProjet) || "") : "";
// Collection Zotero (2026-11-26) : case de la fenêtre « Créer un projet ». Collection au nom du projet, sous « 1. Projets ».
const lienZotero = nomProjet && p.zotero && P.creerCollectionZotero ? (await P.creerCollectionZotero(nomProjet) || "") : "";
if (avisCreation) avisCreation.hide();

// --- Construction de l'entête --------------------------------------
// Ordre des propriétés (2026-11-05, principes Primer) : regroupées par sujet, deux par ligne dans
// l'affichage sur deux colonnes. Le script de Portulan termine le classement à l'ouverture de la note
// (« mois » masqué, « stats_rcs » à la fin). Garder « dossiers_en_ligne », « code », « taches » puis « creation » à la fin de la liste :
// produire_configuration.py en tire le modèle de la configuration minimale.
let entete = !v ? "type: projet" : ["type: projet",
                "metadonnees_partagees: true",
                ligneDossier,
                "objectif:",
                "etat: " + etat,
                "priorite: " + priorite,
                "echeance: " + (p.echeance ? '"' + p.echeance + '"' : ""),   // fenêtre « Créer un projet » (2026-12-01)
                "commentaire:",
                ligneResponsable,
                ligneCollaborateurs,
                ligneBibliothecaire,
                ligneListe("demandeur", p.demandeur),   // fenêtre « Créer un projet » (2026-12-01)
                "participants:",
                'volet: ' + (volet ? '"' + volet + '"' : ''),
                'secteur: ' + (secteur ? '"' + secteur + '"' : ''),
                "stats_rcs: " + (statsRcs === "oui" ? "true" : "false"),
                "mois:",
                "dossiers_en_ligne:",
                "code:",
                "taches:",
                'creation: "' + aujourdhui + '"'].join("\n");
// dossiers_en_ligne en liste (2026-12-01; « documents » jusqu'au 2026-12-04) : le dossier OneDrive est le premier élément; d'autres documents s'ajoutent par « + ».
if (adresseDocuments) entete = entete.replace(/^dossiers_en_ligne:$/m, "dossiers_en_ligne:\n  - " + adresseDocuments);
if (adresseCode) entete = entete.replace(/^code:$/m, "code: " + adresseCode);
if (lienZotero) entete = entete.replace(/^(taches:.*)$/m, "$1" + String.fromCharCode(10) + "zotero: " + lienZotero);
if (things) entete = entete.replace(/^taches:$/m, "taches: things:///show?query=" + encodeURIComponent(nomProjet));
// Propriétés vides retirées (2026-11-27) : seulement celles que la fenêtre a remplies.
if (P.sansVides) entete = P.sansVides(entete);
-%>
---
<% entete %>
---

<%* if (taches) { -%>
## Tâches
<%* } -%>

