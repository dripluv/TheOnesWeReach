# Dialogue Format Guide

Dialogue files are ordinary UTF-8 text files under `datafiles/characters/<character_id>/dialogue.dialogue`. Use lowercase IDs with underscores and no spaces. Writers do not write GML or GameMaker asset names.

## Nodes and text

Start every node with `::` followed by its unique ID. Put the semantic speaker ID on the next non-empty line with a colon. Text can use multiple lines.

```text
:: test_npc_intro
test_npc:
This text appears in the dialogue box.
It can continue on another line.
```

Blank lines and lines beginning with `#` are ignored.

## Choices and branches

A choice begins with `*` and ends with `-> destination_id`. Use `END` to complete the active character conversation, or `CANCEL` to leave without completing it.

```text
* Ask a question. -> answer_node
* Leave. -> END
```

A node without choices can continue directly:

```text
-> another_node
```

When its destination is `END` or `CANCEL`, the UI shows a Close button. Completion happens when this button is clicked, not upon entering the terminal node. If every choice is unavailable, Close cancels without completion.

The box reveals about 30 characters per second. Space, Enter, the text area, or its button completes the current page; the next press advances a page or opens choices. Choices appear only after the last page and are selected by mouse. Space/Enter never auto-select. Long text is wrapped and paginated before reveal. A node supports at most three raw choices; a fourth rejects the file with its node and line context. The reveal progress is temporary and is not part of debug snapshots.

## Conditions

Put one supported condition in square brackets immediately after `*`. Choices whose condition is false are hidden.

```text
* [has:field_kit] Use the field kit. -> use_kit
* [flag:test_npc_helped] Mention the earlier test. -> followup
* [!flag:door_open] Ask about the door. -> door_question
* [stress<50] Take a breath. -> calm
* [stress<=50] Stay calm. -> calm
* [stress>50] Admit the pressure. -> pressure
* [stress>=50] Ask for support. -> support
```

Also supported: `event:name`, `!event:name`, `done:entry_id`, `!done:entry_id`, and qualified `done:character_id/entry_id` (including its negation). Local done references use the owning character library, not the current speaker. Unknown done references are rejected. These are the only supported condition forms. There is no general expression language.

## Approved actions

Actions begin with `@`. They execute on every entry into their node, before that node's choices are evaluated.

```text
@stress +5
@stress -5
@set test_npc_helped true
@set test_npc_helped false
@give field_kit
@take field_kit
@event prototype_conversation
```

Actions can only call the approved game APIs. Never write GameMaker variables, object names, assignment expressions, or code in a dialogue file.

## Complete example

```text
:: greeting
test_npc:
This is a small test conversation.

* Help. -> helped
* Leave. -> END

:: helped
test_npc:
Thank you.
@set helped_once true
@stress -5
-> END
```

## Common errors

- Reusing a node ID in the same file
- Referring to a destination node that does not exist
- Omitting `->` from a choice
- Using a speaker or item ID that is absent from programmer-owned definitions
- Misspelling an action or condition
- Writing an empty node or speaker

In development mode, validation reports the file, node, line, and problem in the GameMaker output log. A file with validation errors is rejected safely rather than opened at runtime.

## Character selection and packaging

See CHARACTER_WORKFLOW_ZH.md for the complete authoring and Room Editor workflow. Character
configurations select among entry nodes by ordered conditions and completion history. All conditions
in a character entry must pass; each choice still accepts only one condition. A repeatable unconditional
entry belongs last. `END` and `CANCEL` are reserved node IDs. Actions are not rolled back on cancellation.
Register the character.json path in characters/manifest.json and register both configuration and dialogue
files in Included Files. GameMaker sprite names appear only in character JSON, never narrative text.
The demo uses English because the default font does not guarantee Chinese glyphs.
