# Reconcile uncertain saves

Use a synthetic store and explicit fault points before any staging exercise. Keep claim IDs stable across reconnects. Bind each ID to server-defined recipient, operation and reward revision. Reject mismatched reuse. A deduplication retention window must cover the supported retry horizon or use a durable monotonic watermark for ordered grants.

1. Acquire a session with an owner token and increasing generation. Reject writes from a stale generation inside the conditional write, including after a yield. Refresh the lease only while the owner can safely save. If ownership is uncertain stop new mutations.
2. Save the grant and its completion key in the same profile operation. A full inventory may leave a pending grant. Mark it paid only when delivery is durable. Keep the transform free of external effects because it may run repeatedly.
3. On timeout, preserve pending work and reconcile with a fresh authoritative revision, or retry the same conditional operation. A cached read alone cannot establish absence. Never mint a replacement ID. Notify only after confirmation.
4. Respect request budgets. Stagger saves and cap retries with jitter. At shutdown close admission, coalesce outstanding work per owner and drain within the available deadline. Do not acknowledge undurable work. Recovery needs a durable intent before a crash.
5. For multiple keys model debit, pending transfer and recipient acknowledgement as distinct states. Reconcile gaps using the same ID. Do not refund on timeout alone or assume atomicity across keys.

| Injected fault | Required observation |
| --- | --- |
| Concurrent attempts from the same revision | One commit, stale attempt rereads before retry |
| Lease replaced during a suspended save | Old writer rejected |
| Lost response after durable delivery | Retry sees completion and leaves balance unchanged |
| Disconnect with pending grant | Next owner can settle once after verifying eligibility |
| Future schema or depleted request budget | No fallback overwrite or false success |

[Data stores](https://create.roblox.com/docs/cloud-services/data-stores) · [Budgets and errors](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
