# Mixed-version rollout

| Reader | Record | Expected behavior |
| --- | --- | --- |
| New | Old unlock list | Default missing optional flags without granting entry |
| Old | New optional unlock | Preserve the field on an unrelated save or refuse writes |
| New | Disabled region with active visitor | Allow safe exit and settlement, deny new entry |
| Restored | Pending claim | Resolve by original ID and definition |

Capture fixture input, persisted output and exit location for each row. If the published writer drops fields, defer new writes until that writer can no longer run.
