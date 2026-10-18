# Dialogue integration

The current `SpriteExampleRoom` contains Thea, Jacob, Lily, and Ethan. The two
dialogue demo NPCs and their demo branches have been removed from the project.

## Controls and flow

- Approach a character and press `E` to talk.
- Use `W`/`S` or Up/Down to select an option; press `E` or Enter to confirm.
- Press Escape to leave at any point. The fourth `[Leave Conversation]` entry
  closes a question menu without speaking a line.
- `[Back to questions]` returns directly to the options; the opening line does
  not repeat. After leaving Lily or Ethan's first conversation, later visits
  use their passive line until their patient's outcome is recorded.

The prose for Lily and Ethan follows [the team's prototype dialogue document](https://docs.google.com/document/d/1YAju3ViS2nMNzMgkxq2agfHoPHggw0JTaObwSwaICBs/edit).
Thea and Jacob use the formal text already in `dialogue_database.gml`.
Player actions are `DialogueAction` values; spoken responses remain strings.

## Patient state hook

When a treatment system determines an outcome, call exactly one of:

```gml
dialogue_set_patient_outcome("maya", "lived");
dialogue_set_patient_outcome("maya", "died");
dialogue_set_patient_outcome("caleb", "lived");
dialogue_set_patient_outcome("caleb", "died");
```

The next interaction with Lily or Ethan starts the appropriate result sequence.
Once the last line finishes, later interactions use the corresponding passive
line. `dialogue_get_patient_outcome("maya")` and
`dialogue_get_patient_outcome("caleb")` return `"unknown"`, `"lived"`, or
`"died"`. Call `dialogue_story_reset()` when a new game starts.

The treatment and patient objects are not present in this branch, so no current
gameplay action sets these outcomes yet. No branch has been merged.
