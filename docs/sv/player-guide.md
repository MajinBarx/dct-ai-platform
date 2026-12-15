# Använd AI Platform Control

[English](../player-guide.md) · [Deutsch](../de/player-guide.md) · [Français](../fr/player-guide.md) · [Español](../es/player-guide.md) · [简体中文](../zh-CN/player-guide.md) · [日本語](../ja/player-guide.md) · [한국어](../ko/player-guide.md) · **Svenska** · [Suomi](../fi/player-guide.md) · [Deutsch (Schweiz)](../de-CH/player-guide.md) · [Afrikaans](../af/player-guide.md)

Använd en separat sparfil för solospel. Windows-ZIP 0.3.2 kräver bygge **27358307**, UE4SS och [DCT ModKit 0.5.4](https://github.com/MajinBarx/DCTModKit/releases/tag/v0.5.4) eller senare.

1. Säkerhetskopiera sparfilerna och stäng spelet. Installera via **Get mods** eller importera `PlatformProbe-v<version>.zip` från [GitHub Releases](https://github.com/jcodog/dct-ai-platform/releases) i DCT Launcher. DLL-filen ingår och ersätter inte spelets filer.
2. Aktivera modden och godkänn dess kodändringar. ModKit laddar DLL-filen automatiskt; aktivera bara moddar du litar på. Starta om spelet. Öppna Company > Systems > AI Platform. Standardmodellen är din bästa egna modell; byt med pilarna i **Model**. Model Lab påverkar bara nya projekt.
3. Tilldela ett ledigt rack eller en grupp på sidan, via rackets **Mode** eller via **Agent Ops > Compute**. **Group** ändrar grupptillhörighet. Pågående projekt slutförs före bytet. Välj ett standardläge för att avbryta eller frigöra.
4. Kör med kundefterfrågan. Jämför **From racks**, **Used** och **Unused**. `Verified live rack mode, token routing and platform payment instructions` bekräftar att modden är redo, inte att bokföringen i din sparfil stämmer.

Plattformen får hela produktionen från sina rack, företaget inget. Extra produktion sparas inte. Agent Ops visar kapaciteten utan reglage; ställ in den igen efter avinstallation. Om **Unused** är högt, återställ ett rack till Projects. Vid underskott kan du tilldela fler rack. Standardkontroller är inget bevis på att modden fungerar om omdirigering saknas.

## Äldre racknamn

Om en gammal version lämnat namn som `AI 050 Node` eller `AI 050 AI 050 Node`, byt namn i rackmenyn. Lås upp rack som fastnat i Projects och tilldela dem på nytt.

<a id="remove-the-mod"></a>
## Ta bort modden

1. Öppna alla berörda sparfiler. Välj **Release all** under Company > Systems > AI Platform och spara.
2. Stäng spelet. Stäng av eller ta bort modden och ta bort dess post ur `DCTMods/code_patches.txt` om den finns kvar. ModKit 0.5.4 ignorerar äldre DLL-godkännande. Ta bort `DCTMods/_PlatformProbe_models.txt` och eventuellt `DCTMods/_PlatformProbe_reserve.txt`.

Utan modden arbetar racken i Projects och plattformen betalar med företagets token igen. För att använda dem på plattformen igen, välj AI Platform på nytt.

## Begränsningar

- DLL-filen vägrar starta på andra spelbyggen och ändrar då inte spelkoden.
- Solospel eller värd; gäster och samspel behöver provas.
- Ctrl+F7 stänger av kodändringarna fram till omstart. Plattformens rack producerar då inte för någon.
- Agent Ops > Compute kan visa AI Platform-rack som stillastående eller inaktiva; blandade grupper visas som **Mixed**. Byt läge före Cloud-kontrakt.

<a id="older-diagnostics-builds"></a>
## Äldre diagnosbyggen

AI Token Diagnostics är skrivskyddad. Ctrl+F2 startar och stoppar spårning; den valfria Company-sidan är av som standard. Ctrl+F3 skriver en ögonblicksbild till UE4SS.log. Spårningen visar källor, inte rack. En saldoändring utan observerad händelse bevisar ingen rackkreditering. Installera bara ett bygge åt gången; båda har ID:t `PlatformProbe`.
