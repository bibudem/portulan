from commun import Schema, rendre
# Notes partagées, version du 2026-12-03 : note de projet, note de duo et note de réunion interne. Les deux dernières
# se créent par la fenêtre « Créer une rencontre » et son champ « Particularité ».
B = lambda t: f'<span class="btn">{t}</span>'
P = lambda t: f'<span class="pale">{t}</span>'
s = Schema(1700, 1474)
def bloc(y0, titre, sous, a, b, depot, coffre, note, textes):
    s.zone(20, y0, 1660, 456, titre, sous)
    s.boite(40, y0 + 80, 400, 112, *a)
    s.boite(40, y0 + 216, 400, 112, *b)
    s.boite(530, y0 + 80, 330, 248, *depot, "g")
    s.boite(950, y0 + 80, 300, 248, *coffre, "p")
    s.boite(1300, y0 + 80, 360, 320, note[0], "<br>".join(note[1]))
    s.fleche(440, y0 + 136, 530, y0 + 160); s.fleche(440, y0 + 272, 530, y0 + 248); s.texte(452, y0 + 192, "Git")
    s.fleche(860, y0 + 204, 950, y0 + 204); s.texte(884, y0 + 178, "Git")
    s.fleche(1250, y0 + 204, 1300, y0 + 204)
    s.notes(40, y0 + 350, 1220, textes)
# --- Note de projet ------------------------------------------------------------------
bloc(20, "Note de projet", "texte chiffré pour les membres du projet · propriétés modifiées par le responsable seulement",
     ("Coffre du responsable", "Note de projet avec des collaborateurs internes. Les propriétés partent dans le fichier de métadonnées; le texte, chiffré, après chaque modification."),
     ("Coffre d'un collaborateur interne", "Copie de la note, créée par le script. Ses propriétés viennent du fichier de métadonnées. Son texte part chiffré, lui aussi."),
     ("GitHub : Membres/ et Projets/", "<code>‹projet› (fiche).md</code> : propriétés partagées, en clair<br><br><code>‹nom aléatoire›.json</code> : texte de chaque membre, chiffré pour les autres"),
     ("Coffre de chaque membre", "Déchiffre le texte reçu avec sa clé privée, restée dans le coffre.<br><br>L'insère sous le texte de l'utilisateur, section par section. Un point signale le nouveau."),
     ("‹projet›", ["<b>## Tâches</b>", "[votre texte]", "<b>‹Prénom›</b>", P("[texte reçu, non modifiable]"),
                  "<b>## Notes</b>", "[votre texte]", "<b>‹Prénom›</b>", P("[texte reçu, non modifiable]")]),
     ["Le partage commence dès qu'une note de projet a des collaborateurs internes. Aucun bouton.",
      "Dans la copie, la ligne d'état nomme le responsable. Une modification locale des propriétés serait remplacée.",
      "Si le collaborateur a déjà une note du même nom, un avis lui demande de la renommer."])
# --- Note de duo -----------------------------------------------------------------------
bloc(496, "Note de duo", "chaque personne écrit sa propre note · texte chiffré pour les deux personnes seulement",
     ("Coffre de la gestionnaire", f'{B("Créer")} › Rencontre, particularité Duo, date et participant. La note « ‹date› duo avec ‹Prénom› » est rangée dans le journal, avec la note du jour.'),
     ("Coffre du participant", f'{B("Créer")} › Rencontre, particularité Duo, puis la date. Sa section « Projets en cours » a un titre par projet en cours.'),
     ("GitHub : Duos/", "Fichiers chiffrés, sous un nom aléatoire, illisibles sans la clé privée de l'une des deux personnes.<br><br>Clés publiques : <code>Membres/‹Prénom Nom›/</code>"),
     ("Chacun des deux coffres", "Déchiffre le texte de l'autre personne avec sa clé privée.<br><br>L'insère sous le texte de l'utilisateur, section par section. Un point signale le nouveau."),
     ("‹date› duo avec ‹Prénom›", ["<b>## Agenda</b>", "[votre texte]", "<b>‹Prénom›</b>", P("[texte de l'autre personne, non modifiable]"),
                                  "<b>## Projets en cours</b>", "<b>### ‹projet›</b> " + P("(note du participant)"), P("[détails]"), "<b>## Notes</b>", "[votre texte]"]),
     ["Chaque modification est envoyée, chiffrée. Aucun bouton.",
      "Quand la clé d'une personne change, l'autre chiffre de nouveau ses envois pour la nouvelle clé.",
      "Le texte reçu est en clair dans la note de chacune des deux personnes."])
# --- Note de réunion interne ---------------------------------------------------------
bloc(972, "Note de réunion interne", "chaque utilisateur écrit dans sa propre note · texte en clair, lisible par tous, sauf la section « Notes »",
     ("Coffre de chaque utilisateur", f'{B("Créer")} › Rencontre, particularité Réunion interne, puis la date. La note « ‹date› réunion interne » est rangée dans le journal, avec la note du jour.'),
     ("Coffre du preneur de notes", "Même note. Désigné à tour de rôle dans <code>equipe_interne</code>, sauf <code>hors_rotation</code>."),
     ("GitHub : Réunions/‹date›/", "<code>‹Prénom Nom›.json</code> : sections partagées de la note de chaque utilisateur, en clair<br><br>Le compte rendu vient seulement du preneur de notes"),
     ("Chaque coffre", "Crée la note de réunion dès le premier texte reçu pour cette date.<br><br>Insère le texte des autres sous celui de l'utilisateur, section par section. Un point signale le nouveau."),
     ("‹date› réunion interne", ["<b>## Points d'information</b>", "[votre texte]", "<b>‹Prénom›</b> " + P("[texte reçu]"),
                                "<b>## Tour de table</b>", "<b>### ‹projet›</b>", "[votre texte]", "<b>‹Prénom›</b> " + P("[texte reçu]"),
                                "<b>## Compte rendu</b>", P("[texte du preneur de notes]"),
                                "<b>## Notes</b>", P("[vos notes, non partagées]")]),
     ["La ligne d'état nomme le preneur de notes.",
      "La fenêtre propose d'abord les réunions à venir déjà commencées : la note peut être préparée d'avance.",
      "Le jour de la réunion, son lien apparaît dans « Activités de la journée », dans la note du jour."])
s.legende(40, 1436)
rendre(s, "notes-partagees")
