# AI Platform Control

[English](../../README.md) · [Deutsch](../de/README.md) · **Français** · [Español](../es/README.md)

AI Platform Control est un mod de gameplay expérimental pour DataCenter Tycoon créé par JCoNet LTD. L'objectif est de faire d'AI Platform un quatrième mode de travail indépendant, aux côtés de Projects, Mining et Cloud, que l'on puisse sélectionner à la fois pour une baie et pour un groupe. Affecte des baies ou des groupes, choisis un modèle entraîné et dirige une part de leur production vers une réserve distincte. La plateforme doit traiter ses requêtes avec cette réserve, sans dépenser les jetons de l'entreprise ni compter deux fois la même production.

Prévu : seules les baies affectées et opérationnelles fixent la capacité d’AI Platform. La demande normale des clients peut dépasser cette limite. La plateforme doit afficher la demande non satisfaite et inviter à affecter davantage de baies. Les baies dont la capacité n’est pas nécessaire doivent rester inactives et ne générer aucun jeton.

[Versions expérimentales](https://github.com/jcodog/dct-ai-platform/releases) | [Objectifs du mod](design.md) | [Installation et tests sans risque](player-guide.md) | [Feuille de route et vérifications](roadmap.md) | [Guide de maintenance](releases.md)

## État

| Fonction | État |
| --- | --- |
| Sélecteurs à quatre options | En 0.2.2, AI Platform apparaît dans le sélecteur des baies et celui des groupes sous Agent Ops > Compute. Ce contournement est géré par le mod : le jeu enregistre toujours une baie Projects inactive et épinglée |
| Quatrième mode indépendant | Pas encore livré. Quatre choix dans l'interface ne suffisent pas à faire d'AI Platform un mode à part entière dans le jeu |
| Company > Systems > AI Platform et répartition de 0 à 100 % | Implémentés. Les vues vides du début de partie, la réactivité sur les grosses sauvegardes et la navigation restent à tester en jeu |
| Choix du modèle et traitement des requêtes | Le sélecteur change le modèle entraîné actif dans le jeu. Aucun changement observable du traitement à conditions comparables n'a été vérifié |
| Répartition par baie et dépenses séparées de la plateforme | Implémentées dans une DLL propre à une version du jeu. Tests automatisés réussis. Les flux réels de jetons, le traitement natif des requêtes et les revenus restent à vérifier |
| Sauvegarde et rechargement | Les affectations s'appuient sur des marqueurs dans les noms des baies. La persistance reste à fiabiliser : la réserve et les compteurs de dépenses sont remis à zéro au rechargement ou au changement de carte |
| Multijoueur et catalogue | Le manifeste réserve le mod à l'hôte. Le fonctionnement en multijoueur et l'approbation de cette version de gameplay ne sont pas confirmés |

Le ZIP Windows actuel contient une DLL et nécessite d'approuver les modifications de code dans le lanceur. Il remplace l'ancienne version en lecture seule AI Token Diagnostics, qui utilise le même identifiant `PlatformProbe`. [Différences entre les deux versions](player-guide.md#anciennes-versions-de-diagnostic)

Les deux projets sont expérimentaux. Un ZIP publié et des tests automatisés réussis ne prouvent ni le bon fonctionnement en jeu, ni les performances, ni le fonctionnement en multijoueur. La publication sur GitHub ne vaut pas approbation par le catalogue DCT Launcher.
