# AI Platform Control warten und paketieren

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · [Español](../es/releases.md) · [简体中文](../zh-CN/releases.md) · [日本語](../ja/releases.md) · [한국어](../ko/releases.md) · [Svenska](../sv/releases.md) · [Suomi](../fi/releases.md) · **Deutsch (Schweiz)** · [Afrikaans](../af/releases.md)

Verwende Windows mit Visual Studio 2022 C++ Build Tools. Führe im Repo-Stammverzeichnis `py -B tools/pack.py --gameplay --test-release-mode` aus. Setze bei einer abweichenden Steam-Bibliothek `DCT_ROOT` auf den Spielordner. Das Packprogramm prüft die festgelegte Spiel-EXE und führt die nativen Abrechnungstests aus. Die DLL startet nicht mit anderen EXE-Versionen. Ohne `--gameplay` baut das lokale Packprogramm die ältere Diagnosevariante.

## Tests

`py -B tests/run.py` führt Lua-Tests ohne Spiel aus. Es benötigt das Python-Paket `lupa` oder eine 64-Bit-Lua-5.3- oder 5.4-DLL in `LUA_DLL`. `py -B tests/modkit.py dist/PlatformProbe-v<version>.zip <ModKit Scripts folder>` lädt die fertige ZIP mit dem echten ModKit ausserhalb des Spiels und benötigt `LUA_DLL`.

## Veröffentlichen

Veröffentlichungen werden manuell ausgelöst. Setze `version` in `gameplay/PlatformProbe/mod.json`, aktualisiere RELEASE_NOTES.md, pushe main und pushe den Tag `PlatformProbe-v<version>` auf demselben Commit. Der Workflow verweigert Tags, die nicht zum Manifest passen. Er veröffentlicht die ZIP und eine `.sha256` mit den Prüfsummen für ZIP und DLL. Ein Push auf main führt nur Tests aus. Veröffentliche eine stabile Version erst nach den [Abnahmetests](roadmap.md) und der Moderationsprüfung.

## Veröffentlichung mit dem Quellcode abgleichen

Verwende das im Build ausgegebene MSVC-Toolset. Checke den Tag aus und führe `py -B tools/pack.py --verify <downloaded ZIP>` aus. Das Programm baut die Mod erneut und nennt alle abweichenden Dateien. Ein anderes Toolset kann aus demselben Quellcode eine andere DLL erzeugen.
