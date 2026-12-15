AI Platform Control 0.3.4 runs on the game update of 15 December 2026 (build 27393617) and adds co-op for the host and guests. Neither is tested in the game yet; co-op has only been checked with simulated players.

Experimental build for DataCenter Tycoon 27393617. Use a disposable save. Needs DCT ModKit 0.5.4 or newer.

- Co-op: every player needs this version, ModKit 0.5.4 and the approval for code changes. Guests can assign and release racks, the host picks the model.
- Racks switch between Projects, Mining, Cloud and AI Platform. A running project is finished first.
- All tokens of an AI Platform rack go to the platform, none go directly to the company. The percentage setting is gone.
- Cloud contracts leave AI Platform racks alone.
- Rack names and pins are no longer changed. Earlier test builds left names such as "AI 050 Node": rename those racks once. Previously assigned Projects racks may need to be unpinned and reassigned to AI Platform.
- Without the mod, these racks are normal Projects racks again and the save still works.
- The platform uses what its racks produce right now. There is no reserve, and unused output is lost.
- The racks set the platform's capacity, always 100 % of their output. The capacity slider in Agent Ops is gone, its value stays.
- The rack menu and the group list in Agent Ops > Compute use the game's own mode selector, with AI Platform as a fourth choice.
- Pick the model your platform runs on in the Model tile of Company > Systems > AI Platform. The best own model stays the default.
- "Release all" in Company > Systems > AI Platform, for use before you remove the mod.
- Approve code changes in the launcher. ModKit loads the bundled DLL automatically when the mod is enabled; no separate DLL approval is needed. Only enable mods you trust.

The contributor reported solo testing across fork development builds: switching racks, the full output of one and two racks going to the platform, the mode after a reload and after a restart, a Cloud contract next to AI Platform racks, and a platform whose capacity follows two racks and gains paying customers, and a chosen model that is kept after a restart. Not yet verified in a running game: AI Platform in the game's own selectors, how much the model changes revenue, demand above the output of the racks, large saves, and co-op with two players.
