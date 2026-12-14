# What AI Platform Control is meant to do

The goal is to make AI Platform a workload you can plan capacity for, alongside Mining, Projects and Cloud. A platform should use the production you assign to it, and model choice should have a real effect on the work it serves.

## Workload assignment

- Offer one selector for all four workloads on a rack and in Agent Ops > Compute for a group. A rack should not appear assigned to another workload at the same time. Clear conflicts with active stock work and show pending transitions rather than claiming a rack was switched early.
- Let players choose a trained model and set the share of assigned production routed to the platform. Show assigned racks, configured split, reserve, spending and real serving performance.
- Keep assignments across model switches and save reloads without confusing the player or silently changing unrelated racks. The experimental build uses a mod-defined choice and visible rack-name markers rather than a native fourth mode.

## Token rules

Only production from assigned racks is eligible for the configured split. At 0% it all goes to the company; at 100% all eligible production goes to the platform. The remaining share goes to the company exactly once. Unassigned production, bonuses and refunds should be unaffected. The platform spends only its own reserve. Disconnecting the last assigned rack must stop new supply, but the platform can still spend an existing reserve.

The long-term goal is verifiable model-dependent serving and predictable save behaviour. 

## How the reserve is saved

The game has no place for mod data in its saves, and mods cannot see which save is loaded or when the game saves. The mod therefore writes a checkpoint of the reserve every 10 seconds to `DCTMods/_PlatformProbe_reserve.txt`, together with four totals that the game does save and that only grow: running costs, automatic income, token resale and platform earnings. A loaded save lies between two checkpoints of the session it was saved in. The mod restores the earlier one.

This also handles quitting without saving, going back to an older save and copied saves. Limits: up to about 10 seconds of production can be missing, and up to a minute in older parts of long sessions. Without a matching checkpoint the reserve starts at zero. Deleting the file resets all reserves.
