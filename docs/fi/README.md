# AI Platform Control

[English](../../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · [Español](../es/README.md) · [简体中文](../zh-CN/README.md) · [日本語](../ja/README.md) · [한국어](../ko/README.md) · [Svenska](../sv/README.md) · **Suomi** · [Deutsch (Schweiz)](../de-CH/README.md) · [Afrikaans](../af/README.md)

JCoNet LTD:n kokeellinen pelimodi DataCenter Tycooniin. AI Platform on neljäs työkuorma Projects-, Mining- ja Cloud-tilojen rinnalla. Määritä sille räkkejä tai ryhmiä. Niiden kaikki tokenit menevät alustalle yrityksen saldon sijasta, eikä samaa tuotantoa lasketa kahdesti.

[Julkaisut](https://github.com/jcodog/dct-ai-platform/releases) | [Suunnittelu](design.md) | [Pelaajan opas](player-guide.md) | [Tiekartta](roadmap.md) | [Ylläpito](releases.md)

## Ennen asennusta

Windowsin 0.3.2 vaatii peliversion **27358307**, UE4SS:n ja DCT ModKitin version 0.5.4 tai uudemman. Modi muuttaa pelikoodia muistissa. Hyväksy muutokset käynnistimessä. ModKit lataa DLL:n automaattisesti, joten ota käyttöön vain luotettavia modeja. [Vapauta räkit ennen poistamista](player-guide.md#remove-the-mod).

## Tilanne

| Osa | Tilanne |
| --- | --- |
| Neljäs työkuorma | AI Platform näkyy räkin ja ryhmän valitsimissa. [Pelitestissä (englanniksi)](../fourth-mode.md) räkkitila säilyi latauksessa, yritys ei saanut räkin tokeneita ja Cloud valitsi toisen räkin. Molemmat valitsimet on vielä tarkistettava pelissä. |
| Systems-sivu | Toteutettu. Aloitustilanteet, isojen tallennusten sujuvuus ja siirtymät vaativat testauksen. |
| Mallin valinta | Valinnan käyttö ja säilyminen uudelleenkäynnistyksessä todennettu. Vaikutusta tuloihin ei ole mitattu. |
| Tokenit | Pelikohtainen DLL toteutettu, automaattitestit läpäisty. Todellinen tokenvirta, palvelu ja tulot pitää vielä varmistaa. Käyttämättä jäävä tuotanto menetetään. |
| Kapasiteetti | Vain alustalle määritetyt, käynnissä olevat räkit määräävät kapasiteetin. Kapasiteetin ylittävä kysyntä, vajeen näyttö ja ylimääräisten räkkien lepotila puuttuvat. |
| Tallennus | Peli tallentaa räkkitilan. Modi tallentaa vain mallivalinnan tiedostoon `DCTMods/_PlatformProbe_models.txt`. |
| Moninpeli | Manifesti on vain isännälle. Moninpelin toimintaa ei ole varmennettu. |

Julkaisu korvaa vanhan vain luku -tilassa toimivan [AI Token Diagnosticsin](player-guide.md#older-diagnostics-builds) samalla `PlatformProbe`-tunnuksella. ZIP-julkaisu ja automaattitestit eivät osoita pelin, suorituskyvyn tai moninpelin hyväksyntää. GitHub-julkaisu ja käynnistimen luettelohyväksyntä ovat eri asioita.
