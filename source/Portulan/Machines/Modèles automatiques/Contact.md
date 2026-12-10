<%*
// Une seule fenêtre de Portulan (2026-11-11), « Créer un contact ». Annuler : la note est mise à la corbeille.
const P = window.__suiviRCS || {};
// Pas de section Tâches dans une fiche de contact (2026-11-27).
const v = P.valeursContact || (P.formulaireContact ? await P.formulaireContact() : null);
P.valeursContact = null;
if (!v) { const cible = tp.config.target_file; setTimeout(() => app.fileManager.trashFile(cible).catch(() => {}), 1500); }
const nom = v ? v.nom : "";
if (nom) { try { await tp.file.rename(nom); } catch (e) { (window.__suiviRCS?.avis || ((m, d) => new Notice(m, d)))("Renommage impossible : " + e.message); } }
const slug = nom ? nom.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase().trim().replace(/\s+/g, ".") : "";
// Fenêtre « Créer un contact » (2026-11-26) : poste, unité, organisation et courriel viennent de la fenêtre.
// Le courriel y est proposé d'après le nom et vérifié par l'utilisateur. Sans fenêtre, il est calculé ici.
const courriel = v && "courriel" in v ? v.courriel : (slug ? slug + "@umontreal.ca" : "");
const yaml = x => x ? JSON.stringify(x) : "";
const poste = yaml(v && v.poste), unite = yaml(v && v.unite);
const organisation = v && "organisation" in v ? yaml(v.organisation) : "Université de Montréal";
const lienTeams = courriel ? "https://teams.microsoft.com/l/chat/0/0?users=" + courriel : "";
// Propriétés vides retirées (2026-11-27).
const jour = tp.date.now('YYYY-MM-DD');
// Prénom et nom (2026-12-09) : ceux de la fenêtre.
const entete = (P.sansVides || (x => x))(["type: contact", "prenom: " + yaml(v && v.prenom), "nom: " + yaml(v && v.nomFamille), "poste: " + poste, "unite: " + unite, "organisation: " + organisation,
  "courriel: " + courriel, "teams: " + lienTeams, 'creation: "' + jour + '"'].join("\n"));
// Historique (2026-12-07) : la fiche naît avec sa section Historique et la rangée « Fiche créée » (S.historiqueCree).
const historique = P.historiqueCree ? P.historiqueCree(jour) : "";
-%>
---
<% entete %>
---

<% historique %>
