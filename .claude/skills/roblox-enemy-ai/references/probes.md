# Navigation probes

Record actor ID, request generation, reason, goal, path result and distance advanced. Aggregate repeated failures per zone.

- Swap targets before the first route returns. The old path must never replace the new route.
- Close a gate behind the actor, then ahead. Replan only when remaining movement is obstructed.
- Place a player on an unreachable ledge. After the retry budget, release pursuit and verify a new reachable target can be acquired.
- Cross the leash boundary during windup. Check cancellation against the server combat log.
