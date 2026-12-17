#!/usr/bin/env bash
# Travail continu des IA gratuites (OmniRoute) pour Kick a Ball. Arrêt : créer ia_gratuites/STOP.
cd "$(dirname "$0")/.."; J=docs/jeux/kick-a-ball; O=$J/ia_gratuites; S=KickABall/src; F=$J/refs/frames; rm -f $O/STOP
fin=$(( $(date +%s) + 10800 ))
run() { # nom, commande...
  [ -f $O/STOP ] && exit 0
  local nom=$1; shift
  echo "$(date +%T) envoi $nom" >> $O/journal.txt
  "$@" > $O/.tmp 2>&1; grep -q "aucune IA\|ÉCHEC" $O/.tmp && { echo "$(date +%T) échec $nom" >> $O/journal.txt; sleep 60; return; }
  [ -s $O/.tmp ] && cp $O/.tmp "$O/$nom.md"
  echo "$(date +%T) reçu $nom" >> $O/journal.txt; sleep 20
}
d() { python tools/delegue.py "$@" --long; }
r=1
while [ $(date +%s) -lt $fin ]; do
  run relecture_tir_$r d "Relis ce code Roblox et liste les bugs PROBABLES du tir (choix du joueur, frappe, capture) : fichier, ligne, correction. Rien d'inventé." $S/client/KickController.luau $S/server/Kick.luau
  run relecture_spawn_$r d "Liste les bugs probables de l'apparition et du déplacement des footballeurs (modèles invisibles, modules absents, hauteurs) : fichier, ligne, correction." $S/client/Roamers.luau $S/server/Roamers.luau $S/shared/Roam.luau
  run relecture_entrainement_$r d "Liste les bugs probables de l'entraînement : fichier, ligne, correction." $S/server/Training.luau $S/client/TrainingHud.luau
  run textes_$r d "Vérifie tous les textes affichés au joueur (orthographe FR et EN, longueur pour téléphone, clarté des consignes pour comprendre en 3 secondes) et propose les corrections." $S/shared/Config/Text.luau $S/client/Tutorial.luau
  run footballeurs_$r d "Propose 30 footballeurs ou plus répartis par zone (Malte/Luxembourg/Chypre, Belgique/Pays-Bas, Allemagne/Italie, Espagne/Angleterre, France/Brésil/Portugal/Argentine) avec nom parodique à une lettre près, rareté (zone 1 : rare au maximum), coiffure, barbe, peau, couleurs de maillot national, numéro. Tableau." $S/shared/Config/Footballers.luau
  run ecarts_ui_$r python tools/vision_libre.py "Jeu de référence Roblox. Pour chaque écran visible, liste les détails précis de l'interface et des effets qui rendent le jeu punchy (couleurs hex, tailles en %, contours, textes). Français, listes." $O/.vision.md $F/f_0$(( 10 + (r*7) % 50 )).jpg $F/f_0$(( 11 + (r*7) % 50 )).jpg $F/f_0$(( 12 + (r*7) % 50 )).jpg
  [ -f $O/.vision.md ] && mv $O/.vision.md $O/ecarts_ui_detail_$r.md
  run traductions_$r d "Donne la traduction FR et EN de tous les textes affichés au joueur trouvés dans ces fichiers, tableau clé / FR / EN, et signale les textes en dur." $S/client/Hud.luau $S/client/BallMenu.luau $S/client/Collection.luau
  r=$((r+1)); sleep 300
done
echo "$(date +%T) fin de la boucle" >> $O/journal.txt
