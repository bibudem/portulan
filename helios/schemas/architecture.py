from commun import Schema, rendre
# Architecture, version du 2026-12-03 : dossier Portulan (Machines, Commun, Tableaux; Équipe avant le 2026-11-28), production à partir de source/
# et installateur Windows (Portulan-‹version›.exe).
s = Schema(1720, 1040)
def coffre(x, titre, sous, modules, modeles, notes, tableaux):
    s.zone(x, 20, 480, 700, titre, sous)
    bx = x + 20
    s.boite(bx, 80, 214, 92, "Obsidian et modules", modules)
    s.boite(bx + 226, 80, 214, 92, *modeles, "p")
    s.boite(bx, 190, 440, 70, "Notes de l'utilisateur", notes)
    s.boite(bx, 320, 440, 84, "Script de suivi", "<code>Portulan/Machines/Script.md</code>, lancé par Templater au démarrage : menu Créer, fenêtres, partage, chiffrement", "p")
    s.boite(bx, 466, 440, 70, "Dossier Commun", "<code>Portulan/Commun</code> : copie locale du répertoire GitHub commun", "p")
    s.boite(bx, 598, 440, 98, "Tableaux", tableaux, "p")
    m = bx + 220
    s.fleche(m - 60, 260, m - 60, 320); s.texte(m - 52, 279, "propriétés lues")
    s.fleche(m + 70, 320, m + 70, 260); s.texte(m + 78, 279, "copies et texte reçu")
    s.fleche(m - 60, 404, m - 60, 466); s.texte(m - 52, 425, "écrit")
    s.fleche(m + 70, 466, m + 70, 404); s.texte(m + 78, 425, "lit")
    s.fleche(m, 536, m, 598); s.texte(m + 8, 557, "lu par les tableaux")
coffre(20, "Nouveau coffre", "configuration complète",
       "Templater, Git, Tasks",
       ("Modèles", "note du jour, projet, rencontre, évènement, contact, dossier, ressource"),
       "Classement PARA, s'il est choisi : <code>0. Journal</code> à <code>5. Contacts</code>",
       "Projets, Projets communs, Échéances, Journal et Idées, dans <code>Portulan/Tableaux</code>")
coffre(1220, "Coffre existant", "configuration minimale",
       "ceux de l'utilisateur, plus Templater et Git",
       ("Modèle Projet suivi", "dans <code>Portulan/Machines</code>, lancé par le menu Créer"),
       "dossiers, notes et réglages de l'utilisateur, conservés",
       "Projets communs, dans <code>Portulan/Tableaux</code>")
# GitHub
s.zone(640, 130, 440, 590, "GitHub", "répertoire privé portulan-bibudem/commun-rcs")
gy = 192
for t, d in [("Membres/‹Prénom Nom›/", "fichiers de métadonnées et clé publique"),
             ("Projets/", "texte des notes de projet partagées, chiffré"),
             ("Duos/", "texte des notes de duo, chiffré"),
             ("Réunions/", "notes de réunion interne, en clair, par date et par auteur"),
             ("Notes/", "notes communes, en clair, par auteur"),
             ("Réglages communs.md et .tableau/", "valeurs communes et copie du tableau de suivi"),
             (".github/", "vérification à chaque envoi, changement d'année")]:
    s.boite(660, gy, 400, 62, t, d, "g"); gy += 74
s.fleche(480, 501, 640, 501, deux=True); s.texte(540, 475, "Git")
s.fleche(1240, 501, 1080, 501, deux=True); s.texte(1142, 475, "Git")
s.legende(660, 738)
# Production
s.zone(20, 800, 1680, 220, "Production et installation", "par l'administrateur")
xs = [40, 360, 680, 1000]
items = [("Source", "dossier <code>source/</code> du répertoire <code>developpement</code>"),
         ("produire_tout.sh", "configurations, schémas et page Hélios"),
         ("Installateur", "<code>Portulan-‹version›.exe</code>, joint à chaque version de <code>bibudem/portulan</code>"),
         ("Poste Windows", "l'installateur crée le coffre ou le met à jour")]
for x, (t, d) in zip(xs, items):
    s.boite(x, 870, 280, 92, t, d, "p" if t != "Poste Windows" else "")
for a, b in zip(xs, xs[1:]):
    s.fleche(a + 280, 916, b, 916)
s.boite(1380, 870, 300, 92, "Hélios", "page « Portulan pour Obsidian », pour les utilisateurs")
s.fleche(500, 962, 1530, 962, coude=[(500, 994), (1530, 994)])
s.fleche(1240, 870, 1240, 720, pointille=True); s.texte(1250, 768, "crée ou met à jour")
s.fleche(1060, 870, 260, 720, pointille=True, coude=[(1060, 770), (260, 770)])
rendre(s, "architecture")
