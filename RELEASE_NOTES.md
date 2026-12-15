AI Platform Control 0.3.3 adds co-op and restores support for DataCenter Tycoon build 27393617.

**Experimental prerelease.** Requires DCT ModKit 0.5.4 or newer. Use a backed-up test save. In co-op, everyone needs the same mod version and must approve its code changes in DCT Launcher. ModKit loads the bundled DLL automatically.

- Updated for DataCenter Tycoon build 27393617. Version 0.3.2 does not load on this build.
- Added co-op for host and guests. Guests can assign or release racks; the host applies changes and chooses the model. Everyone needs the same mod version and must approve its code changes.
- Fixed group assignments in Agent Ops > Compute snapping back instead of switching to AI Platform.
- Fixed active platform rack screens saying "CLOUD". They now show "AI PLATFORM" with the matching icon and colour.
- Cloud continues to skip AI Platform racks. The build now checks that the loader and DLL agree before it packages.
- MajinBarx reported solo checks for rack output, capacity, reloads, group assignment and the rack label. The project team also reported successful co-op testing. This release remains experimental.

Spare racks still do not idle automatically, and unmet demand is not shown. Unused output is lost, not stored.
