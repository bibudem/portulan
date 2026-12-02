; Installateur Windows de Portulan (Inno Setup 6.5.2 ou plus récent), premier jet du 2026-11-28.
;
; L'installateur sert d'interface : il présente Portulan, recueille les choix dans ses pages, puis lance
; installation.ps1 en mode assistant (-Assistant), qui fait le travail comme avant.
; Décisions du 2026-11-28 : trois pages d'options (Organisation, Modules, Automatisations; la page Apparence
; est retirée, Obsidian suit le mode de Windows), une même mise en page partout (case et courte description; captures retirées le 2026-11-30); textes en français du Québec; version GitHub seulement, avec une place
; prévue pour une page « Mode de partage » si Relay est retenu (voir « Relay » dans CLAUDE.md du projet).
;
; Corrections de l'essai 7 (2026-11-29 dans « Portulan — corrections après l'essai 7 ») : page
; d'accueil avec le bandeau, page Coffre à boutons radio, libellés des automatisations, page Prêt à installer sans
; espace vide, bouton Terminer, journal « Portulan - journal d'installation.log ».
;
; Inno Setup 6.5.2 ou plus récent (compilé avec 7.1.1 le 2026-11-28) : images PNG dans les pages (PngImage de TBitmapImage), mode sombre
; (notes de version d'Inno Setup 6.5).
;
; Compilation, sous Windows, dans le dossier outils\inno :
;   "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" portulan.iss
; (ou "C:\Program Files (x86)\Inno Setup 6\ISCC.exe", selon l'installation d'Inno Setup)
; Prérequis : une production faite (outils/produire_tout.sh), qui laisse dans le dossier production/ du projet
; portulan_configuration-standard.zip et le dossier portulan_configuration-minimale (racine du projet avant le 2026-11-29).

#define Racine "..\.."
#define Production Racine + "\production"
#define Version Trim(FileRead(FileOpen("..\derniere_version.txt")))

[Setup]
AppId={{6F1B7C2E-5D4A-4E8B-9C3F-2A7D1E0B4C91}
AppName=Portulan
AppVersion={#Version}
AppPublisher=Recherche et communication savante, Bibliothèques de l'Université de Montréal
VersionInfoDescription=Installation de Portulan pour Obsidian
OutputDir={#Production}
OutputBaseFilename=Portulan-{#Version}
; Rien n'est installé dans Program Files : Portulan va dans le coffre Obsidian choisi.
CreateAppDir=no
Uninstallable=no
PrivilegesRequired=lowest
DisableProgramGroupPage=yes
; Page d'accueil affichée (2026-11-29) : DisableWelcomePage vaut yes par défaut depuis Inno Setup 5.6.
DisableWelcomePage=no
DisableReadyPage=no
; Images et mode (2026-11-28) : logo, nom et phrase sur les pages d'accueil et de fin; pictogramme seul,
; transparent, dans le coin des autres pages, en version sombre si Windows est en mode sombre (« dynamic »,
; WizardSmallImageFileDynamicDark). Anciennes images : maintenance\archives\2026-12-01 images de l'installateur\, hors de GitHub.
WizardStyle=modern dynamic
WizardSizePercent=120
SetupIconFile=images\portulan.ico
WizardImageFile=images\assistant-202x386.png,images\assistant-430x824.png
; Mode sombre (2026-12-02) : la même image, aussi en version sombre. Sans cette directive, la VM en mode sombre montrait
; l'image intégrée d'Inno Setup (boîte et disque) à la page d'accueil.
WizardImageFileDynamicDark=images\assistant-202x386.png,images\assistant-430x824.png
WizardSmallImageFile=images\pictogramme-clair-55.png,images\pictogramme-clair-110.png
WizardSmallImageFileDynamicDark=images\pictogramme-sombre-55.png,images\pictogramme-sombre-110.png
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Messages]
; Phrases en français du Québec, selon guide-de-redaction.md, à la racine du projet (les autres viennent de French.isl).
fr.SetupWindowTitle=Installation de %1
; Page d'accueil (2026-11-29) : titre et phrase de présentation de l'Accueil; %n est un saut de ligne.
fr.WelcomeLabel1=Portulan {#Version}
fr.WelcomeLabel2=Portulan est une configuration d'Obsidian : suivi et partage des projets, création guidée des notes et automatisation des flux de travail.%n%nAvant de commencer, fermez Obsidian.
fr.FinishedHeadingLabel=Installation terminée
fr.FinishedLabelNoIcons=Portulan est installé.%n%nSi Obsidian ne s'ouvre pas, lancez-le, puis ouvrez le coffre.
fr.ButtonInstall=&Installer
fr.ButtonFinish=&Terminer
fr.InstallingLabel=Lors d'une première installation, vous serez invité à vous authentifier à l'aide de votre compte GitHub.
fr.ClickFinish=
fr.ReadyLabel1=Validez la configuration.
fr.ReadyLabel2a=
fr.ReadyLabel2b=

[Files]
; Fichiers de travail, dans un dossier temporaire retiré à la fin.
Source: "..\installation.ps1"; DestDir: "{tmp}\portulan"
Source: "{#Production}\portulan_configuration-standard.zip"; DestDir: "{tmp}\portulan"; DestName: "configuration standard.zip"
Source: "{#Production}\portulan_configuration-minimale\*"; DestDir: "{tmp}\portulan\configuration minimale"; Flags: recursesubdirs createallsubdirs

[Code]
const
  NL = #13#10;
  NombreEtapes = 6;   { repères « PORTULAN-ETAPE <n> » écrits par installation.ps1 }

var
  { Coffre (2026-11-29, question 1, réponse A) : deux boutons radio, chacun avec son champ et son bouton Parcourir. }
  PageCoffre: TWizardPage;
  RadioNouveau, RadioExistant: TNewRadioButton;
  ChampNouveau, ChampExistant: TNewEdit;
  BoutonNouveau, BoutonExistant: TNewButton;
  PageIdentite: TInputQueryWizardPage;
  PageOrganisation, PageModules, PageAutomatisations: TWizardPage;
  { Organisation }
  CasePara, CaseJournal: TNewCheckBox;
  EtiquetteDossierProjets: TNewStaticText;
  ChampDossierProjets: TNewEdit;
  { Modules }
  CaseContacts, CaseTaches, CaseMenus, CaseIdees: TNewCheckBox;
  { Automatisations : trois options et deux sous-options de suppression (2026-11-28) }
  CaseOneDrive, CaseSupprOneDrive, CaseZotero, CaseSupprZotero, CaseArchivage: TNewCheckBox;
  DescOneDrive, DescArchivage, TexteSupprOneDrive, TexteSupprZotero: TNewStaticText;
  ResultatInstallation: Integer;
  Echec: Boolean;
  { Fin de l'installation (2026-11-30) : adresse du coffre, reçue de installation.ps1; Obsidian s'ouvre au clic sur Terminer. }
  AdresseObsidian: String;
  MiseAJour: Boolean;
  CaseOuvrir: TNewCheckBox;
  EtapesAffichees: Boolean;

{ --- Outils ------------------------------------------------------------------------------- }

function DossierOneDrive(): String;
begin
  Result := GetEnv('OneDriveCommercial');
  if (Result = '') or not DirExists(Result) then Result := GetEnv('OneDrive');
  if (Result <> '') and not DirExists(Result) then Result := '';
end;

{ Coffre choisi à la page Coffre : le champ du bouton radio coché. }
function CheminCoffre(): String;
begin
  if RadioExistant.Checked then Result := Trim(ChampExistant.Text) else Result := Trim(ChampNouveau.Text);
  Result := RemoveBackslashUnlessRoot(Result);
end;

function CoffreExistant(): Boolean;
begin
  Result := RadioExistant.Checked;
end;

function EstUnCoffre(Dossier: String): Boolean;
begin
  Result := (Dossier <> '') and DirExists(AddBackslash(Dossier) + '.obsidian');
end;

{ Mise en page commune des pages d'options (2026-11-28) :
  une colonne d'options à gauche, chacune faite d'une case et d'une courte description dessous, avec le même espacement;
  sur toute la largeur de la page (captures retirées le 2026-11-30). Haut avance d'un élément à l'autre. }
function LargeurOptions(): Integer;
begin
  Result := WizardForm.InnerNotebook.Width;
end;

function NouvelleCase(Page: TWizardPage; var Haut: Integer; Retrait: Integer; Libelle: String; Coche: Boolean): TNewCheckBox;
begin
  Result := TNewCheckBox.Create(Page);
  Result.Parent := Page.Surface;
  Result.Top := Haut;
  Result.Left := Retrait;
  Result.Width := LargeurOptions() - Retrait;
  Result.Height := ScaleY(20);
  Result.Caption := Libelle;
  Result.Checked := Coche;
  Result.Font.Style := [fsBold];
  Haut := Haut + ScaleY(22);
end;

{ Sous-option (2026-11-29) : son libellé est trop long pour une ligne. Une case sans libellé, puis un texte sur
  plusieurs lignes à côté; un clic sur le texte coche ou décoche la case. }
function NouvelleSousCase(Page: TWizardPage; var Haut: Integer; Libelle: String; var Texte: TNewStaticText): TNewCheckBox;
begin
  Result := TNewCheckBox.Create(Page);
  Result.Parent := Page.Surface;
  Result.Top := Haut;
  Result.Left := ScaleX(18);
  Result.Width := ScaleX(18);
  Result.Height := ScaleY(20);
  Result.Caption := '';
  Texte := TNewStaticText.Create(Page);
  Texte.Parent := Page.Surface;
  Texte.Top := Haut + ScaleY(2);
  Texte.Left := ScaleX(36);
  Texte.Width := LargeurOptions() - ScaleX(36);
  Texte.WordWrap := True;
  Texte.Caption := Libelle;
  Haut := Haut + Texte.Height + ScaleY(8);
end;

function NouvelleDescription(Page: TWizardPage; var Haut: Integer; Texte: String): TNewStaticText;
begin
  Result := TNewStaticText.Create(Page);
  Result.Parent := Page.Surface;
  Result.Top := Haut;
  Result.Left := ScaleX(18);
  Result.Width := LargeurOptions() - ScaleX(18);
  Result.WordWrap := True;
  Result.Caption := Texte;
  Haut := Haut + Result.Height + ScaleY(14);
end;

{ --- Réactions aux choix --------------------------------------------------------------------- }

{ Dépendances : l'archivage et la suppression visent les notes de « 1. Projets » et « 4. Archives » (classement PARA);
  chaque suppression dépend de son option (dossier OneDrive, collection Zotero). Une case grisée est décochée. }
procedure ActualiserAutomatisations();
begin
  CaseArchivage.Enabled := CasePara.Checked;
  DescArchivage.Enabled := CasePara.Checked;
  if not CaseArchivage.Enabled then CaseArchivage.Checked := False;
  CaseSupprOneDrive.Enabled := CasePara.Checked and CaseOneDrive.Enabled and CaseOneDrive.Checked;
  TexteSupprOneDrive.Enabled := CaseSupprOneDrive.Enabled;
  if not CaseSupprOneDrive.Enabled then CaseSupprOneDrive.Checked := False;
  CaseSupprZotero.Enabled := CasePara.Checked and CaseZotero.Checked;
  TexteSupprZotero.Enabled := CaseSupprZotero.Enabled;
  if not CaseSupprZotero.Enabled then CaseSupprZotero.Checked := False;
end;

procedure ClicPara(Sender: TObject);
begin
  ActualiserAutomatisations();
  EtiquetteDossierProjets.Visible := (not CasePara.Checked) and CoffreExistant();
  ChampDossierProjets.Visible := EtiquetteDossierProjets.Visible;
end;
procedure ClicOneDrive(Sender: TObject);     begin ActualiserAutomatisations(); end;
procedure ClicZotero(Sender: TObject);       begin ActualiserAutomatisations(); end;
{ Clic sur le texte d'une sous-option : la case change, comme un clic sur son libellé. }
procedure ClicTexteSupprOneDrive(Sender: TObject);
begin
  if CaseSupprOneDrive.Enabled then begin CaseSupprOneDrive.Checked := not CaseSupprOneDrive.Checked; end;
end;
procedure ClicTexteSupprZotero(Sender: TObject);
begin
  if CaseSupprZotero.Enabled then begin CaseSupprZotero.Checked := not CaseSupprZotero.Checked; end;
end;

{ Page Coffre : seul le champ du bouton radio coché est actif. }
procedure ActualiserCoffre(Sender: TObject);
begin
  ChampNouveau.Enabled := RadioNouveau.Checked;
  BoutonNouveau.Enabled := RadioNouveau.Checked;
  ChampExistant.Enabled := RadioExistant.Checked;
  BoutonExistant.Enabled := RadioExistant.Checked;
end;

procedure Parcourir(Champ: TNewEdit);
var
  Dossier: String;
begin
  Dossier := Champ.Text;
  if BrowseForFolder('Choisissez le dossier du coffre.', Dossier, True) then Champ.Text := Dossier;
end;
procedure ClicParcourirNouveau(Sender: TObject);  begin Parcourir(ChampNouveau); end;
procedure ClicParcourirExistant(Sender: TObject); begin Parcourir(ChampExistant); end;

function NouveauRadio(Page: TWizardPage; Haut: Integer; Libelle: String): TNewRadioButton;
begin
  Result := TNewRadioButton.Create(Page);
  Result.Parent := Page.Surface;
  Result.Top := Haut;
  Result.Left := 0;
  Result.Width := Page.SurfaceWidth;
  Result.Height := ScaleY(20);
  Result.Caption := Libelle;
  Result.Font.Style := [fsBold];
  Result.OnClick := @ActualiserCoffre;
end;

function NouveauChamp(Page: TWizardPage; Haut: Integer): TNewEdit;
begin
  Result := TNewEdit.Create(Page);
  Result.Parent := Page.Surface;
  Result.Top := Haut;
  Result.Left := ScaleX(18);
  Result.Width := Page.SurfaceWidth - ScaleX(18) - ScaleX(88);
end;

function NouveauBouton(Page: TWizardPage; Champ: TNewEdit): TNewButton;
begin
  Result := TNewButton.Create(Page);
  Result.Parent := Page.Surface;
  Result.Top := Champ.Top - ScaleY(1);
  Result.Left := Page.SurfaceWidth - ScaleX(80);
  Result.Width := ScaleX(80);
  Result.Height := ScaleY(23);
  Result.Caption := 'Parcourir…';
end;

{ --- Pages ---------------------------------------------------------------------------------- }

{ En-tête et contenu alignés sur le titre de la page, sans retrait (2026-11-28). À faire avant de
  créer les pages : leur largeur utile (SurfaceWidth) suit celle du conteneur. }
procedure AlignerSurTitre();
var
  Ecart: Integer;
begin
  Ecart := WizardForm.PageDescriptionLabel.Left - WizardForm.PageNameLabel.Left;
  WizardForm.PageDescriptionLabel.Left := WizardForm.PageNameLabel.Left;
  WizardForm.PageDescriptionLabel.Width := WizardForm.PageDescriptionLabel.Width + Ecart;
  Ecart := WizardForm.InnerNotebook.Left - WizardForm.PageNameLabel.Left;
  WizardForm.InnerNotebook.Left := WizardForm.PageNameLabel.Left;
  WizardForm.InnerNotebook.Width := WizardForm.InnerNotebook.Width + Ecart;
end;

procedure InitializeWizard();
var
  Haut: Integer;
begin
  AlignerSurTitre();
  { Case de la dernière page (2026-11-30) : Obsidian s'ouvre au clic sur Terminer. }
  CaseOuvrir := TNewCheckBox.Create(WizardForm);
  CaseOuvrir.Parent := WizardForm.FinishedPage;
  CaseOuvrir.Left := WizardForm.FinishedLabel.Left;
  CaseOuvrir.Width := WizardForm.FinishedLabel.Width;
  CaseOuvrir.Height := ScaleY(20);
  CaseOuvrir.Caption := 'Ouvrir Obsidian';
  CaseOuvrir.Checked := True;
  CaseOuvrir.Visible := False;

  { Coffre : nouveau (emplacement proposé) ou existant (dossier racine, qui contient .obsidian). Contenu en haut de
    la page, sans texte au-dessus des champs (2026-11-29 : espace vide retiré). }
  PageCoffre := CreateCustomPage(wpWelcome, 'Coffre', 'Où installer Portulan?');
  RadioNouveau := NouveauRadio(PageCoffre, 0, 'Nouveau coffre');
  ChampNouveau := NouveauChamp(PageCoffre, ScaleY(24));
  if DossierOneDrive() <> '' then
    ChampNouveau.Text := AddBackslash(DossierOneDrive()) + 'Obsidian\Université de Montréal'
  else
    ChampNouveau.Text := ExpandConstant('{%USERPROFILE}\Obsidian\Université de Montréal');
  BoutonNouveau := NouveauBouton(PageCoffre, ChampNouveau);
  BoutonNouveau.OnClick := @ClicParcourirNouveau;
  RadioExistant := NouveauRadio(PageCoffre, ScaleY(64), 'Coffre existant');
  ChampExistant := NouveauChamp(PageCoffre, ScaleY(88));
  BoutonExistant := NouveauBouton(PageCoffre, ChampExistant);
  BoutonExistant.OnClick := @ClicParcourirExistant;
  RadioNouveau.Checked := True;
  ActualiserCoffre(nil);

  { Identité : nom et courriel, pour Git et la colonne « Responsable » du tableau de suivi. }
  PageIdentite := CreateInputQueryPage(PageCoffre.ID, 'Identité',
    'Entrez le prénom, le nom et l''adresse courriel du propriétaire du coffre.', '');
  PageIdentite.Add('Prénom et nom :', False);
  PageIdentite.Add('Adresse courriel :', False);

  { Organisation : PARA et journal du jour. }
  PageOrganisation := CreateCustomPage(PageIdentite.ID, 'Organisation', 'Choisissez le classement des notes.');
  Haut := 0;
  CasePara := NouvelleCase(PageOrganisation, Haut, 0, 'Classement PARA', True);
  CasePara.OnClick := @ClicPara;
  NouvelleDescription(PageOrganisation, Haut, 'Les notes sont classées en journal, projets, dossiers, ressources et archives.');
  CaseJournal := NouvelleCase(PageOrganisation, Haut, 0, 'Journal quotidien', False);
  NouvelleDescription(PageOrganisation, Haut, 'La note du jour s''ouvre au démarrage d''Obsidian.');
  { Coffre existant sans PARA : dossier des notes de projet. }
  EtiquetteDossierProjets := TNewStaticText.Create(PageOrganisation);
  EtiquetteDossierProjets.Parent := PageOrganisation.Surface;
  EtiquetteDossierProjets.Top := Haut;
  EtiquetteDossierProjets.Caption := 'Dossier des notes de projet :';
  ChampDossierProjets := TNewEdit.Create(PageOrganisation);
  ChampDossierProjets.Parent := PageOrganisation.Surface;
  ChampDossierProjets.Top := Haut + ScaleY(20);
  ChampDossierProjets.Width := LargeurOptions();

  { Modules : contacts, tâches, menus des propriétés, idées (2026-11-29). }
  PageModules := CreateCustomPage(PageOrganisation.ID, 'Modules',
    'Choisissez les fonctionnalités à activer.');
  Haut := 0;
  CaseContacts := NouvelleCase(PageModules, Haut, 0, 'Gestionnaire de contacts', False);
  NouvelleDescription(PageModules, Haut, 'Les personnes nommées dans les notes sont consignées dans le dossier « 5. Contacts ».');
  CaseTaches := NouvelleCase(PageModules, Haut, 0, 'Gestionnaire de tâches', True);
  NouvelleDescription(PageModules, Haut, 'Le module Tasks gère les tâches des notes de projet et du journal.');
  { Menus des propriétés cochés par défaut (2026-11-28). }
  CaseMenus := NouvelleCase(PageModules, Haut, 0, 'Menus des propriétés', True);
  NouvelleDescription(PageModules, Haut, 'Un clic sur l''état ou la priorité d''un projet ouvre la liste des choix.');
  { Idées décochées par défaut, comme les contacts (2026-11-29). }
  CaseIdees := NouvelleCase(PageModules, Haut, 0, 'Organisateur d''idées', False);
  NouvelleDescription(PageModules, Haut, 'Chaque idée devient une note du dossier « 3. Ressources/Idées », visible dans un tableau, puis un projet au besoin.');

  { Automatisations : OneDrive et Zotero, chacun avec sa suppression; archivage. }
  PageAutomatisations := CreateCustomPage(PageModules.ID, 'Automatisations',
    'Choisissez les flux de travail à intégrer à d''autres applications.');
  Haut := 0;
  { Libellés et textes du 2026-11-29. }
  CaseOneDrive := NouvelleCase(PageAutomatisations, Haut, 0, 'OneDrive', DossierOneDrive() <> '');
  CaseOneDrive.Enabled := DossierOneDrive() <> '';
  CaseOneDrive.OnClick := @ClicOneDrive;
  DescOneDrive := NouvelleDescription(PageAutomatisations, Haut, 'À la création d''un projet, Portulan offre l''option de générer le dossier OneDrive correspondant.');
  DescOneDrive.Enabled := CaseOneDrive.Enabled;
  Haut := Haut - ScaleY(6);
  CaseSupprOneDrive := NouvelleSousCase(PageAutomatisations, Haut, 'Suppression simultanée du projet et du dossier', TexteSupprOneDrive);
  TexteSupprOneDrive.OnClick := @ClicTexteSupprOneDrive;
  Haut := Haut + ScaleY(8);
  CaseZotero := NouvelleCase(PageAutomatisations, Haut, 0, 'Zotero', False);
  CaseZotero.OnClick := @ClicZotero;
  NouvelleDescription(PageAutomatisations, Haut, 'À la création d''un projet, Portulan offre l''option de générer la collection Zotero correspondante. Zotero doit être ouvert.');
  Haut := Haut - ScaleY(6);
  CaseSupprZotero := NouvelleSousCase(PageAutomatisations, Haut, 'Suppression simultanée du projet et de la collection', TexteSupprZotero);
  TexteSupprZotero.OnClick := @ClicTexteSupprZotero;
  Haut := Haut + ScaleY(8);
  CaseArchivage := NouvelleCase(PageAutomatisations, Haut, 0, 'Archiver', False);
  DescArchivage := NouvelleDescription(PageAutomatisations, Haut, 'Lorsqu''un projet passe à l''état Terminé ou Annulé, Portulan offre l''option d''archiver sa note, dans Obsidian, ainsi que son dossier OneDrive et sa collection Zotero, s''ils existent.');

  { Place prévue : page « Mode de partage » (GitHub ou Relay), si Relay est retenu. }
end;

{ Dernière page, étapes du premier lancement (2026-12-01) : un bloc de texte par titre et par paragraphe, pour
  mettre les titres en gras et aérer la page (le texte de la page est un seul bloc, d'une seule police). }
function BlocFin(var Haut: Integer; Retrait: Integer; Texte: String; Gras: Boolean; Ecart: Integer): TNewStaticText;
begin
  Result := TNewStaticText.Create(WizardForm);
  Result.Parent := WizardForm.FinishedPage;
  Result.Left := WizardForm.FinishedLabel.Left + Retrait;
  Result.Top := Haut;
  Result.Width := WizardForm.FinishedLabel.Width - Retrait;
  Result.WordWrap := True;
  if Gras then Result.Font.Style := [fsBold];
  Result.Caption := Texte;
  Haut := Haut + Result.Height + Ecart;
end;

procedure AfficherEtapes();
var
  Haut, Retrait: Integer;
  Rappel: TNewStaticText;
  Filet: TPanel;
  Texte: String;
begin
  if EtapesAffichees then Exit;
  EtapesAffichees := True;
  WizardForm.FinishedLabel.Visible := False;
  Haut := WizardForm.FinishedLabel.Top;
  Retrait := ScaleX(18);
  { Coffre existant : un deuxième appareil passe toujours par ce choix (coffre reçu par Sync). Rappel en tête, plus
    discret, avec un filet. }
  if CoffreExistant() then
  begin
    Rappel := BlocFin(Haut, ScaleX(10), 'Deuxième appareil : copiez d''abord Portulan\Machines\.cle-privee.json du premier appareil, par une clé USB.', False, ScaleY(14));
    Rappel.Font.Color := $595959;
    Filet := TPanel.Create(WizardForm);
    Filet.Parent := WizardForm.FinishedPage;
    Filet.BevelOuter := bvNone;
    Filet.Color := $2A38C8;
    Filet.Left := WizardForm.FinishedLabel.Left;
    Filet.Top := Rappel.Top;
    Filet.Width := ScaleX(3);
    Filet.Height := Rappel.Height;
  end;
  BlocFin(Haut, 0, 'Portulan est installé. Veuillez suivre les étapes afin de terminer la configuration.', False, ScaleY(14));
  { Les paramètres s'ouvrent d'eux-mêmes après la fenêtre de confiance : l'étape 2 s'y fait. Coffre existant : la
    fenêtre manque si les modules y sont déjà actifs. }
  BlocFin(Haut, 0, '1. Faire confiance à l''auteur du coffre', True, ScaleY(2));
  Texte := 'Sélectionnez « Faire confiance à l''auteur et activer les modules ».' + #13#10 + 'Les paramètres s''ouvrent.';
  if CoffreExistant() then
    Texte := Texte + #13#10 + 'Si la fenêtre n''apparaît pas, ouvrez les paramètres avec la roue dentée, en bas à gauche.';
  BlocFin(Haut, Retrait, Texte, False, ScaleY(12));
  BlocFin(Haut, 0, '2. Activer Templater', True, ScaleY(2));
  BlocFin(Haut, Retrait, 'À gauche, sous Modules complémentaires, sélectionnez Templater, puis activez :', False, ScaleY(2));
  BlocFin(Haut, Retrait * 2, '•  Trigger Templater on new file creation' + #13#10 + '•  Enable startup templates', False, ScaleY(2));
  BlocFin(Haut, Retrait, 'Chaque fois, cochez « I understand the risks », puis sélectionnez « Enable ».', False, ScaleY(12));
  BlocFin(Haut, 0, '3. Redémarrer Obsidian', True, ScaleY(2));
  BlocFin(Haut, Retrait, 'Fermez les paramètres, puis redémarrez Obsidian.', False, ScaleY(12));
  if CoffreExistant() then
    BlocFin(Haut, 0, 'Ensuite, ajoutez vos projets au suivi : voir la documentation, section « Coffre existant ».', False, ScaleY(12));
  CaseOuvrir.Top := Haut + ScaleY(4);
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  { Échec de installation.ps1 : la dernière page ne dit pas que Portulan est installé. }
  { Dernière page (2026-11-30) : les étapes
    sont lues ici, et Obsidian s'ouvre au clic sur Terminer. }
  if (CurPageID = wpFinished) and not Echec then
  begin
    if MiseAJour then
    begin
      WizardForm.FinishedLabel.Caption := 'Portulan est à jour. Les notes et les réglages sont conservés.';
      WizardForm.AdjustLabelHeight(WizardForm.FinishedLabel);
      CaseOuvrir.Top := WizardForm.FinishedLabel.Top + WizardForm.FinishedLabel.Height + ScaleY(16);
    end
    else
      AfficherEtapes();
    CaseOuvrir.Visible := AdresseObsidian <> '';
  end;
  if (CurPageID = wpFinished) and Echec then
  begin
    WizardForm.FinishedHeadingLabel.Caption := 'L''installation ne s''est pas terminée';
    WizardForm.FinishedLabel.Caption := 'Le détail est dans le journal « Portulan - journal d''installation.log », dans le dossier temporaire de Windows (%TEMP%).';
  end;
  { Prêt à installer (2026-11-29) : l'étiquette vide au-dessus du récapitulatif est retirée, la liste remonte. }
  if CurPageID = wpReady then
  begin
    WizardForm.ReadyLabel.Visible := False;
    WizardForm.ReadyMemo.Height := WizardForm.ReadyMemo.Top + WizardForm.ReadyMemo.Height;
    WizardForm.ReadyMemo.Top := 0;
  end;
  if CurPageID = PageOrganisation.ID then ClicPara(nil);
  if CurPageID = PageAutomatisations.ID then ClicOneDrive(nil);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = PageCoffre.ID then
  begin
    if CheminCoffre() = '' then
    begin
      MsgBox('Choisissez le dossier du coffre.', mbError, MB_OK);
      Result := False;
    end
    else if CoffreExistant() and not EstUnCoffre(CheminCoffre()) then
    begin
      MsgBox('Ce dossier n''est pas la racine d''un coffre Obsidian. Choisissez le dossier racine du coffre.', mbError, MB_OK);
      Result := False;
    end
    else if (not CoffreExistant()) and EstUnCoffre(CheminCoffre()) then
    begin
      MsgBox('Ce dossier contient déjà un coffre Obsidian. Choisissez « Coffre existant ».', mbError, MB_OK);
      Result := False;
    end;
  end
  else if CurPageID = PageIdentite.ID then
  begin
    if Trim(PageIdentite.Values[0]) = '' then
    begin
      MsgBox('Entrez le prénom et le nom.', mbError, MB_OK);
      Result := False;
    end
    else if Pos('@', PageIdentite.Values[1]) = 0 then
    begin
      MsgBox('Entrez l''adresse courriel.', mbError, MB_OK);
      Result := False;
    end;
  end;
end;

{ --- Résumé et lancement ------------------------------------------------------------------- }

{ Pascal Script n'accepte pas de procédure imbriquée : la liste passe en paramètre. }
procedure Ajouter(var Liste: String; Coche: Boolean; Nom: String);
begin
  if Coche then
  begin
    if Liste <> '' then Liste := Liste + ',';
    Liste := Liste + Nom;
  end;
end;

function Options(): String;
begin
  Result := '';
  Ajouter(Result, CasePara.Checked, 'para');
  Ajouter(Result, CaseJournal.Checked, 'journal');
  Ajouter(Result, CaseContacts.Checked, 'contacts');
  Ajouter(Result, CaseTaches.Checked, 'taches');
  Ajouter(Result, CaseMenus.Checked, 'menus');
  Ajouter(Result, CaseIdees.Checked, 'idees');
  Ajouter(Result, CaseOneDrive.Checked, 'onedrive');
  Ajouter(Result, CaseSupprOneDrive.Checked, 'suppression-onedrive');
  Ajouter(Result, CaseZotero.Checked, 'zotero');
  Ajouter(Result, CaseSupprZotero.Checked, 'suppression-zotero');
  Ajouter(Result, CaseArchivage.Checked, 'archivage');
end;

function OuiNon(Coche: Boolean): String;
begin
  if Coche then Result := 'oui' else Result := 'non';
end;

function UpdateReadyMemo(Space, NewLine, MemoUserInfoInfo, MemoDirInfo, MemoTypeInfo, MemoComponentsInfo, MemoGroupInfo, MemoTasksInfo: String): String;
begin
  { Mêmes libellés que les pages (2026-11-29). }
  Result := 'Coffre :' + NewLine + Space;
  if CoffreExistant() then Result := Result + 'Coffre existant : ' else Result := Result + 'Nouveau coffre : ';
  Result := Result + CheminCoffre();
  Result := Result + NewLine + NewLine + 'Identité :' + NewLine +
    Space + 'Prénom et nom : ' + Trim(PageIdentite.Values[0]) + NewLine +
    Space + 'Adresse courriel : ' + Trim(PageIdentite.Values[1]);
  Result := Result + NewLine + NewLine + 'Organisation :' + NewLine +
    Space + 'Classement PARA : ' + OuiNon(CasePara.Checked) + NewLine +
    Space + 'Journal quotidien : ' + OuiNon(CaseJournal.Checked);
  if (not CasePara.Checked) and CoffreExistant() and (Trim(ChampDossierProjets.Text) <> '') then
    Result := Result + NewLine + Space + 'Dossier des notes de projet : ' + ChampDossierProjets.Text;
  Result := Result + NewLine + NewLine + 'Modules :' + NewLine +
    Space + 'Gestionnaire de contacts : ' + OuiNon(CaseContacts.Checked) + NewLine +
    Space + 'Gestionnaire de tâches : ' + OuiNon(CaseTaches.Checked) + NewLine +
    Space + 'Menus des propriétés : ' + OuiNon(CaseMenus.Checked) + NewLine +
    Space + 'Organisateur d''idées : ' + OuiNon(CaseIdees.Checked);
  Result := Result + NewLine + NewLine + 'Automatisations :' + NewLine +
    Space + 'OneDrive : ' + OuiNon(CaseOneDrive.Checked) + NewLine +
    Space + Space + 'Suppression simultanée du projet et du dossier : ' + OuiNon(CaseSupprOneDrive.Checked) + NewLine +
    Space + 'Zotero : ' + OuiNon(CaseZotero.Checked) + NewLine +
    Space + Space + 'Suppression simultanée du projet et de la collection : ' + OuiNon(CaseSupprZotero.Checked) + NewLine +
    Space + 'Archiver : ' + OuiNon(CaseArchivage.Checked);
end;

{ Barre d'avancement (2026-11-28) : installation.ps1, dans une fenêtre cachée, écrit un repère
  « PORTULAN-ETAPE <n> » au début de chaque étape. ExecAndLogOutput passe sa sortie ligne par ligne à SortiePowerShell,
  qui met à jour la page d'installation. Une console lancée par ExecAndLogOutput est toujours cachée (aide d'Inno Setup). }
function LibelleEtape(N: Integer): String;
begin
  case N of
    1: Result := 'Vérification de Git et d''Obsidian…';
    2: Result := 'Identité Git…';
    3: Result := 'Configuration du coffre…';
    4: Result := 'Connexion à GitHub…';
    5: Result := 'Activation du suivi…';
    6: Result := 'Dernières étapes…';
  else
    Result := 'Préparation…';
  end;
end;

procedure MontrerEtape(N: Integer);
begin
  WizardForm.StatusLabel.Caption := 'Étape ' + IntToStr(N) + ' de ' + IntToStr(NombreEtapes) + ' : ' + LibelleEtape(N);
  WizardForm.FilenameLabel.Caption := '';
  WizardForm.ProgressGauge.Max := NombreEtapes;
  WizardForm.ProgressGauge.Position := N - 1;
end;

{ Fenêtre de GitHub (2026-11-30) : une fenêtre ouverte en arrière-plan reste derrière l'installateur; installation.ps1 l'amène devant, et le texte dit où la trouver sinon. }
{ Précision sous l'étape (2026-11-30 : l'étape 1 paraissait figée). Codes envoyés par installation.ps1. }
function LibelleDetail(Code: String): String;
begin
  if Code = 'git' then Result := 'Installation de Git pour Windows par WinGet. Cette étape peut prendre quelques minutes.'
  else if Code = 'obsidian' then Result := 'Installation d''Obsidian par WinGet. Cette étape peut prendre quelques minutes.'
  else if Code = 'github' then Result := 'Connexion à GitHub : suivez la fenêtre « Connect to GitHub », ou son icône dans la barre des tâches.'
  else if Code = 'copie' then Result := 'Copie du répertoire GitHub commun.'
  else Result := '';
end;

procedure SortiePowerShell(const S: String; const Error, FirstLine: Boolean);
var
  Ligne: String;
begin
  Ligne := Trim(S);
  if Error then Exit;
  if Pos('PORTULAN-ETAPE ', Ligne) = 1 then
    MontrerEtape(StrToIntDef(Copy(Ligne, 16, 3), 0))
  else if Pos('PORTULAN-DETAIL ', Ligne) = 1 then
    WizardForm.FilenameLabel.Caption := LibelleDetail(Copy(Ligne, 17, 40))
  else if Pos('PORTULAN-OUVRIR ', Ligne) = 1 then
    AdresseObsidian := Copy(Ligne, 17, Length(Ligne))
  else if Ligne = 'PORTULAN-MISEAJOUR' then
    MiseAJour := True;
end;

{ Guillemets doublés pour un argument de PowerShell entre guillemets. }
function Argument(Valeur: String): String;
begin
  StringChangeEx(Valeur, '"', '""', True);
  Result := '"' + Valeur + '"';
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Parametres, Journal: String;
  Lance: Boolean;
begin
  if CurStep = ssPostInstall then
  begin
    Parametres := '-NoProfile -ExecutionPolicy Bypass -File ' + Argument(ExpandConstant('{tmp}\portulan\installation.ps1')) +
      ' -Assistant' +
      ' -CheminCoffre ' + Argument(CheminCoffre()) +
      ' -NomComplet ' + Argument(Trim(PageIdentite.Values[0])) +
      ' -AdresseCourriel ' + Argument(Trim(PageIdentite.Values[1])) +
      ' -Theme systeme' +   { page Apparence retirée : Obsidian suit le mode de Windows }
      ' -Options ' + Argument(Options());
    if (not CasePara.Checked) and CoffreExistant() then
      Parametres := Parametres + ' -DossierDesProjets ' + Argument(Trim(ChampDossierProjets.Text));
    { Fenêtre de PowerShell cachée : l'avancement est dans la page d'installation. La connexion à GitHub (Git Credential
      Manager, navigateur) et les installations de Git et d'Obsidian gardent leurs propres fenêtres. }
    WizardForm.StatusLabel.Caption := 'Démarrage de l''installation de Portulan…';
    WizardForm.FilenameLabel.Caption := '';
    WizardForm.ProgressGauge.Max := NombreEtapes;
    WizardForm.ProgressGauge.Position := 0;
    { Barre animée pendant l'installation (2026-11-30) : une étape peut durer plusieurs minutes sans avancer. }
    WizardForm.ProgressGauge.Style := npbstMarquee;
    try
      Lance := ExecAndLogOutput('powershell.exe', Parametres, '', SW_SHOWNORMAL, ewWaitUntilTerminated, ResultatInstallation, @SortiePowerShell);
    except
      Lance := False;
    end;
    WizardForm.ProgressGauge.Style := npbstNormal;
    if Lance and (ResultatInstallation = 0) then
    begin
      WizardForm.ProgressGauge.Position := NombreEtapes;
      WizardForm.StatusLabel.Caption := 'Installation terminée';
    end
    else
    begin
      Echec := True;
      Journal := ExpandConstant('{%TEMP}\Portulan - journal d''installation.log');
      { Le journal s'ouvre aussi dans le Bloc-notes : rien à chercher dans les dossiers cachés. }
      if FileExists(Journal) then
        ShellExec('', 'notepad.exe', '"' + Journal + '"', '', SW_SHOW, ewNoWait, ResultatInstallation);
      MsgBox('L''installation de Portulan s''est arrêtée.' + NL + NL +
        'Le détail est dans le journal :' + NL + Journal + NL + NL +
        'Écrivez à Hugo Bernier (hugo.bernier@umontreal.ca) en joignant ce fichier.', mbError, MB_OK);
    end;
  end;
end;

{ Ouverture d'Obsidian au clic sur Terminer (2026-11-30), si la case est cochée : Obsidian.exe avec l'adresse du coffre;
  l'adresse seule si Obsidian.exe est introuvable. }
procedure DeinitializeSetup();
var
  Exe: String;
  Code: Integer;
begin
  if Echec or (AdresseObsidian = '') or (CaseOuvrir = nil) or not CaseOuvrir.Checked then Exit;
  Exe := ExpandConstant('{localappdata}\Programs\Obsidian\Obsidian.exe');
  if not FileExists(Exe) then Exe := ExpandConstant('{commonpf}\Obsidian\Obsidian.exe');
  if FileExists(Exe) then
    Exec(Exe, '"' + AdresseObsidian + '"', '', SW_SHOWNORMAL, ewNoWait, Code)
  else
    ShellExec('open', AdresseObsidian, '', '', SW_SHOWNORMAL, ewNoWait, Code);
end;
