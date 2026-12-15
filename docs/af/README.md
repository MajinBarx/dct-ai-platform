# AI Platform Control

[English](../../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · [Español](../es/README.md) · [简体中文](../zh-CN/README.md) · [日本語](../ja/README.md) · [한국어](../ko/README.md) · [Svenska](../sv/README.md) · [Suomi](../fi/README.md) · [Deutsch (Schweiz)](../de-CH/README.md) · **Afrikaans**

AI Platform Control is ’n eksperimentele spelmod vir DataCenter Tycoon deur JCoNet LTD. Dit voeg AI Platform as vierde werklas by, langs Projects, Mining en Cloud. Wys rakke of groepe toe. Hul hele tokenproduksie gaan na die platform, sonder om uit die maatskappy se saldo te betaal of dieselfde produksie dubbel te tel.

[Vrystellings](https://github.com/jcodog/dct-ai-platform/releases) | [Ontwerp](design.md) | [Spelersgids](player-guide.md) | [Padkaart](roadmap.md) | [Onderhoud](releases.md)

## Voor installasie

Die Windows-ZIP vir 0.3.2 vereis spelbou **27358307**, UE4SS en DCT ModKit 0.5.4 of nuwer. Die mod wysig spelkode in geheue. Keur die wysigings in die lanseerder goed. ModKit laai die DLL outomaties; aktiveer net mods wat jy vertrou. [Stel die rakke vry voordat jy die mod verwyder](player-guide.md#remove-the-mod).

## Stand van sake

| Deel | Stand |
| --- | --- |
| Vierde werklas | AI Platform is ’n regte rakmodus. Die [speltoets (Engels)](../fourth-mode.md) het bevestig dat die rak werk sonder om die maatskappy te krediteer, die modus ná herlaai behou en nie deur Cloud oorgeneem word nie. Albei kieslyste moet nog nagegaan word. |
| Systems-blad | Gebou. Leë begintoestande, werkverrigting met groot stoorspeletjies en navigasie moet nog in die spel getoets word. |
| Modelkeuse | Keuse werk en word oor herbegin behou. Uitwerking op inkomste is nog nie gemeet nie. |
| Tokens | Die bou-spesifieke DLL slaag outomatiese toetse. Werklike tokenvloei, kliëntediens en inkomste moet nog bevestig word. Ongebruikte produksie gaan verlore. |
| Kapasiteit | Toegewysde rakke wat loop bepaal die kapasiteit. Vraag bo kapasiteit, ’n sigbare tekort en oortollige rakke wat rus, is nog nie gebou nie. |
| Stoor | Die spel stoor die rakmodus. Die mod stoor net die modelkeuse in `DCTMods/_PlatformProbe_models.txt`. |
| Multispeler | Die manifes is slegs vir die gasheer. Multispelergedrag is nog nie bevestig nie. |

Hierdie weergawe vervang die ouer leesalleen-[AI Token Diagnostics](player-guide.md#older-diagnostics-builds) onder dieselfde `PlatformProbe`-ID. ’n Gepubliseerde ZIP en geslaagde outomatiese toetse is nie bewys dat spel-, werkverrigting- of multispelertoetse geslaag het nie. GitHub-vrystellings en goedkeuring in die lanseerderkatalogus is aparte sake.
