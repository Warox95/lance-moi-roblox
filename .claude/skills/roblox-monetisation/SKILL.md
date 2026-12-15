---
name: roblox-monetisation
description: Concevoir les achats d'un jeu Roblox (game passes, produits développeur, abonnements, prix, moments d'achat) de façon efficace et conforme aux règles Roblox. À utiliser avant d'ajouter ou de modifier une boutique, un prix ou un achat.
---
Source vérifiée : `docs/recherche/6_playbook_technique_codex.md` (sections « Monétisation et prix », « Livraison fiable des produits développeur »). Tout code d'achat passe aussi par l'agent `monetisation` puis `/codex:adversarial-review`.

1. Rétention d'abord : si D1 ou le temps de session sont faibles, corriger le jeu avant d'optimiser les offres.
2. Pass = avantage durable ; produit développeur = rachetable (consommable) ; abonnement = avantages mensuels expliqués avant l'invite ; serveur privé gratuit ou payant.
3. Plusieurs niveaux de prix, offre de bienvenue, Managed Pricing pour les prix régionaux. Proposer l'achat après une réussite ou quand le joueur poursuit un objectif, jamais à l'arrivée, après un échec ou après un refus.
4. Interdit ou risqué : fausse rareté, faux compte à rebours, remise fictive, délai qui force la décision, redirection vers un autre paiement, cible enfants trompeuse.
5. Tirage aléatoire payant (même via une monnaie achetable en Robux) : afficher les issues et probabilités réelles avant la dépense, vérifier `PolicyService:GetPolicyInfoForPlayerAsync` (`ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`). Au lancement : pas de tirage payant ni d'échange payant.
6. Serveur seul juge : `MarketplaceService.ProcessReceipt` idempotent (un reçu = un seul crédit durable), sauvegarde avant `PurchaseGranted`, tests reconnexion / serveur qui ferme / reçu rejoué.
7. Mesurer conversion par article, ARPDAU et rétention des nouveaux ; retirer une offre qui fait baisser la rétention.
