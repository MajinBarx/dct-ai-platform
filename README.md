# AI Platform Control

[Experimental releases](https://github.com/jcodog/dct-ai-platform/releases) include the Windows DLL and Lua controls in a single launcher ZIP. Use a disposable solo save on game build 27358307. In-game validation is pending.

Read the [setup and testing guide](gameplay/README.md) before enabling code changes. The gameplay build replaces AI Token Diagnostics under the same PlatformProbe ID. Main pushes publish experimental prereleases only.

## Earlier diagnostics builds

PlatformProbe is a read-only AddTokens diagnostic. Press Ctrl+F2 to start or stop a trace. The optional Company > Systems > AI Token Diagnostics page is off by default. Enable it in launcher settings and restart the game. The Trace button and shortcut share one recording.

The page lists observed amounts and source categories. AddTokens supplies no rack ID. Native credits may bypass the reflected hook, so a balance change alone is never counted as an event. Ctrl+F3 writes a separate read-only snapshot to UE4SS.log.

The default trace lasts 15 seconds and logs up to ten individual calls. Set detailed credits to zero for summary logging. The prerelease ZIP contains only the manifest and Lua files. In-game testing and moderator sign-off are pending.
