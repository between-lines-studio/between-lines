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

Feature scenes belong under that feature's `scenes/` folder. The main entry scene and level scenes belong to `features/gameplay/scenes/`, including `features/gameplay/scenes/levels/`. Keep scene references local to their owning feature where practical. Blender source and shared office-shell geometry variants belong to `features/world/assets/environments/office/`; per-floor Godot material themes belong to `features/world/resources/office/themes/`. Background art behind playable areas, such as the window backdrop, belongs to `features/world/assets/environments/backgrounds/`; its scripts and weather settings stay with the office ones. The gameplay level scenes assemble the shared static components without runtime room-generation logic.

## Script Architecture

Feature-specific GDScript belongs under the owning feature's `scripts/` folder. Put shared behavior under `core/scripts/` only when multiple features need it. Use autoloads sparingly and keep them under `core/scripts/autoload/`.

## Data Architecture

Puzzle examples and definitions belong to `features/puzzles/content/` and `features/puzzles/resources/`. Learning material and progression data belong with their respective features. Shared configuration, definitions, and localization live under `core/data/`. Player save data belongs in Godot's `user://` storage at runtime, not in the repository.

## Testing Architecture

Keep tests with the feature they cover, using `tests/unit/`, `tests/integration/`, or another relevant test grouping inside the feature. Cross-feature gameplay flow tests belong to `features/gameplay/tests/integration/`.

## Build and Deployment

GitHub Actions workflows are under `.github/workflows/`. See the [workflow guide](docs/workflows/) for triggers, validation, build artifacts, and publishing procedures. Keep the guide synchronized when workflow behavior changes.
