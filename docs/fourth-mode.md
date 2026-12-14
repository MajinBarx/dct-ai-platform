# Can AI Platform be a real fourth rack mode?

**Yes, the core works.** The game code was read (Steam build 27358307, EXE SHA-256 `950cd3bc…8140`), and a [lab test](../lab/README.md#fourthmodetest) with one rack confirmed the main points in the game on 2026-12-14. The finished feature does not exist yet: 0.3.0 still uses the workaround with labelled, pinned Projects racks.

## Results in the game

| Check | Result |
| --- | --- |
| Rack accepts mode 3 and keeps running | Yes, output stayed at 128.80 tokens/s |
| Company stops earning from it | Yes, +391/s in Projects, +256/s in mode 3 with three racks of 128.80/s each |
| Mode survives saving and loading | Yes, with the patches active |
| Rack menu | Stays usable, but the Mode field is empty |
| Same save without the mod | Loads and saves normally, the rack is a Projects rack again |

The rack stores its mode as one byte: Projects 0, Mining 1, Cloud 2. The idea is to use 3 for AI Platform. All addresses below are relative to the image base.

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
| Cloud | Automatic rack selection (`0x4D45F30`) accepts any running rack that is not a busy Projects rack | **Cloud could take AI Platform racks.** Needs a patch |
| Cloud contract ends | `0x4D52EC0` and `0x4D61340` replace a remembered mode above 2 with Projects | Only matters if a player rents out an AI Platform rack |

## A save opened without the mod

The game loads the rack as an idle Projects rack. The save stays usable, but the AI Platform assignment is gone once it is saved again. The same happens if the patches are not active, for example after a game update. The rack label should therefore stay as a backup of the assignment.

## What has to be changed

1. Raise the limit from 2 to 3 in four places. Each is a one-byte change and the bytes around it occur once in the EXE:

   | Address | Instruction |
   | --- | --- |
   | `0x4FC427B` | `cmp dil, 2` in the setter |
   | `0x4FA66A4` | `cmp r14b, 2` in the request check |
   | `0x4FB7F29` | `cmp cl, 2` when loading the mode |
   | `0x4FB806D` | `cmp al, 2` when loading the pending mode |

2. Keep Cloud's automatic selection away from mode 3.
3. Credit production in a new place. The current hook sits inside the Projects loop, which mode 3 racks never reach. The DLL has to add up their output once per production tick and split it between company and reserve.
4. Move the rack and group selectors from labels to the real mode, and convert 0.3.0 assignments.

## Still unknown

- Game screens: at least the compute counters (`0x52A08F0`) count mode 3 as Cloud, and the Mode field in the rack menu is empty. Not every screen was read.
- Multiplayer: whether the value 3 reaches clients correctly was not checked.
- Every address depends on the game build and must be checked again after an update.

## First test

Use a copied save and one rack. Set mode 3 with only the four limit patches and check that the rack keeps running, that company tokens stop rising from it, that the mode survives a reload, and that the same save opens without the mod. Build the rest only if all four hold.
