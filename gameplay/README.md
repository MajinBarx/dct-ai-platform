# AI Platform Control 0.3.0

Experimental Windows test build for DataCenter Tycoon build 27358307. Use a disposable solo save. This has not been verified in a running game.

1. Close the game. Import PlatformProbe-v0.3.0.zip as a local mod in DCT Launcher. It shares the PlatformProbe ID with AI Token Diagnostics and replaces it. Keep the diagnostics ZIP to switch back.
2. Enable the mod and approve code changes for PlatformProbe in the launcher. Restart the game. ModKit 0.5.0 or later and its UE4SS runtime must already be installed. Approve platform.dll as well: copy its line from UE4SS.log to DCTMods/dll_mods.txt and restart. Restart after a ModKit data reload.
3. Open Company > Systems > AI Platform. Choose a trained model, then select Assigned production to set the percentage. Select a rack under Racks or a group under Groups to assign it. Select an assigned entry again to release it. A mixed group releases its assigned members first.
4. Select Projects, Mining, Cloud or AI Platform in the rack Mode slot or in Agent Ops > Compute beside a group. The rack Group selector still controls membership. Clear active projects first. Switching from Mining or Cloud waits up to two minutes for all selected racks to finish the stock transition and produce tokens. Pick a stock mode to cancel. A mixed group has no highlighted mode.

   The game defines three native modes. The mod replaces their selectors and saves the fourth choice using a pinned idle rack and its label. The game still reports Projects to systems outside these selectors. No extra enum value is sent to the server. The original controls are used when routing is unavailable.
5. Found the platform and generate customer demand in the game. The mod replaces the native platform's company-token payment with its own reserve on the host. Even with no assigned racks the platform cannot draw on the company balance while these changes are active. The platform can spend existing reserves after a disconnect.

The game saves the percentage and original assignment pin in a visible rack label such as [AI 050%] or [AI:050%]. Avoid renaming assigned racks. Release the racks before removing the mod to restore the labels and pins. The reserve and spent counter are restored from DCTMods/_PlatformProbe_reserve.txt when a save loads. The selected model uses the game's active model setting.

## Disposable save checks

Compare two powered and connected racks. Assign only one. With other token activity paused, compare the company change against the assigned share at 0%, 25% and 100%. Include both remaining reserve and cumulative spent when reconciling production. Disconnect the assigned rack, then reconnect it. Try a group, switch between two trained models with different stats, and save and reload. Check the stock serving rate and revenue as well as the mod page. Check UE4SS.log for “Verified live rack split and platform payment instructions”. The two ModKit patch entries alone are insufficient. Paid / real sec samples the reserve debit using wall time. Game serving is the stock simulation rate.

## Build

Run py -B tools/pack.py --gameplay --test-release-mode from the repo on Windows with Visual Studio 2022 C++ Build Tools. Set DCT_ROOT to the game folder for a nondefault Steam library. The packer checks the executable hash and both production locations and runs the native accounting tests before packaging. Pushing a version tag publishes the gameplay variant as an experimental prerelease. The hosted runner checks the pinned production manifest. The DLL checks the executable hash at runtime. The default local packer command still builds diagnostics only.
