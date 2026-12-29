[![The Ones We Reach by Team Charisma](https://img.itch.zone/aW1nLzMzNDgwNDQ1LnBuZw==/original/CO3kHa.png)](https://arctex.itch.io/the-ones-we-reach)

# The Ones We Reach

[**Download for Windows**](https://arctex.itch.io/the-ones-we-reach) · [Watch the video](https://www.youtube.com/watch?v=ODwNgyR69yg) · [Team contributions](#team-contributions) · [Run from source](#run-from-source)

Lily is waiting outside a damaged apartment building. She wants to know if her daughter Maya is safe. What you can tell her depends on which doors you opened first.

You’re an emergency responder with **six minutes** to search three floors and care for five patients. Box breathing can steady your hands, but the shift clock keeps running. At the end of your shift, you hear what happened to everyone, including the people you never met.

**Team Charisma** · University of Utah, GAMES 3720 · Fall 2026 · GameMaker / GML

## Playing the game

Download and extract `The Ones We Reach.zip` from [itch.io](https://arctex.itch.io/the-ones-we-reach), then run `new_blank.exe`. Select **Play** to practice with Tina. The shift clock starts after practice.

| Action | Controls |
| --- | --- |
| Move | WASD or arrow keys |
| Talk, examine a patient or pick up supplies | Move close and left-click the highlighted person or object |
| Check tasks | Tab |
| Steady your breathing | Press B, then match keys 1–4 to the moving dot |
| Treat a patient | Follow the prompts to pack a wound, time compressions or tighten a tourniquet |

## Team contributions

### Engineering

**[Arctexx](https://github.com/Arctexx) · Engineer and audio designer**

Built the stress and breakdown systems, the gauze minigame and the adaptive audio system. Layered footsteps, ambient sounds and a rising pulse to make the responder’s stress audible. Integrated doors, room transitions and camera effects.

**[dripluv](https://github.com/dripluv) · Gameplay engineer**

Built the tourniquet, CPR and box breathing minigames, along with the inventory system and interactive tutorial. Added individual rescue deadlines and connected patient outcomes to evacuation, family dialogue, tasks and the end-of-shift debrief.

**[lelejiqiren](https://github.com/lelejiqiren) · Engineer**

Prototyped player movement, interaction and dialogue, and helped integrate early tilesets and environment art. Built the patient framework, the patient catalog and the rules for starting and resolving treatments. Implemented the shift timer and debrief, which pairs each patient’s outcome with a family member’s reaction.

### Art and design

**[T3289432u](https://github.com/T3289432u) · Lead artist**

Created character sprites, injured and rescued patient artwork, apartment tiles and furniture. Drew the separate strap pieces, wound animation and rotating rod for the tourniquet interaction, along with the breathing poses and family reaction animations.

**[TypeAPeriod](https://github.com/TypeAPeriod) · Secondary artist**

Created the game logo, UI panel, buttons, timer and stress icons. Wrote the section of the game design document on how sound, visual cues and limited choices help players understand the responder’s perspective.

**[heron-crofts](https://github.com/heron-crofts) · Narrative designer**

Wrote and implemented branching dialogue, patient examinations, family reactions and the end-of-shift conversations. Defined how individual patients respond to treatment, placed residents and dressed the apartments, and tuned how choices affect stress.

**[AidenMichaelRupe](https://github.com/AidenMichaelRupe) · Level designer**

Blocked out the tutorial and early levels, revised the apartment layout and built the third-floor hallway and apartments 301 and 302.

**[Baixiaozey](https://github.com/Baixiaozey) · Level prototyping**

Built an early layout for Room 2 in GameMaker, with separate tile layers for the floors and walls.

## What can you tell Lily?

<details>
<summary>Follow Maya’s story through the code (spoilers)</summary>

Maya’s condition can change before you enter her room. The game tracks what happened separately from what you know.

| Order of events | What the player sees |
| --- | --- |
| Meet Lily first | She asks you to find Maya. Her request appears on the clipboard. |
| Save Maya before meeting Lily | Maya moves to the ambulance when you leave her room. The task to tell Lily appears only after you meet her. |
| Maya dies before you find her | No notification gives away the outcome. Finding her lets you tell Lily. If you never reach Maya, you learn what happened at the debrief. |

In the [patient system](scripts/patient_system/patient_system.gml), `patient_get_outcome()` returns Maya’s actual condition. Dialogue and tasks use `patient_known_outcome()`, which returns `unknown` for an undiscovered death. The [debrief](scripts/shift_flow/shift_flow.gml) applies any deferred stress when that patient’s report opens. The `outcome_stress_applied` flag prevents the game from counting the same loss twice.

</details>

## Run from source

1. Clone or download this repository. Keep the project folders together.
2. Open [The Ones We Reach.yyp](The%20Ones%20We%20Reach.yyp) in GameMaker. The project records IDE version `2026.1.0.27`.
3. Choose **Windows (VM)** and run the project. It opens in `rm_main_menu`. The project was compiled with runtime `2026.0.0.23`.

## Music credit

[**Forget Me Not**](https://opengameart.org/content/forget-me-not) by **Kistol** plays during the box breathing minigame. The track is available under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).
