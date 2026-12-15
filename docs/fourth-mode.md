# AI Platform as a fourth rack mode

Since the upstream 0.3.0 release, AI Platform is a real rack mode with the value 3. This page records how the game (Steam build 27358307, EXE SHA-256 `950cd3bc…8140`) handles it. The mode itself was confirmed in the game with a [lab test](../lab/README.md#fourthmodetest) on 2026-12-14. A first in-game test of a fork development build on 2026-12-14 confirmed the menus, the token credits and the mode after a reload.

## Results of the lab test

| Check | Result |
| --- | --- |
| Rack accepts mode 3 and keeps running | Yes, output stayed at 128.80 tokens/s |
| Company stops earning from it | Yes, +391/s in Projects, +256/s in mode 3 with three racks of 128.80/s each |
| Mode survives saving and loading | Yes, with the patches active |
| Rack menu | The original lab build left the Mode field empty. The released implementation adds AI Platform to the stock selector |
| Same save without the mod | Loads and saves normally, the rack is a Projects rack again |

The rack stores its mode as one byte: Projects 0, Mining 1, Cloud 2. The mod uses 3 for AI Platform. All addresses below are relative to the image base. The patch sites under "What the mod changes" are those of game build 27393617. The other addresses were read in build 27358307 and have moved since.

## What the game does with a fourth value

| Area | Behaviour | Result for mode 3 |
| --- | --- | --- |
| Changing the mode | The request check (`0x4FA6630`) and the setter (`0x4FC4240`) refuse values above 2 | Needs a patch |
| Loading a save | `0x4FB7D50` replaces a mode above 2 with Projects and ignores a pending mode above 2 | Needs a patch |
| Saving | `0x4FAA450` copies the byte into the save data, but the file stores it as an enum name such as `EDCTRackMode::Projects` | Works. Mode 3 is stored as `EDCTRackMode::EDCTRackMode_MAX`, the automatic end marker of the list. If the game ever adds a fourth mode of its own, this has to be checked again |
| Projects | Project code asks "is the mode 0?" (`0x4D15580`). The production tick (`0x4DA3B80`) only collects such racks, and leaving mode 0 clears the assigned project | The rack takes no projects and earns the company nothing |
| Mining | The mining tick code read here only accepts mode 1 | Not affected |
| Rack output | The mode only selects an accelerator bonus (`0x4D51F80`). Unknown values get the Projects base value | Output is still calculated |
| Active project | The setter keeps the new mode pending until the project is done | Same transition as Mining and Cloud |
| Cloud | Automatic rack selection (`0x4D45F30`) accepts any running rack that is not a busy Projects rack | Cloud would take AI Platform racks. Needs a patch |
| Cloud contract ends | `0x4D52EC0` and `0x4D61340` replace a remembered mode above 2 with Projects | Only matters if a player rents out an AI Platform rack |

## A save opened without the mod

The game loads the rack as an idle Projects rack. The save stays usable, but the AI Platform assignment is gone once it is saved again. The same happens if the patches are not active, for example after a game update. Such racks have to be set to AI Platform again.

Rack names cannot carry mod data. On load the game removes characters such as `[`, `]` and `%` from them (`0x4E5DE40`). Earlier fork test builds kept a percentage there, so a reload broke their labels.

## What the mod changes

| Address | Change |
| --- | --- |
| `0x4FE186E`, `0x4FC32F7`, `0x4FD509B`, `0x4FD51DE` | Highest accepted mode is 3 instead of 2: setter, request check, loading the mode, loading the pending mode |
| `0x4DAA46A` | The production tick tells `platform.dll` the elapsed time, then lists the Projects racks as before |
| `0x4D95EC6` | That list looks at every rack once. `platform.dll` credits mode 3 racks here, only during the production tick. The list itself stays the same |
| `0x4D58E27` | Cloud's rack list skips racks in mode 3 or switching to it. Since build 27393617 the check sits in its own function, which the automatic rack selection calls |
| `0x4DA9FA6` | The platform pays from the output of its racks in the same tick. The game calls this right after the production tick's rack list |

The group list on the Compute page (`DCTComputePageWidget`) needs five more:

| Address | Change |
| --- | --- |
| `0x528CBEB` | The selector of a group row gets a fourth option |
| `0x52B9326` | The counts per group clamp the mode to 2, so AI Platform counted as Cloud. Mode 3 is now left out |
| `0x5291BCD` | A group whose racks are in none of the three stock modes shows AI Platform instead of "Mixed" |
| `0x52B998E` | Choosing an option accepts 3 |
| `0x4D37D1F` | The host accepts 3 for a whole group. Build 27393617 added this check; without it the group switched nothing and the selector jumped back |

The remaining changes cover the rack selector, platform capacity and serving model:

| Address | Change |
| --- | --- |
| `0x5355E5A` | The rack's mode selector gets a fourth option |
| `0x5338BF0` | Choosing an option accepts 3 |
| `0x53461D5` | Without output from Projects racks the game greys out the capacity with "No rack online". It no longer does |
| `0x532DF98` | The screen on top of a running platform rack says "AI PLATFORM" with the platform icon, not "CLOUD" |
| Model selection | The last change lets the platform use a player-selected model. See [the design notes](design.md) |

The changes must be active before a save loads, so the mod applies them as soon as ModKit has loaded all mods. All eighteen belong together: ModKit applies all or none, and they stay inert until `platform.dll` has checked the game build. The Lua side uses the game's own request to change modes.

## Still unknown

- Game screens: the contributor reported incorrect summary counts in Agent Ops > Compute and a CLOUD label on rack monitors. The rack monitor label is fixed in 0.3.3. The stock selectors are implemented, but screenshots from the published build are still needed.
- Co-op: the rack sends its mode to guests as a number with as many bits as the list of modes needs. Cloud is 2 and already needs two bits, and 3 fits as well. The project team reported successful live co-op testing; this specific detail was read from the code.
- Every address depends on the game build and must be checked again after an update.
