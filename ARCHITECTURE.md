# The Ones We Reach - Prototype Architecture

This project is a small GameMaker foundation for one continuous timed run. It intentionally contains placeholder presentation and test narrative rather than final game content.

## Running and controls

Open `The Ones We Reach.yyp` in GameMaker 2026 and run the Windows target.

- **WASD:** move
- **Left mouse:** select buttons and interact with a highlighted NPC while in range
- **Space / Enter:** complete or advance the current dialogue page; choices remain mouse-only
- **Tab:** expand or collapse the item strip
- **Escape:** open or close Settings outside dialogue
- **F3:** show or hide the development overlay
- **F5:** capture one development snapshot at a stable gameplay boundary
- **F9:** restore the captured snapshot, including from the Ending screen

The normal run duration is configured in `Config_Create()` as 300 seconds. Change only `game_duration` to 30 for fast timer testing.

For an automated development smoke run, launch the compiled runner with `--self-test`. It exercises dialogue loading/actions, state cloning, world spawning, snapshot restore, the expiry-during-dialogue policy, and the Ending transition, prints `SELF_TEST_PASS`, then exits. The flag has no effect on normal launches.

## Ownership and managers

`obj_game_manager` is persistent across the three rooms and coordinates the run lifecycle. Its focused runtime sections act as the Game, Time, Interaction, Dialogue, UI, and Debug managers:

- **Game lifecycle:** initializes new runs, changes rooms, restarts, and retains final values for the Ending screen.
- **Time:** advances only `GameState.elapsed_time` with `delta_time`. Overlays never stop it.
- **Interaction:** converts GUI mouse coordinates through the active camera, chooses the nearest hovered interactable, checks player range, and then calls that object's interaction callback.
- **Dialogue:** uses parsed external data and the functions in `scr_dialogue`; NPCs submit their character ID; ordered content rules choose the entry.
- **UI:** synchronizes native UI Layer visibility, routes input through placed component bounds before world interaction, and leaves final composition to `RoomUI`.
- **Debug:** deep-copies authoritative GameState for one in-memory snapshot and restores it with transient overlays closed.

`scr_state` owns the APIs for stress, flags, events, inventory, and snapshots. UI code only reads the state or calls these APIs.

## Runtime state

`GameState_Create()` is the only fresh-run initialization path. Start and Restart both use it. The state contains:

- elapsed run time and ending request
- stress
- unique inventory item IDs and selected item
- named flags and events
- player position and facing
- NPC runtime position, facing, enabled state, placement initialization, and dialogue completion history

## Character content and editor placement

`Definitions_Create()` retains programmer-owned item definitions and calls `Character_LoadAll()`.
`datafiles/characters/manifest.json` lists character configuration paths. Each configuration contains
`id`, `display_name`, independent `portrait`, four-direction `world.idle` / `world.walk` sprite names,
and ordered `dialogues` entries (`id`, `start_node`, `once`, `conditions`). The sibling
`dialogue.dialogue` is keyed by character ID, not its basename. All files must also be registered
in Included Files. Character definitions supply both NPC and speaker lookup tables; a speaker
need not have a world instance. Missing art warns and falls back; invalid content rejects its library.

Drag `obj_npc_placement` into the gameplay world's Instances layer. Edit `character_id`, `facing`,
`initial_enabled`, and position in Room Editor. The marker has a preview sprite but is invisible
at runtime. `Character_SeedPlacements()` initializes runtime records only on a fresh run;
`placements_initialized` prevents re-seeding during snapshot restoration. Unknown/duplicate IDs
reject the placement set. Runtime actors are created from `state.npcs`, never from all definitions.
`obj_npc` synchronizes position, facing and enabled state from those records, uses shared directional
sprite selection, and submits dialogue requests. It has no AI or movement planner.

## Dialogue ownership and completion

`Dialogue_SelectForCharacter(game, character_id)` chooses the first eligible entry in array order,
skipping completed one-time entries. `Dialogue_StartForCharacter()` starts it and records the active
owner/entry only after a successful start. Low-level `Dialogue_Start(game, library, node)` remains
available for debug/code callers; it does not consume a character entry. Existing active dialogue or
pending ending rejects a new start.

`END` closes and records `GameState.dialogue_history[character_id + "/" + entry_id] = true`.
`CANCEL`, forced close, and the all-hidden-choice escape close without completion. Node actions run
on every entry, before filtering choices; cancellation never rolls them back. History records completion,
not opening a conversation. Flags describe story outcomes; events are durable named facts.
`Dialogue_Close(game, completed=false)` is the common close boundary and checks pending ending.

Conditions retain has/flag/stress, adding event/!event and done/!done. Character entries AND their
condition array. Choices keep one condition. `done:intro` is relative to the owning library;
`done:other/intro` is cross-character. References resolve against configured conversation entries.
All authoritative state, including history and placement initialization, is deep-cloned for snapshots.
The portrait component resolves the current speaker's sprite independently of the world sprite.

`Dialogue_ParseFile()` reads Included Files and delegates to `Dialogue_ParseText()`; validation and
traversal remain separate. `Character_ParseJSON()` is separately testable. Errors report file plus node,
line or entry when available. To extend commands or conditions, update syntax validation and execution
together. No GML expressions or executable narrative code are accepted.

`scr_dialogue_presentation` owns temporary typing, wrapping, pagination, and cached character positions.
The display stages are TYPING, READY, and CHOICES. It reads the placed dialogue-text component's bounds;
story actions still run only in `Dialogue_EnterNode()`. Space, Enter, text clicks, and the button share one
advance function. `DIALOGUE_CHOICE_LIMIT` is three; adding more requires matching RoomUI components.

Read `CHARACTER_WORKFLOW_ZH.md` for the end-to-end authoring tutorial and
`DEMO_WALKTHROUGH_ZH.md` for the live demonstration sequence. `DIALOGUE_FORMAT.md` is the grammar reference.

## UI composition and ending policy

The global `RoomUI` resource has `UI_HUD`, `UI_TIMER`, `UI_INVENTORY`, `UI_DIALOGUE`, `UI_SETTINGS`, `UI_DEBUG`, `UI_TITLE`, and `UI_ENDING` layers. Absolute Flex Panels provide editor-placeable bounds; reusable component objects draw dynamic values and `scr_ui` uses those same runtime bounds for input. The manager's Draw GUI event only calls the development capture hook; title and ending composition is editor-placeable.

The HUD uses the four requested corners. Dialogue and Settings disable world interaction and player movement; Settings movement can be changed through `movement_in_settings`. Expanded inventory permits movement and interaction outside its own panel. UI clicks are consumed for the complete frame, including a click that closes an overlay.

Static frames, player frames, highlight, face, slider pieces, and item icon use coherent placeholder sprites. No runtime primitive shape drawing remains. Dynamic timer, stress, dialogue, inventory, and slider values read authoritative state. See `UI_WORKFLOW.md` for the Room Editor workflow and replacement steps. Development tests and screenshot flow live in `scr_dev_tests` and `scr_dev_capture`.

At zero remaining time, new interaction is blocked. Settings and inventory close and the Ending begins immediately. If dialogue is active, its choices and actions remain usable; the Ending begins when that conversation closes.

## Known limitations

- Dialogue uses a runtime Arial 24 font and title/ending headings use runtime Arial 36. An editable GameMaker font asset and Chinese glyph range are still needed for final localization. Art remains placeholder.
- Inventory items are unique and have no quantities.
- Settings are in-memory and have no audio assets to control.
- Debugging stores one in-memory snapshot. Automatic recording and JSON export/import are deliberate future extension points.
- Snapshot capture is limited to stable boundaries outside dialogue; active dialogue state is not serialized.
- The prototype has no obstacles, collision map, NPC AI, pathfinding, player save/load, or final narrative systems. NPC walk sprites are driven by changes to authoritative coordinates; the delivered NPC stays stationary.
