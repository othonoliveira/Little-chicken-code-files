# The Crucible: selected code

Selected GDScript files from **The Crucible**, a 2D top-down action game made in **Godot** for **Pirate Software Game Jam 15** (2024). I was the sole programmer.

- Play it and see my other games: https://ggurthang.itch.io
- Engine: Godot, language: GDScript

This repository holds the scripts that show how I structure gameplay code: the player controller and a boss fight built on a small state machine. It is not the full project.

## Files

| File | What it does |
| --- | --- |
| `player.gd` | Player controller. Movement with acceleration and a speed limit, mouse-aim rotation, animation tree control, melee attack with a toggled hitbox, damage with knockback and a short hurt state, an inventory menu that pauses the game, and item effects (speed, strength, health, weakness). |
| `boss.gd` | Boss controller. Chases the player, drives a health bar through a property setter, takes damage from the player's attack hitbox, and at 12 of 20 health becomes invincible and switches to a summoning phase until the summoned enemies are defeated. At 0 health it switches to the death state. |
| `StateMachine.gd` | Reusable state machine node. Its child nodes are the states, and `change_state(name)` enters the new state, then exits the old one. |
| `Idle.gd`, `Walk.gd`, `Dash.gd`, `Punch.gd` | The boss's states, one script each. Details below. |

## Boss state machine

Each state is its own node and script with `enter()`, `exit()` and `transition()`. A state decides when to leave by calling `change_state()` on the state machine, so the boss's behaviour is spread across small scripts and not one large `if` chain.

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Walk: player enters detection area
    Walk --> Punch: player closer than 100 units
    Punch --> Walk: player farther than 100 units
    Walk --> Dash: timer ends (not summoning, boss alive)
    Dash --> Walk: dash finished
    Walk --> Summoning: set by boss.gd at 12 health
    Walk --> Death: set by boss.gd at 0 health
```

| State | Behaviour | Leaves when |
| --- | --- | --- |
| **Idle** | Waits. A detection area watches for the player. When the player enters, the detection shape is disabled and the boss health bar is shown. | Player enters the area, then goes to Walk. |
| **Walk** | Plays the walk animation and turns the boss's physics processing on so it chases the player. Starts a timer. Turns physics processing off again on exit. | Player is closer than 100 units, goes to Punch. The timer ends and the boss is not summoning and is alive, goes to Dash. |
| **Dash** | Plays the dash animation and tweens the boss to the player's position over 0.8 seconds. | Tween finishes, goes back to Walk. |
| **Punch** | Plays the punch animation. When it finishes, the player takes damage and knockback. | Player is farther than 100 units, goes to Walk. |

`boss.gd` also triggers a **Summoning** state and a **Death** state. Their scripts are not in this repository.

## What I would point a reviewer to

- **`StateMachine.gd` and the four state scripts**: a short example of keeping behaviour in separate state nodes.
- **`boss.gd`**: a phase change (summon, then invincible, then back to chasing) driven by a property setter on `health`.
- **`player.gd`**: movement, combat and inventory in one controller, including pausing the game from the menu.

## Notes

This was built under game jam time limits, so some parts are rough and I would refactor them given more time. For example, the player controller handles input, combat and inventory in one script, and the boss uses a hard-coded summon position.

## Contact

Othon Oliveira, Fortaleza, Brazil
