# AI Platform Control verwenden

[English](../player-guide.md) · [Deutsch](../de/player-guide.md) · [Français](../fr/player-guide.md) · [Español](../es/player-guide.md) · [简体中文](../zh-CN/player-guide.md) · [日本語](../ja/player-guide.md) · [한국어](../ko/player-guide.md) · [Svenska](../sv/player-guide.md) · [Suomi](../fi/player-guide.md) · **Deutsch (Schweiz)** · [Afrikaans](../af/player-guide.md)

Verwende einen separaten Einzelspieler-Spielstand zum Testen. Die Windows-ZIP 0.3.2 benötigt Spielbuild **27358307**, UE4SS und [DCT ModKit 0.5.4](https://github.com/MajinBarx/DCTModKit/releases/tag/v0.5.4) oder neuer.

1. Sichere deine Spielstände und beende das Spiel. Suche im DCT Launcher unter **Get mods** nach der Mod oder importiere `PlatformProbe-v<version>.zip` aus den [GitHub-Veröffentlichungen](https://github.com/jcodog/dct-ai-platform/releases). Damit ersetzt du AI Token Diagnostics. Die DLL ist enthalten.
2. Aktiviere die Mod und genehmige die Codeänderungen. ModKit lädt die DLL automatisch. Aktiviere nur vertrauenswürdige Mods. Starte das Spiel neu und öffne Company > Systems > AI Platform. Voreingestellt ist dein bestes eigenes Modell. Ändere es über die Pfeile in der Kachel **Model**. Die Auswahl im Model Lab gilt für neue Projekte.
3. Weise ein freies Rack oder eine Gruppe auf der Seite zu oder wähle **AI Platform** unter **Mode** am Rack oder unter **Agent Ops > Compute**. **Group** regelt weiterhin die Gruppenmitgliedschaft. Ein Rack beendet sein Projekt vor dem Wechsel. Mit einem normalen Spielmodus brichst du ab oder gibst das Rack frei.
4. Lass die Plattform Kunden bedienen. Vergleiche **From racks**, **Used** und **Unused**. Der Logeintrag `Verified live rack mode, token routing and platform payment instructions` zeigt Bereitschaft, nicht korrekte Abrechnung in deinem Spielstand.

Alle Tokens eines Plattform-Racks fliessen an die Plattform. Andere Racks arbeiten wie gewohnt. Überschuss verfällt. Agent Ops zeigt die der Rackproduktion entsprechende Kapazität ohne Regler an. Stelle den Regler nach der Deinstallation wieder ein. Bleibt **Unused** hoch, setze ein Rack auf Projects zurück. Reicht die Kapazität nicht, weise ein weiteres Rack zu. Normale Spielsteuerungen sind kein Beleg für funktionierende Umleitung.

## Alte Builds mit markierten Racknamen

Alte Builds kennzeichneten Racks über den Namen. Das Spiel kann die Kennzeichnung beim Laden verändern. Benenne Racks wie `AI 050 Node` oder `AI 050 AI 050 Node` im Rackmenü um. Hebe alte Projects-Fixierungen auf und stelle das Rack auf AI Platform.

<a id="remove-the-mod"></a>
## Mod entfernen

1. Lade alle betroffenen Spielstände. Wähle unter Company > Systems > AI Platform **Release all** und speichere.
2. Beende das Spiel. Deaktiviere oder entferne die Mod. Entferne einen verbliebenen Eintrag in `DCTMods/code_patches.txt`. ModKit 0.5.4 ignoriert alte DLL-Freigaben. Lösche `DCTMods/_PlatformProbe_models.txt` und, falls vorhanden, die alte Entwicklungsdatei `DCTMods/_PlatformProbe_reserve.txt`.

Ohne Mod arbeiten die Racks wieder als normale Projects-Racks und die Plattform bezahlt mit Unternehmenstokens. Für eine erneute Zuweisung wählst du AI Platform wieder als Modus.

## Einschränkungen

- Nur Build 27358307. Bei anderen Builds startet die DLL nicht; der Spielcode bleibt unverändert.
- Einzelspieler oder Host. Gast- und separate Koop-Tests stehen noch aus.
- Ctrl+F7 in ModKit deaktiviert die Codeänderungen bis zum Neustart. Plattform-Racks produzieren in der Zwischenzeit für niemanden.
- Agent Ops > Compute kann Plattform-Racks als stillstehend oder untätig zählen. Eine gemischte Gruppe erscheint als **Mixed**.
- Wechsle den Modus, bevor ein AI Platform-Rack für Cloud-Aufträge genutzt wird.

<a id="older-diagnostics-builds"></a>
## Ältere Diagnose-Builds

AI Token Diagnostics verändert das Spiel nicht. Ctrl+F2 startet und stoppt die Aufzeichnung; die optionale Company-Seite ist standardmässig aus. Ctrl+F3 schreibt eine Momentaufnahme in UE4SS.log. Die Aufzeichnung zeigt beobachtete Gutschriften nach Quelle, nicht nach Rack. Eine Saldoänderung ohne beobachtetes Ereignis belegt keine Rackgutschrift. Installiere nur einen Build gleichzeitig; beide verwenden `PlatformProbe`.
