# Så ska AI Platform Control fungera

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · [Español](../es/design.md) · [简体中文](../zh-CN/design.md) · [日本語](../ja/design.md) · [한국어](../ko/design.md) · **Svenska** · [Suomi](../fi/design.md) · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

AI Platform är en självständig arbetslast, inte ett ledigt Projects-rack med ny etikett. Visa fyra lägen för rack och grupper i Agent Ops > Compute. Visa pågående byten som väntande. Slutför eller hantera konflikter med aktiva jobb. Behåll tilldelningen vid omladdning utan att ändra andra rack. Se [rackläget (engelska)](../fourth-mode.md).

<a id="capacity-demand-and-idle-racks"></a>
## Kapacitet, efterfrågan och vilande rack

Bara tilldelade, lämpliga rack som är i drift bidrar. Att lägga till ett rack höjer taket utan att ändra efterfrågan. Modell och maskinvara bestämmer betjäningskapaciteten. Låt efterfrågan växa normalt även över taket. Visa efterfrågan, kapacitet och betjänad trafik separat. Visa underskott och be om fler rack i stället för att låna från otilldelade rack.

Överflödiga rack ska förbli tilldelade men vila utan att producera token. Vid noll efterfrågan ska alla vila; de startar igen när de behövs. Outnyttjad kapacitet är ingen reserv. I 0.3.2 fortsätter extraracken att köra, spelet begränsar kundantalet och underskottet visas ännu inte.

## Token, modell och gränssnitt

Alla token från tilldelade rack går till plattformen. Företaget får inget från dessa rack. Andra rack, bonusar och återbetalningar påverkas inte. Med två av fem rack i AI Platform arbetar tre för företaget. Ingen reserv byggs upp; oanvänd produktion går förlorad. `platform.dll` behåller högst en sekunds produktion mellan uppdateringar och sätter kapaciteten till rackens aktuella produktion. Spelet räknar annars bara Projects-rack. Standardreglaget döljs, men värdet visas.

Spelet väljer modellen med högst kvalitet bland egna modeller (`0x4D931C0`), inte startmodellen. `ServerSetActiveModel` påverkar bara nya projekt. Ändringen vid `0x4D9323B` frågar `platform.dll` först och tillåter eget modellval. Modden sparar valet i `DCTMods/_PlatformProbe_models.txt`, med nyckel från den första egna modellens slumpvärde. Spelet sparar rackläget. Inga token sparas.

Company > Systems > AI Platform ska visa tilldelade rack, produktion, förbrukning och faktisk betjäning. Visa tydliga nästa steg om tränad modell, plattform, lämpliga rack eller fungerande omdirigering saknas. Sidan ska gå att öppna, växla och rulla snabbt även på stora sparfiler, utan bakgrundsskanning när den är dold. `cards.lua` bygger sidan med UMG; `company_panel.lua` sköter sidfält, timer och mus. Sidor utan `mount` får tabellayout.
