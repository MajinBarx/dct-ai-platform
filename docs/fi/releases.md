# AI Platform Controlin ylläpito ja paketointi

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · [Español](../es/releases.md) · [简体中文](../zh-CN/releases.md) · [日本語](../ja/releases.md) · [한국어](../ko/releases.md) · [Svenska](../sv/releases.md) · **Suomi** · [Deutsch (Schweiz)](../de-CH/releases.md) · [Afrikaans](../af/releases.md)

Käytä Windowsia ja Visual Studio 2022 C++ Build Toolsia. Aja repon juuressa `py -B tools/pack.py --gameplay --test-release-mode`. Aseta `DCT_ROOT` pelikansioon, jos Steam-kirjasto ei ole oletussijainnissa. Paketointi tarkistaa pelin määritetyn suoritustiedoston ja ajaa natiivin kirjanpidon testit. DLL ei käynnisty tukemattomilla tiedostoilla. Ilman `--gameplay`-valintaa paketoidaan vanha diagnostiikkaversio.

## Testit

`py -B tests/run.py` ajaa Lua-testit ilman peliä. Tarvitset Pythonin `lupa`-paketin tai 64-bittisen Lua 5.3- tai 5.4-DLL:n polun muuttujaan `LUA_DLL`. `py -B tests/modkit.py dist/PlatformProbe-v<version>.zip <ModKit Scripts folder>` lataa valmiin ZIP:n oikealla ModKitilla ilman peliä ja tarvitsee `LUA_DLL`:n.

## Julkaisu

Aseta `version` tiedostossa `gameplay/PlatformProbe/mod.json`. Päivitä RELEASE_NOTES.md, työnnä main ja työnnä sitten tunniste `PlatformProbe-v<version>` samaan commitiin. Työnkulku hylkää manifestista poikkeavan tunnisteen. Se julkaisee ZIP:n ja `.sha256`-tiedoston sekä ZIP:n että DLL:n tarkistussummille. Pelkkä main-push ajaa testit. Julkaise vakaa versio vasta [testien](roadmap.md) ja moderaattorin arvioinnin jälkeen.

## Tarkista lähdekoodivastaavuus

Käytä samaa MSVC-työkaluversiota, joka näkyy rakennuslokissa. Siirry julkaisutunnisteeseen ja aja `py -B tools/pack.py --verify <downloaded ZIP>`. Komento rakentaa modin uudelleen ja luettelee poikkeavat tiedostot. Eri työkaluversio voi tuottaa samasta lähdekoodista erilaisen DLL:n.
