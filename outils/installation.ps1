# Installation de Portulan (Windows)
#
# Lancé seulement par l'installateur Windows Portulan-<version>.exe (Inno Setup), qui recueille les choix dans ses pages
# et passe chaque réponse en paramètre. Le mode console (questions au clavier, lancé par « installer Portulan.cmd »)
# est retiré le 2026-11-29, avec ses lanceurs .cmd.
#
# Deux cas, reconnus d'après le contenu du coffre :
#  - coffre neuf (aucune note, aucun module complémentaire) : la configuration standard
#    remplace les réglages d'Obsidian;
#  - coffre existant : les notes et les réglages sont conservés. Le script n'ajoute que le
#    suivi, installe Templater et Git s'ils manquent, et sinon complète leurs réglages.
# Puis : copie du répertoire GitHub partagé, nom de l'utilisateur dans les réglages du suivi, suivi activé.
# Un nouveau coffre est créé à l'emplacement choisi dans l'installateur; Git pour Windows et Obsidian sont installés
# par winget s'ils manquent.
# Une installation réussie retire les fichiers d'installation du coffre.
# Un coffre déjà relié au répertoire GitHub est mis à jour plutôt qu'installé (voir « Mise à jour »).
#
# Nouvelle structure (2026-11-28) : tout Portulan est dans le dossier « Portulan » du coffre (Lisez-moi, Réglages,
# Journal des modifications, Tableaux, Modèles, Machines, Commun). Aucun coffre Windows n'a l'ancienne structure (Système/Portulan) :
# Un seul utilisateur, sur Mac. Aucune migration n'est donc faite ici.
#
# Mode « assistant » (2026-11-28) : lancé par l'installateur Inno Setup (Portulan-<version>.exe), qui a déjà recueilli
# les choix dans ses pages. Aucune question au clavier : chaque réponse vient d'un paramètre, et chaque confirmation
# est donnée. Sans -Assistant ni -CheminCoffre, le script s'arrête (2026-11-29).
#   -CheminCoffre    chemin du coffre, nouveau ou existant
#   -NomComplet, -AdresseCourriel  identité de l'utilisateur (Git et colonne « Responsable »)
#   -Theme           systeme, claire ou sombre
#   -DossierDesProjets  coffre sans PARA : dossier des notes de projet (vide : aucun)
#   -Options         liste séparée par des virgules : para, journal, contacts, taches, menus, onedrive,
#                    suppression-onedrive, zotero, suppression-zotero, archivage. « para » choisit la configuration
#                    complète (dossiers PARA, modèles, Échéances); sans « para », la configuration réduite, et ni
#                    l'archivage ni la suppression, qui supposent « 1. Projets » et « 4. Archives ».
# Les étapes propres à GitHub sont regroupées sous « GitHub » : elles disparaîtraient si Relay remplace GitHub
# (voir « Relay » dans CLAUDE.md du projet).

param(
    [switch]$Assistant,
    [string]$CheminCoffre = "",
    [string]$NomComplet = "",
    [string]$AdresseCourriel = "",
    [ValidateSet("", "systeme", "claire", "sombre")][string]$Theme = "",
    [string]$DossierDesProjets = "",
    [string]$Options = ""
)

$ErrorActionPreference = "Stop"
# Les noms des paramètres diffèrent de ceux des variables du script : PowerShell ne distingue pas les majuscules
# ($Nom et $nom seraient la même variable; essai 2 du 2026-11-28).
if (-not $Assistant -or -not $CheminCoffre) {
    Write-Host "Ce script se lance par l'installateur Windows Portulan-<version>.exe." -ForegroundColor Red
    exit 1
}
# Tout ce qui s'affiche est aussi écrit dans un journal, que l'installateur montre en cas d'échec.
try { Start-Transcript -Path (Join-Path $env:TEMP "Portulan - journal d'installation.log") -Force | Out-Null } catch { }
$Depot = "https://github.com/portulan-bibudem/commun-rcs.git"   # portulan-rcs/portulan avant le 2026-11-28 (organisation et répertoire renommés)
$Fichiers = Split-Path -Parent $MyInvocation.MyCommand.Path   # dossier « fichiers d'installation »
$ChoixAssistant = @($Options.Split(",") | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
function Option($nom) { return ($ChoixAssistant -contains $nom) }

# Barre d'avancement de l'installateur Windows (2026-11-28) : en mode assistant, chaque étape écrit
# un repère en ASCII, « PORTULAN-ETAPE <n> », sur la sortie standard, hors du journal. L'installateur Inno Setup le lit
# ligne par ligne (ExecAndLogOutput) et avance sa barre; les libellés des étapes sont dans portulan.iss.
$EtapesAssistant = @{ "Logiciels" = 1; "Identité Git" = 2; "Mise à jour des fichiers" = 3; "Configuration du coffre" = 3;
                      "Copie du répertoire GitHub partagé" = 4; "Identité de l'utilisateur" = 5; "Étapes restantes dans Obsidian" = 6 }
function Titre($texte) {
    Write-Host ""; Write-Host "== $texte" -ForegroundColor Cyan
    if ($EtapesAssistant.ContainsKey($texte)) {
        try { [Console]::Out.WriteLine("PORTULAN-ETAPE " + $EtapesAssistant[$texte]); [Console]::Out.Flush() } catch { }
    }
}
# Repères pour l'installateur Windows (2026-11-30) : en mode assistant,
# « PORTULAN-DETAIL <code> » (précision sous l'étape; les textes, accentués, sont dans portulan.iss), « PORTULAN-OUVRIR <adresse> »
# (Obsidian s'ouvre au clic sur Terminer) et « PORTULAN-MISEAJOUR ». En ASCII, comme PORTULAN-ETAPE.
function Repere($texte) {
    if ($Assistant) { try { [Console]::Out.WriteLine("PORTULAN-" + $texte); [Console]::Out.Flush() } catch { } }
}
# Fenêtre « Connect to GitHub » au premier plan (2026-11-30) : Windows laisse derrière l'installateur une fenêtre ouverte
# par un processus en arrière-plan. Ce script, lancé par l'installateur, qui est au premier plan, peut céder ce droit
# (AllowSetForegroundWindow, ASFW_ANY) et amener lui-même la fenêtre de Git Credential Manager au premier plan dès
# qu'elle paraît (SetForegroundWindow; Microsoft Learn, « SetForegroundWindow », Remarks). Windows peut refuser malgré
# tout : l'installateur dit aussi où trouver la fenêtre. La surveillance tourne dans ce processus (runspace), pas dans
# un processus à part, qui n'aurait pas ce droit; elle s'arrête après 5 minutes ou dès la connexion faite.
# Git Credential Manager resté ouvert (2026-12-06, VM Windows ARM64) : après la connexion dans le navigateur, il ne se
# ferme pas, et Git l'attend sans fin. La surveillance l'arrête, comme on le ferait dans le Gestionnaire des tâches, quand
# sa fenêtre a paru, qu'il a attendu le navigateur (port en écoute), puis que pendant 30 secondes aucune de ses
# fenêtres n'est ouverte et qu'il n'attend plus le navigateur. Git reprend alors avec l'accès enregistré. Essais du
# 2026-12-07 : l'accès ne paraissait pas dans « cmdkey /list », mais l'installation s'est terminée sans nouvelle
# connexion dès Git Credential Manager arrêté (condition « cmdkey » du 2026-12-06 retirée); puis le port d'écoute de
# Git Credential Manager n'a pas été vu, et la surveillance l'a arrêté pendant la connexion dans le navigateur. Ce port
# passe probablement par HTTP.sys, qui l'ouvre au nom du processus System (4) : un port de Git Credential Manager, ou
# un port dynamique de System absent au début de la surveillance, compte comme une attente du navigateur. Tant qu'aucune
# attente n'a été vue, ou si les ports ne peuvent pas être lus, rien n'est arrêté : l'installateur s'arrête alors après
# 10 minutes, avec un message. La surveillance dure jusqu'à la fin des commandes Git de l'étape.
function SurveillerConnexionGitHub {
    if (-not $Assistant) { return }
    try {
        if (-not ("Portulan.Fenetre" -as [type])) {
            Add-Type -Namespace Portulan -Name Fenetre -ErrorAction Stop -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool AllowSetForegroundWindow(int dwProcessId);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
'@
        }
        [void][Portulan.Fenetre]::AllowSetForegroundWindow(-1)
        $script:EtatGitHub = [hashtable]::Synchronized(@{ arrete = $false })
        $script:SurveillanceGitHub = [powershell]::Create()
        [void]$script:SurveillanceGitHub.AddScript({
            param($etat)
            $deja = @()
            try { $deja = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Where-Object { $_.OwningProcess -eq 4 } | ForEach-Object { $_.LocalPort }) } catch { }
            $fin = (Get-Date).AddMinutes(10); $devant = $false; $vuEcoute = $false; $calme = $null
            while ((Get-Date) -lt $fin) {
                $gcm = @(Get-Process -Name "git-credential-manager*" -ErrorAction SilentlyContinue)
                $p = $gcm | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
                $ecoute = $false
                if ($gcm.Count) {
                    try {
                        $ecoute = @(Get-NetTCPConnection -State Listen -ErrorAction Stop | Where-Object {
                            ($gcm.Id -contains $_.OwningProcess) -or ($_.OwningProcess -eq 4 -and $_.LocalPort -ge 49152 -and $deja -notcontains $_.LocalPort) }).Count -gt 0
                    } catch { $ecoute = $true }
                    if ($ecoute) { $vuEcoute = $true }
                }
                if ($p) {
                    # Fenêtre « Connect to GitHub » devant l'installateur, une fois.
                    if (-not $devant) {
                        [void][Portulan.Fenetre]::ShowWindow($p.MainWindowHandle, 9)
                        [void][Portulan.Fenetre]::SetForegroundWindow($p.MainWindowHandle)
                        $devant = $true
                    }
                    $calme = $null
                } elseif ($gcm.Count) {
                    if ($ecoute -or -not $devant -or -not $vuEcoute) { $calme = $null }
                    elseif (-not $calme) { $calme = Get-Date }
                    elseif (((Get-Date) - $calme).TotalSeconds -ge 30) {
                        $gcm | Stop-Process -Force -ErrorAction SilentlyContinue
                        $etat.arrete = $true
                        $calme = $null
                    }
                } else { $calme = $null }
                Start-Sleep -Milliseconds 500
            }
        }).AddArgument($script:EtatGitHub)
        $script:SurveillanceGitHubEtat = $script:SurveillanceGitHub.BeginInvoke()
    } catch { }
}
function ArreterSurveillanceGitHub {
    if ($script:SurveillanceGitHub) {
        try { $script:SurveillanceGitHub.Stop(); $script:SurveillanceGitHub.Dispose() } catch { }
        $script:SurveillanceGitHub = $null
    }
}
function Arret($texte) { Write-Host ""; Write-Host $texte -ForegroundColor Red; exit 1 }
function CodeSilencieux([scriptblock]$commande) {
    # Commande externe, sans sortie, dont seul le code de retour compte. Sous Windows PowerShell 5.1,
    # rediriger la sortie d'erreur d'une commande externe avec $ErrorActionPreference = "Stop" la
    # transforme en erreur bloquante : la préférence passe à "Continue" le temps de la commande.
    $ancien = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try { & $commande *> $null; $code = $LASTEXITCODE } catch { $code = 1 }
    $ErrorActionPreference = $ancien
    return $code
}
function EcrireUtf8($chemin, $texte) {
    # UTF-8 sans BOM : Obsidian lit l'entête des notes à partir du premier caractère.
    [System.IO.File]::WriteAllText($chemin, $texte, (New-Object System.Text.UTF8Encoding($false)))
}
function LireJson($chemin) { return ([System.IO.File]::ReadAllText($chemin, [System.Text.Encoding]::UTF8) | ConvertFrom-Json) }
function EcrireJson($chemin, $objet) { EcrireUtf8 $chemin (ConvertTo-Json -InputObject $objet -Depth 20) }
function Propriete($objet, $nom, $defaut) {
    if (-not ($objet.PSObject.Properties.Name -contains $nom)) { $objet | Add-Member -NotePropertyName $nom -NotePropertyValue $defaut }
}
function CommandesPortulan($t, $complete) {
    # Commandes de Portulan dans Templater : « Insert » seulement. Templater traite une entrée en texte comme
    # « Insert » et « Create » à la fois; « Create » créerait une note vide en exécutant la commande.
    # Remplace les entrées existantes de ces commandes et ajoute celles qui manquent. Retourne $true si la liste a changé.
    Propriete $t "enabled_templates_hotkeys" @()
    # Depuis le 2026-11-05, Portulan n'inscrit plus aucune commande dans Templater : chaque action a un
    # seul accès (bouton créer, ruban, clic droit, boutons des notes). Les anciennes entrées sont retirées.
    $chemins = @()
    # Coffre existant : seules les entrées de Système/Portulan sont visées, jamais les modèles de l'utilisateur.
    $retirees = @("Système/Portulan/Mettre à jour Portulan.md", "Système/Portulan/Resynchroniser.md",
        "Système/Portulan/Ajouter au suivi.md", "Système/Portulan/Réunion d'équipe.md", "Système/Portulan/Projet suivi.md")
    if ($complete) { $retirees += @("Système/Modèles/Rencontre.md", "Système/Insérer/Entrée d'historique.md", "Système/Insérer/Dossier partagé.md") }
    $avant = ConvertTo-Json -InputObject @($t.enabled_templates_hotkeys) -Depth 5 -Compress
    $garder = @($t.enabled_templates_hotkeys | Where-Object { $_ } | Where-Object {
        $modele = if ($_ -is [string]) { $_ } else { $_.template }
        ($chemins -notcontains $modele) -and ($retirees -notcontains $modele)
    })
    $t.enabled_templates_hotkeys = $garder + @($chemins | ForEach-Object { [PSCustomObject]@{ template = $_; insert_enabled = $true; create_enabled = $false } })
    return ($avant -ne (ConvertTo-Json -InputObject @($t.enabled_templates_hotkeys) -Depth 5 -Compress))
}
function NettoyerAnciens($coffre, $complete) {
    # Fichiers remplacés le 2026-11-05 : commandes devenues des boutons, Formation devenu Évènement,
    # modèles d'insertion retirés. Seuls des fichiers de la configuration sont visés, jamais des notes.
    # Coffre existant : seulement Système\Portulan; les dossiers Modèles et Insérer peuvent appartenir à l'utilisateur.
    # Depuis la nouvelle structure (2026-11-28), aucun ancien fichier à retirer sous Windows.
    # Bouton « synchroniser » de la note Réglages : retiré le 2026-11-29 (icône et commande Synchroniser à la place).
}
function MettreAJourReglages($coffre, $modele) {
    # Réglages.md (2026-11-29) : les propriétés restent celles du coffre; le texte, sous les propriétés, vient de la
    # version (l'ancien texte avait encore le bouton Synchroniser, par exemple). Même règle que installer_portulan.sh.
    $cible = Join-Path $coffre "Portulan\Réglages.md"
    if (-not (Test-Path -LiteralPath $cible) -or -not (Test-Path -LiteralPath $modele)) { return }
    $entete = '(?s)\A---\r?\n.*?\r?\n---\r?\n'
    $c = [System.IO.File]::ReadAllText($cible, [System.Text.Encoding]::UTF8)
    $s = [System.IO.File]::ReadAllText($modele, [System.Text.Encoding]::UTF8)
    $mc = [regex]::Match($c, $entete); $ms = [regex]::Match($s, $entete)
    if ($mc.Success -and $ms.Success -and $c.Substring($mc.Length) -ne $s.Substring($ms.Length)) {
        EcrireUtf8 $cible ($c.Substring(0, $mc.Length) + $s.Substring($ms.Length))
        Write-Host "Réglages : texte mis à jour, propriétés conservées."
    }
}
function OuvrirObsidian($coffre, $note = "") {
    # Ouverture d'Obsidian à la fin de l'installation (2026-11-05) : le coffre est inscrit dans la liste
    # des coffres d'Obsidian (%APPDATA%\obsidian\obsidian.json) s'il n'y est pas, marqué « ouvert », puis
    # ouvert par son identifiant (obsidian://open?vault=<id>). L'adresse par chemin (?path=) affichait
    # l'écran de démarrage au lieu du coffre (essai du 2026-11-05).
    # Les étapes de sécurité (confiance, Templater) restent à l'utilisateur.
    # $note (2026-11-28) : chemin d'une note depuis la racine du coffre, sans .md, ouverte avec le coffre (paramètre
    # « file » de l'action « open », encodé : la barre oblique devient %2F, l'espace %20; aide d'Obsidian, « Obsidian URI »).
    try {
        $liste = Join-Path $env:APPDATA "obsidian\obsidian.json"
        $d = if (Test-Path -LiteralPath $liste) { LireJson $liste } else { [PSCustomObject]@{} }
        Propriete $d "vaults" ([PSCustomObject]@{})
        $chemin = (Resolve-Path -LiteralPath $coffre).Path.TrimEnd('\')
        $entree = @($d.vaults.PSObject.Properties | Where-Object { $_.Value.path -and ([string]$_.Value.path).TrimEnd('\') -ieq $chemin }) | Select-Object -First 1
        if ($entree) { $id = $entree.Name; Propriete $entree.Value "open" $true; $entree.Value.open = $true }
        else {
            $id = -join ((1..16) | ForEach-Object { "{0:x}" -f (Get-Random -Maximum 16) })
            $d.vaults | Add-Member -NotePropertyName $id -NotePropertyValue ([PSCustomObject]@{ path = $chemin; ts = [DateTimeOffset]::Now.ToUnixTimeMilliseconds(); open = $true })
        }
        New-Item -ItemType Directory -Force -Path (Split-Path $liste) | Out-Null
        EcrireJson $liste $d
        $adresse = "obsidian://open?vault=" + $id
        if ($note) { $adresse += "&file=" + [uri]::EscapeDataString($note) }
        # Mode assistant (2026-11-30) : l'installateur ouvre Obsidian au clic sur Terminer, après avoir montré les étapes.
        if ($Assistant) { Repere ("OUVRIR " + $adresse); return $true }
        # Obsidian.exe d'abord, avec l'adresse en argument (2026-11-30) : Obsidian installé à l'instant et
        # jamais lancé, Windows ne reconnaît pas encore l'adresse obsidian:// et affiche « Obtenir une application pour
        # ouvrir ce lien » (cause soupçonnée à l'essai 7, confirmée le 2026-11-30). L'adresse seule, si Obsidian.exe est
        # introuvable. Le coffre, marqué « ouvert » dans obsidian.json, s'ouvre de toute façon.
        $exe = @((Join-Path $env:LOCALAPPDATA "Programs\Obsidian\Obsidian.exe"), (Join-Path $env:ProgramFiles "Obsidian\Obsidian.exe")) |
            Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if ($exe) {
            Start-Process -FilePath $exe -ArgumentList ('"' + $adresse + '"')
            Write-Host "Obsidian lancé : $exe $adresse"
            return $true
        }
        Start-Process $adresse
        Write-Host "Obsidian.exe introuvable : ouverture par l'adresse $adresse"
        return $true
    } catch { Write-Host ("Ouverture d'Obsidian impossible : " + $_.Exception.Message); return $false }
}
function AjouterModule($coffre, $source, $nom) {
    # Copie le module s'il est absent (avec ses réglages de départ) et l'inscrit dans la liste des modules actifs.
    $dossier = Join-Path $coffre ".obsidian\plugins\$nom"
    $nouveau = -not (Test-Path -LiteralPath (Join-Path $dossier "main.js"))
    if ($nouveau) {
        New-Item -ItemType Directory -Force -Path $dossier | Out-Null
        Get-ChildItem -LiteralPath (Join-Path $source "modules\$nom") -Force | Copy-Item -Destination $dossier -Force
        $libelle = @{ "templater-obsidian" = "Templater"; "obsidian-git" = "Git" }[$nom]
        if (-not $libelle) { $libelle = $nom }
        Write-Host "Module complémentaire $libelle installé."
    } else {
        Write-Host "Module complémentaire $nom déjà présent : ses réglages sont complétés, non remplacés."
    }
    $liste = Join-Path $coffre ".obsidian\community-plugins.json"
    $actifs = @()
    if (Test-Path -LiteralPath $liste) { $actifs = @(LireJson $liste) }
    if ($actifs -notcontains $nom) { $actifs += $nom; EcrireJson $liste $actifs }
    return $nouveau
}

Write-Host "Installation de Portulan" -ForegroundColor Cyan

# --- Coffre -------------------------------------------------------------------
# Le coffre vient de la page « Coffre » de l'installateur : nouveau (dossier absent ou vide) ou existant (.obsidian).
$coffre = $CheminCoffre.TrimEnd('\')
if ((Test-Path -LiteralPath $coffre) -and -not (Test-Path -LiteralPath (Join-Path $coffre ".obsidian")) -and @(Get-ChildItem -LiteralPath $coffre -Force).Count -gt 0) {
    Arret "Le dossier $coffre existe déjà et contient des fichiers qui ne forment pas un coffre Obsidian. Choisir un autre dossier."
}
$nouveauCoffre = -not (Test-Path -LiteralPath (Join-Path $coffre ".obsidian"))
Write-Host "Coffre : $coffre"
# Coffre dans OneDrive : accepté (2026-11-05).
if (Get-Process -Name "Obsidian" -ErrorAction SilentlyContinue) {
    Arret "Obsidian est ouvert. Le quitter complètement, puis relancer ce script."
}

# --- Cas du coffre, avant l'installation des logiciels ------------------------------------
# Le cas se reconnaît d'après le contenu du coffre, sans Git. Les choix sont déjà confirmés dans l'installateur.
function LireVersion($chemin) {
    if (-not (Test-Path -LiteralPath $chemin)) { return "inconnue" }
    $m = [regex]::Match([System.IO.File]::ReadAllText($chemin, [System.Text.Encoding]::UTF8), '(?m)^version:\s*(\S+)')
    if ($m.Success) { return $m.Groups[1].Value }
    return "inconnue"
}
$versionPaquet = LireVersion (Join-Path $Fichiers "configuration minimale\Portulan\Machines\Version.md")
# Date de la version (2026-11-29), écrite par la production dans Version.md : affichée entre parenthèses après le numéro.
$dateVersion = ""
try { $mDate = [regex]::Match([System.IO.File]::ReadAllText((Join-Path $Fichiers "configuration minimale\Portulan\Machines\Version.md"), [System.Text.Encoding]::UTF8), '(?m)^date:\s*(\S+)'); if ($mDate.Success) { $dateVersion = " (" + $mDate.Groups[1].Value + ")" } } catch { }
# Coffre déjà installé : la copie du répertoire GitHub est reliée à portulan-bibudem/commun-rcs (commun-<client> : un
# répertoire par client). Anciens noms : portulan-rcs/portulan, tracepart, suivi-rcs, rcs-udem; GitHub redirige les anciennes adresses.
$configDepot = Join-Path $coffre "Portulan\Commun\.git\config"
$installe = (Test-Path -LiteralPath $configDepot) -and
    ([System.IO.File]::ReadAllText($configDepot) -match '(?m)(rcs-udem|portulan-rcs|portulan-bibudem)/(commun-[a-z0-9-]+|commun|portulan|tracepart|suivi-rcs)(\.git)?/?\s*$')
$notes = @(Get-ChildItem -LiteralPath $coffre -Recurse -Filter *.md -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notlike "*\.obsidian\*" -and $_.FullName -notlike "$Fichiers*" -and $_.Name -notin @("Bienvenue.md", "Welcome.md") })
$modules = Join-Path $coffre ".obsidian\community-plugins.json"
$existant = ($notes.Count -gt 0) -or ((Test-Path -LiteralPath $modules) -and @(LireJson $modules).Count -gt 0)
# Reprise : la configuration standard est déjà là (installation précédente interrompue avant la
# copie du répertoire GitHub). L'installation reprend à la copie, sans toucher à la configuration.
$reprise = Test-Path -LiteralPath (Join-Path $coffre "Portulan\Machines\Modèles automatiques\Projet.md")
# Deuxième appareil (2026-11-24) : le coffre, synchronisé depuis un autre appareil, contient déjà Portulan,
# et son module Git désigne le dossier Portulan/Commun, mais sans copie du répertoire GitHub (Sync ne copie pas .git).
# L'installation reprend alors à la copie, sans toucher à la configuration.
$moduleGit = Join-Path $coffre ".obsidian\plugins\obsidian-git\data.json"
$deuxieme = (-not $installe) -and (Test-Path -LiteralPath (Join-Path $coffre "Portulan\Machines\Script.md")) -and
    (Test-Path -LiteralPath $moduleGit) -and ("$((LireJson $moduleGit).basePath)".Normalize() -eq "Portulan/Commun".Normalize())
if ($deuxieme) { $reprise = $true }
if ($reprise) { $existant = $false }
if ($installe) {
    Titre "Mise à jour"
    $avant = LireVersion (Join-Path $coffre "Portulan\Machines\Version.md")
    $apres = LireVersion (Join-Path $Fichiers "configuration minimale\Portulan\Machines\Version.md")
    Write-Host "Portulan est déjà installé dans ce coffre."
    Write-Host "Version installée : $avant. Version de ce paquet : $apres."
} elseif (-not $nouveauCoffre) {
    Titre "Coffre"
    if ($deuxieme) {
        Write-Host "Portulan est déjà configuré dans ce coffre, par un autre appareil. L'installation reprendra à la copie du répertoire GitHub."
    } elseif ($reprise) {
        Write-Host "La configuration d'un nouveau coffre est déjà dans ce coffre. L'installation reprendra à la copie du répertoire GitHub."
    } elseif ($existant) {
        Write-Host "Ce coffre contient déjà $($notes.Count) note(s). Portulan y sera ajouté : script de suivi, modèle de note de projet, tableau de suivi, modules complémentaires Templater et Git. Les notes et les réglages du coffre sont conservés."
    } else {
        Write-Host "Ce coffre ne contient encore aucune note. Il recevra donc la configuration complète d'un nouveau coffre : réglages d'Obsidian, modules complémentaires, dossiers, modèles, note « Échéances » et tableau de suivi."
    }
}

# --- Logiciels : Git pour Windows et Obsidian, installés par winget s'ils manquent ------------
function RafraichirChemin {
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
}
function InstallerWinget($id, $nomLogiciel, $lien) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Arret "$nomLogiciel est absent et WinGet n'est pas disponible. Installer $nomLogiciel ($lien), puis relancer ce script."
    }
    # Installation pour l'utilisateur seulement (--scope user) : sans droits d'administrateur,
    # dans %LOCALAPPDATA%\Programs.
    # Git pour Windows s'installe pour tous les utilisateurs une fois la fenêtre acceptée : la mention
    # « pour cet utilisateur seulement » ne vaut que pour Obsidian.
    Repere ("DETAIL " + $(if ($id -eq "Git.Git") { "git" } else { "obsidian" }))
    if ($id -eq "Git.Git") { Write-Host "Installation de $nomLogiciel par WinGet." }
    else { Write-Host "Installation de $nomLogiciel par WinGet, pour cet utilisateur seulement." }
    # Git pour Windows demande les droits d'administrateur malgré --scope user (essai 22) : le même
    # installateur sert aux deux portées dans le manifeste WinGet (ElevationRequirement: elevatesSelf).
    if ($id -eq "Git.Git") { Write-Host "Une fenêtre « Contrôle de compte d'utilisateur » peut apparaître pour Git pour Windows : sélectionner « Oui »." -ForegroundColor Yellow }
    winget install --id $id -e --source winget --scope user --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
    if ($LASTEXITCODE -ne 0) {
        Arret "L'installation de $nomLogiciel a échoué (code $LASTEXITCODE). Installer $nomLogiciel ($lien), puis relancer ce script."
    }
    RafraichirChemin
}
Titre "Logiciels"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    InstallerWinget "Git.Git" "Git pour Windows" "git-scm.com"
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Arret "Git est installé, mais Windows ne le trouve pas encore. Fermer l'installateur, puis le relancer."
    }
}
Write-Host (git --version)
$aide = (git config --get credential.helper) 2>$null
if ($aide -notmatch "manager") {
    Write-Host "Attention : Git Credential Manager n'est pas configuré (credential.helper = '$aide'). La connexion à GitHub pourrait échouer." -ForegroundColor Yellow
}
$exeObsidian = @((Join-Path $env:LOCALAPPDATA "Programs\Obsidian\Obsidian.exe"), (Join-Path $env:ProgramFiles "Obsidian\Obsidian.exe")) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $exeObsidian) {
    if ((CodeSilencieux { winget list --id Obsidian.Obsidian -e --accept-source-agreements --disable-interactivity }) -ne 0) { InstallerWinget "Obsidian.Obsidian" "Obsidian" "obsidian.md/download" }
}
Write-Host "Obsidian : installé."
if ($nouveauCoffre) {
    New-Item -ItemType Directory -Force -Path $coffre | Out-Null
    Write-Host "Coffre créé : $coffre"
}

Titre "Identité Git"
$nom = (git config --global user.name) 2>$null
$courriel = (git config --global user.email) 2>$null
if (-not $nom) {
    $nom = $NomComplet
    if (-not $nom) { Arret "Le nom est obligatoire." }
    git config --global user.name "$nom"
}
if (-not $courriel) {
    $courriel = $AdresseCourriel
    if (-not $courriel) { Arret "Le courriel est obligatoire." }
    git config --global user.email "$courriel"
}
Write-Host "Nom et courriel qui seront inscrits dans le répertoire GitHub commun : $nom <$courriel>"

# --- Mise à jour d'un coffre déjà installé ------------------------------------------
# Un coffre dont Portulan\Commun est déjà relié au répertoire GitHub commun est mis à jour :
# modèles, vues et script de suivi remplacés; notes, note de réglages et réglages d'Obsidian conservés.
# Type de la propriété « version » de Version.md : texte (2026.11.0). Une version antérieure,
# au format de date (2026-11-02), a pu faire enregistrer le type « date » dans .obsidian/types.json.
function TypeVersionTexte($coffre) {
    $chemin = Join-Path $coffre ".obsidian\types.json"
    if (-not (Test-Path -LiteralPath $chemin)) { EcrireUtf8 $chemin "{`n  ""types"": {`n    ""version"": ""text""`n  }`n}"; return }
    $texte = [System.IO.File]::ReadAllText($chemin, [System.Text.Encoding]::UTF8)
    if ($texte -match '"version"\s*:') { $texte = [regex]::Replace($texte, '"version"\s*:\s*"[^"]*"', '"version": "text"') }
    elseif ($texte -match '"types"\s*:\s*\{\s*\}') { $texte = [regex]::Replace($texte, '"types"\s*:\s*\{\s*\}', "`"types`": {`n    `"version`": `"text`"`n  }") }
    else { $texte = [regex]::Replace($texte, '"types"\s*:\s*\{', "`"types`": {`n    `"version`": `"text`",") }
    EcrireUtf8 $chemin $texte
}
# Copie un dossier dans un autre, fichier par fichier, en remplaçant les fichiers présents.
# Les chemins se construisent par les noms des éléments : %TEMP% peut être écrit sous sa forme courte
# (nom 8.3 du dossier d'utilisateur, comme PRENOM~1) alors que Windows renvoie la forme longue, ce qui faussait un calcul de position.
function CopierDossier($de, $vers, $exclus) {
    New-Item -ItemType Directory -Force -Path $vers | Out-Null
    foreach ($e in Get-ChildItem -LiteralPath $de -Force) {
        $cible = Join-Path $vers $e.Name
        if ($e.PSIsContainer) { CopierDossier $e.FullName $cible $exclus }
        elseif ($exclus -notcontains $e.Name) { Copy-Item -LiteralPath $e.FullName -Destination $cible -Force }
    }
}
# Mise à jour confirmée avant l'installation des logiciels (voir « Confirmation »).
if ($installe) {
    Titre "Mise à jour des fichiers"
    $source = Join-Path $Fichiers "configuration minimale"
    $complete = Test-Path -LiteralPath (Join-Path $coffre "Portulan\Machines\Modèles automatiques\Projet.md")
    if ($complete) {
        # Configuration standard : remplacer le dossier Portulan, sauf ce qui est à l'utilisateur (Réglages et
        # tableaux qu'il adapte) et la copie du répertoire GitHub (Commun, absente du paquet). Le style aussi.
        $tmp = Join-Path $env:TEMP ("portulan-" + [guid]::NewGuid())
        Expand-Archive -LiteralPath (Join-Path $Fichiers "configuration standard.zip") -DestinationPath $tmp -Force
        CopierDossier (Join-Path $tmp "Portulan") (Join-Path $coffre "Portulan") @("Réglages.md", "Projets.base", "Échéances.md")
        MettreAJourReglages $coffre (Join-Path $tmp "Portulan\Réglages.md")
        $style = ".obsidian\snippets\github-primer.css"
        if (Test-Path -LiteralPath (Join-Path $tmp $style)) {
            New-Item -ItemType Directory -Force -Path (Split-Path (Join-Path $coffre $style)) | Out-Null
            Copy-Item -LiteralPath (Join-Path $tmp $style) -Destination (Join-Path $coffre $style) -Force
        }
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "Dossier Portulan et style remplacés (réglages et tableaux conservés)."
    } else {
        # Configuration minimale : remplacer le script de suivi, le modèle Projet, le journal des modifications et la bannière.
        CopierDossier (Join-Path $source "Portulan\Machines") (Join-Path $coffre "Portulan\Machines") @()
        Copy-Item -LiteralPath (Join-Path $source "Portulan\Journal des modifications.md") -Destination (Join-Path $coffre "Portulan") -Force
        MettreAJourReglages $coffre (Join-Path $source "Portulan\Réglages.md")
        Write-Host "Script de suivi et modèle Projet remplacés."
    }
    TypeVersionTexte $coffre
    NettoyerAnciens $coffre $complete
    # Anciennes commandes de Portulan retirées de Templater (2026-11-05).
    $chemin = Join-Path $coffre ".obsidian\plugins\templater-obsidian\data.json"
    if (Test-Path -LiteralPath $chemin) {
        $t = LireJson $chemin
        if (CommandesPortulan $t $complete) {
            EcrireJson $chemin $t
            Write-Host "Anciennes commandes de Portulan retirées de Templater."
        }
    }
    Write-Host "Les notes, les propriétés de la note « Réglages » et les réglages d'Obsidian sont conservés."
    Remove-Item -LiteralPath $Fichiers -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem -LiteralPath $coffre -Filter "portulan_script-installation*.zip" -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    Write-Host ""
    Repere "MISEAJOUR"
    if (OuvrirObsidian $coffre) { Write-Host "Mise à jour terminée : version $apres. Le script ouvre Obsidian sur ce coffre." -ForegroundColor Green }
    else { Write-Host "Mise à jour terminée : version $apres. Ouvrir Obsidian sur ce coffre." -ForegroundColor Green }
    exit 0
}

# --- Configuration ---------------------------------------------------------------
# Le cas ($existant, $reprise) est reconnu et confirmé avant l'installation des logiciels.
Titre "Configuration du coffre"

# Mode assistant sans « para » : configuration réduite, même dans un coffre neuf (2026-11-28, option A).
$reduite = $existant -or (-not (Option "para") -and -not $reprise)
if ($reprise) {
} elseif ($reduite) {
    $source = Join-Path $Fichiers "configuration minimale"
    $git = Join-Path $coffre ".obsidian\plugins\obsidian-git\data.json"
    if ((Test-Path -LiteralPath (Join-Path $coffre ".git")) -or ((Test-Path -LiteralPath $git) -and (LireJson $git).basePath)) {
        Arret "Le module Git de ce coffre sert déjà à un autre répertoire. Le module ne gère qu'un répertoire à la fois : écrire à Hugo Bernier (hugo.bernier@umontreal.ca) avant d'installer le système de suivi."
    }
    # Dossier Portulan : script, modèle, journal des modifications et accueil remplacés; Réglages et tableaux conservés s'ils existent.
    $portulan = Join-Path $coffre "Portulan"
    CopierDossier (Join-Path $source "Portulan\Machines") (Join-Path $portulan "Machines") @()
    Copy-Item -LiteralPath (Join-Path $source "Portulan\Journal des modifications.md") -Destination $portulan -Force
    Copy-Item -LiteralPath (Join-Path $source "Portulan\Lisez-moi.md") -Destination $portulan -Force
    if (-not (Test-Path -LiteralPath (Join-Path $portulan "Réglages.md"))) {
        Copy-Item -LiteralPath (Join-Path $source "Portulan\Réglages.md") -Destination $portulan
    }
    $tableaux = Join-Path $portulan "Tableaux"
    New-Item -ItemType Directory -Force -Path $tableaux | Out-Null
    if (-not (Test-Path -LiteralPath (Join-Path $tableaux "Projets communs.base"))) {
        Copy-Item -LiteralPath (Join-Path $source "Portulan\Tableaux\Projets communs.base") -Destination $tableaux
    }
    TypeVersionTexte $coffre
    NettoyerAnciens $coffre $false
    Write-Host "Portulan copié dans le dossier Portulan du coffre."

    # PARA dans un coffre existant (mode assistant, option « para », 2026-11-28) : dossiers de classement, modèles,
    # tableaux et modules de la configuration standard, ajoutés sans rien déplacer ni remplacer chez l'utilisateur.
    # Le style de Portulan n'est pas imposé : l'apparence du coffre reste celle de l'utilisateur.
    $paraExistant = Option "para"
    if ($paraExistant) {
        $tmp = Join-Path $env:TEMP ("portulan-" + [guid]::NewGuid())
        Expand-Archive -LiteralPath (Join-Path $Fichiers "configuration standard.zip") -DestinationPath $tmp -Force
        foreach ($d in @("À classer", "0. Journal", "1. Projets", "2. Dossiers", "3. Ressources", "4. Archives", "5. Contacts\Personnes", "5. Contacts\Organisations")) {
            New-Item -ItemType Directory -Force -Path (Join-Path $coffre $d) | Out-Null
        }
        CopierDossier (Join-Path $tmp "Portulan\Machines") (Join-Path $portulan "Machines") @()
        CopierDossier (Join-Path $tmp "Portulan\Modèles") (Join-Path $portulan "Modèles") @()
        foreach ($f in @("Projets.base", "Échéances.md")) {
            if (-not (Test-Path -LiteralPath (Join-Path $tableaux $f))) { Copy-Item -LiteralPath (Join-Path $tmp "Portulan\Tableaux\$f") -Destination $tableaux }
        }
        # Lisez-moi complet (Accueil.md avant le 2026-12-02), avec la seule bannière sombre : sans le style de Portulan, rien ne cacherait la claire.
        $accueil = [System.IO.File]::ReadAllText((Join-Path $tmp "Portulan\Lisez-moi.md"), [System.Text.Encoding]::UTF8)
        EcrireUtf8 (Join-Path $portulan "Lisez-moi.md") ($accueil.Replace("![[portulan-banniere-clair.svg]]", ""))
        # Module Tasks (Échéances), s'il manque. Dataview retiré de Portulan le 2026-11-29 : aucun bloc ne s'en sert.
        foreach ($m in @("obsidian-tasks-plugin", "omnisearch")) {   # Omnisearch : recherche de la Passerelle (2026-12-01)
            $de = Join-Path $tmp ".obsidian\plugins\$m"
            $vers = Join-Path $coffre ".obsidian\plugins\$m"
            if ((Test-Path -LiteralPath $de) -and -not (Test-Path -LiteralPath (Join-Path $vers "main.js"))) {
                CopierDossier $de $vers @()
                $liste = Join-Path $coffre ".obsidian\community-plugins.json"
                $actifs = @(); if (Test-Path -LiteralPath $liste) { $actifs = @(LireJson $liste) }
                if ($actifs -notcontains $m) { $actifs += $m; EcrireJson $liste $actifs }
                Write-Host "Module complémentaire $m installé."
            }
        }
        $modeleTemplater = LireJson (Join-Path $tmp ".obsidian\plugins\templater-obsidian\data.json")
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "Classement PARA ajouté : dossiers « À classer » à « 5. Contacts », modèles, Projets et Échéances."
    }

    # Templater : ajouter le script de démarrage et les deux commandes, sans toucher au reste.
    if (-not (AjouterModule $coffre $source "templater-obsidian")) {
        $chemin = Join-Path $coffre ".obsidian\plugins\templater-obsidian\data.json"
        $t = New-Object PSObject
        if (Test-Path -LiteralPath $chemin) { $t = LireJson $chemin }
        Propriete $t "startup_templates" @()
        Propriete $t "enabled_templates_hotkeys" @()
        $miroir = "Portulan/Machines/Script.md"
        $demarrage = @($t.startup_templates | Where-Object { $_ })
        if ($demarrage -notcontains $miroir) { $demarrage += $miroir }
        $t.startup_templates = $demarrage
        CommandesPortulan $t $false | Out-Null   # le menu + remplace le raccourci « Projet suivi » (2026-11-05, menu + depuis le 2026-11-11)
        EcrireJson $chemin $t
        Write-Host "Réglages de Templater complétés : script de démarrage."
    }

    # PARA : modèles des dossiers de classement, dossier des modèles et scripts de démarrage de la configuration
    # standard, ajoutés aux réglages de Templater. Une règle de l'utilisateur pour le même dossier est gardée.
    if ($paraExistant) {
        $chemin = Join-Path $coffre ".obsidian\plugins\templater-obsidian\data.json"
        $t = LireJson $chemin
        Propriete $t "folder_templates" @()
        Propriete $t "startup_templates" @()
        Propriete $t "templates_folder" ""
        $regles = @($t.folder_templates | Where-Object { $_ -and $_.folder })
        foreach ($r in @($modeleTemplater.folder_templates)) {
            if (-not ($regles | Where-Object { $_.folder -eq $r.folder })) { $regles += $r }
        }
        $t.folder_templates = $regles
        if (-not $t.templates_folder) { $t.templates_folder = $modeleTemplater.templates_folder }
        $demarrage = @($t.startup_templates | Where-Object { $_ })
        foreach ($d in @($modeleTemplater.startup_templates)) { if ($demarrage -notcontains $d) { $demarrage += $d } }
        $t.startup_templates = $demarrage
        Propriete $t "trigger_on_file_creation_mode" "folder"
        if ($t.trigger_on_file_creation_mode -eq "none") { $t.trigger_on_file_creation_mode = "folder" }
        EcrireJson $chemin $t
        Write-Host "Réglages de Templater complétés : modèles des dossiers PARA et scripts de démarrage."
    }

    # Modèle Projet appliqué à un dossier : toute note créée dans ce dossier devient une note de projet. Le dossier vient
    # de la page Organisation de l'installateur (coffre existant sans PARA).
    if ($paraExistant) { $dossierProjets = "" }   # les modèles PARA s'appliquent déjà à « 1. Projets »
    else { $dossierProjets = $DossierDesProjets }
    if ($dossierProjets) {
        $dossierProjets = $dossierProjets.Trim("/\ ").Replace("\", "/")
        if (-not (Test-Path -LiteralPath (Join-Path $coffre $dossierProjets))) { Write-Host "Dossier créé : $dossierProjets" }
        New-Item -ItemType Directory -Force -Path (Join-Path $coffre $dossierProjets) | Out-Null
        $chemin = Join-Path $coffre ".obsidian\plugins\templater-obsidian\data.json"
        $t = LireJson $chemin
        Propriete $t "folder_templates" @()
        $regles = @($t.folder_templates | Where-Object { $_ -and $_.folder })
        if (-not ($regles | Where-Object { $_.folder -eq $dossierProjets })) {
            $regles += [PSCustomObject]@{ folder = $dossierProjets; template = "Portulan/Machines/Projet suivi.md" }
            $t.folder_templates = $regles
            Propriete $t "trigger_on_file_creation_mode" "folder"
            if ($t.trigger_on_file_creation_mode -eq "none") { $t.trigger_on_file_creation_mode = "folder" }
            EcrireJson $chemin $t
            Write-Host "Modèle Projet associé au dossier : $dossierProjets"
            if ($t.trigger_on_file_creation_mode -ne "folder") {
                Write-Host "Attention : Templater applique ses modèles selon un autre mode ($($t.trigger_on_file_creation_mode)). Utiliser plutôt la commande de création « Projet suivi »." -ForegroundColor Yellow
            }
        } else {
            Write-Host "Le dossier $dossierProjets a déjà un modèle dans Templater : rien n'est changé."
        }
    }

    # Dossier Portulan ignoré par Templater à la création des fichiers (2026-11-30) : un modèle déposé par Obsidian Sync
    # sur un deuxième appareil était exécuté sur place (« Trigger Templater on new file creation »).
    # Templater 2.27.0 attend des objets {"folder": ...} et écarte au chargement toute entrée sans « folder » :
    # une entrée en texte (posée par la première version de ce correctif) est remplacée.
    $chemin = Join-Path $coffre ".obsidian\plugins\templater-obsidian\data.json"
    if (Test-Path -LiteralPath $chemin) {
        $t = LireJson $chemin
        Propriete $t "ignore_folders_on_creation" @()
        $avant = @($t.ignore_folders_on_creation | Where-Object { $null -ne $_ })
        $ignores = @($avant | Where-Object { $_ -isnot [string] -and $_.folder })
        $manque = -not ($ignores | Where-Object { $_.folder -eq "Portulan" })
        if ($manque) { $ignores += [PSCustomObject]@{ folder = "Portulan" } }
        if ($manque -or $ignores.Count -ne $avant.Count) {
            $t.ignore_folders_on_creation = @($ignores)
            EcrireJson $chemin $t
            Write-Host "Templater : le dossier Portulan est ignoré à la création des fichiers."
        }
        # Dossier des modèles de Templater (2026-11-30) : « Portulan/Modèles », comme la configuration standard. Une autre
        # valeur sous « Portulan » (« Portulan », « Portulan/Commun ») proposait les scripts et les données comme modèles, et
        # Templater ignore toute nouvelle note dont le chemin contient ce texte. Une valeur hors de Portulan est gardée.
        Propriete $t "templates_folder" ""
        $dossierModeles = "$($t.templates_folder)".Trim("/")
        if (($dossierModeles -eq "Portulan" -or $dossierModeles.StartsWith("Portulan/")) -and $dossierModeles -ne "Portulan/Modèles" -and
                (Test-Path -LiteralPath (Join-Path $coffre "Portulan\Modèles"))) {
            $t.templates_folder = "Portulan/Modèles"
            EcrireJson $chemin $t
            Write-Host "Templater : dossier des modèles réglé sur Portulan/Modèles."
        }
    }

    # Git : régler le dossier du répertoire GitHub, l'envoi et la récupération.
    if (-not (AjouterModule $coffre $source "obsidian-git")) {
        $g = New-Object PSObject
        if (Test-Path -LiteralPath $git) { $g = LireJson $git }
        $modele = LireJson (Join-Path $source "modules\obsidian-git\data.json")
        foreach ($cle in @("basePath", "autoSaveInterval", "autoPullInterval", "autoPullOnBoot", "commitMessage", "autoCommitMessage", "disablePopups", "disablePopupsForNoChanges", "showErrorNotices")) {
            Propriete $g $cle $null
            $g.$cle = $modele.$cle
        }
        EcrireJson $git $g
        Write-Host "Réglages du module Git complétés."
    }
} else {
    Expand-Archive -LiteralPath (Join-Path $Fichiers "configuration standard.zip") -DestinationPath $coffre -Force
    Write-Host "Configuration copiée dans $coffre"
    # Apparence, configuration standard seulement : valeur « theme » de .obsidian/appearance.json.
    # moonstone : clair; obsidian : sombre; system : selon Windows. Modifiable ensuite dans
    # Paramètres → Apparence.
    $themes = @{ "1" = "moonstone"; "2" = "obsidian"; "3" = "system" }
    $choix = @{ "claire" = "1"; "sombre" = "2"; "systeme" = "3"; "" = "3" }[$Theme]
    $apparence = Join-Path $coffre ".obsidian\appearance.json"
    $a = LireJson $apparence
    Propriete $a "theme" ""
    $a.theme = $themes[$choix]
    EcrireJson $apparence $a
    Write-Host ("Apparence : " + @{ "1" = "claire"; "2" = "sombre"; "3" = "selon le réglage de Windows" }[$choix] + ". Modifiable dans Paramètres → Apparence.")
}

# Apparence d'un coffre existant ou en configuration réduite (mode assistant) : seulement le thème de base.
if ($Theme -and $reduite) {
    $apparence = Join-Path $coffre ".obsidian\appearance.json"
    $a = if (Test-Path -LiteralPath $apparence) { LireJson $apparence } else { [PSCustomObject]@{} }
    Propriete $a "theme" ""
    $a.theme = @{ "claire" = "moonstone"; "sombre" = "obsidian"; "systeme" = "system" }[$Theme]
    EcrireJson $apparence $a
}

# --- GitHub : copie du répertoire commun ---------------------------------------------------
# Étape propre à GitHub : à retirer si Relay remplace GitHub (voir « Relay » dans CLAUDE.md du projet).
Titre "Copie du répertoire GitHub partagé"
$cible = Join-Path $coffre "Portulan\Commun"
if (Test-Path -LiteralPath (Join-Path $cible ".git")) {
    Write-Host "Le répertoire GitHub est déjà copié : $cible"
} else {
    # Dossier Portulan\Commun déjà présent, sans copie Git (2026-11-24) : apporté par un service de synchronisation,
    # qui ne copie pas .git. git clone exige un dossier absent ou vide. Rien n'est supprimé ni déplacé.
    if ((Test-Path -LiteralPath $cible) -and @(Get-ChildItem -LiteralPath $cible -Force).Count -gt 0) {
        Arret "Le dossier $cible existe déjà, sans copie du répertoire GitHub. Il vient sans doute d'un service de synchronisation, comme Obsidian Sync. 1. Sur chaque appareil, exclure ce dossier de la synchronisation (Obsidian Sync : Paramètres → Sync → Dossiers exclus). 2. Déplacer le dossier hors du coffre, par exemple sur le Bureau. 3. Relancer ce script."
    }
    Repere "DETAIL github"
    SurveillerConnexionGitHub
    Write-Host "Une fenêtre « Connect to GitHub » peut apparaître : sélectionner « Sign in with your browser »,"
    Write-Host "se connecter, puis sélectionner « Authorize git-ecosystem »."
    # Accès en lecture, vérifié avant toute copie. Limite de 10 minutes (2026-12-06) : au-delà, l'installateur s'arrête
    # avec un message, au lieu d'attendre sans fin.
    $sortieGit = Join-Path $env:TEMP "portulan-acces-github.txt"
    $acces = Start-Process -FilePath "git" -ArgumentList @("ls-remote", $Depot, "HEAD") -NoNewWindow -PassThru `
        -RedirectStandardOutput $sortieGit -RedirectStandardError "$sortieGit.err"
    $null = $acces.Handle   # garde le code de retour lisible après WaitForExit (Windows PowerShell 5.1)
    if (-not $acces.WaitForExit(600000)) {
        CodeSilencieux { taskkill /T /F /PID $acces.Id } | Out-Null
        Get-Process -Name "git-credential-manager*" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        ArreterSurveillanceGitHub
        Arret "La connexion à GitHub n'a pas abouti en 10 minutes. Ouvrez PowerShell, lancez « git ls-remote $Depot HEAD » et connectez-vous si GitHub le demande, puis relancez l'installateur. Si l'accès est refusé, vérifiez l'invitation à l'organisation portulan-bibudem."
    }
    $codeAcces = $acces.ExitCode
    if ($codeAcces -ne 0) {
        ArreterSurveillanceGitHub
        if ($script:EtatGitHub -and $script:EtatGitHub.arrete) {
            Arret "Git Credential Manager restait ouvert après la connexion; l'installateur l'a arrêté, mais l'accès à GitHub n'a pas pu être vérifié. Relancez l'installateur et, si GitHub le demande, reconnectez-vous."
        }
        Arret "Accès refusé au répertoire GitHub portulan-bibudem/commun-rcs. Vérifier que l'invitation à l'organisation portulan-bibudem est acceptée (courriel de GitHub) et que la double authentification est configurée, puis relancer ce script."
    }
    if ($script:EtatGitHub -and $script:EtatGitHub.arrete) {
        Write-Host "Git Credential Manager restait ouvert après la connexion : l'installateur l'a arrêté. L'accès à GitHub est enregistré."
    }
    Repere "DETAIL copie"
    git clone $Depot "$cible"
    $codeCopie = $LASTEXITCODE
    ArreterSurveillanceGitHub   # après la copie : Git Credential Manager y sert aussi
    if ($codeCopie -ne 0) {
        Arret "La copie du répertoire GitHub a échoué. Vérifier que l'invitation à l'organisation portulan-bibudem est acceptée et que la double authentification est configurée, puis relancer ce script."
    }
}

# Accès en écriture : un envoi à blanc, sans rien envoyer. Sans ce droit, les fichiers de
# métadonnées ne partiraient pas; l'installation continue, mais la personne-ressource doit corriger l'accès.
if ((CodeSilencieux { git -C "$cible" push --dry-run --quiet origin HEAD }) -ne 0) {
    Write-Host "Attention : le compte GitHub n'a pas le droit d'écriture sur portulan-bibudem/commun-rcs. Les projets de ce coffre n'apparaîtront pas au tableau des autres utilisateurs. Écrivez à Hugo Bernier (hugo.bernier@umontreal.ca) : le compte doit être dans l'équipe GitHub RCS." -ForegroundColor Yellow
}

# --- Réglages du suivi ---------------------------------------------------------
Titre "Identité de l'utilisateur"
$reglages = Join-Path $coffre "Portulan\Réglages.md"
if (-not (Test-Path -LiteralPath $reglages)) { Arret "Note introuvable : $reglages" }
# Le nom vient d'être inscrit pour l'identité Git : il sert aussi au suivi, sans redemander.
# Une identité Git déjà présente peut avoir une autre forme : le nom du suivi est alors demandé.
$nomSuivi = if ($NomComplet) { $NomComplet } else { $nom }
$valeur = $nomSuivi
if ($nomSuivi -match '[:#"]') { $valeur = '"' + ($nomSuivi -replace '"', '\"') + '"' }
$texte = [System.IO.File]::ReadAllText($reglages, [System.Text.Encoding]::UTF8)
# La valeur peut être sur la même ligne (« responsable: Prénom Nom ») ou en liste sur les lignes suivantes.
$texte = [regex]::Replace($texte, '(?m)^responsable:[^\r\n]*(\r?\n[ \t]+- [^\r\n]*)*', "responsable: $valeur", 1)
$texte = [regex]::Replace($texte, '(?m)^suivi_actif:.*$', 'suivi_actif: true', 1)
# Options de l'assistant (2026-11-28) : une case par option, dans les propriétés de la note Réglages.
function Case($texte, $cle, $valeur) {
    $v = if ($valeur) { "true" } else { "false" }
    if ($texte -match "(?m)^$cle\s*:") { return [regex]::Replace($texte, "(?m)^$cle\s*:.*$", "${cle}: $v", 1) }
    return [regex]::Replace($texte, '(?m)^suivi_actif:.*$', "`$0`n${cle}: $v", 1)
}
$para = Option "para"
$texte = Case $texte "journal_quotidien_au_demarrage" (Option "journal")
$texte = Case $texte "contacts_actif" (Option "contacts")
$texte = Case $texte "taches_actives" (Option "taches")
$texte = Case $texte "menus_proprietes" (Option "menus")
$texte = Case $texte "idees_actif" (Option "idees")   # 2026-11-29
$texte = Case $texte "zotero_actif" (Option "zotero")
$texte = Case $texte "archivage_actif" ($para -and (Option "archivage"))
# Suppression (2026-11-28) : un réglage par espace, offert avec son option et le classement PARA.
$texte = Case $texte "suppression_onedrive" ($para -and (Option "onedrive") -and (Option "suppression-onedrive"))
$texte = Case $texte "suppression_zotero" ($para -and (Option "zotero") -and (Option "suppression-zotero"))
# OneDrive : le dossier OneDrive de l'Université sur ce poste. L'adresse web (adresse_onedrive) reste vide :
# sa forme n'est pas vérifiée (2026-11-28).
$racineOneDrive = @($env:OneDriveCommercial, $env:OneDrive) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
if ((Option "onedrive") -and $racineOneDrive) {
    $valeurOD = '"' + ($racineOneDrive -replace '\\', '/') + '"'
    if ($texte -match '(?m)^dossier_onedrive\s*:') { $texte = [regex]::Replace($texte, '(?m)^dossier_onedrive\s*:.*$', "dossier_onedrive: $valeurOD", 1) }
    else { $texte = [regex]::Replace($texte, '(?m)^suivi_actif:.*$', "`$0`ndossier_onedrive: $valeurOD", 1) }
} elseif (Option "onedrive") {
    Write-Host "Attention : aucun dossier OneDrive trouvé sur ce poste. L'option OneDrive n'est pas activée." -ForegroundColor Yellow
}
EcrireUtf8 $reglages $texte
Write-Host "Système de suivi activé pour : $nomSuivi"
Write-Host "Les fichiers de métadonnées iront dans : Portulan\Commun\Membres\$nomSuivi"

# --- Nettoyage -----------------------------------------------------------------------
Remove-Item -LiteralPath $Fichiers -Recurse -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath $coffre -Filter "portulan_script-installation*.zip" -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

# --- Suite dans Obsidian ------------------------------------------------------------
Titre "Étapes restantes dans Obsidian"
# Rédigées en Markdown, affichées dans la console et le journal d'installation. Note « Démarrage » du 2026-11-28 au
# 2026-11-30 : retirée, la page finale de l'installateur donne les mêmes étapes.
# Dans la console, les astérisques du gras et les accents graves du code sont retirés (2026-11-15).
$etapes = @()
# Deuxième appareil (2026-11-24) : la clé privée ne vient pas avec la synchronisation, qui ne copie pas les
# fichiers dont le nom commence par un point. Rappel en tête, avant les réglages de Templater, si elle manque.
if ($deuxieme -and -not (Test-Path -LiteralPath (Join-Path $coffre "Portulan\Machines\.cle-privee.json"))) {
    $etapes += "**Deuxième appareil, avant les étapes suivantes :** copiez le fichier ``Portulan\Machines\.cle-privee.json`` du premier appareil au même endroit dans ce coffre, par une clé USB. Sans cette copie, Portulan crée une nouvelle clé, et les notes de duo reçues ensuite ne sont plus lisibles sur le premier appareil. Ne déposez jamais ce fichier dans OneDrive, dans un courriel ni dans GitHub."
    $etapes += ""
}
Set-Clipboard -Value $coffre
# Templater (2026-11-28) : les deux cases restent à l'utilisateur. Templater 2.27.0 les garde dans le stockage local
# d'Obsidian et demande une confirmation (« I understand the risks »; LocalSettings.ts et Settings.ts de Templater).
# Textes du 2026-11-30 : les mêmes que la page finale de l'installateur.
$etapes += "1. **Faire confiance à l'auteur du coffre.** Sélectionnez **Faire confiance à l'auteur et activer les modules**. Les paramètres s'ouvrent. Si la fenêtre n'apparaît pas, ouvrez les paramètres avec la roue dentée, en bas à gauche."
$etapes += "2. **Activer Templater.** À gauche, sous **Modules complémentaires**, sélectionnez **Templater**, puis activez **Trigger Templater on new file creation** et **Enable startup templates**. Chaque fois, cochez **I understand the risks**, puis sélectionnez **Enable**."
$etapes += "3. **Redémarrer Obsidian.** Fermez les paramètres, puis redémarrez Obsidian."
if ($existant) {
    $etapes += ""
    $etapes += "Ensuite, dans ce coffre existant :"
    $etapes += ""
    $etapes += "4. Ajoutez vos notes de projet au suivi une à une. Dans l'explorateur de fichiers, faites un clic droit sur la note, puis sélectionnez **Ajouter au suivi**. Vérifiez les valeurs de la fenêtre, puis sélectionnez **Ajouter au suivi**. La case ``metadonnees_partagees`` et les propriétés du suivi sont ajoutées à la note, sans toucher au contenu."
    $etapes += "5. Sélectionnez l'icône **Synchroniser** du ruban de gauche. Les notes dont la case ``metadonnees_partagees`` est cochée apparaissent au tableau de suivi."
}
$etapes += ""
$etapes += "> Consultez la [documentation](https://helios.bib.umontreal.ca/books/8-experience-numerique-en-recherche/page/portulan-pour-obsidian#bkmrk-installation-premier-lancement)."
$etapes | ForEach-Object { Write-Host (($_ -replace '\*\*|`', '') -replace '^> ', '' -replace '\[([^\]]+)\]\(([^)]+)\)', ('$1' + [char]0xA0 + ': $2')) }
$noteAccueil = "Portulan/Lisez-moi"
# Nouveau coffre : disposition des onglets d'Obsidian préparée pour que le Lisez-moi s'ouvre seul, en mode lecture
# (.obsidian/workspace.json, même forme que celle qu'Obsidian écrit). Un coffre existant garde sa disposition : le Lisez-moi
# s'ouvre alors par l'adresse obsidian://, en mode d'édition.
$disposition = Join-Path $coffre ".obsidian\workspace.json"
$dispositionEcrite = $false
if (-not $existant -and -not (Test-Path -LiteralPath $disposition)) {
    try {
        $feuille = [ordered]@{ id = "d1a5c0de00000003"; type = "leaf"; state = [ordered]@{ type = "markdown";
            state = [ordered]@{ file = "$noteAccueil.md"; mode = "preview"; source = $false }; icon = "lucide-file"; title = "Lisez-moi" } }
        $explorateur = [ordered]@{ id = "d1a5c0de00000006"; type = "leaf"; state = [ordered]@{ type = "file-explorer";
            state = [ordered]@{ sortOrder = "alphabetical"; autoReveal = $false }; icon = "lucide-folder-closed"; title = "Explorateur de fichiers" } }
        $plan = [ordered]@{
            main = [ordered]@{ id = "d1a5c0de00000001"; type = "split"; direction = "vertical";
                children = @([ordered]@{ id = "d1a5c0de00000002"; type = "tabs"; children = @($feuille) }) }
            left = [ordered]@{ id = "d1a5c0de00000004"; type = "split"; direction = "horizontal"; width = 300;
                children = @([ordered]@{ id = "d1a5c0de00000005"; type = "tabs"; children = @($explorateur) }) }
            # Ruban minimal (2026-11-29) : seules les icônes de Portulan restent (Créer, Explorer,
            # Synchroniser). Les icônes d'Obsidian et des modules sont masquées, en français et en anglais (l'identifiant
            # contient le titre, traduit). Leurs commandes restent dans la palette.
            "left-ribbon" = [ordered]@{ hiddenItems = [ordered]@{
                "switcher:Ouvrir le sélecteur rapide" = $true; "switcher:Open quick switcher" = $true
                "daily-notes:Ouvrir la note quotidienne" = $true; "daily-notes:Open today's daily note" = $true
                "command-palette:Ouvrir la palette de commandes" = $true; "command-palette:Open command palette" = $true
                "bases:Créer une nouvelle base" = $true; "bases:Create new base" = $true
                "templater-obsidian:Templater" = $true; "obsidian-git:Open Git source control" = $true } }
            active = "d1a5c0de00000003"
            lastOpenFiles = @()
        }
        EcrireUtf8 $disposition ($plan | ConvertTo-Json -Depth 12)
        $dispositionEcrite = $true
    } catch { }
}
if ($dispositionEcrite) { OuvrirObsidian $coffre | Out-Null } else { OuvrirObsidian $coffre $noteAccueil | Out-Null }
Write-Host ""
Write-Host "Installation terminée. Les fichiers d'installation ont été retirés." -ForegroundColor Green
exit 0
