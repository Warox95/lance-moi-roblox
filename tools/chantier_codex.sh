#!/usr/bin/env bash
# Comme chantier.sh, mais avec Codex. Usage : bash tools/chantier_codex.sh <branche> <fichier_brief>
cd "$(dirname "$0")/.."
br=$1; brief=$(cat "$2")
git fetch -q origin master
wt=.worktrees/$br
[ -d "$wt" ] || git worktree add -q -b "$br" "$wt" origin/master
rm -rf "$wt/graphify-out"; cp -r graphify-out "$wt/" 2>/dev/null
codex exec -c model_reasoning_effort=xhigh -C "$wt" --sandbox workspace-write "$brief" > ".worktrees/$br.log" 2>&1
echo "FIN code=$? ; journal .worktrees/$br.log"
