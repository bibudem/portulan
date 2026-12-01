<%*
/* ------------------------------------------------------------------ *
 * Journal quotidien (bloc ajouté le 2026-10-20)
 * - ⌥ ⌘ J : le journal porte déjà sa date, ce bloc ne fait rien.
 * - Clic droit sur 0. Journal → Nouvelle note : la fenêtre « Journal quotidien »
 *   de Portulan demande la date (aujourd'hui par défaut, 2026-11-11) et le
 *   journal est renommé AAAA-MM-JJ, parce que les requêtes Tasks lisent la
 *   date dans le nom du fichier.
 *   Si le journal de cette date existe, il est ouvert et la nouvelle
 *   note vide va à la corbeille. Échap annule.
 * Templater retire ce bloc de la note une fois exécuté.
 * ------------------------------------------------------------------ */
const formatJour = /^\d{4}-\d{2}-\d{2}$/;
if (!formatJour.test(tp.file.title)) {
  const P = window.__suiviRCS || {};
  const jour = (P.formulaireJour ? await P.formulaireJour() : null) || "";
  const enCreation = tp.config.run_mode === 2;
  if (!jour) {
    if (enCreation) await app.fileManager.trashFile(tp.config.target_file);
    throw new Error("Journal quotidien annulé.");
  }
  // Emplacement selon le format du module Notes quotidiennes (2026-11-05) : AAAA/AAAA-MM/AAAA-MM-JJ
  // dans un nouveau coffre; un coffre mis à jour garde son format, et ses notes restent à plat.
  const opts = app.internalPlugins?.getPluginById?.("daily-notes")?.instance?.options || {};
  const chemin = (opts.folder || "0. Journal") + "/" + window.moment(jour, "YYYY-MM-DD").format(opts.format || "YYYY-MM-DD");
  const dossierJour = chemin.slice(0, chemin.lastIndexOf("/"));
  const existante = app.vault.getAbstractFileByPath(chemin + ".md");
  if (existante) {
    if (enCreation) await app.fileManager.trashFile(tp.config.target_file);
    await app.workspace.getLeaf(false).openFile(existante);
    throw new Error("La note du " + jour + " existe déjà : elle est ouverte.");
  }
  const morceaux = dossierJour.split("/");
  for (let i = 1; i <= morceaux.length; i++) {
    const d = morceaux.slice(0, i).join("/");
    if (!app.vault.getAbstractFileByPath(d)) await app.vault.createFolder(d);
  }
  await tp.file.move(chemin);
}
// Case taches_actives (2026-11-12), lue directement dans Réglages depuis le 2026-11-30 : un appareil où le script de
// Portulan ne tourne pas (deuxième appareil, Templater pas encore prêt) respecte aussi le choix. Absente = cochée.
const taches = (f => !f || app.metadataCache.getFileCache(f)?.frontmatter?.taches_actives !== false)(app.vault.getAbstractFileByPath("Portulan/Réglages.md"));
-%>
---
tags:
  - journal
---
```portulan
créer
```

<%* if (taches) { -%>
## Priorités et tâches
```tasks
not done
happens on or before {{query.file.filenameWithoutExtension}}
sort by priority
sort by due
```
## Tâches complétées
```tasks
done on {{query.file.filenameWithoutExtension}}
group by filename
hide done date
short mode
```
<%* } -%>
