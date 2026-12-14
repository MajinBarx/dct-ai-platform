# AI Platform Control verwenden

[English](../player-guide.md) · **Deutsch** · [Français](../fr/player-guide.md) · [Español](../es/player-guide.md)

Nutze einen entbehrlichen Solo-Spielstand. Der aktuelle experimentelle Windows-Gameplay-Build ist für DataCenter Tycoon Build **27358307** und DCT ModKit **0.3.0 oder neuer** mit UE4SS vorgesehen.

1. Schließe das Spiel. Importiere das Paket `PlatformProbe-v0.2.2.zip` aus [GitHub Releases](https://github.com/jcodog/dct-ai-platform/releases/tag/PlatformProbe-v0.2.2) in DCT Launcher. Es ersetzt AI Token Diagnostics. Die DLL ist bereits enthalten.
2. Aktiviere die Mod, genehmige ihre Codeänderungen im Launcher und starte das Spiel neu. Öffne Company > Systems > AI Platform, wähle ein trainiertes Modell und stelle **Assigned production** ein.
3. Weise dort ein unbeschäftigtes Rack oder eine Gruppe zu. Alternativ wähle **AI Platform** unter **Mode** am Rack oder in **Agent Ops > Compute**. Die Zugehörigkeit eines Racks änderst du weiterhin über **Group**. Beende zuerst aktive Projects-Aufträge. Beim Wechsel von Mining oder Cloud kann der reguläre Spielwechsel abgewartet werden müssen. Wähle einen Standardmodus, um eine Zuweisung abzubrechen oder aufzuheben.
4. Betreibe die Plattform bei vorhandener Kundennachfrage. Vergleiche Eingänge in der Reserve, Ausgaben und Anfrageverarbeitung im Spiel. Die Logmeldung `Verified live rack split and platform payment instructions` zeigt die Betriebsbereitschaft an. Sie belegt keine korrekte Abrechnung in deinem Spielstand.

Lass die sichtbaren AI-Markierungen in den Namen zugewiesener Racks stehen. Hebe Zuweisungen vor der Deinstallation auf, damit die Mod die ursprünglichen Namen und Fixierungen wiederherstellen kann. Reserve und Ausgabensummen werden beim Neuladen oder Kartenwechsel zurückgesetzt. Wenn die Umleitung nicht verfügbar ist, belegen weder die Standardsteuerung noch ein steigender Kontostand, dass die Mod funktioniert.

## Ältere Diagnose-Builds

Der ältere Build AI Token Diagnostics ist schreibgeschützt. Strg+F2 startet oder stoppt eine Aufzeichnung. Die optionale Company-Seite ist standardmäßig aus. Strg+F3 schreibt eine Momentaufnahme in `UE4SS.log`. Die Aufzeichnung erfasst beobachtete Gutschriften nach Quelle, nicht nach Rack. Eine Kontostandsänderung ohne beobachtetes Ereignis belegt keine Rack-Gutschrift. Installiere jeweils nur einen Build, da beide die ID `PlatformProbe` verwenden.
