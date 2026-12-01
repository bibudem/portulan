<%*
/* ------------------------------------------------------------------ *
 * Gabarit : Rencontre — une note par rencontre
 *
 * Crée la note « AAAA-MM-JJ titre » avec les journaux quotidiens, dans le
 * dossier du journal quotidien de sa date (0. Journal/AAAA/AAAA-MM,
 * 2026-11-11), avec les propriétés projet, dossier (si un dossier est
 * choisi, 2026-11-13) et participants. La rencontre remonte dans la
 * section « Rencontres » des projets et des dossiers liés.
 *
 * Deux façons de l'utiliser :
 *  - menu + de Portulan → Rencontre, ou ⌘ I (Templater: Create new
 *    note from template) → la note est créée et rangée.
 *  - Raccourci d'insertion dans un journal quotidien → la note est
 *    créée à part, et seul le lien est inséré au curseur.
 *
 * Une seule fenêtre de Portulan (2026-11-11) : titre obligatoire,
 * date, projets, dossiers, participants. Le menu + l'ouvre avant de créer la
 * note; sinon, le modèle l'ouvre. Annuler : aucune note.
 * ------------------------------------------------------------------ */

const aujourdhui = tp.date.now("YYYY-MM-DD");
// Mode 0 : ⌘ I. Mode 2 : modèle automatique du dossier (clic droit → Nouvelle note).
const noteEnCours = tp.config.run_mode === 0 || tp.config.run_mode === 2;

// Convention de nommage (règle du 2026-10-30) : aucun séparateur.
// « - », « – » ou « — » entourés d'espaces deviennent une espace.
// Valeurs (2026-11-11) : celles du menu + de Portulan, sinon sa fenêtre « Créer une rencontre ».
// Annuler : rien n'est inséré; une note créée pour la rencontre est mise à la corbeille.
const P = window.__suiviRCS || {};
const v = P.valeursRencontre || (P.formulaireRencontre ? await P.formulaireRencontre() : null);
P.valeursRencontre = null;
if (!v && noteEnCours) { const cible = tp.config.target_file; setTimeout(() => app.fileManager.trashFile(cible).catch(() => {}), 1500); }
const titre = v ? v.titre : "";
const date = (v && v.date) || aujourdhui;

// Projets et participants : noms des notes cochées dans la fenêtre.
const projetsRetenus = v ? v.projets : [];
const dossiersRetenus = v ? (v.dossiers || []) : [];
const participants = v ? v.participants : [];

// --- Contenu de la note de rencontre -------------------------------
const q = s => '"' + s.replace(/"/g, '\\"') + '"';
const lien = n => q("[[" + n + "]]");
// Rangement avec les journaux quotidiens (2026-11-11) : dans le dossier du journal quotidien de sa date.
const dossier = P.dossierDuJour ? P.dossierDuJour(date) : "0. Journal/" + date.slice(0, 4) + "/" + date.slice(0, 7);
for (let i = 1, m = dossier.split("/"); i <= m.length; i++) {
  const d = m.slice(0, i).join("/");
  if (!app.vault.getAbstractFileByPath(d)) await app.vault.createFolder(d);
}
let nom = (date + " " + titre).replace(/[\\/:*?"<>|#^\[\]]/g, " ").replace(/\s+/g, " ").trim();
// Déjà en place (2026-12-01) : le menu + crée la note dans son dossier, sous son nom (creerDepuisModele de Script.md).
// Un déplacement ici ferait appliquer à la note le modèle de son nouveau dossier par Templater.
const cible = tp.config.target_file;
const enPlace = noteEnCours && cible?.parent?.path === dossier && [nom, nom + " (2)"].includes(cible.basename);
if (enPlace) nom = cible.basename;
else if (app.vault.getAbstractFileByPath(dossier + "/" + nom + ".md")) nom += " (2)";

// Propriétés vides retirées (2026-11-27) : P.sansVides, appliqué plus bas.
const note0 = ["---", "type: rencontre", "date: " + date, "projet:"]
  .concat(projetsRetenus.map(f => "  - " + lien(f)))
  .concat(dossiersRetenus.length ? ["dossier:"].concat(dossiersRetenus.map(f => "  - " + lien(f))) : [])
  .concat(["tags:", "  - rencontre"])
  // Participants en dernier, sur les deux colonnes (2026-11-30 : le même ordre partout).
  .concat(["participants:"])
  .concat(participants.map(f => "  - " + lien(f)))
  .concat(["---",
           // Modèle vide (2026-11-27) : rien sous les propriétés. La phrase « Rencontre du … »
           // répétait la date, le titre « Notes » n'apportait rien, et la puce est retirée.
           // Une ligne vide sous les propriétés (2026-12-01) : Templater applique le modèle du dossier
           // (Journal quotidien) à une note sans texte sous ses propriétés, 300 ms après sa création.
           "", ""])
  .join("\n");
const note = (P.sansVides || (x => x))(note0);

const lienJournal = "## " + titre + "\n- Rencontre : [[" + nom + "]]\n";

if (!v) {
  // Annulée : rien à écrire.
} else if (noteEnCours) {
  // Créée par le menu « créer », avec ⌘ I ou par clic droit dans Rencontres : on range la note.
  if (!enPlace) await tp.file.move(dossier + "/" + nom);
  // 2026-11-05 : plus rien n'est ajouté au journal; le bouton « créer » du journal
  // quotidien affiche les notes de la journée à sa droite.
  tR += note;
} else {
  // Insérée dans une note (ex. journal) : note créée à part, lien au curseur.
  await tp.file.create_new(note, nom, true, app.vault.getAbstractFileByPath(dossier));
  tR += lienJournal;
}
-%>
