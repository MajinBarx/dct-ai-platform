# AI Platform Control changelog

## 0.4.0

- AI Platform is now a real fourth rack mode instead of a pinned, idle Projects rack. Racks switch directly from Projects, Mining or Cloud, and finish a running project first.
- Cloud contracts no longer take AI Platform racks.
- Racks assigned with 0.3.0 move to the new mode by themselves, and so do labelled racks from saves that were opened without the mod.
- Renaming an assigned rack no longer ends the assignment.
- New code changes and a new platform.dll: the line in DCTMods/dll_mods.txt has to be replaced.

## 0.3.0

- The reserve and spent counters survive saving, loading and restarts.
- Fixed the rack menu on build 27358307 ("Unsupported mode layout: GridPanel"). A failed layout no longer builds new widgets twice per second.
- platform.dll is loaded through DCT.dll and needs its line in DCTMods/dll_mods.txt. Needs ModKit 0.5.0.
- New: release all racks at once.
- Releases come from version tags, with checksums. `tools/pack.py --verify` compares a release with the source.

## 0.1.4

The panel shows balance, observed rack production and the most recent trace. It does not route racks, change models or create a separate token pool.

# PlatformProbe changelog

## 0.1.3

- Adds launcher controls for the token-trace duration and detailed credit log limit. Still read-only.

## 0.1.2

- Name the developer build AI Platform Control Diagnostics and keep the installed mod ID for upgrades.
- Capture passive changes to CompanyTokens alongside reflected calls and rack TPS for 15 seconds. No game values are changed.

## 0.1.1

- Ctrl+F2 toggles a read-only token-credit trace. Ctrl+F3 records reflected platform and rack state.
- Developer diagnostic only. Does not add a rack mode, change tokens or write saves.
