# What AI Platform Control is meant to do

The goal is to make AI Platform an independent fourth workload alongside Mining, Projects and Cloud. The game should treat a rack assigned to AI Platform as doing that work, not as an idle Projects rack with a different label. A platform should use only the production you assign to it, and model choice should change the work it serves.

## Workload assignment

- Offer one selector for all four workloads on a rack and in Agent Ops > Compute for a group. A rack should not appear assigned to another workload at the same time. Clear conflicts with active stock work and show pending transitions rather than claiming a rack was switched early.
- Let players choose a trained model. All tokens of an assigned rack go to the platform. Show assigned racks, their output, what is used and real serving performance.
- Keep assignments across model switches and save reloads without silently changing unrelated racks. Since 0.4.0 AI Platform is a real rack mode. See [how it works](fourth-mode.md).

## Token rules

A rack works either for the company or for the platform. All tokens of AI Platform racks go to the platform and none go directly to the company. All other racks work for the company as before. With five racks and two of them on AI Platform, three still supply the company. Unassigned production, bonuses and refunds should be unaffected. The platform uses only what its racks produce right now. There is no reserve: unused output is lost, and without platform racks the platform gets nothing. `platform.dll` keeps at most one second of output between two ticks, because the game pays in whole tokens. The platform's capacity follows the racks as well: on every production tick `platform.dll` sets it to their output, because the game's own limit counts only Projects racks. While routing is active, the stock slider is hidden and only its value stays.

## Models, saves and the Systems page

Changing models should produce a measurable difference in serving, not just change the displayed name or stats. Use the stock simulation if it already produces that difference. Compare models with the same assigned racks and comparable demand, and compare rack output with game serving.

Assignments and model selection should survive a reload. There are no stored tokens to save.

Give AI Platform its own Company > Systems page. On a starter save with no trained model, no platform or no eligible racks, show what is missing and what the player can do next. When routing is unavailable, show why instead of hanging on Loading or repeating warnings. Opening, switching and scrolling the page should stay responsive on larger saves without background scans while it is hidden.
