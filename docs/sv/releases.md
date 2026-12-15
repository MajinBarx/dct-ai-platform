# Underhåll och paketera AI Platform Control

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · [Español](../es/releases.md) · [简体中文](../zh-CN/releases.md) · [日本語](../ja/releases.md) · [한국어](../ko/releases.md) · **Svenska** · [Suomi](../fi/releases.md) · [Deutsch (Schweiz)](../de-CH/releases.md) · [Afrikaans](../af/releases.md)

Bygg på Windows med Visual Studio 2022 C++ Build Tools. Kör `py -B tools/pack.py --gameplay --test-release-mode` från repots rot. Sätt `DCT_ROOT` till spelmappen om Steam-biblioteket inte ligger på standardplatsen. Paketeraren kontrollerar den låsta spelbinären och kör de inbyggda bokföringstesterna. DLL-filen körs inte med en spelbinär som saknar stöd. Utan `--gameplay` byggs den äldre diagnosvarianten.

## Tester

`py -B tests/run.py` kör Lua-tester utan spelet. Det kräver Python-paketet `lupa` eller en 64-bitars Lua 5.3- eller 5.4-DLL i `LUA_DLL`. `py -B tests/modkit.py dist/PlatformProbe-v<version>.zip <ModKit Scripts folder>` laddar ZIP-filen med riktig ModKit utanför spelet och kräver `LUA_DLL`.

## Publicera

Sätt `version` i `gameplay/PlatformProbe/mod.json`, uppdatera RELEASE_NOTES.md, pusha till main och pusha sedan `PlatformProbe-v<version>` på samma commit. En tagg som avviker från manifestet avvisas. Utgåvan får ZIP och en `.sha256` med kontrollsummor för både ZIP och DLL. Push till main kör bara tester. Vänta med stabil utgåva tills [kontroller](roadmap.md) och moderatorgranskning är klara.

## Verifiera källan

Använd samma MSVC-verktygsversion som visas i byggloggen. Checka ut taggen och kör `py -B tools/pack.py --verify <downloaded ZIP>`. Den bygger om och listar avvikande filer. En annan verktygsversion kan ge en annan DLL med samma källkod.
