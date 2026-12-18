<%*
/* ------------------------------------------------------------------ *
 * Gabarit : Évènement (2026-11-05, remplace Formation)
 * Une formation, un atelier, une conférence, une journée d'études ou une
 * présentation à laquelle j'ai assisté. Créé par le menu « créer » ou par
 * le bouton de la note du jour.
 * La note vit dans le journal, avec les notes du jour de la date de sa
 * séance (0. Journal/AAAA/AAAA-MM), sous le nom « AAAA-MM-JJ Nom », comme
 * une rencontre (2026-12-10; dans 3. Ressources auparavant). Propriété
 * projet : la note paraît sous les documents du projet.
 * ------------------------------------------------------------------ */

// --- Valeurs (2026-11-11) -------------------------------------------
// Une seule fenêtre de Portulan, « Créer un évènement » : nom, catégorie, date de la séance, formateur,
// organisateur, projet (2026-12-17) et dossier de rattachement. Le menu Créer l'ouvre avant de créer la note; sinon, le modèle
// l'ouvre. Annuler : la note est mise à la corbeille.
const P = window.__suiviRCS || {};
const v = P.valeursEvenement || (P.formulaireEvenement ? await P.formulaireEvenement() : null);
P.valeursEvenement = null;
if (!v) { const cible = tp.config.target_file; setTimeout(() => app.fileManager.trashFile(cible).catch(() => {}), 1500); }
const e = v || {};
const nom = e.nom || "";
const aujourdhui = tp.date.now("YYYY-MM-DD");
const seance = e.seance || aujourdhui;
// Renomme et range dans le journal (2026-12-10; 3. Ressources avant), peu importe où la note a été créée (⌘ I la crée
// dans À classer) : dossier de la note du jour de la séance (P.dossierDuJour, comme le modèle Rencontre), nom
// « AAAA-MM-JJ Nom ». Le menu Créer la crée déjà à sa place, sous ce nom : aucun déplacement. Templater applique le
// modèle du dossier d'arrivée à une note déplacée dans les 300 ms qui suivent sa création.
const dossier = P.dossierDuJour ? P.dossierDuJour(seance) : "0. Journal/" + seance.slice(0, 4) + "/" + seance.slice(0, 7);
const nomNote = P.nomDuJour ? P.nomDuJour(seance, nom) : (seance + " " + nom).replace(/[\\/:*?"<>|#^\[\]]/g, " ").replace(/\s+/g, " ").trim();
const cible = tp.config.target_file;
const enPlace = cible?.parent?.path === dossier && [nomNote, nomNote + " (2)"].includes(cible.basename);
if (v && !enPlace) {
  try {
    for (let i = 1, m = dossier.split("/"); i <= m.length; i++) {
      const d = m.slice(0, i).join("/");
      if (!app.vault.getAbstractFileByPath(d)) await app.vault.createFolder(d);
    }
    await tp.file.move(dossier + "/" + (app.vault.getAbstractFileByPath(dossier + "/" + nomNote + ".md") ? nomNote + " (2)" : nomNote));
  }
  catch (err) { new Notice("Déplacement impossible : " + err.message); }
}
const q = s => '"' + String(s).replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"';
const categorie = e.categorie || "";
// Projet (2026-12-17) : champ Projet de la fenêtre; la note paraît sous les documents du projet.
const ligneProjet = e.projet ? 'projet:\n  - "[[' + e.projet + ']]"' : "projet:";
const ligneDossier = e.dossier ? 'dossier:\n  - "[[' + e.dossier + ']]"' : "dossier:";
// Module Contacts (2026-11-27) : e.formateur.contacts, plusieurs noms, chacun inscrit en lien.
const formateurs = !e.formateur ? [] : e.formateur.contacts ? e.formateur.contacts.map(n => '"[[' + n + ']]"')
  : e.formateur.contact ? ['"[[' + e.formateur.contact + ']]"'] : e.formateur.texte ? [q(e.formateur.texte)] : [];
const ligneFormateur = formateurs.length ? "formateur:\n" + formateurs.map(f => "  - " + f).join("\n") : "formateur:";
// Organisateur (2026-11-27, module Contacts) : plusieurs noms, chacun inscrit en lien; sinon le texte de la fenêtre.
const ligneOrganisateur = Array.isArray(e.organisateur)
  ? (e.organisateur.length ? "organisateur:\n" + e.organisateur.map(n => '  - "[[' + n + ']]"').join("\n") : "organisateur:")
  : "organisateur: " + (e.organisateur || "");
// Une ligne vide sous les propriétés, à la fin de ce modèle (2026-12-01) : Templater applique le modèle du dossier
// (Note du jour; Ressource de travail avant le 2026-12-10) à une note sans texte sous ses propriétés, 300 ms après sa création.
// Propriétés vides retirées (2026-11-27).
const entete = (P.sansVides || (x => x))(["type: évènement", "categorie: " + categorie, ligneProjet, ligneDossier, 'seance: "' + seance + '"',
  ligneFormateur, ligneOrganisateur, "lien:", 'creation: "' + aujourdhui + '"'].join("\n"));
-%>
---
<% entete %>
---

