# PRISM - Premium Mobile Multiplayer Game Engine Foundation

**PRISM** is a high-performance 3D mobile multiplayer game architecture built in **Godot 4.7.x** using **GDScript**, targeting **Android First** with a **3D Mobile Renderer** targeting a stable 60 FPS.

This repository contains the complete professional project architecture, autoload manager foundation, boot pipeline, loading sequence, and directory infrastructure for PRISM.

---

## Architectural Principles
- **Clean Architecture & Single Responsibility**: Decoupled systems communicating cleanly via signals.
- **Data-Driven & Modular**: Dynamic resource loading and modular configurations without magic numbers or hardcoded paths.
- **Android First & 3D Mobile Optimized**: Configured for ASTC/ETC2 VRAM texture compression, 60 FPS cap, and mobile viewport stretching.

---

## Engine & Project Configuration

- **Engine**: Godot 4.7.x
- **Language**: GDScript
- **Rendering**: 3D Mobile Renderer (`rendering_method="mobile"`)
- **Display Target**: 1280x720 (Canvas Items stretch, Landscape orientation)
- **Target Performance**: 60 FPS (`physics_ticks_per_second=60`, `max_fps=60`)

---

## Registered Input Map Actions

The project pre-registers standard input actions mapped for touch and keyboard/mouse:
- `move_forward`, `move_backward`, `move_left`, `move_right`
- `jump`, `crouch`, `sprint`
- `fire`, `reload`, `grenade`, `aim`
- `weapon_next`, `weapon_previous`
- `pause`, `interact`

---

## Autoload Managers

1. **`GameManager`** (`res://scripts/autoload/GameManager.gd`): Core state machine (`BOOT`, `MAIN_MENU`, `LOBBY`, `LOADING`, `IN_GAME`, `PAUSED`) and lifecycle coordinator.
2. **`SceneManager`** (`res://scripts/autoload/SceneManager.gd`): Non-blocking threaded scene transition and loading screen manager.
3. **`AudioManager`** (`res://scripts/autoload/AudioManager.gd`): Audio bus channel manager (`Master`, `Music`, `SFX`, `Voice`) and sound pool controller.
4. **`SettingsManager`** (`res://scripts/autoload/SettingsManager.gd`): Persistent user configuration manager (`user://settings.cfg`).
5. **`NetworkManager`** (`res://scripts/autoload/NetworkManager.gd`): Multiplayer peer architecture wrapper (ENet/WebRTC foundation).
6. **`SaveManager`** (`res://scripts/autoload/SaveManager.gd`): File persistence and state serialization controller (`user://save/`).
7. **`UIManager`** (`res://scripts/autoload/UIManager.gd`): Centralized UI canvas layer manager and modal dialog stack handler.
8. **`InputManager`** (`res://scripts/autoload/InputManager.gd`): Touch joystick & input mapping abstraction layer.
9. **`ResourceManager`** (`res://scripts/autoload/ResourceManager.gd`): Async resource preloader, memory cache manager, and asset lifecycle coordinator.

---

## Core Scenes

- **Boot Scene** (`res://scenes/boot/Boot.tscn`): Project entry point. Sequentially bootstraps all managers, verifies persistent configurations, preloads assets, and launches Main Scene.
- **Main Scene** (`res://scenes/main/Main.tscn`): Primary application shell container.
- **Loading Scene** (`res://scenes/loading/Loading.tscn`): Generic loading UI supporting progress bars, rotating tips, and animated visual feedback.

---

## Project Structure

```
res://
  assets/
    audio/ (music/, sfx/, voice/)
    fonts/
    icons/
    materials/
    models/ (characters/, weapons/, props/, vehicles/)
    textures/
    ui/
    animations/
    maps/
  config/
  docs/
  addons/
  resources/
  save/
  scripts/
    autoload/
    core/
    network/
    player/
    weapons/
    ui/
    audio/
    game/
    camera/
    utilities/
    effects/
    multiplayer/
    physics/
    inventory/
    data/
  scenes/
    boot/
    main/
    lobby/
    player/
    maps/
    ui/
    loading/
    settings/
    multiplayer/
  materials/
  shaders/
  themes/
```
