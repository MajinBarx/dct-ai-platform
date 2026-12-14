# AI Platform Control pflegen und paketieren

[English](../releases.md) · **Deutsch** · [Français](../fr/releases.md) · [Español](../es/releases.md)

Nutze eine Windows-Buildumgebung mit Visual Studio 2022 C++ Build Tools. Erzeuge das Gameplay-ZIP im Stammverzeichnis des Repositorys mit `py -B tools/pack.py --gameplay --test-release-mode`. Setze bei einer abweichenden Steam-Bibliothek `DCT_ROOT` auf den Spielordner. Der Packer prüft die festgelegte Spiel-EXE und führt die nativen Abrechnungstests aus. Die DLL verweigert nicht unterstützte EXE-Dateien. Ohne `--gameplay` baut der lokale Packer die ältere Diagnosevariante.

Pushes auf `main`, bei denen CI nicht übersprungen wird, und manuelle Workflow-Läufe können das Windows-Gameplay-ZIP als experimentelle Vorabversion veröffentlichen. Benenne Tag und ZIP nach dem Schema `PlatformProbe-v<version>` und verwende dieselbe Version im paketierten Manifest. Setze `[skip ci]` bei einem reinen Dokumentations-Commit, der keine neue Version erzeugen soll. Veröffentliche keinen stabilen Build, bevor die [Abnahmetests](roadmap.md) und die Moderatorenprüfung abgeschlossen sind.
