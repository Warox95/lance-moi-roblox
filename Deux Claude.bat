@echo off
rem Ouvre 2 volets cote a cote : gauche = compte principal, droite = Claude n2 (OmniRoute).
set "R=%~dp0"
where wt >nul 2>nul
if errorlevel 1 (
  start "Claude principal" /d "%R%" cmd /k claude
  start "Claude n2 OmniRoute" cmd /k "%R%tools\claude_omni.cmd"
  exit /b
)
wt -d "%R%" --title "Claude principal" cmd /k claude ; split-pane -V -d "%R%" --title "Claude n2 OmniRoute" cmd /k "%R%tools\claude_omni.cmd"
