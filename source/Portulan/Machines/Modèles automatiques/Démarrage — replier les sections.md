<%*
/* ------------------------------------------------------------------ *
 * Démarrage — replier les sections (2026-10-14). Depuis le 2026-11-27 : ne replie plus rien; déplie les sections
 * qu'il repliait auparavant. Le reste (onglets au démarrage) ne change pas.
 * Lancé par Templater au démarrage d'Obsidian (« Startup templates »).
 * À chaque ouverture d'une note, replie les sections secondaires :
 *   1. Projets   → ### Terminées
 *   5. Contacts  → ## Tâches (2026-10-21; Rencontres retirées le 2026-11-14 : mentions liées)
 *   Échéances.md → ## Plus tard, ## Sans échéance, ## Fait (2026-10-21)
 *   0. Journal   → ## tâches complétées (2026-11-05)
 *   toutes les notes → ## Historique (2026-11-06)
 * Au démarrage : Échéances dans un onglet épinglé, puis la note du jour par-dessus (2026-11-05).
 * Depuis le 2026-11-19 : « Projets actifs » remplace Échéances dans l'onglet épinglé; la note du jour
 * ne s'ouvre plus si la case journal_quotidien_au_demarrage est décochée dans Réglages.
 * Depuis le 2026-11-21 : l'aide-mémoire des raccourcis s'ouvre dans la barre latérale droite, épinglé.
 * Depuis le 2026-11-30 : le tableau des projets ne s'ouvre plus au démarrage; l'icône Tableaux du ruban l'ouvre.
 * Patron « Progressive disclosure » de Primer : visible d'un coup d'œil,
 * le détail derrière le chevron. Ne modifie jamais le texte des notes.
 * Une section dépliée reste ouverte jusqu'à ce qu'on change de note.
 * Utilise getFoldInfo/applyFoldInfo, des fonctions internes d'Obsidian :
 * si elles changent, le script cesse d'agir sans rien abîmer.
 * ------------------------------------------------------------------ */
const CIBLES = {
  "1. Projets/": ["Terminées"],
  "5. Contacts/": ["Tâches"],
  "Portulan/Tableaux/Échéances.md": ["Plus tard", "Sans échéance", "Fait"],
  "0. Journal/": ["Tâches complétées"],
};
// Sections repliées dans toutes les notes, en plus de celles du dossier (2026-11-06).
const PARTOUT = ["Historique"];
const replier = (leaf) => {
  try {
    const view = leaf && leaf.view;
    if (!view || view.getViewType() !== "markdown" || !view.file) return;
    const chemin = view.file.path.normalize("NFC");
    const prefixe = Object.keys(CIBLES).find((p) => chemin.startsWith(p));
    const mode = view.currentMode;
    if (!mode || typeof mode.getFoldInfo !== "function" || typeof mode.applyFoldInfo !== "function") return;
    const lignes = view.editor ? view.editor.getValue().split("\n") : [];
    const titres = (prefixe ? CIBLES[prefixe] : []).concat(PARTOUT);
    const plis = [];
    lignes.forEach((ligne, i) => {
      const m = ligne.match(/^(#{1,6})\s+(.*?)\s*$/);
      if (!m || !titres.some((t) => t.toLowerCase() === m[2].toLowerCase())) return; // insensible à la casse (2026-10-28)
      const niveau = m[1].length;
      let fin = lignes.length - 1;
      for (let j = i + 1; j < lignes.length; j++) {
        const n = lignes[j].match(/^(#{1,6})\s/);
        if (n && n[1].length <= niveau) { fin = j - 1; break; }
      }
      while (fin > i && lignes[fin].trim() === "") fin--;
      if (fin > i) plis.push({ from: i, to: fin });
    });
    if (!plis.length) return;
    // Plus de sections repliées (2026-11-27) : le script déplie maintenant les sections qu'il repliait
    // auparavant (Obsidian garde l'état de repli d'une note); un pli fait à la main sur un autre titre reste.
    const info = mode.getFoldInfo() || { folds: [], lines: lignes.length };
    const existants = info.folds || [];
    const restants = existants.filter((e) => !plis.some((p) => p.from === e.from));
    if (restants.length === existants.length) return;
    mode.applyFoldInfo({ folds: restants, lines: lignes.length });
  } catch (e) {
    console.warn("Démarrage — replier les sections :", e);
  }
};
// Échéances.md s'ouvre en mode lecture (2026-11-01). Le module Homepage,
// retiré de la configuration, ne le faisait pas sous Windows.
// Seule l'ouverture de la note est visée : passer ensuite en mode d'édition reste possible.
const lecture = async (leaf) => {
  try {
    const view = leaf && leaf.view;
    if (!view || view.getViewType() !== "markdown" || !view.file) return;
    // 2026-11-26 : la note « Projets actifs » est retirée; le tableau des projets s'ouvre directement.
    // 2026-11-28 : l'accueil de Portulan s'ouvre aussi en mode lecture.
    if (!["Portulan/Tableaux/Échéances.md", "Portulan/Lisez-moi.md"].includes(view.file.path.normalize("NFC"))) return;
    const etat = leaf.getViewState();
    if (etat.state && etat.state.mode === "preview") return;
    etat.state = Object.assign({}, etat.state, { mode: "preview" });
    await leaf.setViewState(etat);
  } catch (e) {
    console.warn("Démarrage — mode lecture d'Échéances :", e);
  }
};
app.workspace.on("file-open", () => {
  setTimeout(async () => {
    const leaf = app.workspace.getMostRecentLeaf();
    await lecture(leaf);
    replier(leaf);
  }, 150);
});
// Au démarrage, la note d'accueil peut s'ouvrir avant que ce script écoute
// « file-open » (constaté sous Windows le 2026-11-01). Les onglets déjà
// ouverts sont donc traités aussi, à deux reprises.
const traiterOuverts = () => app.workspace.iterateAllLeaves(async (leaf) => {
  await lecture(leaf);
  replier(leaf);
});
// Note du jour ouverte au démarrage (2026-11-05). Si un onglet l'affiche déjà, il est activé; sinon la
// commande d'Obsidian l'ouvre, et le crée au besoin avec son modèle.
const ouvrirJournal = async () => {
  try {
    // Case journal_quotidien_au_demarrage décochée dans Réglages (2026-11-19) : aucune note du jour
    // n'est ouvert ni créé au démarrage.
    const reg = app.vault.getAbstractFileByPath("Portulan/Réglages.md");
    if (reg && app.metadataCache.getFileCache(reg)?.frontmatter?.journal_quotidien_au_demarrage === false) return;
    const module = app.internalPlugins?.getPluginById?.("daily-notes");
    if (!module?.enabled) return;
    const o = module.instance?.options || {};
    const chemin = ((o.folder ? o.folder + "/" : "") + window.moment().format(o.format || "YYYY-MM-DD") + ".md").normalize("NFC");
    let onglet = null;
    app.workspace.iterateAllLeaves((l) => {
      const e = l.getViewState && l.getViewState();
      if (String((e && e.state && e.state.file) || "").normalize("NFC") === chemin) onglet = l;
    });
    if (onglet) app.workspace.setActiveLeaf(onglet, { focus: true });
    else app.commands.executeCommandById("daily-notes");
  } catch (e) {
    console.warn("Démarrage — note du jour :", e);
  }
};
// Ruban allégé, une seule fois par coffre (2026-11-05). Le script attend le premier démarrage où Templater et Git
// sont actifs : avant, leurs icônes n'existent pas (essai 1). L'utilisateur peut ensuite réafficher une icône :
// le script ne la masque plus.
// Depuis le 2026-11-26, toutes les icônes sont masquées, sauf le sélecteur rapide et le menu +
// de Portulan. Depuis le 2026-11-28, le sélecteur rapide est masqué aussi (⌘ O reste) : seules
// restent l'icône de Portulan (accueil) et le menu +. Nouvelle clé de mémoire : le ruban est allégé une fois de plus
// dans les coffres déjà allégés. Une icône est reconnue par le début de sa clé (le module), car la suite est traduite selon la langue
// d'Obsidian, par exemple « graph:Ouvrir la vue graphique ».
const allegerRuban = async () => {
  try {
    const cle = "portulan.rubanAllege3";   // 3 (2026-11-30) : Tableaux et Synchroniser gardés, sur les postes déjà allégés aussi
    if ((app.loadLocalStorage ? app.loadLocalStorage(cle) : null) === "1") return;
    if (!["templater-obsidian", "obsidian-git"].every((m) => app.plugins?.enabledPlugins?.has(m))) return;
    // Icônes de Portulan gardées (2026-11-30 : Tableaux et Synchroniser manquaient, la liste datait d'avant le 2026-11-29).
    // Explorer (2026-12-01) : nouveau nom de Tableaux; l'ancienne clé reste pour les coffres qui l'ont encore.
    // Journal, Suivre et Idées (2026-12-03) : icônes du ruban depuis le 2026-12-02; sans elles, un nouveau coffre les masquait.
    // Consulter (2026-12-03) : nouveau nom de Suivre.
    const garder = (k) => ["templater-obsidian:Passerelle", "templater-obsidian:Créer", "templater-obsidian:Explorer", "templater-obsidian:Tableaux", "templater-obsidian:Synchroniser",
      "templater-obsidian:Journal", "templater-obsidian:Suivre", "templater-obsidian:Consulter", "templater-obsidian:Idées"].includes(k);
    const disposition = app.workspace.getLayout();
    const ruban = disposition["left-ribbon"] = disposition["left-ribbon"] || {};
    const caches = Object.assign({}, ruban.hiddenItems || {},
      { "templater-obsidian:Templater": true, "obsidian-git:Open Git source control": true });
    for (const k of Object.keys(caches)) caches[k] = !garder(k);
    ruban.hiddenItems = caches;
    await app.workspace.changeLayout(disposition);
    if (app.saveLocalStorage) app.saveLocalStorage(cle, "1");
  } catch (e) {
    console.warn("Démarrage — ruban :", e);
  }
};
// Aide-mémoire des raccourcis dans la barre latérale droite, au démarrage (2026-11-21) : à côté de la
// note en cours, en mode lecture, épinglé, sans prendre le focus. S'il y est déjà (disposition restaurée), il est
// ramené devant, sans prendre le focus (2026-11-28, choix A : un autre module, comme les cartes de révision,
// pouvait occuper l'onglet affiché). API publique : getRightLeaf (nouvel onglet dans la barre), openFile, setPinned, revealLeaf.
const ouvrirAideMemoire = async () => {
  try {
    const chemin = "Système/Raccourcis clavier.md".normalize("NFC");
    const f = app.vault.getMarkdownFiles().find((x) => x.path.normalize("NFC") === chemin);
    if (!f) return;
    let deja = null;
    app.workspace.iterateAllLeaves((l) => {
      const s = l.getViewState && l.getViewState();
      const p = String((s && s.state && s.state.file) || "").normalize("NFC");
      if (p === chemin && l.getRoot && l.getRoot() === app.workspace.rightSplit) deja = l;
    });
    if (deja) { app.workspace.revealLeaf(deja); return; }
    const leaf = app.workspace.getRightLeaf(false);
    if (!leaf) return;
    await leaf.openFile(f, { state: { mode: "preview" }, active: false });
    leaf.setPinned(true);
    app.workspace.revealLeaf(leaf);
  } catch (e) {
    console.warn("Démarrage — aide-mémoire :", e);
  }
};
app.workspace.onLayoutReady(() => {
  setTimeout(allegerRuban, 100);
  setTimeout(ouvrirAideMemoire, 1800);
  setTimeout(ouvrirJournal, 1200);
  setTimeout(traiterOuverts, 500);
  setTimeout(traiterOuverts, 2500);
});
-%>
