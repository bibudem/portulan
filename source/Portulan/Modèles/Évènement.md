<%*
/* ------------------------------------------------------------------ *
 * Gabarit : Évènement (2026-11-05, remplace Formation)
 * Une formation, un atelier, une conférence, une journée d'études ou une
 * présentation à laquelle j'ai assisté. Créé par le menu « créer » du
 * journal quotidien.
 * La note vit dans `3. Ressources` : son contenu me sert après la séance.
 * Le journal du jour garde seulement un lien vers elle.
 * ------------------------------------------------------------------ */

// --- Valeurs (2026-11-11) -------------------------------------------
// Une seule fenêtre de Portulan, « Créer un évènement » : nom, catégorie, date de la séance, formateur,
// organisateur, dossier de rattachement. Le menu + l'ouvre avant de créer la note; sinon, le modèle
// l'ouvre. Annuler : la note est mise à la corbeille.
const P = window.__suiviRCS || {};
const v = P.valeursEvenement || (P.formulaireEvenement ? await P.formulaireEvenement() : null);
P.valeursEvenement = null;
if (!v) { const cible = tp.config.target_file; setTimeout(() => app.fileManager.trashFile(cible).catch(() => {}), 1500); }
const e = v || {};
const nom = e.nom || "";
// Renomme et range dans 3. Ressources, peu importe où la note a été créée
// (⌘ I la crée dans + À classer). Un déplacement ne déclenche pas le modèle
// de dossier de 3. Ressources : seul la création le fait.
if (v) {
  try { await tp.file.move("3. Ressources/" + nom); }
  catch (err) { new Notice("Déplacement impossible : " + err.message); }
}
const q = s => '"' + String(s).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
const categorie = e.categorie || "";
const ligneDossier = e.dossier ? 'dossier:\n  - "[[' + e.dossier + ']]"' : "dossier:";
const aujourdhui = tp.date.now("YYYY-MM-DD");
const seance = e.seance || aujourdhui;
// Module Contacts (2026-11-27) : e.formateur.contacts, plusieurs noms, chacun inscrit en lien.
const formateurs = !e.formateur ? [] : e.formateur.contacts ? e.formateur.contacts.map(n => '"[[' + n + ']]"')
  : e.formateur.contact ? ['"[[' + e.formateur.contact + ']]"'] : e.formateur.texte ? [q(e.formateur.texte)] : [];
const ligneFormateur = formateurs.length ? "formateur:\n" + formateurs.map(f => "  - " + f).join("\n") : "formateur:";
// Organisateur (2026-11-27, module Contacts) : plusieurs noms, chacun inscrit en lien; sinon le texte de la fenêtre.
const ligneOrganisateur = Array.isArray(e.organisateur)
  ? (e.organisateur.length ? "organisateur:\n" + e.organisateur.map(n => '  - "[[' + n + ']]"').join("\n") : "organisateur:")
  : "organisateur: " + (e.organisateur || "");
// Propriétés vides retirées (2026-11-27).
const entete = (P.sansVides || (x => x))(["type: évènement", "categorie: " + categorie, ligneDossier, 'seance: "' + seance + '"',
  ligneFormateur, ligneOrganisateur, "lien:", 'creation: "' + aujourdhui + '"'].join("\n"));
-%>
---
<% entete %>
---
