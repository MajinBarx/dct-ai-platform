# AI Platform Control 0.3.0

Experimental Windows test build for DataCenter Tycoon build 27358307. Use a disposable solo save. The main functions were checked in a running solo game, see the release notes for what is still open.

1. Close the game. Import PlatformProbe-v0.3.0.zip as a local mod in DCT Launcher. It shares the PlatformProbe ID with AI Token Diagnostics and replaces it. Keep the diagnostics ZIP to switch back.
2. Enable the mod and approve code changes for PlatformProbe in the launcher. Restart the game. Builds from main require ModKit 0.5.3 or later and its UE4SS runtime. The published 0.3.0 ZIP still accepts 0.5.2 or later. Approve platform.dll as well: copy its line from UE4SS.log to DCTMods/dll_mods.txt and restart. Restart after a ModKit data reload.
3. Open Company > Systems > AI Platform. Pick the model for the platform with the arrows in the Model tile. All tokens of an assigned rack go to the platform. Press Assign next to a rack or a rack group. Release gives it back to the company. A mixed group releases its assigned members first.
4. Select Projects, Mining, Cloud or AI Platform in the rack Mode slot or in Agent Ops > Compute beside a group. The rack Group selector still controls membership. A rack with a running project finishes it before it switches. Pick a stock mode to cancel. A mixed group shows "Mixed". The page under Company > Systems only assigns idle racks.

   AI Platform is rack mode 3. The game defines modes 0 to 2, and the mod raises that limit. The original controls are used when routing is unavailable.
5. Found the platform and generate customer demand in the game. The mod replaces the native platform's company-token payment with the live output of the platform racks on the host. Even with no assigned racks the platform cannot draw on the company balance while these changes are active. Nothing is stored: unused output is lost.

Rack names and pins are not changed. The platform runs on your best own model until you pick another one. The choice is kept in `DCTMods/_PlatformProbe_models.txt`. The mod does not change the active model, which is for new projects.

## Disposable save checks

Compare two powered and connected racks. Assign only one. With other token activity paused, check that only the other rack adds tokens to the company. Compare From racks, Used and Unused with the racks' tokens per second. Disconnect the assigned rack, then reconnect it. Try a group, and save and reload. Check the stock serving rate and revenue as well as the mod page. Check UE4SS.log for “Verified live rack mode, token routing and platform payment instructions”. The ModKit patch entries alone are insufficient. Game serving is the stock simulation rate.

## Build

Run py -B tools/pack.py --gameplay --test-release-mode from the repo on Windows with Visual Studio 2022 C++ Build Tools. Set DCT_ROOT to the game folder for a nondefault Steam library. The packer checks the executable hash and all eight patch locations and runs the native accounting tests before packaging. Pushing a version tag publishes the gameplay variant as an experimental prerelease. The hosted runner checks the pinned production manifest. The DLL checks the executable hash at runtime. The default local packer command still builds diagnostics only.
