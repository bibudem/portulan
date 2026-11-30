@echo off
rem Compile l'installateur de Portulan (portulan.iss) sans rien taper : double-cliquer sur ce fichier.
rem Le resultat est aussi ecrit dans compilation.log, dans ce dossier, pour l'envoyer a Claude.
cd /d "%~dp0"
set ISCC=
if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe
if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe
if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe" set ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe
if exist "%LOCALAPPDATA%\Programs\Inno Setup 7\ISCC.exe" set ISCC=%LOCALAPPDATA%\Programs\Inno Setup 7\ISCC.exe
if exist "%ProgramFiles(x86)%\Inno Setup 7\ISCC.exe" set ISCC=%ProgramFiles(x86)%\Inno Setup 7\ISCC.exe
if exist "%ProgramFiles%\Inno Setup 7\ISCC.exe" set ISCC=%ProgramFiles%\Inno Setup 7\ISCC.exe
if "%ISCC%"=="" (
  echo Inno Setup est introuvable. L'installer, puis relancer ce fichier.
  echo Inno Setup est introuvable. > compilation.log
  pause
  exit /b 1
)
"%ISCC%" portulan.iss > compilation.log 2>&1
type compilation.log
echo.
echo Resultat ecrit dans : %~dp0compilation.log
pause
