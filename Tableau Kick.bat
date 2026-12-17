@echo off
cd /d "%~dp0"
python tools\tableau_kick.py
if errorlevel 1 pause
