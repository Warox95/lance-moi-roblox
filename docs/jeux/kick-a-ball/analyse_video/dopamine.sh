#!/usr/bin/env bash
cd "$(dirname "$0")/../../../.."; F=docs/jeux/kick-a-ball/refs/frames; O=docs/jeux/kick-a-ball/analyse_video
for n in 1 2 3 4 5 6 7; do
  s=$(( (n-1)*9 + 2 )); files=""; for i in $(seq $s $((s+8))); do f=$(printf "%s/f_%03d.jpg" $F $i); [ -f $f ] && files="$files $f"; done
  python tools/vision_libre.py "Inventaire DOPAMINE image par image : pour chaque image liste précisément (sans rien inventer) les moments de récompense et effets visibles : popups, compteurs qui montent, étoiles, confettis, flashs, rayons de lumière, banderoles, probabilités affichées (ex. 1/12), boutons animés, vibrations, effets de zone, indices de sons ou de musique, couleurs hex dominantes, tailles relatives. Français, liste par image." $O/dopamine_lot$n.md $files >> $O/journal_dopamine.txt 2>&1
  sleep 15
done
