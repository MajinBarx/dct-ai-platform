# Maintenir et empaqueter AI Platform Control

[English](../releases.md) · [Deutsch](../de/releases.md) · **Français** · [Español](../es/releases.md)

Utilise un environnement de compilation Windows avec Visual Studio 2022 C++ Build Tools. À la racine du dépôt, exécute `py -B tools/pack.py --gameplay --test-release-mode` pour produire le ZIP de gameplay. Si la bibliothèque Steam n'est pas à son emplacement par défaut, fais pointer `DCT_ROOT` sur le dossier du jeu. L'outil vérifie l'exécutable attendu et lance les tests natifs de comptabilisation. La DLL refuse les exécutables non pris en charge. Sans `--gameplay`, l'outil local construit l'ancienne variante de diagnostic.

Un push sur `main` sans désactivation de la CI ou une exécution manuelle du workflow peut publier le ZIP de gameplay Windows en préversion expérimentale. Respecte le format `PlatformProbe-v<version>` pour le tag et le ZIP, et la même version dans le manifeste inclus. Utilise `[skip ci]` pour une modification limitée à la documentation qui ne doit pas produire de nouvelle version. Ne publie pas de version stable avant la fin des [vérifications](roadmap.md) et de la revue par la modération.
