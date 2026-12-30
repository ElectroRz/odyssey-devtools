# Run fault injection

Start parties A and B in the same room template with separate run IDs. Deliver A's completion after B starts. B must remain active. Deliver A's completion twice while its first save is pending. Restart the worker between durable credit and acknowledgement.

Inspect three independent outcomes: the participant ledger contains one credit, the pending index converges after retry, and the closed run owns no timers or NPCs. Force an exit failure and verify a safe retry without reopening the reward phase.
