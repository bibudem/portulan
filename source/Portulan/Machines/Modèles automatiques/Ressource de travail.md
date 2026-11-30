<%*
/* ------------------------------------------------------------------ *
 * Gabarit : Ressource (modèle automatique de 3. Ressources)
 * Première question : qui a produit le contenu?
 *  - production personnelle → `type: référence` : aide-mémoire, mode d'emploi, synthèse.
 *  - une autre source → `type: ressource de travail` : sortie d'IAG,
 *    document reçu, page externe. Provenance, état de l'évaluation
 *    et encadré « Contenu d'une autre source ».
 * Choix ajouté le 2026-10-30 : avant, toute nouvelle ressource
 * recevait l'encadré, même écrite par moi.
 * Propriété `lien` dans les deux cas, demandée à la création.
 * ------------------------------------------------------------------ */

// --- Valeurs (2026-11-11) -------------------------------------------
// Une seule fenêtre de Portulan, « Créer une ressource » : nom, qui a produit le contenu, provenance et
// état de l'évaluation (autre source seulement), projet de rattachement, lien. Annuler : la note est
// mise à la corbeille.
const P = window.__suiviRCS || {};
const v = P.valeursRessource || (P.formulaireRessource ? await P.formulaireRessource() : null);
P.valeursRessource = null;
if (!v) { const cible = tp.config.target_file; setTimeout(() => app.fileManager.trashFile(cible).catch(() => {}), 1500); }
const x = v || {};
const nom = x.nom || "";
if (nom) {
  try { await tp.file.rename(nom); }
  catch (e) { (window.__suiviRCS?.avis || ((m, d) => new Notice(m, d)))("Renommage impossible : " + e.message); }
}

// --- Qui a produit le contenu? -------------------------------------
// Production personnelle : référence. Une autre source : ressource de travail.
const sorte = x.sorte || "référence";

// --- Projet de rattachement (facultatif) ---------------------------
const ligneProjet = x.projet ? 'projet:\n  - "[' + '[' + x.projet + ']' + ']"' : "projet:";   // crochets séparés : pas de faux lien dans la vue graphique

// --- Lien (facultatif) ---------------------------------------------
// Même forme que dans les projets : chaque entrée avec son libellé,
// « [libellé](https://…) ». D'autres liens s'ajoutent ensuite dans
// le panneau des propriétés.
const q = s => '"' + s.replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
const adresse = x.adresse || "";
let ligneLien = "lien:";
if (adresse) {
  let entree = adresse;
  const dejaMarkdown = /^\[[^\]]*\]\([^)]+\)$/.test(adresse);
  const estAdresse = /^(https?:\/\/|www\.)/i.test(adresse);
  if (!dejaMarkdown && estAdresse) {
    const libelle = (x.libelle || nom || adresse).replace(/[\[\]]/g, "");
    entree = "[" + libelle + "](" + adresse + ")";
  }
  ligneLien = "lien:\n  - " + q(entree);
}

const aujourdhui = tp.date.now("YYYY-MM-DD");
let entete, encadre, corps;

if (sorte === "référence") {
  // --- Référence : production personnelle --------------------------
  entete = ["type: référence",
            ligneProjet,
            ligneLien,
            'creation: "' + aujourdhui + '"'];
  encadre = "";
  corps = [""];
} else {
  // --- Ressource de travail : contenu d'une autre source ------------
  // Provenance : un outil d'IAG ou un texte (entre guillemets), ou une fiche de contact (en lien).
  const pr = x.provenance;
  const provenance = !pr ? "" : pr.contact ? '"[' + '[' + pr.contact + ']' + ']"' : pr.texte ? q(pr.texte) : "";
  const ligneProvenance = provenance ? "provenance:\n  - " + provenance : "provenance:";

  // Vocabulaire propre aux ressources de travail : on ne les rédige pas, on les jauge.
  const etat = x.evaluation || "À évaluer";

  entete = ["type: ressource de travail",
            ligneProjet,
            ligneProvenance,
            "evaluation: " + etat,
            'consulte: "' + aujourdhui + '"',
            ligneLien,
            'creation: "' + aujourdhui + '"'];
  // Bannière Portulan (2026-11-27) au lieu de l'encadré : masquée quand evaluation vaut Vérifié.
  encadre = "```portulan\nautre source\n```\n";
  corps = [""];
}
-%>
---
<% (P.sansVides || (x => x))(entete.join("\n")) %>
---
<% encadre %><% corps.join("\n") %>
