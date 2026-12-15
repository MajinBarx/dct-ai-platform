# AI Platform Controlin käyttö

[English](../player-guide.md) · [Deutsch](../de/player-guide.md) · [Français](../fr/player-guide.md) · [Español](../es/player-guide.md) · [简体中文](../zh-CN/player-guide.md) · [日本語](../ja/player-guide.md) · [한국어](../ko/player-guide.md) · [Svenska](../sv/player-guide.md) · **Suomi** · [Deutsch (Schweiz)](../de-CH/player-guide.md) · [Afrikaans](../af/player-guide.md)

Käytä erillistä yksinpelitallennusta. Windowsin 0.3.2-ZIP vaatii peliversion **27358307**, UE4SS:n sekä [DCT ModKitin 0.5.4](https://github.com/MajinBarx/DCTModKit/releases/tag/v0.5.4) tai uudemman.

1. Varmuuskopioi tallennukset ja sulje peli. Etsi modi DCT Launcherin kohdasta **Get mods** tai tuo uusin `PlatformProbe-v<version>.zip` [GitHub Releasesista](https://github.com/jcodog/dct-ai-platform/releases). DLL tulee mukana. Modi korvaa AI Token Diagnosticsin.
2. Ota modi käyttöön ja hyväksy koodimuutokset. ModKit lataa DLL:n automaattisesti; ota käyttöön vain luotettavia modeja. Käynnistä peli uudelleen ja avaa Company > Systems > AI Platform. Oletuksena käytetään parasta omaa mallia. Vaihda sitä **Model**-ruudun nuolilla. Model Labin valinta vaikuttaa uusiin projekteihin.
3. Määritä vapaa räkki tai ryhmä sivulta, räkin **Mode**-valikosta tai kohdasta **Agent Ops > Compute**. **Group** vaihtaa ryhmää. Räkki hoitaa projektinsa loppuun ennen vaihtoa. Valitse pelin oma tila peruuttaaksesi tai vapauttaaksesi räkin.
4. Aja alustaa, kun asiakkailla on kysyntää. Vertaa lukuja **From racks**, **Used** ja **Unused**. Lokirivi `Verified live rack mode, token routing and platform payment instructions` kertoo valmiudesta, ei tallennuksen kirjanpidon oikeellisuudesta.

Alusta saa räkeiltään kaikki tokenit; yritys ei saa niistä mitään. Muut räkit toimivat normaalisti. Ylijäämää ei säästetä. Agent Ops näyttää tuotantoa vastaavan kapasiteetin ilman liukusäädintä. Säädä arvo taas itse, kun poistat modin. Jos **Unused** pysyy suurena, palauta räkki Projectsiin. Jos kapasiteetti ei riitä, lisää räkki. Pelin omat säätimet eivät todista modin toimivan, jos ohjaus ei ole käytettävissä.

## Vanhat räkkien nimet

Vanhat versiot merkitsivät räkin nimen, jota peli muuttaa latauksessa. Nimeä esimerkiksi `AI 050 Node` tai `AI 050 AI 050 Node` uudelleen räkin valikosta. Jos vanha versio lukitsi räkin Projectsiin, avaa lukitus ja valitse AI Platform.

<a id="remove-the-mod"></a>
## Modin poistaminen

1. Lataa jokainen tallennus, jossa modi on käytössä. Valitse **Release all** kohdassa Company > Systems > AI Platform ja tallenna.
2. Sulje peli. Poista modi käytöstä tai kokonaan. Poista jäljelle jäänyt merkintä tiedostosta `DCTMods/code_patches.txt`. ModKit 0.5.4 sivuuttaa vanhan DLL-hyväksynnän. Poista `DCTMods/_PlatformProbe_models.txt` ja mahdollinen kehitysversion `DCTMods/_PlatformProbe_reserve.txt`.

Ilman modia räkit toimivat Projectsin tavallisina räkkeinä. Valitse AI Platform uudestaan, jos otat modin takaisin käyttöön. Ilman modia alusta maksaa taas yrityksen tokeneilla.

## Rajoitukset

- DLL käynnistyy vain peliversiossa 27358307. Muulloin pelikoodi pysyy ennallaan.
- Yksinpeli tai isäntä. Vieraiden toiminta ja yhteispeli ovat vielä testaamatta.
- ModKitin Ctrl+F7 poistaa koodimuutokset käytöstä uudelleenkäynnistykseen asti. Alustan räkit eivät silloin tuota kenellekään.
- Agent Ops > Compute voi näyttää alustan räkit pysähtyneinä tai joutilaana. Eri tiloja sisältävä ryhmä näkyy nimellä **Mixed**. Vaihda tila ennen Cloud-sopimusta.

<a id="older-diagnostics-builds"></a>
## Vanhat diagnostiikkaversiot

AI Token Diagnostics ei muuta peliä. Ctrl+F2 aloittaa ja lopettaa seurannan. Valinnainen Company-sivu on oletuksena pois päältä. Ctrl+F3 kirjoittaa tilannekuvan UE4SS.log-tiedostoon. Seuranta näyttää hyvitysten lähteet, ei yksittäisiä räkkejä. Saldon muutos ilman havaittua tapahtumaa ei todista räkin hyvitystä. Asenna vain yksi versio kerrallaan; molemmat käyttävät `PlatformProbe`-tunnusta.
