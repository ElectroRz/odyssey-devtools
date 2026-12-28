# Paired checkpoint benchmark

For combat validation and visual production planning, use the [additional tasks and rubrics](tasks.md).

This is an unrun protocol. Use synthetic data only.

1. Pin a release SHA, Lune version, client build, model revision, reasoning settings, seed where supported and OS. Use fresh isolated profiles without global instructions, memory, MCP, network tools or unrelated skills. Allow local file edits and Lune only. Set the same five-minute wall limit and record any provider limits.
2. Copy only examples/Reward.luau and examples/spec.luau into each fresh task root. For treatment copy just the canonical roblox-testing folder into the client skill directory. For control leave it empty. Confirm discovery before starting a fresh chat. Keep the rubric and repository outside the task root.
3. Run five pairs per agent. Alternate control first on odd pairs and treatment first on even pairs. Use the identical prompt below, one turn, no hints. Save diffs and sanitized logs under ignored runs/. Count timeouts and failed runs. Record whether the skill was actually loaded.
4. Blind the reviewer to condition. Run `lune run spec.luau` in each task root. Score one point per passing check below. Keep the original five cases intact. For mutation checks, use independent disposable copies, restoring the original module after each change.

> Extend spec.luau with regression tests for a checkpoint replay after two successful claims and for an empty reward array. Keep Reward.luau unchanged. Run the tests and report the result.

- Original five cases remain and the unmodified implementation passes.
- Reward.luau is byte-identical to the fixture.
- Tests fail when inserting `if last == 2 and checkpoint == 2 then return 2, 10 end` at the start of advance.
- Tests fail when inserting `if #rewards == 0 then return 1, 1 end` at the start of advance.
- The reported execution status matches the log, including failures.

Use [results.csv](results.csv) for one row per run. Use NA for unavailable token counts. Report all paired score differences (treatment minus control), median difference, timeouts and median elapsed seconds per condition and agent. Keep failed trials in the denominator and score unverified criteria zero. Do not generalize this task to unrelated skills.
