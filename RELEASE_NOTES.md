AI Platform is now a real fourth rack mode, and the platform reserve survives saving, loading and restarting.

Experimental build for DataCenter Tycoon 27358307. Use a disposable solo save. Needs DCT ModKit 0.5.0 or newer.

- Racks switch between Projects, Mining, Cloud and AI Platform. A running project is finished first.
- Cloud contracts leave AI Platform racks alone.
- Racks you assigned with an older version move to the new mode by themselves.
- Without the mod, these racks are normal Projects racks again and the save still works.
- The reserve and the spent counter are restored when you load a save.
- "Release all racks" in Company > Systems > AI Platform, for use before you remove the mod.
- platform.dll needs its own approval. Copy its line from UE4SS.log to DCTMods/dll_mods.txt, in addition to the approval for code changes, and restart. Replace the line of an older version. It is also in the .sha256 file of this release.

Tested in the game so far: only the rack mode itself, with a small lab mod. Not yet verified in a running game: this build with its menus, the token split, Cloud contracts next to AI Platform racks, restoring the reserve, and multiplayer.
