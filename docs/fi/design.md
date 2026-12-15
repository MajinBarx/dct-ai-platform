# AI Platform Controlin tavoite

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · [Español](../es/design.md) · [简体中文](../zh-CN/design.md) · [日本語](../ja/design.md) · [한국어](../ko/design.md) · [Svenska](../sv/design.md) · **Suomi** · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

AI Platform on itsenäinen työkuorma, ei uudelleen nimetty joutilaana oleva Projects-räkki. Kaikki neljä tilaa valitaan samasta valitsimesta räkille tai Agent Ops > Compute -näkymässä ryhmälle. Älä määritä samalle räkille kahta työtä. Näytä odottavat vaihdot ja käsittele käynnissä olevan työn ristiriidat. Säilytä määritykset latauksessa muuttamatta muita räkkejä. Katso [räkkitilan kuvaus (englanniksi)](../fourth-mode.md).

<a id="capacity-demand-and-idle-racks"></a>
## Kapasiteetti, kysyntä ja lepotila

Vain alustalle määritetyt, soveltuvat ja käynnissä olevat räkit lasketaan kapasiteettiin. Räkin lisääminen muuttaa kapasiteettia, ei asiakkaiden kysyntää. Malli ja laitteisto määräävät, paljonko työtä voidaan palvella. Anna kysynnän kasvaa normaalisti yli kapasiteetin. Näytä kysyntä, kapasiteetti ja toteutunut palvelu erikseen. Näytä vaje ja kehota lisäämään räkkejä. Älä leikkaa näytettävää kysyntää tai lainaa muiden räkkien kapasiteettia.

Tarpeettomat räkit säilyvät osoitettuina mutta lepäävät eivätkä tuota tokeneita. Kun kysyntää ei ole, kaikki lepäävät. Kun kysyntä kasvaa, vapaat räkit palaavat töihin. Käyttämätöntä kapasiteettia ei lasketa tuotannoksi eikä yrityksen hyväksi. Versiossa 0.3.2 ylimääräiset räkit vielä käyvät, asiakasmäärä jää kapasiteettirajaan eikä vajetta näytetä.

## Tokenit, mallit ja näkymä

Kaikki AI Platform -räkin tokenit menevät alustalle. Jos viidestä räkistä kaksi on alustalla, kolme muuta palvelee yritystä normaalisti. Bonukset ja hyvitykset pysyvät ennallaan. Alusta voi käyttää vain nykyistä tuotantoa; ylijäämä menetetään. `platform.dll` pitää päivitysten välillä enintään sekunnin tuotannon, koska peli käyttää kokonaisia tokeneita. DLL asettaa kapasiteetin joka päivityksellä räkkien tuotannon mukaan. Muuten peli laskisi vain Projects-räkit. Liukusäädin piilotetaan ohjauksen aikana, mutta arvo näkyy.

Peli valitsee laadultaan parhaan oman mallin (`0x4D931C0`), ei aloitusmallia. `ServerSetActiveModel` koskee vain uusia projekteja. Versiosta 0.3.0 lähtien muutos osoitteessa `0x4D9323B` kysyy ensin `platform.dll`:ltä mallivalintaa. Se tallennetaan tiedostoon `DCTMods/_PlatformProbe_models.txt`; tunniste perustuu ensimmäisen oman mallin satunnaiseen onniarvoon. Pelitallennus säilyttää räkkiin määritetyn tilan. Tokeneita ei tallenneta.

Company > Systems > AI Platform näyttää räkit, tuotannon, kulutuksen ja toteutuneen palvelun. Kerro, mitä puuttuu ja mitä pelaaja voi tehdä, jos mallia, alustaa tai räkkejä ei vielä ole. Jos tokenohjaus ei toimi, näytä syy sen sijaan että sivu jää lataamaan tai toistaa varoituksia. Pidä avaus, vaihto ja vieritys sujuvina isoillakin tallennuksilla. Älä skannaa, kun sivu on piilossa. `cards.lua` tekee sivun UMG-elementeillä; `company_panel.lua` hoitaa sivupalkin, ajastimen ja hiiren. Ilman `mount`-toimintoa käytetään taulukkoasettelua.
