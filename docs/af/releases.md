# Onderhou en verpak AI Platform Control

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · [Español](../es/releases.md) · [简体中文](../zh-CN/releases.md) · [日本語](../ja/releases.md) · [한국어](../ko/releases.md) · [Svenska](../sv/releases.md) · [Suomi](../fi/releases.md) · [Deutsch (Schweiz)](../de-CH/releases.md) · **Afrikaans**

Gebruik Windows met Visual Studio 2022 C++ Build Tools. Voer `py -B tools/pack.py --gameplay --test-release-mode` vanaf die repo se wortel uit. Stel `DCT_ROOT` na die spelgids as jou Steam-biblioteek op ’n ander plek is. Die verpakker kontroleer die vasgelegde spelprogram en voer die inheemse boekhoudingstoetse uit. Die DLL weier om met onondersteunde programme te begin. Sonder `--gameplay` bou die verpakker die ouer diagnostiese variant.

## Toetse

`py -B tests/run.py` voer Lua-toetse sonder die spel uit. Dit benodig die Python-pakket `lupa`, of ’n 64-bis Lua 5.3- of 5.4-DLL waarvan die pad in `LUA_DLL` staan. `py -B tests/modkit.py dist/PlatformProbe-v<version>.zip <ModKit Scripts folder>` laai die voltooide ZIP met die regte ModKit buite die spel en benodig `LUA_DLL`.

## Publiseer

Stel `version` in `gameplay/PlatformProbe/mod.json`, werk RELEASE_NOTES.md by, stoot na main en stoot dan die merker `PlatformProbe-v<version>` op dieselfde commit. Die werkvloei weier ’n merker wat nie by die manifes pas nie. Dit publiseer die ZIP en ’n `.sha256` met die kontrolesomme vir die ZIP en DLL. ’n Stoot na main voer net toetse uit. Publiseer eers ’n stabiele weergawe nadat die [padkaarttoetse](roadmap.md) en moderatorhersiening voltooi is.

## Vergelyk die vrystelling met die bronkode

Gebruik dieselfde MSVC-gereedskapweergawe wat die bouproses uitdruk. Skakel oor na die merker en voer `py -B tools/pack.py --verify <downloaded ZIP>` uit. Dit herbou die mod en lys die lêers wat verskil. ’n Ander gereedskapweergawe kan ’n ander DLL uit dieselfde bronkode lewer.
