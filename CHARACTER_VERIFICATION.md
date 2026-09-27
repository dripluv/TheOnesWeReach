# Character workflow verification

Environment: Windows VM, GameMaker LTS 2026 IDE 2026.0.0.16 / runtime 2026.0.0.23.

## Reproduce automated checks

```powershell
python tools/validate_project.py
python tools/verify_windows.py
```

The Windows check discovers the installed GameMaker user profile (ignoring the unknown-user placeholder).
If multiple profiles exist, pass `--user` with the directory containing the intended `local_settings.json`.
It compiles the project, runs the development `--self-test` entrypoint, and rejects a missing PASS marker or any failed assertion.
Logs: `build/character-compile.log`, `build/character-selftest.log`.
Latest verified run: 129 passing integration assertions and `SELF_TEST_PASS`.

## Verified automatically

- 63 resource references; registered asset-browser parent folders; composite PNGs and editable layer PNGs;
  the three Included Files; all configured character sprite references.
- Successful asset compiler load/link, UI Layer compilation, and Windows VM compilation.
- Character load, template fields, duplicate character and entry IDs, invalid JSON, missing file,
  missing entry node, invalid completion reference, malformed choice, command, condition, node and speaker diagnostics.
- First eligible entry in order, once-only completion, CANCEL/retry, event precedence, local/qualified done,
  negative conditions, repeatable fallback, no eligible entry, all-hidden choices closing without completion.
- Two character-keyed libraries sharing the same dialogue basename remain distinct; identical entry IDs
  maintain separate per-character completion histories.
- UI consumes a real placed choice button's closing click; modal background input is consumed; GUI size remains
  stable for 1366×768, 1600×900 and 1920×1080 windows.
- TYPING/READY/CHOICES staging, delta-time reveal, page completion and pagination, all-hidden Close,
  a four-choice file rejection, three face thresholds, four player walk animations, and slider endpoints.
- One editor placement produces one actor; changed marker position is used by a fresh run; duplicate/unknown
  placements reject the population; a temporary second character reuses the same actor implementation.
- All four idle/walk sprite bindings (four walk frames each); independent portrait binding; enabled state sync;
  missing sprite fallback. Movement animations are driven by authoritative position changes, not NPC AI.
- Capture rejects dialogue and pending ending; state/history snapshots are independent; restore rebuilds NPCs
  with captured position, facing, enabled state, flags, items and time, closes overlays, recomputes camera.
- Snapshot restore from ending; restart clears snapshot/history. Debug snapshot APIs reject when debug mode is off.
- Restart directly from gameplay rebuilds exactly one player and the configured NPC population.
- Shared production time path advances in settings, dialogue and inventory. A 30-second duration with elapsed
  time advanced to its boundary verifies immediate expiry and deferred expiry, actions after expiry, and both
  END and CANCEL entering ending with the appropriate completion state. This is a boundary integration test,
  not a 30-second wall-clock endurance run.

Negative-test errors in the self-test log are intentional; normal launches use only the valid delivered content.

## Visual checks

Inspected actual Runner captures of Title, HUD, typing dialogue, choice dialogue, Settings, expanded inventory,
and Ending. Copies are in `build/ui-captures/`. `--ui-capture` writes to the configured `UI_CAPTURE_DIR` inside
GameMaker's local save area; the capture hook remains debug-gated.

## Pending interactive editor acceptance

The visible GameMaker editor is occupied by a different `TheOnesWeReach` checkout and a "Project Modified"
reload/save modal. A separate launch of this workspace did not expose a targetable editor window. Opening
this workspace project in Room Editor, dragging/saving a UI component and NPC marker, and checking the
resulting click bounds are still pending. Compiler linking, Runner screenshots, and runtime marker tests do
not substitute for that editor interaction.

## Boundaries

One occurrence of each character ID per room; static NPCs with animation-ready rendering; English demo text;
no Chinese font asset, NPC AI, hot reload, save files or custom authoring editor. Editor markers use a generic
preview image. New content requires both manifest and Included Files registration. The demo test character
is the only retained placed character.
