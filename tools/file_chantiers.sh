#!/usr/bin/env bash
# Enchaîne des chantiers : pour chacun, code via OmniRoute, vérifie le build, fusionne dans master et pousse.
# Usage : bash tools/file_chantiers.sh c0-vol-lateral c1-ui-hud ...
cd "$(dirname "$0")/.."
R=$(pwd); T=~/.rokit/bin
for br in "$@"; do
  bash tools/${MOTEUR:-chantier}.sh "$br" "docs/jeux/lance-moi/chantiers/$br.txt"
  cd "$R/.worktrees/$br"
  if [ "$(git rev-list --count origin/master..HEAD)" -gt 0 ] && { $T/stylua src; git commit -qam stylua 2>/dev/null; true; } && $T/selene src >/dev/null && $T/rojo build -o "$R/build/$br.rbxl" >/dev/null; then
    git push -q -u origin "$br"; cd "$R"
    git pull -q && git -c user.name=Claude -c user.email=noreply@anthropic.com merge -q --no-edit "$br" && git push -q origin master && { graphify update . >/dev/null 2>&1; echo "FUSIONNE $br"; } || { git merge --abort; echo "CONFLIT $br"; exit 1; }
  else echo "ECHEC $br (voir .worktrees/$br.log)"; cd "$R"; exit 1; fi
done
