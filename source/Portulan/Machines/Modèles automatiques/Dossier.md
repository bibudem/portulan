<%*
/* ------------------------------------------------------------------ *
 * Gabarit : Dossier (responsabilité continue)
 * Un dossier n'alimente pas le tableau de suivi commun : seuls les
 * projets de « 1. Projets » y figurent. Décision du 2026-10-23.
 * ------------------------------------------------------------------ */

// Une seule fenêtre de Portulan (2026-11-11), « Créer un dossier ». Le nom suit la convention de nommage
// (règle du 2026-10-30, aucun séparateur). Annuler : la note est mise à la corbeille.
const P = window.__suiviRCS || {};
const v = P.valeursDossier || (P.formulaireDossier ? await P.formulaireDossier() : null);
P.valeursDossier = null;
if (!v) { const cible = tp.config.target_file; setTimeout(() => app.fileManager.trashFile(cible).catch(() => {}), 1500); }
const nom = v ? v.nom : "";
let adresseDocuments = "", lienTaches = "";
if (nom) {
  const cible = "2. Dossiers/" + nom;
  try { await app.vault.createFolder(cible); } catch (e) {}
  try { await tp.file.move(cible + "/" + nom); }
  catch (e) { try { await tp.file.rename(nom); } catch (e2) {} }
  // Dossier OneDrive du même nom dans « 2. Dossiers » (2026-11-21), selon dossier_onedrive et adresse_onedrive de Réglages.
  // Things ne crée pas de domaine par lien : un message rappelle de le créer à la main (Guide Things).
  adresseDocuments = P.creerDossierDocuments ? (P.creerDossierDocuments("2. Dossiers", nom) || "") : "";
  if (P.thingsActif && P.thingsActif()) lienTaches = "things:///show?query=" + encodeURIComponent(nom);
  if (lienTaches) (window.__suiviRCS?.avis || ((m, d) => new Notice(m, d)))("Rappel : créez le domaine « " + nom + " » dans Things. Things ne permet pas de le créer automatiquement.");
}
// Propriétés vides retirées (2026-11-27).
// dossiers_en_ligne en liste (2026-12-01; « documents » jusqu'au 2026-12-04), comme dans la note de projet.
const entete = (P.sansVides || (x => x))(["type: dossier", "dossiers_en_ligne:" + (adresseDocuments ? "\n  - " + adresseDocuments : ""), "taches: " + lienTaches,
  'creation: "' + tp.date.now('YYYY-MM-DD') + '"'].join("\n"));
-%>
---
<% entete %>
---
