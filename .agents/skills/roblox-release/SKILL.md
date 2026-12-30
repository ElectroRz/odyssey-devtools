---
name: roblox-release
description: "Use before a Roblox launch, plugin tag or update when release evidence and a rollback decision are needed."
---

# Release

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Identify the exact commit, target universe or package, artifact hash and previous known-good version. Check permissions, asset ownership, configuration and compatibility with existing saves.
2. Run repository tests and rebuild in isolation. Compare the artifact with the intended distribution. For Studio audits record scope and scan caps, triage findings and test join, core action, save and reconnect where applicable.
3. Assign a decision owner, blocker list, monitoring window and rollback thresholds. Rehearse restore in staging and check whether older code can read newer data before selecting rollback.

When previous clients or servers can coexist, run executable compatibility contracts in both directions. Extract flags, IDs and routes from the final package and diff against the approved manifest. Rehearse rollback using a record saved by the candidate. Block rollback if the published writer loses data.

## Pitfalls

Do not infer readiness from a partial audit or mark skipped checks as passed. Never publish to an unconfirmed target or include raw player logs in release notes.

## Acceptance

Produce a go or hold decision with commands, results, outstanding risks and recovery steps. After authorized publication verify the remote version and smoke-test the deployed artifact separately.

[Official reference](https://create.roblox.com/docs/production/publishing/publish-experiences-and-places)
