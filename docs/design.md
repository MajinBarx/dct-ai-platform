# What AI Platform Control is meant to do

The goal is to make AI Platform an independent fourth workload alongside Mining, Projects and Cloud. The game should treat a rack assigned to AI Platform as doing that work, not as an idle Projects rack with a different label. A platform should use only the production you assign to it, and model choice should change the work it serves.

## Workload assignment

- Offer one selector for all four workloads on a rack and in Agent Ops > Compute for a group. A rack should not appear assigned to another workload at the same time. Clear conflicts with active stock work and show pending transitions rather than claiming a rack was switched early.
- Let players choose a trained model and set the share of assigned production routed to the platform. Show assigned racks, configured split, reserve, spending and real serving performance.
- Keep assignments across model switches and save reloads without silently changing unrelated racks. The experimental build presents AI Platform as a mod-defined choice backed by pinned, idle Projects racks and visible rack-name markers. That workaround is not the finished fourth workload.

## Token rules

Only production from assigned racks is eligible for the configured split. At 0% it all goes to the company; at 100% all eligible production goes to the platform. The remaining share goes to the company exactly once. Unassigned production, bonuses and refunds should be unaffected. The platform spends only its own reserve. Disconnecting the last assigned rack must stop new supply, but the platform can still spend an existing reserve.

## Models, saves and the Systems page

Changing models should produce a measurable difference in serving, not just change the displayed name or stats. Use the stock simulation if it already produces that difference. Compare models with the same assigned racks, split and comparable demand, and keep reserve spending separate from game serving.

Assignments, model selection and the split should survive a reload. The reserve should have a defined save and map-change policy that does not silently discard or duplicate tokens. Since 0.3.0 the reserve and the spent counter are restored from checkpoints, see below.

Give AI Platform its own Company > Systems page. On a starter save with no trained model, no platform or no eligible racks, show what is missing and what the player can do next. When routing is unavailable, show why instead of hanging on Loading or repeating warnings. Opening, switching and scrolling the page should stay responsive on larger saves without background scans while it is hidden.

## How the reserve is saved

The game has no place for mod data in its saves, and mods cannot see which save is loaded or when the game saves. The mod therefore writes a checkpoint of the reserve every 10 seconds to `DCTMods/_PlatformProbe_reserve.txt`, together with four totals that the game does save and that only grow: running costs, automatic income, token resale and platform earnings. A loaded save lies between two checkpoints of the session it was saved in. The mod restores the earlier one.

This also handles quitting without saving, going back to an older save and copied saves. Limits: up to about 10 seconds of production can be missing, and up to a minute in older parts of long sessions. Without a matching checkpoint the reserve starts at zero. Deleting the file resets all reserves.
