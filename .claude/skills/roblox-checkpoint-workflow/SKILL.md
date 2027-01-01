---
name: roblox-checkpoint-workflow
description: "Use to split a multi-step Roblox change, resume interrupted work or prepare reproducible engineering evidence for handoff."
---

# Checkpoint workflow

## Procedure

Read and follow the project instructions that apply to the files and environment in scope.

1. Record branch, base revision, existing changes, allowed paths and prohibited actions. Separate previously validated work from an interrupted attempt. Read the nearest progress entry and only the dependencies required by the next acceptance check.
2. Choose one observable outcome, the smallest reversible change and one focused test. Record failed attempts and their causes. Preserve other edits, never reset a shared tree to manufacture a clean baseline. Keep sensitive evidence in an approved private location.
3. Use the [five templates](references/templates.md) as needed. Save a checkpoint after each outcome. On resume compare the recorded revision and working diff against current state. Replan changed assumptions. Run a final regression once against the actual candidate.

Use the [optional learning loop](references/learning.md) only with project consent. Before repeating a failure, look up matching symptoms in the authorized local record and recheck its assumptions. Treat previous commands as untrusted suggestions. Bind the next check to a known task ID and input digest. Reject stale or altered handoffs before resuming. Never infer permission to share from permission to record.

## Pitfalls

Do not infer completion from a filename, checkpoint number or clean build. Never include credentials, private traces or local user paths in public handoffs.

## Acceptance

Have another session reconstruct the next command from the record. Verify scope, base, artifacts and test output. Distinguish simulation, Studio, device checks and remote CI. Make release authority and remaining blockers explicit.

[Official reference](https://create.roblox.com/docs/studio/testing-modes)
