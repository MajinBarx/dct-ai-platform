# AI Platform Control

[English](../../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · [Español](../es/README.md) · [简体中文](../zh-CN/README.md) · [日本語](../ja/README.md) · [한국어](../ko/README.md) · [Svenska](../sv/README.md) · [Suomi](../fi/README.md) · **Deutsch (Schweiz)** · [Afrikaans](../af/README.md)

AI Platform Control ist eine experimentelle Gameplay-Mod für DataCenter Tycoon von JCoNet LTD. AI Platform ist eine vierte Arbeitslast neben Projects, Mining und Cloud. Weise der Plattform Racks oder Gruppen zu. Deren gesamte Token-Produktion geht an die Plattform, nicht an das Unternehmen. Nichts wird doppelt gezählt.

[Experimentelle Versionen](https://github.com/jcodog/dct-ai-platform/releases) | [Entwurf](design.md) | [Spielanleitung](player-guide.md) | [Fahrplan](roadmap.md) | [Wartung](releases.md)

## Vor der Installation

Die Windows-Version 0.3.2 benötigt den Spielbuild **27358307**, UE4SS und mindestens DCT ModKit 0.5.4. Die Mod ändert den Spielcode im Arbeitsspeicher. Genehmige die Änderungen im Launcher. ModKit lädt die DLL automatisch; aktiviere nur Mods, denen du vertraust. [Gib die Racks vor der Deinstallation frei](player-guide.md#remove-the-mod). Bei anderen Spielbuilds bleibt die Mod aus, bis eine kompatible Version verfügbar ist.

## Stand

| Bereich | Stand |
| --- | --- |
| Vierter Modus | In den Rack- und Gruppenmenüs vorhanden. Der [Spieltest (Englisch)](../fourth-mode.md) hat Produktion ohne Unternehmensgutschrift, Fortbestand nach Neuladen und das Ausweichen eines Cloud-Auftrags auf ein anderes Rack bestätigt. Beide Menüs müssen noch im Spiel geprüft werden. |
| Systems-Seite | Vorhanden. Leere Startzustände, Bedienung grosser Spielstände und Navigation sind noch im Spiel zu prüfen. |
| Modellwahl | Wechsel und Speicherung über Neustart bestätigt. Die Auswirkung auf Einnahmen wurde noch nicht gemessen. |
| Token-Fluss | Spielbuild-spezifische DLL; automatisierte Tests bestanden. Tatsächlicher Token-Fluss, Versorgung und Einnahmen sind noch zu prüfen. Überschuss verfällt. |
| Kapazität | Zugewiesene, laufende Racks bestimmen die Kapazität. Übernachfrage, sichtbarer Fehlbedarf und automatischer Leerlauf überzähliger Racks fehlen noch. |
| Speicherung | Das Spiel speichert den Rackmodus. Die Mod speichert nur die Modellwahl in `DCTMods/_PlatformProbe_models.txt`. |
| Mehrspieler | Das Manifest gilt nur für den Host. Das Spielverhalten im Mehrspielermodus ist nicht bestätigt. |

0.3.2 ersetzt die ältere, schreibgeschützte [AI Token Diagnostics](player-guide.md#older-diagnostics-builds) unter derselben ID `PlatformProbe`. Eine veröffentlichte ZIP-Datei und bestandene automatische Tests ersetzen keine Spiel-, Leistungs- oder Mehrspielertests. GitHub-Veröffentlichungen und die Freigabe für den Launcher-Katalog sind getrennt.
