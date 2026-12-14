# AI Platform Control

AI Platform Control is an experimental DataCenter Tycoon gameplay mod by JCoNet LTD. The goal is to run a dedicated AI workload: assign the racks or groups you want, choose a trained model and route a share of those racks' output into a separate reserve. The platform should serve from that reserve without spending company tokens or counting the same production twice.

[Experimental releases](https://github.com/jcodog/dct-ai-platform/releases) | [What we're building](docs/design.md) | [Setup and safe testing](docs/player-guide.md) | [Roadmap and acceptance checks](docs/roadmap.md) | [Maintainer guide](docs/releases.md)

## Status

| Area | State |
| --- | --- |
| Rack and group selectors with an AI Platform option | Implemented in 0.2.2. AI Platform is mod-managed; the game still stores a pinned, idle Projects rack |
| Company > Systems > AI Platform, model selector and 0-100% split | Implemented. UI behaviour and model effects still need verification in-game |
| Per-rack routing and separate platform spending | Implemented in a build-specific DLL; automated tests passed. Real token flow, stock serving and revenue still need verification |
| Save and reload | Assignments use rack-name markers. The reserve and spent counters currently reset on reload or map change |
| Native fourth mode, multiplayer and catalogue listing | A true native fourth mode is unresolved. Guest behaviour and approval for this gameplay build are not verified |

The current Windows gameplay ZIP includes a DLL and requires code-change approval. It replaces the older read-only AI Token Diagnostics build under the same `PlatformProbe` ID. [How the two builds differ](docs/player-guide.md#older-diagnostics-builds)

Both projects are experimental. A published ZIP and passing automated tests do not mean that the gameplay, performance or multiplayer checks have passed. GitHub releases are separate from DCT Launcher catalogue approval.
