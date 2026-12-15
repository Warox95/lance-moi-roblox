@echo off
cd /d "%~dp0"
python tools\tableau_de_bord.py
if errorlevel 1 pause
