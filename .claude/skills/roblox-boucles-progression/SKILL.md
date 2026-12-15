---
name: roblox-boucles-progression
description: Concevoir la progression d'un simulateur/tycoon/jeu de collection Roblox comme les jeux du top (entraînement de stats, améliorations, zones à paliers, œufs et raretés, pets qui boostent, revenu passif, rebirth, quêtes, codes, événements). À utiliser avant d'ajouter ou d'équilibrer une mécanique de progression.
---
Source : `docs/recherche/8_mecaniques_top30.md` (analyse web de Codex des 30 jeux les plus joués le 15/12/2026, avec liens). Lire la section utile par plages de lignes.

Fréquence dans le top 30 (minimums vérifiés) : game pass 30/30 · événements/mises à jour datées 29 · améliorations en monnaie du jeu 22 · codes 19 · quêtes 19 · coop 19 · tirages avec rareté affichée 18 · zones à paliers 18 · récompenses de temps/quotidiennes 18 · classement 14 · collection + index 13 · PvP 11 · revenu passif 10 · échanges 10 · entraînement par répétition 6 · pets qui boostent 5 · rebirth 2. Chez les 14 simulateurs/tycoons/collection : améliorations 13/14, zones 13/14, tirages 14/14, index 11/14, revenu passif 10/14.

Règles de conception :
1. Superposer les horloges de récompense : chaque geste (XP visible), chaque essai (butin garanti + surprise de rareté), en parallèle (revenu de la base pendant qu'on joue), première découverte (bonus d'index), seuil (nouvelle zone/activité), retour différé (série, cadeaux, gains hors ligne plafonnés).
2. Séparer trois progrès : stat entraînée gratuitement par répétition, matériel acheté avec la monnaie du jeu, réussite d'un geste court qui exploite les deux. Afficher l'effet en chiffres avant l'achat.
3. La prochaine zone est visible et chiffrée (« encore X pour Y »), chaque zone change décor, lumière, son et famille de drops.
4. Chaque exemplaire a un rôle (production, bonus, doublon recyclable) ; protection contre la malchance (pity, choix après N doublons).
5. Rebirth seulement quand une boucle complète existe, facultatif, avec ce qu'on garde/perd prévisualisé et une nouvelle fonction, pas qu'un multiplicateur.
6. Serveur seul juge (XP, altitude, tirages, inventaire, encaissements) ; identifiant d'action contre les doubles crédits.
7. Hasard payant (Robux ou monnaie achetable, potions de chance, pets payants qui changent les chances) : probabilités exactes avant achat + PolicyService. Voir `roblox-monetisation`.
