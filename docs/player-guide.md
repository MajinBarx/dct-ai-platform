# Use AI Platform Control

**English** · [Deutsch](de/player-guide.md) · [Français](fr/player-guide.md) · [Español](es/player-guide.md)

Use a disposable solo save. The current experimental Windows gameplay build targets DataCenter Tycoon build **27358307** and DCT ModKit **0.3.0 or newer** with UE4SS.

1. Close the game. Import the `PlatformProbe-v0.2.2.zip` asset from [GitHub Releases](https://github.com/jcodog/dct-ai-platform/releases/tag/PlatformProbe-v0.2.2) into DCT Launcher. This replaces AI Token Diagnostics. The DLL is already bundled.
2. Enable the mod and approve its code changes in the launcher. Restart the game. Open Company > Systems > AI Platform, choose a trained model, then set **Assigned production**.
3. Assign an idle rack or group there, or use **AI Platform** in the rack **Mode** or **Agent Ops > Compute** selector. The rack **Group** control still handles membership. Clear active projects first; switches from Mining or Cloud can wait for the stock transition. Pick a stock mode to cancel or release an assignment.
4. Run the platform with customer demand. Compare reserve credits, spending and game serving. The log message `Verified live rack split and platform payment instructions` is a readiness check, not proof of correct accounting on your save.

Keep the visible AI markers on assigned rack names. Release the racks before uninstalling so the mod can restore the original labels and pins. The reserve and spending totals reset on reload or map change. If routing is unavailable, do not treat the stock controls or a rising balance as proof that the mod is working.

## Older diagnostics builds

The older AI Token Diagnostics build is read-only. Ctrl+F2 starts or stops a trace; its optional Company page is off by default. Ctrl+F3 writes a snapshot to UE4SS.log. The trace reports observed credits by source, not rack identity. A balance change without an observed event does not prove a rack credit. Install only one build at a time; they share the `PlatformProbe` ID.
