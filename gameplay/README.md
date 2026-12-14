# AI Platform Control 0.4.0

Experimental Windows test build for DataCenter Tycoon build 27358307. Use a disposable solo save. This has not been verified in a running game.

1. Close the game. Import PlatformProbe-v0.4.0.zip as a local mod in DCT Launcher. It shares the PlatformProbe ID with AI Token Diagnostics and replaces it. Keep the diagnostics ZIP to switch back.
2. Enable the mod and approve code changes for PlatformProbe in the launcher. Restart the game. ModKit 0.5.0 or later and its UE4SS runtime must already be installed. Approve platform.dll as well: copy its line from UE4SS.log to DCTMods/dll_mods.txt and restart. Restart after a ModKit data reload.
3. Open Company > Systems > AI Platform. Choose a trained model, then select Assigned production to set the percentage. Select a rack under Racks or a group under Groups to assign it. Select an assigned entry again to release it. A mixed group releases its assigned members first.
4. Select Projects, Mining, Cloud or AI Platform in the rack Mode slot or in Agent Ops > Compute beside a group. The rack Group selector still controls membership. A rack with a running project finishes it first and shows "Switching..." until then. Pick a stock mode to cancel. A mixed group has no highlighted mode. The page under Company > Systems only assigns idle racks.

   AI Platform is rack mode 3. The game defines modes 0 to 2, and the mod raises that limit. The original controls are used when routing is unavailable.
5. Found the platform and generate customer demand in the game. The mod replaces the native platform's company-token payment with its own reserve on the host. Even with no assigned racks the platform cannot draw on the company balance while these changes are active. The platform can spend existing reserves after a disconnect.

The share and the original assignment pin are part of the rack name, such as [AI 050%] or [AI:050%]. If you rename an assigned rack, the mod adds the label again. Release the racks before removing the mod to get the plain names back. Racks assigned with 0.3.0 move to the new mode by themselves. The reserve and spent counter are restored from DCTMods/_PlatformProbe_reserve.txt when a save loads. The selected model uses the game's active model setting.

## Disposable save checks

Compare two powered and connected racks. Assign only one. With other token activity paused, compare the company change against the assigned share at 0%, 25% and 100%. Include both remaining reserve and cumulative spent when reconciling production. Disconnect the assigned rack, then reconnect it. Try a group, switch between two trained models with different stats, and save and reload. Check the stock serving rate and revenue as well as the mod page. Check UE4SS.log for “Verified live rack mode, token split and platform payment instructions”. The ModKit patch entries alone are insufficient. Paid / real sec samples the reserve debit using wall time. Game serving is the stock simulation rate.

## Build

Run py -B tools/pack.py --gameplay --test-release-mode from the repo on Windows with Visual Studio 2022 C++ Build Tools. Set DCT_ROOT to the game folder for a nondefault Steam library. The packer checks the executable hash and all eight patch locations and runs the native accounting tests before packaging. Pushing a version tag publishes the gameplay variant as an experimental prerelease. The hosted runner checks the pinned production manifest. The DLL checks the executable hash at runtime. The default local packer command still builds diagnostics only.
