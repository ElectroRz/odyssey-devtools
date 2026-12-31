# Studio smoke test

## Live results — v0.5.1 candidate

The v0.5.0 review identified a clipped report. On 2026-12-31 the focused widget retest passed in Roblox Studio 0.751.0.7511608 on Windows, in Edit mode on an unsaved Baseplate. [Sanitized evidence](evidence/studio-0.5.1.md) includes the package hash, visible report content and control run.

Both scopes reached the footer. The selection report rewrapped after width changes and remained scrollable with Output open. Reopening the side tab retained the report. The asset type warning occurred with and without Odyssey installed. The requesting component remains unknown.

Coverage is limited to this Studio build and synthetic data. The patch retest excluded the unchanged module suite in Studio, overlapping roots, empty selection and maximum-size reports. Automated audit and adapter tests run separately.

## Reproduction checklist

Use a new, unsaved blank place. For an asset warning investigation, capture Output in a separate blank session before installing Odyssey and compare it with the plugin session.

1. Install the generated model using the README instructions.
2. Restart Studio. Verify a DevTools toolbar button appears and toggles a dockable widget.
3. Click Scan project. Verify it completes, displays counts, and does not change Explorer instances.
4. Open Studio Output and click Print. Verify the printed report matches the widget.
5. In an empty model in Workspace, create two Parts with the same name. Anchor one, leave the other unanchored. Add a disabled Script and an enabled ParticleEmitter with Rate 125 inside one Part.
6. Select the model and click Scan selection. Expect one duplicate-name group, one disabled script, one unanchored part and one high-emitter-rate finding (assuming the fixture has no extra matching instances).
7. Select the model and its child Part together; scan again. Verify the child was not double-counted.
8. Clear selection and click Scan selection. Verify the status requests a selection.
9. Scroll over the report to the class counts and final sentence. Open and close Output to vary the height. Widen and narrow the side panel, check line wrapping and scroll to the footer again. Collapse and reopen the tab, then rescan and verify the report starts at the top.
10. Remove the sample objects and uninstall the local plugin if desired. Verify no errors are emitted by normal operation.

Record the tested Studio version, date, OS and any failures in an issue or release note. Do not mark the integration test passed before running it.
