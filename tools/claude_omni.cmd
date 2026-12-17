@echo off
rem 2e Claude : meme CLI, mais branche sur OmniRoute (Claude n°2 Opus). La cle est lue dans .env, jamais ecrite ici.
cd /d "%~dp0.."
for /f "usebackq tokens=1,* delims==" %%a in (".env") do if /i "%%a"=="OMNIROUTE_API_KEY" set "K=%%~b"
if not defined K (echo OMNIROUTE_API_KEY introuvable dans .env & pause & exit /b 1)
set "ANTHROPIC_BASE_URL=http://127.0.0.1:20128"
set "ANTHROPIC_AUTH_TOKEN=%K%"
set "ANTHROPIC_API_KEY="
set "CLAUDE_CODE_OAUTH_TOKEN="
title Claude n2 (OmniRoute)
claude --model claude/claude-opus-5-5-high
