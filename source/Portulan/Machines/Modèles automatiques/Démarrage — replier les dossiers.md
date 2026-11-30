<%*
/* ------------------------------------------------------------------ *
 * Démarrage — replier les dossiers (2026-10-31)
 * Lancé par Templater au démarrage d'Obsidian (« Startup templates »).
 * Replie tous les dossiers de l'explorateur de fichiers à l'ouverture,
 * comme un clic sur le bouton « Tout réduire ».
 * Procédé : clique le chevron de chaque dossier déplié, du plus
 * profond au plus haut, pour que les sous-dossiers soient aussi repliés.
 * Repose sur les classes CSS de l'explorateur (.nav-folder, .is-collapsed) :
 * si elles changent, le script cesse d'agir sans rien abîmer.
 * ------------------------------------------------------------------ */
const ICONES = '.collapse-icon, .tree-item-collapse, [data-action="toggle-folder"]';
const replierDossiers = () => {
  try {
    const leaf = app.workspace.getLeavesOfType("file-explorer")[0];
    const racine = leaf && leaf.view && leaf.view.containerEl;
    if (!racine) return;
    for (let passe = 0; passe < 10; passe++) {
      const ouverts = Array.from(
        racine.querySelectorAll(".nav-folder:not(.mod-root):not(.is-collapsed)")
      ).reverse(); // du plus profond au plus haut
      if (!ouverts.length) return;
      ouverts.forEach((dossier) => {
        const icone = dossier.querySelector(":scope > .nav-folder-title " + ICONES)
          || dossier.querySelector(ICONES);
        if (icone) icone.click();
      });
    }
  } catch (e) {
    console.warn("Démarrage — replier les dossiers :", e);
  }
};
app.workspace.onLayoutReady(() => setTimeout(replierDossiers, 300));
-%>
