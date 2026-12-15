# Ziel von AI Platform Control

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · [Español](../es/design.md) · [简体中文](../zh-CN/design.md) · [日本語](../ja/design.md) · [한국어](../ko/design.md) · [Svenska](../sv/design.md) · [Suomi](../fi/design.md) · **Deutsch (Schweiz)** · [Afrikaans](../af/design.md)

AI Platform ist eine eigenständige Arbeitslast, kein untätiges Projects-Rack mit einem anderen Namen. Verwende dieselbe Auswahl mit vier Modi für Racks und für Gruppen unter Agent Ops > Compute. Weise einem Rack nicht zwei Arbeiten gleichzeitig zu. Berücksichtige laufende Aufträge und zeige ausstehende Wechsel an. Behalte Zuweisungen beim Neuladen bei, ohne fremde Racks anzutasten. Siehe [Rackmodus (Englisch)](../fourth-mode.md).

<a id="capacity-demand-and-idle-racks"></a>
## Kapazität, Nachfrage und Leerlauf

Nur geeignete zugewiesene Racks, die online sind, tragen zur Kapazität bei. Ein weiteres Rack erhöht die Kapazität, nicht die Kundennachfrage. Modell und Hardware bestimmen die mögliche Leistung. Lass die Nachfrage wie im Grundspiel weiter wachsen, auch über die Kapazität hinaus. Zeige Nachfrage, verfügbare Kapazität und tatsächlich bedienten Bedarf getrennt an. Zeige bei einem Engpass den Fehlbedarf und weise darauf hin, dass weitere Racks nötig sind. Begrenze nicht die angezeigte Nachfrage und leihe keine Kapazität von nicht zugewiesenen Racks.

Nicht benötigte Racks sollen zugewiesen bleiben, aber im Leerlauf keine Tokens erzeugen. Ohne Nachfrage ruhen alle Racks; bei steigender Nachfrage arbeiten verfügbare Racks wieder. Ungenutzte Kapazität ist kein Token-Vorrat und darf weder gespeichert noch dem Unternehmen gutgeschrieben werden. In 0.3.2 laufen überzählige Racks noch weiter. Das Spiel deckelt die Nutzerzahl und die Seite zeigt noch keinen Fehlbedarf.

## Tokens, Modelle und Systems-Seite

Alle Tokens eines zugewiesenen Racks gehen an die Plattform. Sind zwei von fünf Racks zugewiesen, arbeiten drei weiter für das Unternehmen. Sonstige Produktion, Boni und Rückerstattungen bleiben unverändert. Die Plattform verwendet nur die laufende Produktion; ungenutzte Tokens verfallen. Weil das Spiel mit ganzen Tokens rechnet, überbrückt `platform.dll` höchstens eine Sekunde Produktion zwischen zwei Aktualisierungen. Bei jeder Aktualisierung setzt die DLL die Kapazität auf die Produktion der zugewiesenen Racks; das Grundspiel berücksichtigt sonst nur Projects-Racks. Bei aktiver Umleitung bleibt der Wert sichtbar, der Regler nicht.

Das Spiel wählt das beste eigene Modell (`0x4D931C0`), nie das Startmodell. `ServerSetActiveModel` steuert nur neue Projekte. Seit 0.3.0 fragt der Code bei `0x4D9323B` zuerst `platform.dll`, damit ein anderes Modell gewählt werden kann. Die Mod speichert die Wahl in `DCTMods/_PlatformProbe_models.txt`, mit einem Schlüssel aus dem zufälligen Glückswert des ersten eigenen Modells. Das Spiel speichert den Rackmodus, aber es gibt keinen Token-Vorrat zu speichern.

Company > Systems > AI Platform soll zugewiesene Racks, Produktion, Verbrauch und tatsächlich bedienten Bedarf anzeigen. Ohne trainiertes Modell, Plattform oder geeignetes Rack zeige, was fehlt und was der Spieler tun kann. Wenn die Umleitung ausfällt, zeige den Grund statt eines dauerhaften Ladezustands oder wiederholter Warnungen. Öffnen, Wechseln und Scrollen sollen auch bei grossen Spielständen flüssig sein. Keine Hintergrundscans bei geschlossener Seite. `cards.lua` verwendet UMG-Elemente; `company_panel.lua` verwaltet Seitenleiste, Timer und Maus. Seiten ohne `mount` behalten das Tabellenlayout.
