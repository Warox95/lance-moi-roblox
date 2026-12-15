[délégué : Qwen3.8-27B]
Nous devons répondre en français, avec des puces courtes et actionnables, sans inventer de chiffres. L'utilisateur demande: "À partir de ces guides officiels Roblox et posts DevForum, liste en français les techniques CONCRÈTES qui font réussir un jeu : a) première session / premières minutes (onboarding, ne pas perdre le joueur), b) boucle principale et rétention J1/J7 (récompenses quotidiennes, progression, objectifs), c) ce que l'algorithme de recommandation Roblox récompense, d) miniatures et icône : comment avoir un bon CTR. Puces courtes et actionnables, n'invente aucun chiffre."

Il faut utiliser uniquement les documents fournis. Citer fichier:ligne ou noms exacts quand utile. Mais les fichiers fournis sont des extraits web sans numéros de ligne. On peut citer les noms de fichiers ou pages. "Cite fichier:ligne ou les noms exacts quand c'est utile." On peut citer noms exacts des docs: create_roblox_com_docs_production_game_design_onboarding.txt, etc. Pas de lignes. On peut citer les sections.

Il faut répondre complet. Pas de chiffres inventés. Attention: certains documents contiennent des chiffres (5 minutes, 60 seconds, 61-180 seconds, 2-4 weeks, 2-3 months, 1920x1080, 3 MB, 10 images, 3 uploads, 2-5 thumbnails, 7 days, +8.5%, +12%, +56%, 8000 experiences). L'utilisateur dit "n'invente aucun chiffre". Peut-on utiliser des chiffres présents dans les docs? "n'invente aucun chiffre" signifie ne pas inventer, mais on peut citer des chiffres officiels? Il demande "puces courtes et actionnables". Peut-être éviter les chiffres pour rester sûr, sauf si nécessaire. Mais certains conseils sont liés à des seuils: "ideally in 5 minutes or less", "first play bounce rate <60 seconds average rate 61-180 seconds", "2-4 weeks", "2-3 months", "16:9 1920x1080", "under 3 MB", "2-5 thumbnails", "wait at least 7 days". Sont-ils des chiffres inventés? Non, ils sont dans les docs. Mais l'instruction "n'invente aucun chiffre" peut signifier ne pas ajouter de chiffres non fournis. On peut les utiliser si utiles. Mais pour être prudent, on peut les mentionner avec citation, car ce sont des données fournies. Cependant "puces courtes" et "n'invente aucun chiffre" peut signifier éviter tout chiffre, même fourni? En français, "n'invente aucun chiffre" = ne pas inventer, pas "n'utilise aucun chiffre". Donc on peut utiliser les chiffres présents. Mais pour répondre à la demande de techniques concrètes, on peut inclure les seuils officiels.

Il faut structurer en a, b, c, d.

Analysons les docs:

a) première session / premières minutes (onboarding, ne pas perdre le joueur)
- Onboarding = FTUE, premières minutes. Succès mesuré par D1 retention. (onboarding.txt)
- Objectifs: Teach the essentials, Get to the fun quickly, Leave players wanting more.
- Teach essentials: controls navigation/interaction, afficher controls, tutoriel, core loop, what and why.
- Get to fun quickly: new players decide within minutes; demonstrate value via progression, social motivators, starter items/currency.
- Progression: XP-based leveling, low early thresholds, feel fun immediately; Configs tune thresholds.
- Social motivators: collaboration/competition, test matchmaking parameters.
- Starter items/currency: free items/soft currency, balance, encourage future playtime; A/B test starting amounts.
- Leave wanting more: goals short/mid/long, visible in world/UI; moments of joy rewards, animations, VFX, ending with designed joy.
- Retention doc: improve D1: core loop, FTUE, performance. FTUE: brief tutorial/contextual tooltips, avoid long tutorials, deliver joyful moment after first core loop, preview progress. Analytics: list steps, track completion, track positive/negative, fix drop-offs, avoid complex/time consuming FTUE, ideally in 5 minutes or less after entering.
- Engagement doc: get users into fun immediately, first five minutes, avoid long tutorials, contextual action-based learning, starter items/currency, remove barriers to social interaction, group play.
- Discovery: first play bounce rate negative signal, high bounce suggests not enough engagement early.

b) boucle principale et rétention J1/J7 (récompenses quotidiennes, progression, objectifs)
- Core loops doc: minute to minute interaction, most repeated actions, progression engine. Design central gameplay, repeatable, enjoyable.
- Retention doc: D1 focus core loop, FTUE, performance. Core loop: identify steps, clear/fun, balance challenge, reward with feedback/currency/items/achievements.
- D7 focus progression system: clear goals short-term instant gratification, long-term direction; content variety; balance difficulty; analytics: identify progression, measure distribution by level, fix if too fast/slow.
- Engagement: clear goals short/mid/long, progression system to make content last, balance not gate off fun, enough content upfront.
- Onboarding: goals short/mid/long, skill trees, season passes, quests, collections; visible; moments of joy.
- Quest design page mention but no details in provided text? The index says Quest design: quests, achievements, dailies to increase engagement and retention. But no detailed doc. We can mention "quests, achievements, dailies" from game-design index? It says "Quest design: Learn how to effectively design quests, achievements, and dailies to increase engagement and retention in your games." That's in create_roblox_com_docs_production_game_design.txt. Could use.
- LiveOps essentials: content keeps players coming back after launch. LiveOps planning: interweaving release of two types of content. Content updates: cadences between larger updates. But no specifics.
- Retention D30: ending system, regular updates, social mechanics. But user asks J1/J7, not J30. Could include for retention? Maybe focus J1/J7.
- "récompenses quotidiennes" not explicitly in docs except dailies in quest design index. We can say "dailies" from index. But no concrete techniques. Need not invent. Could say "utiliser des dailies/quests/achievements comme leviers de retour" based on index. But "concrètes" maybe need more. We can include "récompenses après boucle: feedback, currency, items, achievements" from retention. "moments of joy" from onboarding. "progression engine" from core loops. "short/mid/long goals" from onboarding/engagement/retention.

c) ce que l'algorithme de recommandation Roblox récompense
- Discovery doc: Recommended for You two stages retrieval/ranking. Signals: engagement, retention, monetization. Signals from sponsored ads, curation, search, charts, friends, teleport, notifications, curated games, social media sharing can accelerate consideration for organic discovery. But ranking stage only counts users organically joined from Recommended for You? It says Roblox doesn't count engagement, monetization, or retention of users first acquired from ads, curation, friends, search, social media, or any other source in ranking stage. Need phrase carefully.
- 4 factors: what you do (updates/gameplay), what Roblox does/algorithm changes, total users visiting Home, seasonality, other games success.
- Key signals: Priority Signals: Time segments Most important: Play through rate (rate users play after seeing in Recommended for You). First play bounce rate (negative, leave after short session; <60 seconds average rate, 61-180 seconds average rate). Play days per user (D8-28, D2-7, D1). Playtime per user (max 60 min/user/game/day). Important: Intentional co-play days per user (friends, join, invites, private servers). Qualified play sessions per user (meaningful session, filters accidental clicks/quick bounces). Spend days per user. Robux spent per user.
- All signals based on users organically joined from Recommended for You.
- Explore/expand phases: spike new users after content update; if cohort good engagement/monetization, more recommendations.
- Metrics: monitor Home Recommendation impressions/plays; start with most important signals; impression drop follows drop in play through rate, play days, playtime, increase in first play bounce rate. Compare benchmarks.
- Best practices: accurate metadata, no irrelevant keywords, build trust no promotional monetary rewards, unique metadata, original imagery/naming, avoid repetitive titles/images, thumbnail personalization accurate, add own spin to trends, custom thumbnail required for homepage recommendations.
- Issues limiting exposure: leading with giveaways, mismatched metadata/content, non-unique games.
- Smaller games not disadvantaged: signals per user averages.
- Need to list techniques: improve retention/engagement/monetization, content updates, accurate metadata, custom thumbnail, avoid clickbait/giveaways, social co-play, qualified sessions, playtime, spend.

d) miniatures et icône : comment avoir un bon CTR
- Thumbnails doc: thumbnails on Home and detail page; up to 10 images/videos detail page. Image 16:9 ideally 1920x1080, formats, under 3 MB for personalization? It says upload images under 3 MB and 1920x1080. Videos authentic, monthly quota 3, no Xbox/PS/VR. Free camera.
- Home page personalization: show relevant thumbnail to each user; goal improve qualified play through rate; activate 2 or more thumbnails; algorithm random set, gives more impressions to winning thumbnail, minimal traffic to others. Keep multiple active (2-5) to adapt; test multiple with major update, don't change until next update. Analyze performance: impressions, qualified plays, average playtime, qualified play through rate, winning segment.
- Content guidelines: metadata must adhere, accurate, broad audience; avoid age-restricted, blood, violence, firearms, horrifying, toilets, gambling, weapons near sensitive locations.
- Best practices: avoid essential text/elements at bottom (covered by player count); quality/aspect ratio 16:9 1920x1080; relevant content unique, clear; video accuracy authentic; theme/color.
- DevForum 5 tips: avoid restarting tests within 7 days; keep multiple thumbnails active up to 5; showcase new content/gameplay/events, update frequently, avoid clickbait low-quality warnings; avoid testing thumbnails too similar, showcase different gameplay/characters/environments/motivations; monitor qPTR over time, temporary dip after surge normal.
- CTR? The docs mention qualified play through rate, not CTR exactly. User asks "bon CTR". We can translate to "qualified play through rate / play through rate" as proxy. Need not invent. Could say "CTR" not explicit, but "qualified play through rate" is the metric. Maybe mention "play through rate" from discovery. For thumbnails, "qualified play through rate".

Need to ensure no invented numbers. If we include numbers, cite. But maybe safer to avoid numbers except where necessary? The user says "n'invente aucun chiffre". If we include "5 minutes" from doc, it's not invented. But maybe they want no numbers at all? The phrase could be interpreted as "do not make up any numbers" not "do not use numbers". In final, we can include official thresholds with citations. But "puces courtes" maybe no long citations. We can include "5 min (doc)" etc.

Need to cite file names. Since no line numbers, use file names and section names. Example: (create_roblox_com_docs_production_game_design_onboarding.txt, « Onboarding goals »). Or (create_roblox_com_docs_discovery.txt, « Key signals »).

Need to be precise. Let's draft in French.

Potential final structure:

Intro: "Voici les techniques actionnables issues uniquement des docs fournis."

a) Première session / premières minutes
- Faire passer le joueur au fun rapidement: éviter tutoriel long, info contextuelle, tooltips, starter items/currency. (onboarding, engagement, retention)
- Enseigner seulement l'essentiel: contrôles navigation/interaction + core loop (quoi/fait quoi/pourquoi). (onboarding)
- Donner une progression immédiate: XP/leveling, seuils bas au début, récompense visible. (onboarding)
- Créer un moment de joie à la fin de la première boucle: récompense, animation, VFX. (onboarding, retention)
- Laisser des objectifs courts/moyens/longs visibles en UI/monde. (onboarding, engagement)
- Réduire friction sociale: group play, matchmaking testé. (onboarding, engagement)
- Mesurer le funnel: étapes de la boucle, taux de complétion, drop-off, corriger l'étape la plus faible. (retention)
- Performance: tester devices, crashes, frame rate, bugs. (retention, engagement)
- Objectif: D1 retention, limiter bounce early. (onboarding, discovery)

Maybe include "5 minutes" as official: "viser le fun en moins de 5 minutes (doc Retention/Engagement)". But if no numbers, maybe "dans les premières minutes". The docs say "within minutes", "first five minutes", "ideally in 5 minutes or less". We can include "5 min" with citation. It's concrete.

b) Boucle
