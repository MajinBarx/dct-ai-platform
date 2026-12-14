The platform reserve now survives saving, loading and restarting, and the AI Platform choice appears in the rack menu again.

Experimental build for DataCenter Tycoon 27358307. Use a disposable solo save. Needs DCT ModKit 0.5.0 or newer.

- The reserve and the spent counter are restored when you load a save.
- Rack menu: the four modes now fit the grid layout of build 27358307. Before, only the stock selector was shown.
- "Release all racks" in Company > Systems > AI Platform, for use before you remove the mod.
- platform.dll now needs its own approval. Copy its line from UE4SS.log to DCTMods/dll_mods.txt, in addition to the approval for code changes, and restart. The line is also in the .sha256 file of this release.

Not yet verified in a running game: the new rack menu layout, restoring the reserve, token routing on real saves, and multiplayer.
