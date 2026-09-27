# Gameplay UI Workflow

The project uses only three rooms: `rm_title`, `rm_gameplay`, and `rm_ending`. Dialogue, Settings, the hotbar, HUD, and debug display are overlays in the shared `RoomUI` asset; they never change the gameplay room or pause its timer.

## Editing the layout

1. Open `rm_gameplay` in GameMaker 2026.
2. Open the global **UI Folder** in the Room Editor and set the UI canvas preview to **1366 x 768**.
3. Select the relevant named UI Layer and expand its named Flex Panels.
4. Move or resize the Flex Panel that wraps the component. Every delivered panel uses **Absolute** positioning for a direct WYSIWYG workflow.

The component object fills its parent panel. Move `SettingsButton`, `TimerDisplay`, `StressFace`, `StressBar`, `CurrentItem`, `DialoguePortrait`, `DialogueText`, `DialogueChoice0..2`, `SettingsPanel`, or the inventory panels without changing GML. Keep the root layer at the full UI canvas size.

The global layer stack is:

- `UI_HUD`: settings access, face, stress, and current item
- `UI_TIMER`: timer during normal gameplay
- `UI_INVENTORY`: expanded three-slot hotbar with overflow paging
- `UI_DIALOGUE`: dimmer, panel, portrait, speaker, text, choices, and its foreground timer
- `UI_SETTINGS`: dimmer, panel, volume sliders, window size, Exit, Close, and its foreground timer
- `UI_DEBUG`: development inspection overlay
- `UI_TITLE`: title backdrop, labels, Start and Exit buttons
- `UI_ENDING`: ending backdrop, run summary, Restart and Return buttons

`UI_SyncLayers()` controls visibility from `ui_popup`, `inventory_expanded`, room phase, and `DEBUG_MODE`. UI Layers are global in GameMaker, so this phase visibility step is required when changing rooms.

## Reusable components

- `obj_ui_panel`: static panel or dimmer frame
- `obj_ui_button`: normal/hover/pressed frame, dynamic label, routed action
- `obj_ui_icon_button`: icon button used for Settings access
- `obj_ui_slider`: BGM/SFX track and handle
- `obj_ui_label`: static and state-driven text regions
- `obj_ui_timer_display`: authoritative remaining time
- `obj_ui_stress_bar` and `obj_ui_face`: stress presentation
- `obj_ui_item_slot`: one paged hotbar slot
- `obj_ui_portrait`: portrait asset independent from the world NPC

The components define behavior. Their enclosing Flex Panels define placement. Sprite resources define art. `scr_ui` routes pointer input from placed instance bounds before world interaction, so moving a component in the editor also moves its hit area.

## Static and dynamic parts

Panel, button, slot, timer, portrait, three complete face frames, stress track/fill, slider pieces, popup dimmer, field-kit icon, title/ending backdrops, and four-direction player frames are replaceable placeholder sprites. Timer digits, stress amount, slider values, selected item name, speaker, dialogue text, choice labels, and debug values are dynamic and read manager state. All visible shapes use sprites; GML only draws dynamic text and sprites.

The UI resources use the `spr_ui_*_placeholder` prefix under UI/Sprites, the player frames use `spr_player_*_placeholder` under Actors, and the item icon uses `spr_item_field_kit_placeholder`. They share a dark slate, muted teal, warm ivory palette. Source PNGs are project assets. `tools/generate_visual_placeholders.py` regenerates the new sprites offline; `tools/generate_ui_placeholders.ps1` regenerates the older UI sprites. Neither generator runs in the game.

The UI/Sprites asset folder is stored as `folders/Sprites.yy`. Keep that path aligned in the project folder registration and each UI sprite's `parent` reference; `tools/validate_project.py` checks both the path and folder name before compiling.

To replace the art later, edit or replace the PNG frames while retaining each sprite's dimensions, origin, and nine-slice guides. If dimensions change, review the relevant Flex Panel size. No gameplay or action code needs to change.

## Adding elements

Duplicate the closest named Flex Panel in `RoomUI`, change the contained object's instance properties in the Inspector, and position the panel on the 1366 x 768 canvas. Add a small action branch in `UI_ButtonActivate()` only when the new element introduces new behavior. Dialogue text and choices occupy the same placed area and are shown at different stages. The three choice panels are fixed for this prototype; the parser rejects a fourth raw choice. Change `dialogue_choice_limit`, validation, and panel count together when expanding later.

The delivered dialogue has three visible choice components and the hotbar has three visible item components. Inventory remains unlimited because the previous/next buttons page through additional unique item IDs.

Dialogue uses a runtime Arial 24 font for now; it is created on startup and is not an editor font asset. English characters 32–126 are covered. For Chinese dialogue, create a GameMaker font resource with the required Chinese glyph range and replace the `dialogue_font` initialization in `obj_game_manager`. This is also the remaining font workflow limitation.
