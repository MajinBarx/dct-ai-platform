# Färdplan och godkännandekontroller

[English](../roadmap.md) · [Deutsch](../de/roadmap.md) · [Français](../fr/roadmap.md) · [Español](../es/roadmap.md) · [简体中文](../zh-CN/roadmap.md) · [日本語](../ja/roadmap.md) · [한국어](../ko/roadmap.md) · **Svenska** · [Suomi](../fi/roadmap.md) · [Deutsch (Schweiz)](../de-CH/roadmap.md) · [Afrikaans](../af/roadmap.md)

0.3.2 är ett experimentellt testbygge som leder all tilldelad produktion till plattformen utan reserv. Prova själva ZIP-filen på en separat sparfil. Automatiska tester ersätter inte speltest.

1. **Fjärde arbetslasten.** Prova det separata läget i rackets Mode och gruppväljaren i Agent Ops > Compute. Prova blandade grupper, projektbyten, avbrott och återgång till standardlägen, även med Cloud-kontrakt. Se [rackläget (engelska)](../fourth-mode.md).
2. **Stäm av produktionen.** Tilldela ett av två arbetande rack och kontrollera övriga kreditkällor. Det tilldelade racket får inte kreditera företaget. Vid frånkoppling ska betjäning upphöra inom ungefär en sekund. Anslut igen, upprepa med en grupp och verifiera att övrig produktion, bonusar och återbetalningar inte påverkas.
3. **Efterfrågan under, vid och över kapaciteten.** Använd samma modell. Prova att onödiga rack vilar utan produktion, även alla vid noll efterfrågan. Över taket ska efterfrågan och underskott synas medan betjäningen begränsas. Ett tillagt rack ska höja kapaciteten utan att nollställa efterfrågan eller använda andras produktion. När efterfrågan sjunker ska reservrack vila igen. [Inte implementerat ännu](design.md#capacity-demand-and-idle-racks).
4. **Modelltest.** Byt modell och kontrollera att intäkter och betjäning följer valet. En ny bättre modell ska ta över när bästa modellen är vald.
5. **Sparning.** Kontrollera tilldelning efter omladdning och kartbyte. Racknamn ska vara oförändrade.
6. **Små och stora sparfiler.** Prova saknad modell, plattform och lämpliga rack. Testa öppning, växling, rullning och återöppning tillsammans med CDU Check. Ingen evig laddning, återkommande varning eller skanning när sidan är dold. Logga speltest separat.
7. **Utgivning.** Behåll experimentmärkningen tills speltest och moderatorgranskning är klara. Manifestet gäller värden; flerspelarbeteendet är inte verifierat. Kontrollera godkänd katalogväg med underhållarna: experimentmärkningen ensam undantar inte DLL-filer från reglerna.
