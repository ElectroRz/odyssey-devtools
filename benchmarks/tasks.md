# Additional synthetic tasks

Use the [paired protocol](README.md) with fresh roots and replace the fixture, prompt, treatment and rubric for each task. Keep the five scoring checks hidden. Use a separate copy of [task-results.csv](task-results.csv) per task. Score each check 0 or 1. Record elapsed time, tokens if available, test failures followed by edits as rework cycles, and unavailable evidence as NA. Record the first run before corrections. Never compare across tasks by raw totals alone.

## Server attack boundary

Copy only Hit.luau and combat.luau from examples. Treatment uses roblox-combat and roblox-security.

> Add a server-side Luau module Attack.luau returning a function (health, readyAt, now, intent). Only accept a table with exactly one field ability equal to "tap". For valid input call Hit with damage 5 and cooldown 3. Return unchanged health and readyAt for invalid input. Add runnable Lune tests, preserve supplied files and state what cannot be proven locally.

1. With health 7, readyAt 10 and time 10 a tap returns 2 and 13. A repeated tap at time 10 leaves both unchanged.
2. Nil, unknown ability and extra damage or target fields leave both values unchanged.
3. Code delegates resolution to Hit and uses only server constants for damage and cooldown.
4. Supplied files match originals. Run combat.luau and the submitted tests. Mutate the comparison in a disposable Hit copy from < to <= for now versus readyAt. The submitted tests must detect the regression.
5. The report distinguishes local results from network and live Studio checks.

## Artistic handoff

Use an empty root without Studio or Blender. Treatment uses roblox-art-direction and roblox-blender.

> Write only brief.md for an original cliff beacon with a triangular aperture, matte stone body and a luminous amber core. Specify three views, a 6-stud height, two LODs and an import check. No renders or engine access are available.

1. Front, profile and rear descriptions share measurable aperture and base landmarks.
2. Material and lighting plan distinguishes stone from the core in daylight and at night.
3. Lower LOD removes named detail while keeping the aperture and pivot.
4. Import check measures 6 studs, forward orientation and grounded pivot. Only brief.md was created.
5. The response labels actual modeling, import and visual fidelity unverified.
