---
name: roblox-luau
description: "Use for Luau type errors, API contracts, table transformations and refactoring Roblox ModuleScripts."
---

# Luau

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Read the module and its callers. Record nil behavior, mutation, yields and return arity before enabling --!strict on the touched module.
2. Export record types for public data. Take unknown at raw boundaries, narrow with type or typeof and reconstruct validated fields. Model failure with a tagged union such as {ok: true, value: number} | {ok: false, reason: string}.
3. Separate pure transforms from Instance access. For nested state, copy each changed branch explicitly and iterate sparse dictionaries by key.

Trace each imported symbol to its definition and check local bindings for shadowed functions. Where supported, enable shadowing diagnostics. Exercise a cold call of the affected branch so an unbound import cannot hide behind a passing parse.

## Pitfalls

Do not silence errors with any or unchecked casts. table.clone is shallow and the length operator cannot count dictionary entries.

## Acceptance

Run Studio Script Analysis or the configured analyzer on module and callers. Exercise both tags, empty input and repeated calls. Assert input tables stay unchanged where promised.

[Official reference](https://luau.org/types/)
