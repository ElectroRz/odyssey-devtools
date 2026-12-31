# Luau foundations

Each file is independent. Use a relative require in Lune or copy the chosen file into a ModuleScript and require that instance in Studio. No services, timers, remotes or persistence are included. Keep authoritative decisions on the server. Invalid arguments raise errors. Validate network input before calling the modules.

Run [the integrated example](../examples/foundations.luau) with `lune run examples/foundations.luau`. It selects one of two equidistant targets, completes a run and draws a fixed ticket. Run `lune run tests/foundations.luau` for boundary cases.

## StateMachine

`StateMachine.new(graph, initial)` copies a dictionary of nonempty state IDs to dense arrays of permitted destination IDs. Every destination must be declared once per outgoing list. An empty list makes its state terminal. Self-loops are allowed when explicit.

Use dot calls. `machine.state()` returns the current ID, `machine.terminal()` reports whether there are no outgoing edges, and `machine.can(id)` tests permission without mutation. `machine.transition(id)` returns true on success. A disallowed transition returns false without mutation. Unknown IDs raise errors. Create one instance per independent run.

## TargetSelector

`TargetSelector.select(candidates, score)` takes a dictionary keyed by nonempty stable string IDs. The pure callback `score(candidate, id)` returns a finite number or nil to exclude the candidate. The highest score wins. Equal scores select the lexicographically smallest ID. An empty eligible set returns nil. Do not depend on iteration order or mutate the input in the callback. Revalidate the selected target before applying gameplay effects.

## LootRoller

`LootRoller.new(entries)` snapshots a dense array of records such as `{id = "leaf", weight = 1}`. IDs must be unique nonempty strings. Weights must be nonnegative integers with total from 1 through 2147483647. Zero-weight entries never win.

`pool.roll(draw)` returns an ID. Supply a trusted function that takes the total and returns a uniform integer from 1 through that total inclusive. A fixed ticket is appropriate only in tests. `pool.probabilities` is a frozen dictionary of fractions by ID, including zero weights. Multiply by 100 for percentages and round only for display. Rebuild the pool after modifiers change. Granting, deduplication and purchase policy remain the caller's responsibility.

## Advanced engineering

See the [five additional APIs](ADVANCED.md) for performance summaries, scheduled work, perception, traffic limits and cleanup.
