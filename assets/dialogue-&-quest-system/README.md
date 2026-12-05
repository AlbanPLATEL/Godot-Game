# Godot Dialogue & Quest System

Branching dialogue and quests for Godot 4. Conversations are graphs of resources
with conditions and effects, quests track their objectives from game events, and
a visual editor lets you build dialogue graphs inside Godot.

![Talking to the alchemist, taking the quest, collecting the flasks and turning them in](docs/demo.gif)

## Features

- **Dialogue graphs as resources.** A `Dialogue` holds `DialogueNode`s; each node
  has a speaker, text, choices, and a next node for linear lines. Save them as
  `.tres` files and edit them in the Inspector or the visual editor.
- **Conditions** decide whether a node or a choice is available: a flag, an item
  count, a quest's state, or several combined with AND or OR.
- **Effects** run when a node is entered or left, or a choice is picked: set a
  flag, give or take items, start or complete a quest, or fire a custom event.
- **Quests with objectives** (`UNAVAILABLE`, `AVAILABLE`, `ACTIVE`, `COMPLETED`,
  `FAILED`), prerequisites, optional objectives, rewards, and auto-complete.
- **Objectives that track themselves.** Tag an objective `item_collected:tonic`
  or `enemy_killed:goblin`, emit the event from your game, and the quest counts it.
- **A global event bus** (`GameEvents`) so combat, pickups and NPCs never need a
  reference to the quest system.
- **Save and load:** both managers have `serialize()` and `deserialize()`, and the
  state survives a round trip through JSON.
- **A visual dialogue editor** (an editor plugin): a "Dialogue" tab with a node
  graph where you add nodes, write lines, add choices, connect them, and validate
  the graph.

## Demo

![The demo room with the alchemist's first line and its three answers](docs/screenshot.png)

The alchemist needs three flasks of swamp tonic. Talk to them, ask what is in it
for you, accept, collect the flasks around the room, and bring them back. The
quest log and your pack are in the top right.

### The visual editor

![The Dialogue tab in the Godot editor, showing the alchemist's offer as a graph of three nodes](docs/editor.png)

Double-click any `Dialogue` resource (for example
`data/dialogues/alchemist_offer.tres`) and it opens in the **Dialogue** tab at the
top of the editor.

## Requirements

- Godot **4.7** or later, standard build (GDScript only, no .NET needed).
- Tested on **Godot 4.7.2 stable** on Windows, including the editor plugin.
  Earlier 4.x versions are untested.
- Uses the Compatibility renderer, so it runs on older GPUs too.

## Installation

Clone the repository:

```bash
git clone https://github.com/CodingQuests/godot-dialogue-quest-system.git
```

Or download it with **Code > Download ZIP** and unzip it.

Then open Godot, click **Import**, pick the `project.godot` file inside the folder,
and click **Import & Edit**. The editor plugin is already enabled.

## Quick Start

1. Press **F5**.
2. Walk to the alchemist with **WASD** and press **E** to talk.
3. Pick answers with **1**, **2** or **3**. **E** or **Space** continues a line that
   has no answers.
4. Accept the quest, collect the three green flasks, and talk to the alchemist
   again to turn them in.

## How It Works

### Three autoloads

| Autoload | Job |
|---|---|
| `GameEvents` | A signal bus: `enemy_killed`, `item_collected`, `area_entered`, `npc_talked_to`, `custom_event`, quest and dialogue events |
| `DialogueManager` | Walks a dialogue graph, checks conditions, runs effects, keeps flags |
| `QuestManager` | Quest states, objective progress, rewards, prerequisites |

The demo adds a fourth, `Inventory`, which conditions and effects use for item
counts. Replace it with your own inventory; it only needs `get_item_count()`,
`add_item()` and `remove_item()`.

### A conversation

```gdscript
DialogueManager.register_dialogue(load("res://data/dialogues/alchemist_offer.tres"))
DialogueManager.start_dialogue_by_id(&"alchemist_offer", self)
```

Your UI listens to `DialogueManager.dialogue_node_entered(node)`, shows
`node.speaker` and `node.text`, and lists `DialogueManager.get_available_choices()`.
When the player picks one, call `DialogueManager.select_choice(index)`; for a line
with no choices, call `DialogueManager.advance()`. `demo/dialogue_box.gd` is a
complete example in about 50 lines.

Choices whose conditions fail are left out, so the same node can offer
"Here are your three flasks." only when the player actually has three.

### A quest

```gdscript
QuestManager.register_quest(load("res://data/quests/swamp_tonic.tres"))
QuestManager.update_quest_availability()   # no prerequisites, so AVAILABLE
QuestManager.start_quest(&"swamp_tonic")   # or let a StartQuestEffect do it
```

The objective is tagged `item_collected:tonic`. When a flask is picked up, the
pickup reports it to the event bus and the quest does the rest:

```gdscript
GameEvents.emit_item_collected(&"tonic", 1)
```

### Choosing a conversation by quest state

The NPC picks one of three small dialogues from the quest's state: the offer, the
"any luck?" while you are on it, and a thank-you afterwards. That keeps every
graph short and easy to read.

## Project Structure

```
project.godot                         Project file, autoloads, input, the enabled plugin
core/autoloads/game_events.gd         The event bus
core/autoloads/dialogue_manager.gd    Dialogue playback, flags, save data
core/autoloads/quest_manager.gd       Quest states, objectives, rewards, save data
core/resources/dialogue/              Dialogue, DialogueNode, DialogueChoice
core/resources/quest/                 Quest, QuestObjective
core/resources/conditions/            Flag, HasItem, QuestState, Compound (AND/OR)
core/resources/effects/               SetFlag, GiveItem, TakeItem, StartQuest, CompleteQuest, TriggerEvent
core/runtime/dialogue_runtime_context.gd  What conditions and effects can reach
addons/dialogue_quest_editor/         The visual dialogue editor (editor only)
data/dialogues/                       The alchemist's three dialogues
data/quests/                          The swamp tonic quest
demo/                                 Demo only: room, player, NPC, flasks, dialogue box, quest log
assets/kenney_tiny-dungeon/           Kenney Tiny Dungeon sprites (CC0) and their license
```

## Using It In Your Own Game

1. Copy `core/` into your project. Copy `addons/dialogue_quest_editor/` too if you
   want the visual editor, and enable it in Project > Project Settings > Plugins.
2. Add the three autoloads with these exact names: `GameEvents`
   (`core/autoloads/game_events.gd`), `DialogueManager` and `QuestManager`.
3. If you want item conditions and effects, make sure a node with
   `get_item_count()`, `add_item()` and `remove_item()` is at `/root/Inventory`.
4. Make dialogues and quests: in the FileSystem dock, **New Resource**, pick
   `Dialogue` or `Quest`, and save. Register them at startup.
5. Emit game events from your gameplay (`GameEvents.emit_enemy_killed(...)`,
   `emit_item_collected(...)`, `emit_area_entered(...)`), and write a dialogue box
   that listens to `DialogueManager` (copy `demo/dialogue_box.gd` to start).

To save, store `DialogueManager.serialize()` and `QuestManager.serialize()` with
the rest of your save data, and pass them back to `deserialize()` on load.

## Customizing It

- **New conditions:** extend `DialogueCondition` and override `evaluate(context)`.
- **New effects:** extend `DialogueEffect` and override `execute(context)`.
  `CompleteQuestEffect` and `TakeItemEffect` are short examples.
- **New tracked events:** emit `GameEvents.custom_event.emit(&"fish_caught", {"fish": &"trout"})`
  and tag an objective `fish_caught:trout`.
- **Quests that finish themselves:** leave `auto_complete` on and the quest
  completes the moment its last required objective is done.

## Known Limitations

- The visual editor edits dialogues, not quests. Make quests in the Inspector.
- In the visual editor, the Conditions and Effects buttons open the node in the
  Inspector rather than editing inline.
- Starting a dialogue checks only its entry node's conditions. To branch on game
  state at the start, pick the dialogue in your NPC script (as the demo does) or
  use choices with conditions.
- Flags are booleans only.
- The demo's `Inventory` is a deliberately tiny id-to-count dictionary.
- Tested on Godot 4.7.2 on Windows only.

## License

MIT for the code. See [LICENSE](LICENSE).

## Third-Party Assets

The alchemist, knight and flask sprites are from
[Tiny Dungeon](https://kenney.nl/assets/tiny-dungeon) by Kenney, released under
CC0 1.0. Details in [THIRD_PARTY_ASSETS.md](THIRD_PARTY_ASSETS.md), and the pack's
original license is in `assets/kenney_tiny-dungeon/License.txt`.

## Learn How It Works

Want to understand how this works instead of just copying it?

CodingQuests teaches you how to build systems like this step by step in Godot,
with interactive lessons and real projects.

- **[Dialogue & Quest System](https://codingquests.io/quests/dialogue-and-quests?utm_source=github&utm_medium=resource&utm_campaign=godot_dialogue_quest_system)**
  builds this system lesson by lesson: branching dialogue with conditional
  choices, conditions and effects, the runtime that walks the graph, and
  event-driven quest tracking. The first 4 lessons are free with a free
  account, and the first 2 need no account at all.

## More Free Godot Resources from CodingQuests

Other free, MIT-licensed Godot 4 projects that work well next to this one:

- **[Inventory System](https://github.com/CodingQuests/godot-inventory-system)**: A slot inventory with stacking, drag and drop, tooltips, item use and save data.
- **[Save System](https://github.com/CodingQuests/godot-save-system)**: Save slots where picked-up items stay picked up and opened chests stay open.
- **[Stats and Leveling](https://github.com/CodingQuests/godot-stats-leveling)**: Health and mana pools, attributes, modifiers tagged by source, an XP curve and stat points.
- **[Menu System](https://github.com/CodingQuests/godot-menu-system)**: Main, pause and options menus with saved settings, fade transitions and gamepad support.

All twelve are listed on the [CodingQuests GitHub profile](https://github.com/CodingQuests).

Made by [CodingQuests](https://codingquests.io/?utm_source=github&utm_medium=resource&utm_campaign=godot_dialogue_quest_system).
