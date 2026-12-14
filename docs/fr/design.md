# Ce que doit faire AI Platform Control

[English](../design.md) · [Deutsch](../de/design.md) · **Français** · [Español](../es/design.md)

L'objectif est de faire d'AI Platform un quatrième mode de travail indépendant aux côtés de Mining, Projects et Cloud. Le jeu doit faire travailler une baie affectée pour la plateforme, plutôt que de simplement renommer une baie Projects inactive. La plateforme ne doit utiliser que la production qui lui est affectée, et le choix du modèle doit changer le traitement des requêtes.

## Affectation des modes de travail

- Proposer un seul sélecteur à quatre choix sur une baie et un dans Agent Ops > Compute pour les groupes. Une baie ne doit pas apparaître affectée simultanément à un autre mode. Résoudre les conflits avec les tâches natives en cours et afficher les transitions en attente sans annoncer un changement trop tôt.
- Laisser les joueurs choisir un modèle entraîné et la part de production affectée à la plateforme. Afficher les baies affectées, la répartition, la réserve, les dépenses et les performances réelles de traitement.
- Conserver les affectations au changement de modèle et au rechargement sans modifier d'autres baies en silence. La version expérimentale propose AI Platform comme une option gérée par le mod, basée sur des baies Projects inactives et épinglées, avec un marqueur visible dans leur nom. Ce contournement n'est pas le quatrième mode final.

## Capacité, demande et baies inactives

- Seules les baies admissibles, opérationnelles et affectées à AI Platform comptent dans sa capacité de traitement. Ajouter ou retirer une baie modifie la capacité maximale, pas la demande des clients. Le modèle choisi et le matériel disponible doivent déterminer combien de requêtes les baies peuvent traiter.
- Conserver la croissance normale de la demande du jeu, même au-delà de cette limite. Afficher séparément la demande, la capacité disponible et les requêtes réellement traitées. Si la demande dépasse la capacité, afficher ce qui reste à traiter et inviter le joueur à affecter d’autres baies. Ne pas plafonner la demande affichée ni utiliser en silence la capacité de baies non affectées.
- N’utiliser que la capacité affectée nécessaire à la demande du moment. Les baies superflues restent affectées, mais inactives, et ne génèrent aucun jeton. Sans demande, toutes les baies affectées restent inactives. Quand la demande remonte, des baies disponibles reprennent le travail. Appliquer la répartition configurée uniquement à la production admissible réelle, jamais à une capacité inactive ou théorique. La capacité inutilisée ne produit pas d’excédent à perdre, à stocker ou à créditer à l’entreprise.

## Règles de répartition des jetons

Seule la production des baies affectées entre dans le calcul. À 0 %, tout va à l'entreprise. À 100 %, toute la production admissible va à la plateforme. La part restante est créditée exactement une fois à l'entreprise. La production non affectée, les bonus et les remboursements restent inchangés. La plateforme ne dépense que sa propre réserve. Débrancher la dernière baie affectée doit stopper les nouveaux apports sans empêcher la plateforme de dépenser sa réserve existante.

## Modèles, sauvegardes et page Systems

Changer de modèle doit modifier de façon mesurable le traitement des requêtes, pas uniquement le nom ou les statistiques affichées. Réutiliser la simulation native si elle produit déjà cet effet. Comparer des modèles avec les mêmes baies, la même répartition et une demande comparable. Distinguer les dépenses de la réserve et le traitement des requêtes par le jeu.

Les affectations, le modèle et la répartition doivent survivre au rechargement. Il faut définir le comportement de la réserve à la sauvegarde et lors d'un changement de carte pour éviter de perdre ou de dupliquer des jetons en silence. En 0.2.2, la réserve et les compteurs de dépenses sont remis à zéro au changement de carte ou au rechargement.

Donner à AI Platform sa propre page dans Company > Systems. Sur une sauvegarde de départ sans modèle entraîné, sans plateforme ou sans baie admissible, indiquer ce qui manque et la prochaine action possible. Si le routage est indisponible, expliquer pourquoi au lieu de rester bloqué sur Loading ou de répéter des avertissements. L'ouverture, le changement de page et le défilement doivent rester fluides sur les grosses sauvegardes, sans analyse en arrière-plan lorsque la page est masquée.
