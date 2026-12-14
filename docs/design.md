# What AI Platform Control is meant to do

**English** · [Deutsch](de/design.md) · [Français](fr/design.md) · [Español](es/design.md)

The goal is to make AI Platform an independent fourth workload alongside Mining, Projects and Cloud. The game should treat a rack assigned to AI Platform as doing that work, not as an idle Projects rack with a different label. A platform should use only the production you assign to it, and model choice should change the work it serves.

## Workload assignment

- Offer one selector for all four workloads on a rack and in Agent Ops > Compute for a group. A rack should not appear assigned to another workload at the same time. Clear conflicts with active stock work and show pending transitions rather than claiming a rack was switched early.
- Let players choose a trained model and set the share of assigned production routed to the platform. Show assigned racks, configured split, reserve, spending and real serving performance.
- Keep assignments across model switches and save reloads without silently changing unrelated racks. The experimental build presents AI Platform as a mod-defined choice backed by pinned, idle Projects racks and visible rack-name markers. That workaround is not the finished fourth workload.

## Token rules

Only production from assigned racks is eligible for the configured split. At 0% it all goes to the company; at 100% all eligible production goes to the platform. The remaining share goes to the company exactly once. Unassigned production, bonuses and refunds should be unaffected. The platform spends only its own reserve. Disconnecting the last assigned rack must stop new supply, but the platform can still spend an existing reserve.

## Models, saves and the Systems page

Changing models should produce a measurable difference in serving, not just change the displayed name or stats. Use the stock simulation if it already produces that difference. Compare models with the same assigned racks, split and comparable demand, and keep reserve spending separate from game serving.

Assignments, model selection and the split should survive a reload. The reserve should have a defined save and map-change policy that does not silently discard or duplicate tokens. In 0.2.2, reserves and spent counters reset on map changes and reloads.

Give AI Platform its own Company > Systems page. On a starter save with no trained model, no platform or no eligible racks, show what is missing and what the player can do next. When routing is unavailable, show why instead of hanging on Loading or repeating warnings. Opening, switching and scrolling the page should stay responsive on larger saves without background scans while it is hidden.
