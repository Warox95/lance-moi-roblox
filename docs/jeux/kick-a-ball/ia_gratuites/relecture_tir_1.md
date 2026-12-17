[délégué : gemini-3.5-flash-lite]
Voici l'analyse des fichiers fournis concernant les bugs probables du tir (choix, frappe, capture) :

*   **Fichier :** `KickController.luau`, ligne 751
    *   **Bug probable :** Utilisation de `words.freeKick` dans `Banner.flash(words.freeKick, P_RESULT, 1.2, C.Cream)`. La variable `words` pointe vers `TextConfig` (externe), mais la clé `freeKick` n'est pas définie dans la table locale `TEXT` du script, ce qui peut générer une erreur de type `nil` si `TextConfig` ne la possède pas.
    *   **Correction :** Utiliser une clé existante dans le dictionnaire local `lang` (par exemple, ajouter une entrée dans `TEXT` ou utiliser une chaîne directe) : `Banner.flash(lang.refused, P_RESULT, 1.2, C.Cream)` (ou définir `freeKick` dans `TextConfig`).

*   **Choix du joueur, frappe, capture (autres aspects) :**
    *   Pas trouvé d'autres bugs logiques évidents dans le code fourni : les verrous d'état (`state`), la gestion des séquences (`sequence`), les gardes temporelles (`PICK_GUARD`, `SKIP_GUARD`, `REVEAL_GUARD`) et la communication client-serveur (`RemoteEvent`) sont correctement gérés et protégés par des `pcall` ou des vérifications d'état.
