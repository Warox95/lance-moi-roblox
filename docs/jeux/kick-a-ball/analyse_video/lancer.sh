#!/usr/bin/env bash
cd "$(dirname "$0")/../../../.."; A=docs/jeux/kick-a-ball/analyse_video; F=docs/jeux/kick-a-ball/refs/frames
base="Captures successives (1 par seconde) d'un jeu Roblox de référence. Sois précis et chiffré (positions et tailles en % de l'écran, couleurs hex approximatives), sans rien inventer : si ce n'est pas visible, ne le dis pas. Français, Markdown, listes courtes."
ui="$base Relève UNIQUEMENT l'interface : chaque bouton, icône (forme, couleurs, contour, reflet, ombre, animation visible d'une image à l'autre), compteur, fenêtre, police, étiquette."
pnj="$base Relève UNIQUEMENT les personnages/unités : proportions (tête/corps/membres), matériaux, couleurs, accessoires, étiquettes au-dessus, d'où ils sortent, comment ils se déplacent, zones par rareté."
monde="$base Relève UNIQUEMENT le décor, la caméra et le déroulé : disposition du sol et des murs, fosse, bases, entraînement, cadrage et zoom caméra, étapes d'une frappe puis d'une capture, effets."
all=($(seq -f "$F/f_%03g.jpg" 2 64))
i=0; n=1
while [ $i -lt ${#all[@]} ]; do
  lot=("${all[@]:$i:9}")
  for t in ui pnj monde; do python tools/vision_libre.py "${!t}" $A/${t}_lot$n.md "${lot[@]}" & sleep 3; done
  wait; i=$((i+9)); n=$((n+1))
done
echo TERMINE
