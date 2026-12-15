# Die doel van AI Platform Control

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · [Español](../es/design.md) · [简体中文](../zh-CN/design.md) · [日本語](../ja/design.md) · [한국어](../ko/design.md) · [Svenska](../sv/design.md) · [Suomi](../fi/design.md) · [Deutsch (Schweiz)](../de-CH/design.md) · **Afrikaans**

AI Platform moet ’n selfstandige werklas wees en nie ’n ledige Projects-rak met ’n ander naam nie. Gebruik een kieslys met vier modusse vir rakke en groepe in Agent Ops > Compute. Moenie ’n rak gelyk aan twee werklaste toewys nie. Hanteer botsings met werk wat reeds loop en wys ’n oorgang as wagtend totdat dit klaar is. Behou toewysings ná herlaai sonder om ander rakke te verander. Sien [hoe die rakmodus werk (Engels)](../fourth-mode.md).

<a id="capacity-demand-and-idle-racks"></a>
## Kapasiteit, vraag en rakke wat rus

Net geskikte toegewysde rakke wat aanlyn is, dra by tot die platform se kapasiteit. Om ’n rak by te voeg of te verwyder, verander die plafon en nie die kliëntevraag nie. Die model en die beskikbare hardeware bepaal hoeveel werk die rakke kan hanteer. Laat die spel se gewone vraag ook bo die plafon groei. Wys vraag, kapasiteit en werklik gelewerde diens apart. As daar ’n tekort is, wys dit en vra vir meer rakke. Moenie die vertoonde vraag afkap of van ander rakke leen nie.

Rakke wat nie nodig is nie, bly toegewys maar rus en genereer geen tokens nie. Met geen vraag nie rus almal; hulle hervat werk wanneer vraag styg. Ongebruikte kapasiteit is nie ’n voorraad tokens wat gebêre, gemors of aan die maatskappy gekrediteer kan word nie. In 0.3.2 bly ekstra rakke nog loop, die spel beperk die getal gebruikers en die tekort word nie gewys nie.

## Tokens, modelle en die Systems-blad

Alles van ’n AI Platform-rak gaan na die platform. Met twee van vyf rakke toegewys, lewer drie steeds aan die maatskappy. Ander produksie, bonusse en terugbetalings moet onveranderd bly. Die platform gebruik net huidige produksie. Niks word opgegaar nie. `platform.dll` hou hoogstens een sekonde se produksie tussen opdaterings omdat die spel in heel tokens betaal. Die DLL stel ook kapasiteit volgens rakproduksie op elke opdatering, want die spel tel andersins net Projects-rakke. Die oorspronklike skuifbalk verdwyn tydens roetering, maar die waarde bly sigbaar.

Die spel kies die eie model met die hoogste gehalte (`0x4D931C0`), nooit die beginmodel nie. `ServerSetActiveModel` geld net vir nuwe projekte. Sedert 0.3.0 raadpleeg die kode by `0x4D9323B` eers `platform.dll` sodat die speler ’n eie keuse kan maak. Die mod bêre dit in `DCTMods/_PlatformProbe_models.txt`; die sleutel kom van die gelukwaarde van die eerste eie model. Die spel stoor die modus op die rak. Daar is geen tokenvoorraad om te stoor nie.

Company > Systems > AI Platform moet toegewysde rakke, hul produksie, gebruik en werklike diens wys. As ’n opgeleide model, platform of geskikte rakke ontbreek, sê wat die speler volgende kan doen. As roetering nie beskikbaar is nie, sê hoekom in plaas van ’n aanhoudende laaiskerm of herhaalde waarskuwings. Oopmaak, blaai en wissel moet op groot stoorspeletjies glad bly. Moenie skandeer terwyl die blad versteek is nie. `cards.lua` bou die blad met UMG. `company_panel.lua` beheer die sybalk, tydhouer en muis. ’n Blad sonder `mount` behou die tabeluitleg.
