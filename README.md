# AI Platform Control

AI Platform Control is an experimental DataCenter Tycoon gameplay mod by JCoNet LTD. The goal is to run a dedicated AI workload: assign the racks or groups you want, choose a trained model and route a share of those racks' output into a separate reserve. The platform should serve from that reserve without spending company tokens or counting the same production twice.

[Experimental releases](https://github.com/jcodog/dct-ai-platform/releases) | [What we're building](docs/design.md) | [Setup and safe testing](docs/player-guide.md) | [Roadmap and acceptance checks](docs/roadmap.md) | [Maintainer guide](docs/releases.md)

## Before you install

- The mod changes game code in memory. One patch splits the output of assigned racks, the other **replaces the platform's payment from company tokens** with payment from the mod's own reserve. While the mod is active, a platform without assigned racks gets no tokens.
- It only works on game build **27358307**. After a game update it stays off until a new version of the mod is released.
- It needs two approvals from you: one for code changes and one for its DLL. See [setup](docs/player-guide.md).
- Assigned racks keep their `[AI 050%]` label and pin in the save. [Release them before you remove the mod](docs/player-guide.md#remove-the-mod).

## Status

| Area | State |
| --- | --- |
| Rack and group selectors with an AI Platform option | Implemented. The rack menu layout of build 27358307 is supported since 0.3.0 and still needs a check in-game. AI Platform is mod-managed; the game still stores a pinned, idle Projects rack |
| Company > Systems > AI Platform, model selector and 0-100% split | Implemented. UI behaviour and model effects still need verification in-game |
| Per-rack routing and separate platform spending | Implemented in a build-specific DLL; automated tests passed. Real token flow, stock serving and revenue still need verification |
| Save and reload | Assignments use rack-name markers. Since 0.3.0 the reserve and spent counters are restored too, up to about 10 seconds behind the save. Tested offline only |
| Native fourth mode, multiplayer and catalogue listing | A true native fourth mode is unresolved. Guest behaviour and approval for this gameplay build are not verified |

The current Windows gameplay ZIP includes a DLL and requires DCT ModKit 0.5.0 and approval for both its code changes and its DLL. It replaces the older read-only AI Token Diagnostics build under the same `PlatformProbe` ID. [How the two builds differ](docs/player-guide.md#older-diagnostics-builds)

Both projects are experimental. A published ZIP and passing automated tests do not mean that the gameplay, performance or multiplayer checks have passed. GitHub releases are separate from DCT Launcher catalogue approval.
