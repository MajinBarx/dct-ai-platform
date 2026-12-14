# Utiliser AI Platform Control

[English](../player-guide.md) · [Deutsch](../de/player-guide.md) · **Français** · [Español](../es/player-guide.md)

Utilise une sauvegarde solo de test que tu peux jeter. La version expérimentale de gameplay pour Windows vise le build **27358307** de DataCenter Tycoon et DCT ModKit **0.3.0 ou ultérieur** avec UE4SS.

1. Ferme le jeu. Importe le fichier `PlatformProbe-v0.2.2.zip` depuis [GitHub Releases](https://github.com/jcodog/dct-ai-platform/releases/tag/PlatformProbe-v0.2.2) dans DCT Launcher. Il remplace AI Token Diagnostics. La DLL est déjà incluse.
2. Active le mod et approuve ses modifications de code dans le lanceur. Relance le jeu. Ouvre Company > Systems > AI Platform, choisis un modèle entraîné et règle **Assigned production**.
3. Affecte une baie inactive ou un groupe depuis cette page, ou sélectionne **AI Platform** dans **Mode** sur la baie ou dans **Agent Ops > Compute**. **Group** gère toujours l'appartenance au groupe. Termine d'abord les projets actifs. Les changements depuis Mining ou Cloud peuvent attendre la transition prévue par le jeu. Sélectionne un mode natif pour annuler ou retirer une affectation.
4. Fais tourner la plateforme quand il y a une demande client. Compare les crédits de la réserve, les dépenses et le traitement des requêtes par le jeu. Le message `Verified live rack split and platform payment instructions` indique que le mod est prêt, pas que les comptes sont justes sur ta sauvegarde.

Conserve les marqueurs AI visibles dans le nom des baies affectées. Libère les baies avant de désinstaller le mod pour qu'il puisse rétablir les noms et l'épinglage d'origine. La réserve et les totaux des dépenses sont remis à zéro au rechargement ou au changement de carte. Si le routage n'est pas disponible, les contrôles natifs ou un solde en hausse ne prouvent pas que le mod fonctionne.

## Anciennes versions de diagnostic

L'ancienne version AI Token Diagnostics est en lecture seule. Ctrl+F2 démarre ou arrête une trace. Sa page Company facultative est désactivée par défaut. Ctrl+F3 écrit un instantané dans `UE4SS.log`. La trace indique la source des crédits observés, pas l'identité de la baie. Une variation du solde sans événement observé ne prouve pas qu'une baie a été créditée. N'installe qu'une seule version à la fois : les deux partagent l'identifiant `PlatformProbe`.
