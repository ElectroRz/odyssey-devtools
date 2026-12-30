---
name: roblox-architect
description: "Design Roblox module boundaries when adding a cross-service feature, splitting a monolith or resolving cyclic requires."
---

# Architect

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Trace a single action from input to state mutation to rendering. List each module, execution side, dependencies and owner of mutable state.
2. Put rules and private state in ServerScriptService, transport types in ReplicatedStorage and input controllers in StarterPlayerScripts. For a shop, route intent through a server purchase service and return a snapshot to the view.
3. Construct services in a bootstrap module. Inject dependencies before starting listeners. Give each player session a teardown path that disconnects listeners and removes indexed state.

When features ship independently, declare each flag, service dependencies and teardown owner. Start enabled services in dependency order and stop in reverse. Disable a prerequisite in a fixture and verify dependents stay inactive without leaking connections.

## Pitfalls

Avoid yielding or starting loops during require. Break a cycle by extracting a pure contract or passing a callback. Never depend on shared mutable module state crossing the network.

## Acceptance

Draw the resulting acyclic dependency graph. Start two clients, respawn one and verify one handler per action, isolated balances and no remaining session after leave.

[Official reference](https://create.roblox.com/docs/projects/data-model)
