# AI Platform Control

AI Platform Control is an experimental DataCenter Tycoon gameplay mod by JCoNet LTD. The goal is to make AI Platform an independent fourth workload alongside Projects, Mining and Cloud, selectable in both the rack and group mode controls. Assign racks or groups, choose a trained model and route a share of those racks' output into a separate reserve. The platform should serve from that reserve without spending company tokens or counting the same production twice.

[Experimental releases](https://github.com/jcodog/dct-ai-platform/releases) | [What we're building](docs/design.md) | [Setup and safe testing](docs/player-guide.md) | [Roadmap and acceptance checks](docs/roadmap.md) | [Maintainer guide](docs/releases.md)

## Before you install

- The mod changes game code in memory. It lets racks use a fourth mode, splits the output of these racks, keeps Cloud from taking them, and **replaces the platform's payment from company tokens** with payment from the mod's own reserve. While the mod is active, a platform without assigned racks gets no tokens.
- It only works on game build **27358307**. After a game update it stays off until a new version of the mod is released.
- It needs two approvals from you: one for code changes and one for its DLL. See [setup](docs/player-guide.md).
- Without the mod, AI Platform racks are normal Projects racks again. [Release them before you remove the mod](docs/player-guide.md#remove-the-mod).

## Status

| Area | State |
| --- | --- |
| Four-choice selectors | The rack and Agent Ops > Compute group selectors offer AI Platform. Both still need a check in the game |
| Independent fourth workload | Implemented in 0.4.0 as a real rack mode. A [lab test](docs/fourth-mode.md) confirmed the mode itself in the game: the rack runs, the company earns nothing from it, and it survives a reload. A first in-game test of 0.4.0 on 2026-12-14 confirmed the menus, the credits to the reserve and the restored reserve after a reload. Cloud contracts next to these racks are not tested yet |
| Company > Systems > AI Platform and 0-100% split | Implemented. Starter-room empty states, larger-save responsiveness and clean navigation are still open for live testing |
| Model selection and serving | The selector changes the game’s active trained model. An observable change in serving under comparable conditions has not been verified |
| Per-rack routing and separate platform spending | Implemented in a build-specific DLL; automated tests passed. Real token flow, stock serving and revenue still need verification |
| Save and reload | The mode is saved by the game. The mod restores the share, the reserve and the spent counter, up to about 10 seconds behind the save. Mode and reserve were checked in the game, the restored share only offline |
| Multiplayer and catalogue listing | The manifest is host-only. Multiplayer behaviour and approval for this gameplay build are not verified |

The current Windows gameplay ZIP includes a DLL and requires DCT ModKit 0.5.0 and approval for both its code changes and its DLL. It replaces the older read-only AI Token Diagnostics build under the same `PlatformProbe` ID. [How the two builds differ](docs/player-guide.md#older-diagnostics-builds)

Both projects are experimental. A published ZIP and passing automated tests do not mean that the gameplay, performance or multiplayer checks have passed. GitHub releases are separate from DCT Launcher catalogue approval.
