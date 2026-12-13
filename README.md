# AI Platform Control for DataCenter Tycoon

Gameplay mod in development. The only installable build is PlatformProbe, a read-only diagnostic. In a disposable save with an active Mining rack, press Ctrl+F2 and let it run unpaused for 15 seconds without spending tokens. Ctrl+F3 records a rack/platform snapshot. The capture records changes to CompanyTokens even when the reflected hook sees nothing. The UE4SS log labels TRACE start/tick/end and CREDIT calls. A company-wide credit without a rack identity does not prove a safe per-rack hook. The prototype and unwired dev-test tools in lab/ are excluded from the probe ZIP.

Open **Tab → AI platform diagnostics** while in a save. The panel is separate from Agent Ops. Use the button to start/stop a trace; Ctrl+F2 is the fallback. The numbers are company-wide.

## Launcher settings

Select this mod under **My mods → Settings** in DCT Launcher 0.3.0 or newer. Restart the game after changing settings. Missing, invalid or out-of-range settings use the defaults.

- **Token trace duration:** How long Ctrl+F2 records passive rack production. Press the key again to stop early.
- **Detailed credits to log:** Set 0 for balance, rack and count summaries only. Calls are counted even when details are off.

## Releases

Lab tests: `(cd lab && lua serving_test.lua && lua split_test.lua)`.

Build the launcher ZIP with `python tools/pack.py --test-release-mode`. The packer forces the dev-test switch to release mode in the ZIP, if present. It never edits local files. Commit the manifest version, changelog and release notes together, then push a matching numeric tag such as `PlatformProbe-v0.1.1`. Run **Release mod** from GitHub Actions on main and enter that tag. It defaults to a pre-release. PlatformProbe is diagnostic-only and the workflow always publishes it as a pre-release. Do not replace published versions.

For launcher compatibility, the tag, ZIP name, mod folder and manifest must agree. Keep the first line of RELEASE_NOTES.md a plain one-sentence description of the mod; put version changes below it. Ship source Lua and the manifest only. Runtime defaults must work with no config.json. The launcher prefers stable releases over pre-releases, even if the pre-release has a higher version.

See the [DCT Launcher contributor guide](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md). Publishing on GitHub does not add this mod to the launcher catalogue; that requires a separate upstream sources.json entry and maintainer approval.
