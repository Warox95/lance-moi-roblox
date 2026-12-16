# Pre-mortem + red-team : Kick a Ball As Far As You Can (16/12/2026)
Skills : pre-mortem, strategy-red-team (méthode). Verdict : **GO, sous conditions** (sortir vite + se distinguer).

## Concurrence vérifiée (rotrends, 16/12)
- **Kick for Footballers** (xy_kp) : MÊME concept (jauge de frappe, plus loin = footballeurs plus rares, posés sur sa parcelle, revenus hors ligne, mutations Gold/Diamond, météo, quêtes). Créé le 17/11/2026, pic 25,1 k, moyenne 7 j ≈ 5 k (+16 %). → la demande existe et monte ; on arrive 1 mois après le leader.
- Kick a Lucky Block ~6,5 k, +1 Kick a Ball ~3 k ; Kick a Soccer Ball (sans collection) : mort (pic 616). → la collection + base fait la différence, pas la frappe seule.
- Objectif 200-300 joueurs = 5 % du leader : réaliste pour un suiveur bien fini, pas pour un clone pâle.

## Tigres (vrais risques)
| Risque | Urgence | Parade |
|---|---|---|
| Clone tardif du leader, sans raison de venir | BLOQUANT | Accroche propre : **stars parodiques reconnaissables** (look + nom légèrement changé), stades par niveau (quartier → Légendes), miniatures avec ces stars. MVP en ≤ 10 jours. |
| Trend qui retombe avant notre sortie | BLOQUANT | Critère d'arrêt : si Kick for Footballers perd > 50 % de sa moyenne 7 j avant notre sortie, on rediscute. Vérifier chaque semaine. |
| 1re minute ratée (lent, flou) | BLOQUANT | 1re frappe < 10 s, footballeur garanti, placement guidé à 30 s, 1re paire de crampons achetable à 60 s (LECONS). |
| Visuels faibles (déjà le cas sur Lance-moi) | BLOQUANT | Tranche verticale visuelle (stade + 3 footballeurs + frappe) testée par l'utilisateur dans Studio AVANT le reste du contenu. |
| Parodies → signalement / retrait | Fast-follow | Noms changés, aucun logo de club/sponsor, aucune photo ; noms dans UNE table de config → renommage en 5 min. |
| Économie trop lente/rapide | Fast-follow | Tout en tables de config + stats internes (temps de session, entonnoir 1re frappe → placement → crampons → 2e session). |

## Tigres en papier
- « Pas assez de contenu » : 30 footballeurs + 5 stades suffisent au lancement (le top met à jour chaque semaine après).
- « Il faut de la vraie physique » : non, trajectoire scriptée = plus lisible et anti-triche.
- « La triche sur la jauge » : le serveur borne le bonus PERFECT (×1,5 max) et le rythme de frappes ; le reste est calculé serveur.

## Éléphants
- Budget pub : 200-300 joueurs sans pub est incertain ; prévoir un petit test Ads Manager (à décider par l'utilisateur au lancement).
- Noël passe pendant le dev : pas de contenu saisonnier au MVP, ajout réversible après.
- Fiabilité OmniRoute/Codex sur un gros chantier : tâches de 1-3 fichiers, build à chaque fusion.

## Hypothèses porteuses (red-team) → test le moins cher
1. La niche dure ≥ 4 semaines → suivi rotrends hebdo (critère d'arrêt ci-dessus).
2. Les stars parodiques attirent plus que des inventés → A/B de 2 miniatures, 7 jours, juger au qPTR.
3. On sort en ≤ 10 jours → si la tranche verticale n'est pas jouable à J+4, couper du périmètre, pas repousser.
4. (ajout red-team chef 16/12) La frappe seule donne envie de recommencer (game feel) → Test 1 : si l'utilisateur ne fait pas 10 frappes d'affilée sans qu'on le lui demande, on retravaille jauge/son/caméra avant T6.
