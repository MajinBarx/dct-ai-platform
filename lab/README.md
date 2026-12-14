# AI Platform fourth mode (work in progress)

The player must see AI Platform alongside existing modes, on individual racks and groups. One rack belongs to one workload at a time. A group change previews and applies the same assignment to its member racks, without silently stealing a rack from a live cloud contract. Select an unlocked model in AI Platform, leave placements and rack assignments alone on model change, consume only effective throughput of assigned racks, and feed real platform results. Save/load must restore assignments and selected model. No installable gameplay module yet.

PlatformProbe.zip is a read-only discovery tool. Install only on a test save, restart, then Ctrl+F3 writes candidate reflected state, rack modes and aggregate TPS to UE4SS.log. To produce comparable readings, isolate one rack in a copy of the save, hold other jobs and token spend constant, and take snapshots at known intervals while testing stock modes. The main save needs no changes.

Discovered strings in the build: ServerSetRackMode, ServerSetRackGroupMode, PlatformCapacity, ServerSetPlatformCapacity, DCTPlatformFeature, DCTPlatformState, ActiveModelId, ModelQuality, TokensPerUser, CompanyTokens. These are candidate names, not verified signatures or proof of data flow. The Lua module serving.lua defines throughput, demand and quality calculations and refuses to count a rack until the adapter confirms exclusion from stock workloads. Its tests use illustrative model values, not game balance.

Gate before writing the menu: verify where the platform receives compute and where ordinary tokens are credited, and prove one assigned rack can produce platform throughput while contributing zero to stock workloads. Then wire the two existing mode menus, model picker, and persistent assignment, and run save/reload, offline rack, unassigned rack, model swap, and no-double-count checks in a copied save. Do not write an unknown native enum value or ship a decorative menu.

## FourthModeTest

A lab test for [the fourth-mode findings](../docs/fourth-mode.md). It raises four limits from 2 to 3 and moves one rack between Projects and mode 3. It has no menu, no reserve and no protection against Cloud taking the rack. Not for release.

Check the patches against the game and build `dist/FourthModeTest-v0.0.3.zip`: `python -B lab/fourth_mode.py "<DataCenter Tycoon folder>"`.

1. Back up the save and work on a copy. Use a rack that produces tokens and has no project. Start no Cloud contract.
2. Turn off AI Platform Control. Install the ZIP, add the line `FourthModeTest` to `DCTMods/code_patches.txt` and restart the game.
3. Rename one rack so that its name starts with `AI-TEST` (upper or lower case).
4. Press Ctrl+F11 once and wait 45 seconds. The test removes up to half of the stored tokens twice, because a full store hides what the racks earn. It measures 15 seconds in Projects, switches to mode 3 and measures again. More presses change nothing. In the `RESULT` line of `UE4SS.log`, the second rate must be lower by the output of the test rack.
5. Save, load again and look for `RESULT after loading` with `mode=AI test`.
6. Turn the test mod off, restart and load the same save. The rack must be a normal Projects rack again.

Ctrl+F12 switches the rack back to Projects. Stop if a screen breaks or the game crashes, and keep the log.
