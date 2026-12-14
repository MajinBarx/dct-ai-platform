AI Platform is now a real fourth rack mode, and the platform reserve survives saving, loading and restarting.

Experimental build for DataCenter Tycoon 27358307. Use a disposable solo save. Needs DCT ModKit 0.5.2 or newer.

- Racks switch between Projects, Mining, Cloud and AI Platform. A running project is finished first.
- All tokens of an AI Platform rack go to the platform, none go directly to the company. The percentage setting is gone.
- Cloud contracts leave AI Platform racks alone.
- Rack names and pins are no longer changed. Versions 0.3.0 and 0.4.0 left names such as "AI 050 Node": rename those racks once. Racks assigned with 0.3.0 have to be set to AI Platform again.
- Without the mod, these racks are normal Projects racks again and the save still works.
- The reserve and the spent counter are restored when you load a save.
- "Release all racks" in Company > Systems > AI Platform, for use before you remove the mod.
- platform.dll needs its own approval. Copy its line from UE4SS.log to DCTMods/dll_mods.txt, in addition to the approval for code changes, and restart. Replace the line of an older version. It is also in the .sha256 file of this release.

Tested in a solo game with 0.4.0 to 0.4.2: both menus, credits to the reserve, mode and reserve after a reload and after a restart, and a Cloud contract next to AI Platform racks. Not yet verified in a running game: this build without the percentage setting, serving many customers from the reserve, large saves, and multiplayer.
