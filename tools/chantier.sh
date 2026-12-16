#!/usr/bin/env bash
# Confie un chantier à l'autre compte Claude via OmniRoute (Claude Code sans tête, dans un worktree).
# Usage : bash tools/chantier.sh <branche> <fichier_brief> [modele]
set -u
cd "$(dirname "$0")/.."
br=$1; brief=$(cat "$2"); model=${3:-${MODELE:-cc/claude-opus-5-5}}
set -a; . ./.env; set +a
export PATH="/c/Program Files/Blender Foundation/Blender 5.3:$PATH"
git fetch -q origin master
wt=.worktrees/$br
[ -d "$wt" ] || git worktree add -q -b "$br" "$wt" origin/master
rm -rf "$wt/graphify-out"; cp -r graphify-out "$wt/" 2>/dev/null
cd "$wt"
ANTHROPIC_BASE_URL=http://127.0.0.1:20128 ANTHROPIC_API_KEY=$OMNIROUTE_API_KEY ANTHROPIC_AUTH_TOKEN= \
claude -p "$brief" --model "$model" --effort ${EFFORT:-high} --permission-mode acceptEdits --strict-mcp-config \
  --allowedTools "Read,Edit,Write,Glob,Grep,Bash(git *),Bash(stylua*),Bash(selene*),Bash(rojo*),Bash(graphify*),Bash(ls*),Bash(cat*),Bash(grep*),Bash(python tools/delegue.py*),Bash(blender*),Bash(python tools/blender*)" \
  > "../$br.log" 2>&1
echo "FIN code=$? ; journal .worktrees/$br.log"
