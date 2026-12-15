# Gebruik AI Platform Control

[English](../player-guide.md) · [Deutsch](../de/player-guide.md) · [Français](../fr/player-guide.md) · [Español](../es/player-guide.md) · [简体中文](../zh-CN/player-guide.md) · [日本語](../ja/player-guide.md) · [한국어](../ko/player-guide.md) · [Svenska](../sv/player-guide.md) · [Suomi](../fi/player-guide.md) · [Deutsch (Schweiz)](../de-CH/player-guide.md) · **Afrikaans**

Gebruik ’n weggooibare enkelspeler-stoorspeletjie. Die 0.3.2 Windows-ZIP vereis spelbou **27358307**, UE4SS en [DCT ModKit 0.5.4](https://github.com/MajinBarx/DCTModKit/releases/tag/v0.5.4) of nuwer.

1. Rugsteun jou stoorspeletjies en maak die spel toe. Kry die mod by **Get mods** in DCT Launcher, of voer die nuutste `PlatformProbe-v<version>.zip` van [GitHub Releases](https://github.com/jcodog/dct-ai-platform/releases) in. Dit vervang AI Token Diagnostics. Die DLL is ingesluit.
2. Aktiveer die mod en keur die kodewysigings in die lanseerder goed. ModKit laai die DLL outomaties; aktiveer net mods wat jy vertrou. Herbegin die spel en maak Company > Systems > AI Platform oop. Jou beste eie model is die verstek. Gebruik die pyltjies op die **Model**-teël om dit te verander. Die Model Lab-keuse is vir nuwe projekte.
3. Wys ’n ledige rak of groep op die blad toe, of gebruik die rak se **Mode**-kieslys of **Agent Ops > Compute**. **Group** beheer steeds groeplidmaatskap. Die rak voltooi sy huidige projek voor dit oorskakel. Kies ’n gewone spelmodus om die toewysing te kanselleer of die rak vry te stel.
4. Laat die platform kliënte bedien. Vergelyk **From racks**, **Used** en **Unused**. Die logreël `Verified live rack mode, token routing and platform payment instructions` bevestig gereedheid, nie dat die boekhouding op jou stoorspeletjie reg is nie.

Al die toegewysde produksie gaan na die platform en niks daarvan gaan direk na die maatskappy nie. Ander rakke werk soos tevore. Ongebruikte produksie gaan verlore. Agent Ops wys die rakke se produksiekapasiteit sonder die skuifbalk; stel dit weer nadat jy die mod verwyder het. As **Unused** hoog bly, sit ’n rak terug op Projects. As die aanbod te laag is, wys nog ’n rak toe. Die oorspronklike speletjiekontroles bewys nie dat die mod werk as roetering onbeskikbaar is nie.

## Ou weergawes wat rakname gemerk het

Die spel kan name verander wanneer dit die ou merkers laai. Hernoem rakke soos `AI 050 Node` of `AI 050 AI 050 Node` in hul kieslys. Ontpen rakke wat in Projects vasgesteek het en stel hulle op AI Platform.

<a id="remove-the-mod"></a>
## Verwyder die mod

1. Laai elke stoorspeletjie wat die mod gebruik. Kies **Release all** onder Company > Systems > AI Platform en stoor.
2. Maak die spel toe en deaktiveer of verwyder die mod. Verwyder sy inskrywing uit `DCTMods/code_patches.txt` as dit nog daar is. ModKit 0.5.4 ignoreer ou DLL-goedkeuring. Skrap ook `DCTMods/_PlatformProbe_models.txt` en die ou ontwikkelingslêer `DCTMods/_PlatformProbe_reserve.txt` as dit bestaan.

Sonder die mod werk die rakke weer as gewone Projects-rakke en betaal die platform met maatskappytokens. Kies die AI Platform-modus weer as jy dit weer wil gebruik.

## Beperkings

- Net spelbou 27358307. Met ander weergawes begin die DLL nie en die spelkode bly onveranderd.
- Enkelspeler of gasheer. Gaste en toegewyde koöptoetse is nog uitstaande.
- Ctrl+F7 in ModKit skakel die wysigings af tot die volgende herbegin. Die platformrakke produseer intussen vir niemand nie.
- Agent Ops > Compute kan AI Platform-rakke as vasgeloop of ledig tel. ’n Gemengde groep wys **Mixed**.
- Verander die modus voordat jy ’n AI Platform-rak vir ’n Cloud-kontrak gebruik.

<a id="older-diagnostics-builds"></a>
## Ouer diagnostiese weergawes

AI Token Diagnostics is leesalleen. Ctrl+F2 begin of stop ’n nasporing. Die opsionele Company-blad is by verstek af. Ctrl+F3 skryf ’n momentopname na UE4SS.log. Die nasporing wys waargenome krediete per bron, nie per rak nie. ’n Saldoverskil sonder ’n waargenome gebeurtenis is nie bewys van ’n rakkrediet nie. Installeer net een weergawe op ’n slag; hulle deel die `PlatformProbe`-ID.
