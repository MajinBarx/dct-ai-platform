# AI Platform Control

[English](../../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · [Español](../es/README.md) · [简体中文](../zh-CN/README.md) · [日本語](../ja/README.md) · [한국어](../ko/README.md) · **Svenska** · [Suomi](../fi/README.md) · [Deutsch (Schweiz)](../de-CH/README.md) · [Afrikaans](../af/README.md)

En experimentell spelmod för DataCenter Tycoon från JCoNet LTD. AI Platform är en fjärde arbetslast bredvid Projects, Mining och Cloud. Tilldela rack eller grupper: alla deras token går till plattformen, inte företagets saldo. Samma produktion räknas aldrig två gånger.

[Utgåvor](https://github.com/jcodog/dct-ai-platform/releases) | [Design](design.md) | [Spelarguide](player-guide.md) | [Färdplan](roadmap.md) | [Underhåll](releases.md)

## Före installationen

0.3.2 för Windows kräver spelbygge **27358307**, UE4SS och DCT ModKit 0.5.4 eller senare. Modden ändrar spelkod i minnet; godkänn ändringarna i startprogrammet. ModKit laddar DLL-filen automatiskt. Aktivera bara moddar du litar på. [Frigör racken före avinstallation](player-guide.md#remove-the-mod).

## Status

| Område | Status |
| --- | --- |
| Rack- och gruppval | AI Platform finns som fjärde läge. [Labtestet (engelska)](../fourth-mode.md) verifierade själva rackläget, omladdning och att Cloud valde ett annat rack. Båda väljarna behöver fortfarande provas. |
| Systems-sida | Finns. Tomma startlägen och respons på stora sparfiler behöver provas. |
| Modellval | Byte och sparning verifierades. Effekten på intäkterna är inte mätt. |
| Tokenflöde | Byggspecifik DLL och godkända automatiska tester. Testa faktisk betjäning och intäkter i spelet. Oanvänd produktion går förlorad. |
| Kapacitet | Tilldelade rack som kör bestämmer kapaciteten. Större efterfrågan, synligt underskott och automatiskt vilande överkapacitet återstår. |
| Sparning | Spelet sparar rackläget. Modden sparar modellvalet i `DCTMods/_PlatformProbe_models.txt`. |
| Flerspelarläge | Manifestet är enbart för värden. Flerspelarbeteendet är inte verifierat. |

Utgåvan ersätter den äldre, skrivskyddade [AI Token Diagnostics](player-guide.md#older-diagnostics-builds) under samma ID, `PlatformProbe`. En publicerad ZIP är inte bevis på godkända spel-, prestanda- eller flerspelartester. GitHub-utgåvor och startprogrammets kataloggodkännande är separata.
