# Between Lines - Technical Architecture

## Overview

The project uses a feature-based layout. Each feature owns its scenes, scripts, assets, content, resources, and tests where applicable. This keeps changes and their related tests close to the behavior they support.

The project remains a structural scaffold for the playable game loop, with static room-shell models for the campaign floors. Most other feature files are purpose notes; game scenes and logic can be added inside the corresponding feature folders as they are implemented.

## Technology Stack

- Godot 4.x and GDScript
- GUT for automated tests
- Python for development and validation tools
- GitHub Actions for CI/CD

## Directory Responsibilities

| Directory | Responsibility |
| --- | --- |
| `features/` | Feature-owned game content and implementation. Each feature may contain `scenes/`, `scripts/`, `assets/`, `content/`, `resources/`, and `tests/`. |
| `features/gameplay/` | Main entry and level scenes, plus gameplay flow integration tests. |
| `features/player/` | Player scenes, behavior, and character assets. |
| `features/world/` | Office environment, NPCs, world objects, and their behavior and resources. |
| `features/puzzles/` | Puzzle scenes, puzzle definitions, language examples, validation, and puzzle tests. |
| `features/tracing/` | Code trace state and execution visualization. |
| `features/feedback/` | Feedback shown for player predictions and answers. |
| `features/learning/` | Concepts, glossary, hints, lesson cards, and learning support. |
| `features/progression/` | Progression rules, content, resources, and tests. |
| `features/profile/` | Player profile and profile tests. |
| `features/saving/` | Save and load behavior and integration tests. |
| `features/ui/` | Menus, HUD, dialogs, reusable UI components, and UI assets. |
| `core/` | Cross-feature scripts and shared project data, including autoloads. |
| `shared/` | Media assets reused by multiple features, such as audio, animation, materials, and particles. |
| `tools/` | Development and validation utilities. |
| `docs/` | Project and technical documentation. |

Feature folders retain useful internal groupings such as `scenes/`, `scripts/`, and `tests/`; the top-level organization is by feature rather than by file type.

## Scene Architecture

| What | Where |
| --- | --- |
| Feature scenes | that feature's `scenes/` folder |
| Main entry scene and level scenes | `features/gameplay/scenes/`, with the levels in `features/gameplay/scenes/levels/` |
| Blender source and shared office-shell geometry variants | `features/world/assets/environments/office/` |
| Per-floor Godot material themes | `features/world/resources/office/themes/` |
| Background art behind playable areas, such as the window backdrop | `features/world/assets/environments/backgrounds/`; its scripts and weather settings stay with the office ones |
| Shared office scenes that every floor repeats, such as the room shell variants and the per-weather lighting | `features/world/scenes/office/` |

| Rule | |
| --- | --- |
| Scene references | keep them local to their owning feature where practical |
| Level scenes | place the shared office scenes and set only their own text, theme and lighting changes, without runtime room-generation logic |

## Script Architecture

| What | Where |
| --- | --- |
| Feature-specific GDScript | the owning feature's `scripts/` folder |
| Shared behavior | `core/scripts/`, only when multiple features need it |
| Autoloads | `core/scripts/autoload/`; use them sparingly |

## Data Architecture

| What | Where |
| --- | --- |
| Puzzle examples and definitions | `features/puzzles/content/` and `features/puzzles/resources/` |
| Learning material and progression data | with their respective features |
| Shared configuration, definitions, and localization | `core/data/` |
| Player save data | Godot's `user://` storage at runtime, not the repository |

## Testing Architecture

| What | Where |
| --- | --- |
| Feature tests | with the feature they cover, in `tests/unit/`, `tests/integration/`, or another relevant grouping inside the feature |
| Cross-feature gameplay flow tests | `features/gameplay/tests/integration/` |

## Build and Deployment

GitHub Actions workflows are under `.github/workflows/`. See the [workflow guide](docs/workflows/) for triggers, validation, build artifacts, and publishing procedures. Keep the guide synchronized when workflow behavior changes.
