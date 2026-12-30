# Synthetic contracts

Run `python tests/test_contracts.py` from the repository root. The fixture models two hypothetical writers sharing an additive schema. It does not contain game saves, historical production writers or a real Roblox artifact.

- Both writers increment a synthetic counter. The newer writer adds missing defaults. Unknown nested keys, an explicit false value and an existing paid claim must survive a round trip. An unsupported schema must fail closed.
- The test reads configuration back from an in-memory ZIP and compares it to the approved plan. It toggles the trial gate and checks actual reachable destinations. Negative controls change a packaged flag, break a dependency and disconnect the hub.
- For a real integration, substitute reviewed serializers and extract the actual shipped settings. Validate placement, travel time, collision and streaming separately in a staging build. A graph path alone does not prove walkability.
