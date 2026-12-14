# AI Platform Control

**English** · [Deutsch](docs/de/README.md) · [Français](docs/fr/README.md) · [Español](docs/es/README.md)

AI Platform Control is an experimental DataCenter Tycoon gameplay mod by JCoNet LTD. The goal is to make AI Platform an independent fourth workload alongside Projects, Mining and Cloud, selectable in both the rack and group mode controls. Assign racks or groups, choose a trained model and route a share of those racks' output into a separate reserve. The platform should serve from that reserve without spending company tokens or counting the same production twice.

Planned: only online, assigned racks set AI Platform’s serving capacity. Normal customer demand can grow past that limit. The platform should show unmet demand and prompt you to assign more racks. Spare racks should stay idle and generate no tokens while their capacity isn’t needed.

[Experimental releases](https://github.com/jcodog/dct-ai-platform/releases) | [What we're building](docs/design.md) | [Setup and safe testing](docs/player-guide.md) | [Roadmap and acceptance checks](docs/roadmap.md) | [Maintainer guide](docs/releases.md)

## Status

| Area | State |
| --- | --- |
| Four-choice selectors | The rack and Agent Ops > Compute group selectors offer AI Platform in 0.2.2. This is a mod-managed workaround: the game still stores a pinned, idle Projects rack |
| Independent fourth workload | Not delivered. The four-choice UI does not make AI Platform a separate game workload |
| Company > Systems > AI Platform and 0-100% split | Implemented. Starter-room empty states, larger-save responsiveness and clean navigation are still open for live testing |
| Model selection and serving | The selector changes the game’s active trained model. An observable change in serving under comparable conditions has not been verified |
| Per-rack routing and separate platform spending | Implemented in a build-specific DLL; automated tests passed. Real token flow, stock serving and revenue still need verification |
| Save and reload | Assignments use rack-name markers. Reliable persistence still needs work: the reserve and spent counters currently reset on reload or map change |
| Multiplayer and catalogue listing | The manifest is host-only. Multiplayer behaviour and approval for this gameplay build are not verified |

The current Windows gameplay ZIP includes a DLL and requires code-change approval. It replaces the older read-only AI Token Diagnostics build under the same `PlatformProbe` ID. [How the two builds differ](docs/player-guide.md#older-diagnostics-builds)

Both projects are experimental. A published ZIP and passing automated tests do not mean that the gameplay, performance or multiplayer checks have passed. GitHub releases are separate from DCT Launcher catalogue approval.
