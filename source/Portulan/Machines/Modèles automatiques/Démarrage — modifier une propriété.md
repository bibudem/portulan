<%*
/* ------------------------------------------------------------------ *
 * Démarrage — modifier une propriété (2026-11-14)
 * Lancé par Templater au démarrage d'Obsidian (« Startup templates »).
 * Ajoute la commande « Modifier une propriété », offerte dans une note de projet. Le raccourci ⌥⌘P est propre au
 * coffre de référence : produire_configuration.py le retire du paquet (2026-11-15; AltGr+P sous Windows).
 * Deux listes : la propriété, avec sa valeur actuelle, puis les choix permis.
 * Les choix viennent de Portulan/Commun/Réglages communs.md (états, volets, secteurs),
 * des notes de type dossier; libellés des priorités : liste priorites des Réglages communs (sans elle, 1 à 6).
 * Écrit avec app.fileManager.processFrontMatter, l'API publique d'Obsidian.
 * Fonctionne aussi sur l'iPad : commande dans la palette ou dans la barre d'outils mobile.
 * ------------------------------------------------------------------ */
const OBS = tp.obsidian;
const MODULE = app.plugins?.plugins?.["templater-obsidian"];
const nfc = s => String(s ?? "").normalize("NFC");
const ETATS_DEFAUT = ["À commencer", "En cours", "En attente", "Terminé", "Annulé"];   // sans liste etats dans les Réglages communs
const ETATS_IDEE = ["À explorer", "En réflexion", "Retenue", "Abandonnée"];                                 // de Script.md, ETATS_IDEE (2026-11-29)
const EVALUATIONS = ["À évaluer", "Vérifié", "Retenu", "Écarté"];                                         // de Script.md, formulaireRessource
// Types qu'un utilisateur peut choisir (2026-11-28) : menu avec majuscule initiale, valeur en minuscules,
// celle que lit le script. Les types internes (fiche, réunion, duo, note commune) n'ont pas de menu de type; duo et réunion ont celui des participants (2026-11-30).
const TYPES = [["projet", "Projet"], ["dossier", "Dossier"], ["ressource de travail", "Ressource de travail"], ["référence", "Référence"],
  ["contact", "Contact"], ["rencontre", "Rencontre"], ["évènement", "Évènement"], ["idée", "Idée"]];
const CATEGORIES = ["Formation", "Atelier", "Conférence", "Journée d'études", "Présentation", "Autre"];        // de Script.md, CATEGORIES (majuscule : 2026-12-16)
const categorieConnue = v => CATEGORIES.find(c => nfc(c).toLowerCase() === nfc(v).trim().toLowerCase()) || "";   // minuscules d'avant reconnues
const reglagesCommuns = () => fmDe("Portulan/Commun/Réglages communs.md");
const fmDe = chemin => { const f = app.vault.getAbstractFileByPath(chemin); return (f && app.metadataCache.getFileCache(f)?.frontmatter) || {}; };
// Fenêtres séparées (2026-12-08) : une note ouverte dans une nouvelle fenêtre est dans une autre page; les écouteurs et
// l'observateur sont posés sur la page principale et sur celle de chaque fenêtre séparée (floatingSplit, champ doc, lu
// dans Obsidian 1.15.1; évènement window-open de l'API), comme dans Script.md.
const pagesOuvertes = () => [document, ...[...(app.workspace.floatingSplit?.children || [])].map(w => w?.doc).filter(d => d && d !== document)];
const lienEnNom = v => nfc(Array.isArray(v) ? v[0] : v).replace(/^\[\[|\]\]$/g, "").split("|")[0].trim();
const choisir = (items, indice) => new Promise(resolve => {
  class Choix extends OBS.FuzzySuggestModal {
    constructor() { super(app); this.fait = false; this.setPlaceholder(indice); }
    getItems() { return items; }
    getItemText(i) { return i.libelle; }
    onChooseItem(i) { this.fait = true; resolve(i); }
    onClose() { setTimeout(() => { if (!this.fait) resolve(null); }, 0); }
  }
  new Choix().open();
});
// Propriétés modifiables, par type de note. menu: false : pas de menu dans le panneau (lien), seulement la commande.
const proprietes = () => {
  const L = reglagesCommuns(), R = fmDe("Portulan/Réglages.md");
  const liste = (v, defaut = []) => (Array.isArray(v) && v.length ? v : defaut).map(nfc);
  const valeurs = l => l.map(x => ({ valeur: x, libelle: x }));
  const dossiers = app.vault.getMarkdownFiles().filter(f => !nfc(f.path).startsWith("Système/") && !nfc(f.path).startsWith("Portulan/")
    && app.metadataCache.getFileCache(f)?.frontmatter?.type === "dossier").map(f => nfc(f.basename)).sort((a, b) => a.localeCompare(b, "fr"));
  const roles = liste(R.roles).sort((a, b) => a.localeCompare(b, "fr"));   // ordre alphabétique (2026-12-16)
  // Projets et dossiers (2026-12-02), pour lier une idée : notes de type projet, puis de type dossier.
  const notesDuType = t => app.vault.getMarkdownFiles().filter(f => !nfc(f.path).startsWith("Système/") && !nfc(f.path).startsWith("Portulan/")
    && app.metadataCache.getFileCache(f)?.frontmatter?.type === t).map(f => nfc(f.basename)).sort((a, b) => a.localeCompare(b, "fr"));
  const typesIdees = liste(R.types_idees).sort((a, b) => a.localeCompare(b, "fr"));
  return [
    { cle: "type", libelle: "Type", types: TYPES.map(x => x[0]), choix: TYPES.map(([valeur, libelle]) => ({ valeur, libelle })), lire: v => nfc(v) || null },
    { cle: "etat", libelle: "État", types: ["projet"], choix: valeurs(liste(L.etats, ETATS_DEFAUT)), lire: v => nfc(v) },
    { cle: "priorite", libelle: "Priorité", types: ["projet"], choix: [1, 2, 3, 4, 5, 6].map(n => ({ valeur: n, libelle: (l => l.startsWith(String(n)) ? l : n + " · " + l)(String(nfc((Array.isArray(L.priorites) && L.priorites[n - 1]) || String(n)))) })),
      lire: v => (Number(v) >= 1 && Number(v) <= 6 ? Number(v) : null) },
    { cle: "dossier", libelle: "Dossier", types: ["projet"], menu: false, choix: [{ valeur: null, libelle: "Aucun" }, ...valeurs(dossiers)],
      lire: v => lienEnNom(v) || null, ecrire: v => (v ? ["[[" + v + "]]"] : null) },
    { cle: "volet", libelle: "Volet", types: ["projet"], choix: [{ valeur: null, libelle: "Aucun" }, ...valeurs(liste(L.volets).sort((a, b) => a.localeCompare(b, "fr")))], lire: v => nfc(v) || null },   // alphabétique (2026-12-16)
    { cle: "secteur", libelle: "Secteur", types: ["projet"], choix: [{ valeur: null, libelle: "Aucun" }, ...valeurs(liste(L.secteurs).sort((a, b) => a.localeCompare(b, "fr")))], lire: v => nfc(v) || null },   // alphabétique (2026-12-16)
    // Rôle tenu dans le projet (2026-11-21) : liste roles de Réglages; vide ou absente, aucun menu. « Nouveau rôle… »
    // (2026-12-16, choix A) l'y ajoute, comme « Nouveau type… » pour les idées. Rôles en ordre alphabétique (2026-12-16,
    // demande de l'utilisateur), même ajoutés à la main dans Réglages; avant, l'ordre de la liste.
    ...(roles.length ? [{ cle: "role", libelle: "Rôle", types: ["projet"], nouveau: "rôle", ajouter: "ajouterRole", icone: "user",
      choix: [{ valeur: null, libelle: "Aucun" }, ...valeurs(roles)], lire: v => nfc(v) || null }] : []),
    // État d'une note d'idée (2026-11-29) : ses propres états.
    { cle: "etat", libelle: "État", types: ["idée"], choix: valeurs(ETATS_IDEE), lire: v => nfc(v) || null },
    // Type d'une idée (2026-12-02) : liste types_idees de Réglages, et « Nouveau type… », qui l'y ajoute.
    { cle: "categorie", libelle: "Type", types: ["idée"], nouveau: "type", ajouter: "ajouterTypeIdee", icone: "lightbulb",
      choix: [{ valeur: null, libelle: "Aucun" }, ...valeurs(typesIdees)],
      lire: v => nfc(v) || null },
    // Projet ou dossier lié à une idée (2026-12-02), écrit en lien, comme « Transformer en projet ». Le menu offre aussi
    // d'ouvrir la note liée, puisque le clic sur la valeur ouvre le menu plutôt que le lien.
    { cle: "lien", libelle: "Projet/Dossier", types: ["idée"], ouvrir: true,
      choix: [{ valeur: null, libelle: "Aucun" }, ...notesDuType("projet").map(n => ({ valeur: n, libelle: n + " — projet" })),
        ...notesDuType("dossier").map(n => ({ valeur: n, libelle: n + " — dossier" }))],
      lire: v => lienEnNom(v) || null, ecrire: v => (v ? "[[" + v + "]]" : null) },
    { cle: "evaluation", libelle: "Évaluation", types: ["ressource de travail"], choix: valeurs(EVALUATIONS), lire: v => nfc(v) || null },
    { cle: "categorie", libelle: "Catégorie", types: ["évènement"], choix: valeurs(CATEGORIES), lire: v => categorieConnue(v) || nfc(v) || null },
    // Volet par défaut, dans Réglages (2026-12-17, demande de l'utilisateur) : le volet que Créer un projet choisit d'avance,
    // parmi les volets des Réglages communs, en ordre alphabétique.
    { cle: "volet_defaut", libelle: "Volet", types: ["réglages"], choix: [{ valeur: null, libelle: "Aucun" }, ...valeurs(liste(L.volets).sort((a, b) => a.localeCompare(b, "fr")))], lire: v => nfc(v) || null },
  ];
};
const modifier = async note => {
  const fm = app.metadataCache.getFileCache(note)?.frontmatter || {};
  const props = proprietes().filter(p => p.types.includes("projet")).map(p => {
    const actuelle = p.lire(fm[p.cle]);
    const c = p.choix.find(x => x.valeur === actuelle);
    return { ...p, actuelle, libelle: p.libelle + " : " + (c ? c.libelle : actuelle ?? "aucune valeur") };
  });
  const p = await choisir(props, "Propriété à modifier");
  if (!p) return;
  const choix = p.choix.map(x => ({ ...x, libelle: x.libelle + (x.valeur === p.actuelle ? " — valeur actuelle" : "") }));
  const c = await choisir(choix, p.libelle.split(" : ")[0] + " : choisir une valeur");
  if (!c || c.valeur === p.actuelle) return;
  await app.fileManager.processFrontMatter(note, f => { f[p.cle] = p.ecrire ? p.ecrire(c.valeur) : c.valeur; });
  // Plus de notification après le choix (2026-11-29) : la valeur s'affiche déjà.
};
// --- Menus dans le panneau des propriétés (2026-11-21) ------------------------------------------------------
// Case menus_proprietes de Réglages. Un clic sur la valeur d'une propriété à choix fermés, dans le panneau des propriétés ou
// dans une cellule d'un tableau Bases (2026-12-06), ouvre la liste des choix permis
// au lieu de la saisie libre d'Obsidian : Type (toute note d'un type choisi par l'utilisateur), État, Priorité, Volet, Secteur, Rôle et Collaborateurs RCS (projets), Participants (duos, réunions internes), Évaluation
// (ressources de travail), Catégorie (évènements), Type et Projet/Dossier (idées, 2026-12-02), Volet (Réglages, 2026-12-17).
// Propriétés de noms (Client le 2026-12-11, les autres le 2026-12-16) : une fenêtre avec le champ de noms plutôt qu'un menu (NOMS, modifierNoms).
// Protections, pour durer d'une version d'Obsidian à l'autre :
// - repère : l'attribut data-property-key du panneau, celui que vise aussi l'extrait github-primer.css;
// - aucune modification du code d'Obsidian : deux écouteurs sur la page, en phase de capture, retirés avec Templater;
// - repli : en cas d'erreur ou de repère absent, le clic suit son cours et la saisie d'Obsidian reste disponible;
//   la commande « Modifier une propriété » (⌥⌘P) fonctionne toujours;
// - signal : si le panneau affiche des propriétés sans data-property-key, un message le dit une fois par session;
// - interrupteur : décocher menus_proprietes dans Réglages.
const typeDe = f => (f && f.extension === "md" && nfc(app.metadataCache.getFileCache(f)?.frontmatter?.type || "")) || "";
// Propriétés de noms (2026-12-16, choix B de l'utilisateur) : un nom tapé dans le panneau restait du texte, sans fiche;
// seul Client avait sa fenêtre (2026-12-11). Chacune ouvre maintenant la fenêtre de Client, avec les noms de sa fenêtre
// de création : personnes et organisations (organisations), ou personnes. unique : un seul nom, sauf s'il y en a déjà
// plusieurs (rien n'est perdu). scalaire : un texte plutôt qu'une liste (responsable, « text » dans types.json). moi : le
// nom de l'utilisateur (responsable de Réglages) en tête, inscrit en texte, comme dans Créer un projet : Responsable, et
// Demandeur depuis le 2026-12-17 (demande de l'utilisateur).
// Participants d'un duo ou d'une réunion interne : leur menu de l'équipe reste (modifierParticipants). Gestionnaire d'un
// duo : aucune fenêtre, sa valeur relie la note à celle de l'autre personne (cleRencontre, dans Script.md).
const NOMS = {
  client: { types: ["projet"], organisations: true },
  demandeur: { types: ["projet"], organisations: true, unique: true, moi: true },   // moi : 2026-12-17
  responsable: { types: ["projet", "dossier"], unique: true, scalaire: true, moi: true },
  bibliothecaire_disciplinaire: { types: ["projet"] },
  participants: { types: ["projet", "dossier", "rencontre"] },
  formateur: { types: ["évènement"] },
  organisateur: { types: ["évènement"], organisations: true }
};
const nomDe = cle => Object.prototype.hasOwnProperty.call(NOMS, cle) ? NOMS[cle] : null;
// Gestionnaire de contacts actif et fonctions du script présentes; sinon, la saisie d'Obsidian reste.
const nomsActif = cle => {
  const S = window.__suiviRCS, d = nomDe(cle);
  return !!(d && S?.dialogue && S?.contactsActif?.() && S?.creerFichesContacts
    && (d.organisations ? S?.optionsPersonnesEtOrganisations && S?.creerFichesOrganisations : S?.optionsPersonnes));
};
const estNom = (note, cle) => !!nomDe(cle)?.types.includes(typeDe(note)) && nomsActif(cle);
const clesMenu = type => !type ? [] : [...proprietes().filter(p => p.menu !== false && p.types.includes(type)).map(p => p.cle),
  ...(type === "projet" ? ["collaborateurs_rcs"] : []),
  ...(["rencontre en duo", "réunion interne"].includes(type) ? ["participants"] : []),
  ...Object.keys(NOMS).filter(k => NOMS[k].types.includes(type) && nomsActif(k))];
const menusActifs = () => fmDe("Portulan/Réglages.md").menus_proprietes === true;
const noteDuPanneau = el => {
  for (const leaf of app.workspace.getLeavesOfType("markdown")) if (leaf.view?.containerEl?.contains(el)) return leaf.view.file || null;
  return el.closest('.workspace-leaf-content[data-type="file-properties"]') ? app.workspace.getActiveFile() : null;
};
const versListe = v => (Array.isArray(v) ? v : v ? [v] : []).map(lienEnNom).filter(Boolean);
// « Ajouter une propriété » (2026-12-14, choix A; listes approuvées le 2026-12-14) : Obsidian propose toutes les propriétés
// du coffre (79 dans le coffre de référence), sous leur nom technique. Le bouton ouvre plutôt un menu des propriétés du
// type de la note qui manquent, dans cet ordre, sous leur nom français (celui de github-primer.css), puis « Autre
// propriété… », qui rend le clic à Obsidian. Une propriété choisie est ajoutée vide (case : décochée); son menu ou sa
// fenêtre s'ouvre aussitôt, sinon le curseur va dans sa valeur. Type sans liste (note du jour, À classer) ou rien qui
// manque : la saisie d'Obsidian, comme avant. Jamais offertes : type, creation, maj, mois et les marques internes.
const AJOUTS = {
  "projet": ["dossier", "objectif", "etat", "attentes", "priorite", "echeance", "commentaire", "client", "role", "volet", "secteur",
    "dossiers_en_ligne", "teams", "code", "taches", "zotero", "lien", "stats_rcs", "metadonnees_partagees", "responsable",
    "collaborateurs_rcs", "bibliothecaire_disciplinaire", "demandeur", "participants"],
  "dossier": ["dossiers_en_ligne", "taches", "lien", "responsable", "participants"],
  "ressource de travail": ["projet", "provenance", "evaluation", "consulte", "lien"],
  "référence": ["projet", "lien"],
  "contact": ["prenom", "nom", "poste", "unite", "organisation", "courriel", "telephone", "teams", "lien"],
  "organisation": ["organisation", "adresse", "lien"],
  "rencontre": ["date", "projet", "dossier", "participants", "lien"],
  "évènement": ["categorie", "seance", "formateur", "organisateur", "projet", "dossier", "lien"],
  "idée": ["etat", "categorie", "lien"],
  "rencontre en duo": ["date", "gestionnaire", "participants"],
  "réunion interne": ["date", "participants"],
};
const LIBELLES_AJOUT = { dossier: "Dossier", objectif: "Objectif", etat: "État", attentes: "Attendu", priorite: "Priorité",
  echeance: "Échéance", commentaire: "Commentaire", client: "Client", role: "Rôle", volet: "Volet", secteur: "Secteur",
  dossiers_en_ligne: "Infonuagique", teams: "Teams", code: "GitHub", taches: "Tâches", zotero: "Zotero", lien: "Liens",
  stats_rcs: "Stats internes", metadonnees_partagees: "Méta. partagées", responsable: "Responsable",
  collaborateurs_rcs: "Collab. internes", bibliothecaire_disciplinaire: "Bibl. disciplinaire", demandeur: "Demandeur",
  participants: "Participants", projet: "Projet", provenance: "Provenance", evaluation: "Évaluation", consulte: "Consulté",
  prenom: "Prénom", nom: "Nom", poste: "Poste", unite: "Unité", organisation: "Organisation", courriel: "Courriel",
  telephone: "Téléphone", adresse: "Adresse", date: "Date", categorie: "Catégorie", seance: "Séance", formateur: "Formateur",
  organisateur: "Organisateur", gestionnaire: "Gestionnaire" };
const LIBELLES_IDEE = { categorie: "Type", lien: "Projet/Dossier" };   // comme les menus des idées (2026-12-02)
const CASES_AJOUT = ["stats_rcs", "metadonnees_partagees"];
const clesAAjouter = note => {
  const fm = app.metadataCache.getFileCache(note)?.frontmatter || {};
  return (AJOUTS[typeDe(note)] || []).filter(k => !Object.prototype.hasOwnProperty.call(fm, k));
};
const libelleAjout = (note, cle) => (typeDe(note) === "idée" && LIBELLES_IDEE[cle]) || LIBELLES_AJOUT[cle] || cle;
let passerAjout = false;   // « Autre propriété… » : le clic suivant sur le bouton va à Obsidian
const valeurDansPanneau = (note, cle) => {
  for (const leaf of app.workspace.getLeavesOfType("markdown")) {
    if (leaf.view?.file !== note) continue;
    const el = leaf.view.containerEl.querySelector('.metadata-property[data-property-key="' + cle + '"] .metadata-property-value');
    if (el) return el;
  }
  return null;
};
const ajouterPropriete = async (note, cle) => {
  await app.fileManager.processFrontMatter(note, f => { if (!Object.prototype.hasOwnProperty.call(f, cle)) f[cle] = CASES_AJOUT.includes(cle) ? false : null; });
  let el = null;
  for (let i = 0; i < 20 && !el; i++) { await attendre(100); el = valeurDansPanneau(note, cle); }   // panneau redessiné, au plus 2 s
  if (!el) return;
  if (clesMenu(typeDe(note)).includes(cle)) return modifierUne(note, cle, el);
  (el.querySelector('input, textarea, [contenteditable="true"]') || el).focus?.();
};
// Ordre alphabétique des libellés (2026-12-16, demande de l'utilisateur) : avant, l'ordre de AJOUTS, par type de note.
const menuAjout = (note, bouton) => menuDeroulant(bouton, "Ajouter une propriété", [
  ...clesAAjouter(note).map(k => ({ libelle: libelleAjout(note, k), action: () => ajouterPropriete(note, k).catch(erreurMenu) }))
    .sort((a, b) => a.libelle.localeCompare(b.libelle, "fr")),
  { libelle: "Autre propriété…", icone: iconeOcticon("plus", "lucide-plus"), espace: true, action: () => { passerAjout = true; bouton.click(); } }]);
// Menu déroulant d'Obsidian (classe Menu de l'API publique), ouvert sous la valeur cliquée. La coche marque la valeur actuelle.
// Comme tous les menus (2026-12-08, passage de cohérence) : menu d'Obsidian plutôt que natif, le nom de la propriété en
// titre gris avec × (S.nouveauMenu et S.titreMenu de Script.md, s'ils sont là), groupes séparés par un espace
// (portulan-menu-espace) : Ouvrir en tête, les valeurs, puis Nouveau… à la fin; pictogrammes d'Octicons (inscrits par
// Script.md; ceux d'Obsidian s'ils manquent).
let menuCourant = null;
const iconeOcticon = (nom, repli) => OBS.getIcon?.("octicon-" + nom) ? "octicon-" + nom : repli;
const menuDeroulant = (ancre, titre, items) => {
  if (menuCourant) menuCourant.hide();
  const S = window.__suiviRCS;
  const m = typeof S?.nouveauMenu === "function" ? S.nouveauMenu() : new OBS.Menu();
  if (typeof m.setUseNativeMenu === "function") m.setUseNativeMenu(false);
  if (titre && typeof S?.titreMenu === "function") S.titreMenu(m, titre);
  for (const it of items) m.addItem(i => {
    i.setTitle(it.libelle).setChecked(!!it.coche).onClick(it.action);
    if (it.icone) i.setIcon(it.icone);
    if (it.espace) i.dom?.addClass?.("portulan-menu-espace");
  });
  m.onHide(() => { if (menuCourant === m) menuCourant = null; });
  const r = ancre.getBoundingClientRect();
  m.showAtPosition({ x: r.left, y: r.bottom + 4 });
  menuCourant = m;
};
const erreurMenu = e => { console.error("Portulan, menus des propriétés", e); (window.__suiviRCS?.avis || ((m, d) => new OBS.Notice(m, d)))("menu indisponible. Utiliser ⌥⌘P."); };
const collaborateurs = note => {
  const moi = lienEnNom(fmDe("Portulan/Réglages.md").responsable);
  const contacts = app.vault.getMarkdownFiles().filter(f => app.metadataCache.getFileCache(f)?.frontmatter?.type === "contact").map(f => nfc(f.basename));
  const actuels = versListe(app.metadataCache.getFileCache(note)?.frontmatter?.collaborateurs_rcs);
  const communs = versListe(reglagesCommuns().equipe_interne).filter(n => n !== moi);
  const options = [...new Set([...communs, ...actuels])].sort((a, b) => a.localeCompare(b, "fr"));
  const ecrire = noms => app.fileManager.processFrontMatter(note, f => {
    const l = noms.map(n => contacts.includes(n) ? "[[" + n + "]]" : n);
    f.collaborateurs_rcs = l.length ? l : null;
  });
  return { actuels, options, ecrire };
};
// Collaborateurs RCS. Menu : un clic coche ou décoche un nom, puis le menu se ferme. Repli : fenêtre avec le champ de noms.
// Les noms déjà inscrits hors de la liste commune sont gardés.
const modifierCollaborateurs = async (note, ancre) => {
  const { actuels, options, ecrire } = collaborateurs(note);
  if (ancre && OBS.Menu) return menuDeroulant(ancre, "Collaborateurs internes", options.map(n => ({ libelle: n, coche: actuels.includes(n),
    action: () => ecrire(actuels.includes(n) ? actuels.filter(x => x !== n) : [...actuels, n]).catch(erreurMenu) })));
  const S = window.__suiviRCS;
  if (!S?.dialogue) return modifier(note);
  const v = await S.dialogue({ titre: "Collaborateurs internes", intro: "La note leur est partagée.", bouton: "Enregistrer",
    // Champ de noms (2026-11-27) : le même que dans « Créer un projet ».
    champs: [{ cle: "c", type: "filtre", libelle: "Collaborateurs internes", indice: "Rechercher", options: options.map(n => ({ valeur: n, libelle: n, meta: "" })), valeur: actuels }] });
  if (v) await ecrire(v.c || []);
};
// Participants d'un duo ou d'une réunion interne (2026-11-30) : menu des personnes de l'équipe interne, comme les
// collaborateurs internes d'un projet. Réunion : un clic coche ou décoche un nom. Duo : une seule personne, choisie dans l'équipe
// sans la gestionnaire; un clic la remplace (la note part alors à la nouvelle personne). Noms déjà inscrits hors de l'équipe gardés.
const modifierParticipants = async (note, ancre) => {
  const fm = app.metadataCache.getFileCache(note)?.frontmatter || {};
  const duo = nfc(fm.type) === "rencontre en duo", g = lienEnNom(fm.gestionnaire);
  const actuels = versListe(fm.participants);
  const equipe = versListe(reglagesCommuns().equipe_interne).filter(n => !duo || n !== g);
  const options = [...new Set(duo ? equipe : [...equipe, ...actuels])].sort((a, b) => a.localeCompare(b, "fr"));
  const basculer = n => duo ? [n] : actuels.includes(n) ? actuels.filter(x => x !== n) : [...actuels, n];
  const ecrire = noms => app.fileManager.processFrontMatter(note, f => {
    if (duo && actuels[0] && lienEnNom(f.avec) === actuels[0] && noms[0]) f.avec = noms[0];   // gestionnaire : « avec » suit le participant
    f.participants = noms.length ? noms : null;
  });
  if (ancre && OBS.Menu) return menuDeroulant(ancre, "Participants", options.map(n => ({ libelle: n, coche: actuels.includes(n),
    action: () => ecrire(basculer(n)).catch(erreurMenu) })));
  const c = await choisir(options.map(n => ({ valeur: n, libelle: n + (actuels.includes(n) ? " — inscrit" : "") })), "Participants : choisir un nom");
  if (c) await ecrire(basculer(c.valeur));
};
// Saisie d'Obsidian dans le panneau des propriétés (2026-12-14) : le curseur quitte la valeur en cours de saisie, et
// Obsidian a le temps d'écrire ce qu'il doit avant l'écriture de Portulan.
const attendre = ms => new Promise(r => setTimeout(r, ms));
const quitterSaisie = async () => {
  const a = (window.activeDocument || document).activeElement;
  if (a && a !== a.ownerDocument?.body && a.closest?.(".metadata-container, .metadata-properties, .metadata-property")) a.blur?.();
  await attendre(250);
};
// Client d'un projet (2026-12-11, choix A) : propriété libre, sans fenêtre de Portulan jusque-là; un nom tapé dans le
// panneau restait du texte, sans fiche. Le clic ouvre une fenêtre avec le champ de noms de Demandeur : personnes et
// organisations des contacts; un nouveau nom s'ajoute comme personne, comme organisation ou sans fiche (un public, comme
// « Communauté UdeM »). Les valeurs déjà en texte restent sans fiche. Personnes et organisations deviennent des liens,
// les autres valeurs restent du texte. Les fiches nouvelles : S.creerFichesContacts et S.creerFichesOrganisations,
// comme dans Créer un projet. Un clic sur un lien ouvre sa fiche et le × d'une pastille la retire (voir cibleMenu).
// Toutes les propriétés de noms (2026-12-16, NOMS) : la même fenêtre, avec le titre et le libellé de LIBELLES_AJOUT.
// Sans organisations, un nouveau nom s'ajoute comme personne ou sans fiche. Une valeur gardée sans fiche est réécrite
// telle qu'elle était (lien vers une autre note, alias); une valeur en texte qui a une fiche devient un lien vers elle.
const modifierNoms = async (note, cle) => {
  const S = window.__suiviRCS, d = nomDe(cle), libelle = LIBELLES_AJOUT[cle] || cle;
  const pareil = (a, b) => nfc(a).toLowerCase() === nfc(b).toLowerCase();
  const propre = s => nfc(s).replace(/[\\/:*?"<>|#^\[\]]/g, " ").replace(/\s+/g, " ").trim();   // comme nettoyer, dans Script.md
  const moi = d.moi ? lienEnNom(fmDe("Portulan/Réglages.md").responsable) : "";
  const estMoi = n => !!moi && pareil(n, moi);
  const base = d.organisations ? S.optionsPersonnesEtOrganisations() : S.optionsPersonnes();
  const options = moi ? [{ valeur: moi, libelle: moi, meta: "" }, ...base.filter(o => !pareil(o.valeur, moi))] : base;
  const fiche = n => base.find(o => pareil(o.valeur, n));
  const v0 = app.metadataCache.getFileCache(note)?.frontmatter?.[cle];
  const actuels = (Array.isArray(v0) ? v0 : v0 ? [v0] : []).map(x => nfc(x).trim()).filter(Boolean)
    .map(brut => ({ brut, nom: lienEnNom(brut) })).filter(x => x.nom);
  const noms = actuels.map(x => x.nom);
  const brutDe = n => actuels.find(x => pareil(x.nom, n))?.brut || "";
  await quitterSaisie();
  const v = await S.dialogue({ titre: libelle, bouton: "Enregistrer",
    champs: [{ cle, type: "filtre", libelle, libre: true, types: !!d.organisations, texte: true, unique: !!d.unique && noms.length <= 1,
      indice: "Rechercher ou ajouter", options, valeur: noms, textes: noms.filter(n => !fiche(n) && !estMoi(n)) }],
    // Nom tapé sans choisir de ligne (2026-12-14) : il était perdu en silence à l'enregistrement.
    verifier: x => x[cle + "Saisie"] ? { cle, message: "Choisissez une ligne sous le champ pour ajouter « " + x[cle + "Saisie"] + " »." } : null });
  if (!v) return;
  const choisis = (v[cle] || []).map(n => nfc(n).trim()).filter(Boolean);
  const dans = (l, n) => (l || []).some(x => pareil(x, n));
  const sansFiche = n => !fiche(n) && !estMoi(n) && dans(v[cle + "Textes"], n);
  const orgas = (v[cle + "Organisations"] || []).map(propre);
  const nouveaux = choisis.filter(n => !fiche(n) && !estMoi(n) && !sansFiche(n)).map(propre).filter(Boolean);
  await S.creerFichesContacts(nouveaux.filter(n => !dans(orgas, n)));
  if (d.organisations) await S.creerFichesOrganisations(nouveaux.filter(n => dans(orgas, n)));
  const lienGarde = n => /^\[\[.*\]\]$/.test(brutDe(n)) ? brutDe(n) : "";
  const valeurs = choisis.map(n => estMoi(n) ? moi : fiche(n) ? lienGarde(n) || "[[" + fiche(n).valeur + "]]"
    : sansFiche(n) ? brutDe(n) || n : "[[" + propre(n) + "]]");
  // Écriture après la saisie d'Obsidian (2026-12-14) : à l'essai, seule l'écriture précédée de la création d'une fiche
  // (un délai) a tenu; les autres finissaient en « Aucune valeur ». On quitte la saisie du panneau, on attend, on écrit,
  // puis on vérifie : une valeur qui n'a pas tenu est réécrite une fois.
  const ecrire = () => app.fileManager.processFrontMatter(note, f => {
    f[cle] = !valeurs.length ? null : d.scalaire && valeurs.length === 1 ? valeurs[0] : valeurs; });
  const tenue = () => JSON.stringify(versListe(app.metadataCache.getFileCache(note)?.frontmatter?.[cle])) === JSON.stringify(valeurs.map(lienEnNom));
  await quitterSaisie();
  await ecrire();
  await attendre(800);
  if (!tenue()) { console.warn("Portulan, " + libelle + " : valeur réécrite", note.path); await quitterSaisie(); await ecrire(); }
};
// Une seule propriété. Menu sous la valeur; repli : liste au centre de l'écran.
const modifierUne = async (note, cle, ancre) => {
  if (estNom(note, cle)) return modifierNoms(note, cle);   // propriétés de noms (2026-12-16; Client seul avant)
  if (cle === "collaborateurs_rcs") return modifierCollaborateurs(note, ancre);
  if (cle === "participants") return modifierParticipants(note, ancre);
  const t = typeDe(note), p = proprietes().find(x => x.cle === cle && x.types.includes(t)) || proprietes().find(x => x.cle === cle);   // État : projet ou idée (2026-11-29)
  if (!p) return;
  const actuelle = p.lire((app.metadataCache.getFileCache(note)?.frontmatter || {})[cle]);
  const ecrire = valeur => valeur === actuelle ? Promise.resolve()
    : app.fileManager.processFrontMatter(note, f => { f[cle] = p.ecrire ? p.ecrire(valeur) : valeur; });
  // Entrées de plus (2026-12-02) : « Ouvrir … » pour une propriété en lien, « Nouveau type… » ou « Nouveau rôle… »
  // (2026-12-16) pour une liste que l'utilisateur enrichit (fenêtre de Portulan, puis ajout à Réglages par S[p.ajouter]).
  const extras = [];
  if (p.ouvrir && actuelle) extras.push({ valeur: "@ouvrir", libelle: "Ouvrir « " + actuelle + " »" });
  const S = window.__suiviRCS;
  if (p.nouveau && S?.dialogue && S?.[p.ajouter]) extras.push({ valeur: "@nouveau", libelle: "Nouveau " + p.nouveau + "…" });
  const agir = async valeur => {
    if (valeur === "@ouvrir") return app.workspace.openLinkText(actuelle, note.path, false);
    if (valeur === "@nouveau") {
      const v = await S.dialogue({ titre: "Nouveau " + p.nouveau, icone: p.icone || "lightbulb", bouton: "Ajouter",
        champs: [{ cle: "nom", type: "texte", libelle: p.libelle, requis: true }],
        verifier: x => String(x.nom || "").trim() ? null : { cle: "nom", message: "Inscrire le " + p.nouveau + "." } });
      const n = v ? nfc(String(v.nom).trim().replace(/\s+/g, " ")) : "";
      if (!n) return;
      // Un nom déjà dans la liste, à la casse près (2026-12-16) : son écriture est gardée.
      const deja = p.choix.find(x => x.valeur && nfc(String(x.valeur)).toLowerCase() === n.toLowerCase());
      await S[p.ajouter](deja ? deja.valeur : n);
      return ecrire(deja ? deja.valeur : n);
    }
    return ecrire(valeur);
  };
  if (ancre && OBS.Menu) {
    const ouvrir = extras.filter(x => x.valeur === "@ouvrir"), nouveau = extras.filter(x => x.valeur === "@nouveau");
    return menuDeroulant(ancre, p.libelle, [
      ...ouvrir.map(x => ({ libelle: x.libelle, icone: iconeOcticon("link-external", "lucide-external-link"), action: () => agir(x.valeur).catch(erreurMenu) })),
      ...p.choix.map((x, n) => ({ libelle: x.libelle, coche: x.valeur === actuelle, espace: n === 0 && ouvrir.length > 0, action: () => agir(x.valeur).catch(erreurMenu) })),
      ...nouveau.map(x => ({ libelle: x.libelle, icone: iconeOcticon("plus", "lucide-plus"), espace: true, action: () => agir(x.valeur).catch(erreurMenu) }))]);
  }
  const c = await choisir([...extras, ...p.choix].map(x => ({ ...x, libelle: x.libelle + (x.valeur === actuelle ? " — valeur actuelle" : "") })),
    p.libelle + " : choisir une valeur");
  if (c) await agir(c.valeur);
};
// Propriétés de noms (Client le 2026-12-11, les autres le 2026-12-16) : le lien d'une pastille ouvre sa fiche et son ×
// la retire, comme avant; seul le reste de la valeur ouvre la fenêtre. Classes d'Obsidian 1.15.1
// (multi-select-pill-remove-button, internal-link). Pas pour les participants d'un duo : leur menu garde le clic.
const LIENS_NOMS = ".multi-select-pill-remove-button, .internal-link, a";
// Cible du clic : la valeur d'une propriété du menu, dans une note de projet. null sinon, et en cas d'erreur.
const cibleMenu = ev => {
  try {
    if (!menusActifs()) return null;
    // Bouton « Ajouter une propriété » (2026-12-14) : menu des propriétés du type qui manquent (menuAjout).
    const ajout = ev.target?.closest?.(".metadata-add-button");
    if (ajout) {
      if (passerAjout) { passerAjout = false; return null; }
      const noteA = noteDuPanneau(ajout);
      return noteA && clesAAjouter(noteA).length ? { note: noteA, ajout: true, ancre: ajout } : null;
    }
    // Cellule d'un tableau Bases (2026-12-06) : colonne « note.‹clé› » (attribut data-property de .bases-td); la note de
    // la rangée est le lien de sa cellule Nom (file.name, data-href : chemin du fichier; dans Projets communs, la formule
    // projet, qui mène à la note du projet pour ses propres projets, sinon à la fiche, sans menu). Sans cellule Nom dans la vue,
    // ou pour une clé sans menu, la saisie de Bases reste.
    // La colonne État des tableaux de Portulan est la formule etat_label (pictogramme et texte, comme le tableau de bord) : même menu que l'état (2026-12-06).
    const td = ev.target?.closest?.('.bases-view .bases-td[data-property^="note."], .bases-view .bases-td[data-property="formula.etat_label"]');
    if (td) {
      const proprieteTd = td.getAttribute("data-property");
      const cleTd = proprieteTd === "formula.etat_label" ? "etat" : proprieteTd.slice("note.".length);
      const lien = td.closest(".bases-tr")?.querySelector('.bases-td:is([data-property="file.name"], [data-property="formula.projet"]) .internal-link[data-href]')?.getAttribute("data-href");
      const noteTd = lien ? (app.vault.getAbstractFileByPath(lien) || app.metadataCache.getFirstLinkpathDest(lien.replace(/\.md$/, ""), "")) : null;
      if (!(noteTd instanceof OBS.TFile) || !clesMenu(typeDe(noteTd)).includes(cleTd)) return null;
      if (estNom(noteTd, cleTd) && ev.target.closest(LIENS_NOMS)) return null;
      return { note: noteTd, cle: cleTd, ancre: td.querySelector(".bases-table-cell") || td };
    }
    const prop = ev.target?.closest?.(".metadata-property[data-property-key]");
    const ancre = ev.target?.closest?.(".metadata-property-value");
    if (!prop || !ancre) return null;
    const cle = prop.getAttribute("data-property-key");
    const note = noteDuPanneau(prop);
    if (estNom(note, cle) && ev.target.closest(LIENS_NOMS)) return null;
    return clesMenu(typeDe(note)).includes(cle) ? { note, cle, ancre } : null;
  } catch (e) { console.error("Portulan, menus des propriétés", e); return null; }
};
// Pointeur enfoncé : empêche le champ d'Obsidian de prendre le curseur. Clic : ouvre le menu, juste après le clic,
// pour que la fermeture des autres menus par ce même clic ait déjà eu lieu.
const surPointeur = ev => {
  if (ev.button > 0 || !cibleMenu(ev)) return;
  ev.preventDefault(); ev.stopPropagation();
};
const surClic = ev => {
  if (ev.button > 0) return;
  const c = cibleMenu(ev);
  if (!c) return;
  ev.preventDefault(); ev.stopPropagation();
  setTimeout(() => { try { if (c.ajout) menuAjout(c.note, c.ancre); else modifierUne(c.note, c.cle, c.ancre).catch(erreurMenu); } catch (e) { erreurMenu(e); } }, 0);
};
// Clic droit sur le nom d'une propriété (2026-12-14, choix A) : Portulan cache l'icône de type d'Obsidian depuis le
// 2026-11-06 (github-primer.css), et avec elle son menu, seul moyen de retirer une propriété à la souris (l'aide
// d'Obsidian ne donne sinon que ⌘⌫, la propriété sélectionnée). Le menu offre « Retirer la propriété », en action
// destructive, sous le nom français de la propriété. Jamais pour les propriétés que Portulan gère (type, creation, maj,
// marques internes), ni dans les notes de Portulan (Réglages, dossier commun). Le clic droit sur la valeur reste à Obsidian.
const CLES_PROTEGEES = ["type", "creation", "maj", "mois", "nouveau", "partage", "partage_id"];
const surMenuContextuel = ev => {
  try {
    if (!menusActifs()) return;
    const prop = ev.target?.closest?.(".metadata-property-key")?.closest?.(".metadata-property[data-property-key]");
    if (!prop) return;
    const cle = prop.getAttribute("data-property-key"), note = noteDuPanneau(prop);
    if (!note || !cle || CLES_PROTEGEES.includes(cle) || nfc(note.path).startsWith("Portulan/")) return;
    ev.preventDefault(); ev.stopPropagation();
    if (menuCourant) menuCourant.hide();
    const S = window.__suiviRCS;
    const m = typeof S?.nouveauMenu === "function" ? S.nouveauMenu() : new OBS.Menu();
    if (typeof m.setUseNativeMenu === "function") m.setUseNativeMenu(false);
    if (typeof S?.titreMenu === "function") S.titreMenu(m, libelleAjout(note, cle));
    m.addItem(i => {
      i.setTitle("Retirer la propriété").setIcon(iconeOcticon("trash", "lucide-trash-2"))
        .onClick(() => app.fileManager.processFrontMatter(note, f => { delete f[cle]; }).catch(erreurMenu));
      i.setSection?.("danger"); i.setWarning?.(true);
    });
    m.onHide(() => { if (menuCourant === m) menuCourant = null; });
    m.showAtMouseEvent(ev);
    menuCourant = m;
  } catch (e) { console.error("Portulan, menus des propriétés", e); }
};
let averti = false;
const verifierStructure = f => {
  if (averti || !clesMenu(typeDe(f)).length || !menusActifs()) return;
  setTimeout(() => {
    try {
      const props = app.workspace.getActiveViewOfType(OBS.MarkdownView)?.containerEl?.querySelectorAll(".metadata-property") || [];
      if (props.length && ![...props].some(x => x.hasAttribute("data-property-key"))) {
        averti = true;
        (window.__suiviRCS?.avis || ((m, d) => new OBS.Notice(m, d)))("les menus des propriétés ne reconnaissent plus le panneau d'Obsidian. La saisie d'Obsidian et ⌥⌘P restent disponibles.");
      }
    } catch (e) { console.error("Portulan, menus des propriétés", e); }
  }, 1500);
};
// Bouton « × » du courriel et du lien Teams d'une fiche de contact, et des liens d'un projet (2026-12-01). Obsidian affiche une adresse comme
// un lien : un clic ouvre Mail, et la valeur ne s'efface pas. Le bouton, au bout de la ligne, vide la propriété; la
// ligne reste, prête pour une nouvelle adresse. Même structure du panneau que les menus (data-property-key), même
// interrupteur (menus_proprietes). Le panneau est redessiné par Obsidian à chaque changement : un observateur
// (MutationObserver) remet le bouton, au plus une fois par image affichée.
// Projets (2026-12-01) : code et taches, des liens remplis à la création. dossiers_en_ligne est une liste :
// chaque pastille a déjà le × d'Obsidian.
const CLES_EFFACABLES = { contact: ["courriel", "teams"], projet: ["code", "taches"] };
const ajouterBoutonsEffacer = () => {
  if (!menusActifs()) return;
  const toutes = [...new Set(Object.values(CLES_EFFACABLES).flat())];
  const selecteur = toutes.map(c => '.metadata-property[data-property-key="' + c + '"]').join(",");
  for (const prop of pagesOuvertes().flatMap(p => [...p.querySelectorAll(selecteur)])) {
    const note = noteDuPanneau(prop), cle = prop.getAttribute("data-property-key");
    const valeur = note ? app.metadataCache.getFileCache(note)?.frontmatter?.[cle] : null;
    const bouton = prop.querySelector(":scope > .portulan-effacer");
    if (!(CLES_EFFACABLES[typeDe(note)] || []).includes(cle) || !valeur) { if (bouton) bouton.remove(); continue; }
    if (bouton) continue;
    const b = prop.createEl("button", { cls: "portulan-effacer clickable-icon", attr: { "aria-label": "Effacer", type: "button" } });
    OBS.setIcon(b, OBS.getIcon?.("octicon-x") ? "octicon-x" : "x");   // × d'Octicons (2026-12-08), inscrit par Script.md; celui d'Obsidian s'il manque
    b.addEventListener("pointerdown", ev => { ev.preventDefault(); ev.stopPropagation(); });
    b.addEventListener("click", ev => {
      ev.preventDefault(); ev.stopPropagation();
      app.fileManager.processFrontMatter(note, f => { f[cle] = null; }).catch(erreurMenu);
    });
  }
};
let imageEffacer = 0;
const planifierBoutons = () => { if (!imageEffacer) imageEffacer = requestAnimationFrame(() => { imageEffacer = 0; try { ajouterBoutonsEffacer(); } catch (e) { console.error("Portulan, bouton effacer", e); } }); };
if (MODULE && !window.__portulanMenus) {
  window.__portulanMenus = true;
  MODULE.register(() => { delete window.__portulanMenus; });
  const observateur = new MutationObserver(planifierBoutons);
  MODULE.register(() => observateur.disconnect());
  // Chaque page : l'espace de travail de la page principale, le corps d'une fenêtre séparée (2026-12-08).
  const surPage = page => {
    observateur.observe(page === document ? app.workspace.containerEl : page.body, { childList: true, subtree: true });
    MODULE.registerDomEvent(page, "pointerdown", surPointeur, { capture: true });
    MODULE.registerDomEvent(page, "click", surClic, { capture: true });
    MODULE.registerDomEvent(page, "contextmenu", surMenuContextuel, { capture: true });   // 2026-12-14
  };
  pagesOuvertes().forEach(surPage);
  MODULE.registerEvent(app.workspace.on("window-open", (ww, win) => { const d = ww?.doc || win?.document; if (d && d !== document && d.body) { surPage(d); planifierBoutons(); } }));
  planifierBoutons();
  MODULE.registerEvent(app.workspace.on("file-open", verifierStructure));
}
// Menu d'une colonne du tableau de bord (2026-12-06) : le script de Portulan ouvre ce même menu sous la colonne État
// (projet, idée) ou Évaluation (ressource), à chaque chargement de ce script.
window.__portulanModifierUne = (note, cle, ancre) => modifierUne(note, cle, ancre).catch(erreurMenu);
if (MODULE) MODULE.addCommand({
  id: "modifier-propriete",
  name: "Modifier une propriété",
  checkCallback: verifier => {
    const note = app.workspace.getActiveFile();
    const ok = note && note.extension === "md" && app.metadataCache.getFileCache(note)?.frontmatter?.type === "projet";
    if (ok && !verifier) modifier(note);
    return !!ok;
  }
});
-%>
