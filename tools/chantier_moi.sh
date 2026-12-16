#!/usr/bin/env bash
# Confie un chantier au compte Claude principal (Claude Code sans tête, dans un worktree).
# Usage : bash tools/chantier.sh <branche> <fichier_brief> [modele]
set -u
cd "$(dirname "$0")/.."
br=$1; brief=$(cat "$2"); model=${3:-opus}
set -a; . ./.env; set +a
git fetch -q origin master
wt=.worktrees/$br
[ -d "$wt" ] || git worktree add -q -b "$br" "$wt" origin/master
rm -rf "$wt/graphify-out"; cp -r graphify-out "$wt/" 2>/dev/null
cd "$wt"

claude -p "$brief" --model "$model" --effort ${EFFORT:-high} --permission-mode acceptEdits --strict-mcp-config \
  --allowedTools "Read,Edit,Write,Glob,Grep,Bash(git *),Bash(stylua*),Bash(selene*),Bash(rojo*),Bash(graphify*),Bash(ls*),Bash(cat*),Bash(grep*),Bash(python tools/delegue.py*)" \
  > "../$br.log" 2>&1
echo "FIN code=$? ; journal .worktrees/$br.log"
