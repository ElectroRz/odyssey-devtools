# Studio smoke test — v0.1.0

Status at initial packaging: **not yet run in live Roblox Studio**. Execute in a new, unsaved blank place, not a production game.

1. Install the generated model using the README instructions.
2. Restart Studio. Verify a DevTools toolbar button appears and toggles a dockable widget.
3. Click Scan project. Verify it completes, displays counts, and does not change Explorer instances.
4. Open Studio Output and click Print. Verify the printed report matches the widget.
5. In an empty model in Workspace, create two Parts with the same name. Anchor one, leave the other unanchored. Add a disabled Script and an enabled ParticleEmitter with Rate 125 inside one Part.
6. Select the model and click Scan selection. Expect one duplicate-name group, one disabled script, one unanchored part and one high-emitter-rate finding (assuming the fixture has no extra matching instances).
7. Select the model and its child Part together; scan again. Verify the child was not double-counted.
8. Clear selection and click Scan selection. Verify the status requests a selection.
9. Resize/dock the widget, scroll to the class counts, and reopen the widget.
10. Remove the sample objects and uninstall the local plugin if desired. Verify no errors are emitted by normal operation.

Record the tested Studio version, date, OS and any failures in an issue or release note. Do not mark the integration test passed before running it.
