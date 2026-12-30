# Reset table

Use a synthetic anchor at second 100 and period 60. Window zero covers [100, 160). A claim at 159 and its retry at 160 share the original claim key. A newly completed objective at 160 belongs to window one.

Test a stale session sending progress from window zero after window one has begun. Reject stale progress without canceling previously committed rewards. Skip to window three and apply the configured missed-day rule. Treat negative windows as pre-launch if the feature has a launch gate.
