<%*
// Organisation (2026-12-01) : modèle automatique de « 5. Contacts/Organisations ». Une seule fenêtre de Portulan,
// « Créer une organisation ». Annuler : la note est mise à la corbeille.
// Membres et responsables : liens vers les fiches de « 5. Contacts/Personnes ». Le lien est inscrit ici seulement.
const P = window.__suiviRCS || {};
const v = P.valeursOrganisation || (P.formulaireOrganisation ? await P.formulaireOrganisation() : null);
P.valeursOrganisation = null;
if (!v) { const cible = tp.config.target_file; setTimeout(() => app.fileManager.trashFile(cible).catch(() => {}), 1500); }
const nom = v ? v.nom : "";
if (nom) { try { await tp.file.rename(nom); } catch (e) { (window.__suiviRCS?.avis || ((m, d) => new Notice(m, d)))("Renommage impossible : " + e.message); } }
const liens = (cle, noms) => noms && noms.length ? cle + ":\n" + noms.map(n => '  - "[[' + n + ']]"').join("\n") : cle + ":";
const adresse = v && v.adresse ? JSON.stringify(v.adresse) : "";
// Propriétés vides retirées (2026-11-27).
const jour = tp.date.now('YYYY-MM-DD');
const entete = (P.sansVides || (x => x))(["type: organisation", "adresse: " + adresse, liens("responsables", v && v.responsables),
  liens("membres", v && v.membres), 'creation: "' + jour + '"'].join("\n"));
// Historique (2026-12-07) : la fiche naît avec sa section Historique et la rangée « Fiche créée » (S.historiqueCree).
const historique = P.historiqueCree ? P.historiqueCree(jour) : "";
-%>
---
<% entete %>
---

<% historique %>

