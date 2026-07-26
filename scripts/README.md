# GDScript Architecture (`res://scripts/`)

Clean, modular GDScript codebase for PRISM.

## Subdirectory Architecture
- `autoload/`: Global singletons registered in `project.godot` (GameManager, SceneManager, AudioManager, etc.).
- `core/`: Base engine interfaces, core systems, and application lifecycle logic.
- `network/`: Network protocols, packet definitions, and connection handling.
- `player/`: Player controller interfaces and state machine scripts.
- `weapons/`: Weapon logic components and ballistics utilities.
- `ui/`: UI view controllers, HUD widgets, and menu controllers.
- `audio/`: Dynamic audio controllers and sound trigger scripts.
- `game/`: Match rules, round state controllers, and game mode logic.
- `camera/`: 3D camera controllers, spring arm rigs, and camera shake utilities.
- `utilities/`: Helper classes, math functions, object pools, and debug scripts.
- `effects/`: Particle system controllers and VFX triggers.
- `multiplayer/`: State synchronization, lag compensation, and RPC handlers.
- `physics/`: Custom physics queries, collision filtering, and raycast utilities.
- `inventory/`: Item, equipment, and loadout data structures.
- `data/`: Data models and parser utilities.
