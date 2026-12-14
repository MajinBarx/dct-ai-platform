# AI Platform Control

[English](../../README.md) · **Deutsch** · [Français](../fr/README.md) · [Español](../es/README.md)

AI Platform Control ist eine experimentelle Gameplay-Mod für DataCenter Tycoon von JCoNet LTD. AI Platform soll neben Projects, Mining und Cloud ein eigenständiger vierter Betriebsmodus werden, den man am Rack und in der Gruppensteuerung auswählen kann. Weise Racks oder Gruppen zu, wähle ein trainiertes Modell und leite einen Anteil der Produktion dieser Racks in eine eigene Reserve. Die Plattform soll ihre Anfragen aus dieser Reserve bedienen, ohne Firmen-Token zu verbrauchen oder Produktion doppelt anzurechnen.

Geplant: Nur zugewiesene, betriebsbereite Racks bestimmen die Kapazität von AI Platform. Die normale Kundennachfrage kann darüber hinauswachsen. Die Plattform soll ungedeckte Nachfrage anzeigen und dazu auffordern, weitere Racks zuzuweisen. Nicht benötigte Racks sollen im Leerlauf bleiben und keine Token erzeugen.

[Experimentelle Versionen](https://github.com/jcodog/dct-ai-platform/releases) | [Was die Mod leisten soll](design.md) | [Einrichtung und sichere Tests](player-guide.md) | [Fahrplan und Abnahmetests](roadmap.md) | [Anleitung zur Veröffentlichung](releases.md)

## Stand

| Bereich | Stand |
| --- | --- |
| Auswahl mit vier Optionen | In 0.2.2 bieten Racks und der Gruppenmodus unter Agent Ops > Compute die Option AI Platform. Das ist eine Zwischenlösung der Mod: Das Spiel speichert weiterhin ein angeheftetes, unbeschäftigtes Projects-Rack |
| Eigenständiger vierter Betriebsmodus | Noch nicht umgesetzt. Vier Optionen in der Oberfläche machen AI Platform noch nicht zu einem eigenen Betriebsmodus im Spiel |
| Company > Systems > AI Platform und Aufteilung von 0–100 % | Umgesetzt. Leere Zustände im Startraum, Reaktionszeit bei großen Spielständen und saubere Navigation müssen noch im Spiel geprüft werden |
| Modellauswahl und Anfrageverarbeitung | Die Auswahl wechselt das aktive trainierte Modell im Spiel. Ein messbarer Unterschied bei der Verarbeitung unter vergleichbaren Bedingungen ist nicht nachgewiesen |
| Aufteilung je Rack und getrennte Plattformausgaben | In einer versionsgebundenen DLL umgesetzt. Automatisierte Tests bestanden. Reale Token-Flüsse, Anfrageverarbeitung im Spiel und Umsatz noch zu prüfen |
| Speichern und Laden | Zuweisungen verwenden Markierungen im Rack-Namen. Die dauerhafte Speicherung ist noch offen: Reserve und Ausgabenzähler werden beim Neuladen oder Kartenwechsel zurückgesetzt |
| Mehrspieler und Katalog | Laut Manifest nur für den Host. Mehrspielerbetrieb und Katalogfreigabe dieses Gameplay-Builds sind nicht bestätigt |

Das aktuelle Windows-Gameplay-ZIP enthält eine DLL. Du musst die Codeänderungen im Launcher genehmigen. Es ersetzt den älteren schreibgeschützten Build AI Token Diagnostics mit derselben ID `PlatformProbe`. [Unterschiede zwischen beiden Builds](player-guide.md#ältere-diagnose-builds)

Beide Projekte sind experimentell. Ein veröffentlichtes ZIP und bestandene automatisierte Tests belegen weder das Verhalten im Spiel noch Leistung oder Mehrspielerbetrieb. Die Freigabe für den DCT-Launcher-Katalog ist unabhängig von GitHub Releases.
