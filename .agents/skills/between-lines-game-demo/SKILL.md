---
name: "between-lines-game-demo"
description: "Use for BETWEEN LINES game work. Routes implementation tasks to concise feature guides for gameplay, puzzles, world, tracing, learning, player controls, and feedback."
---

# BETWEEN LINES — Game Feature Router

Use this skill for work on the Godot 4.7 BETWEEN LINES project. Read only the feature guide needed for the task; use the UI skill for visual interface work. For environment art or world props, also use `between-lines-world-assets` and `between-lines-art-direction`.

## Product invariants

- Students reverse-engineer a program from office evidence, assemble it as Work Queue cards, run it, and compare observable outcomes.
- The office is the program; staff behavior is driven by the constrained interpreter.
- Preserve the short demo scope of exactly two challenges. Do not add free-form code execution, answer-giving hints, timers, heavy scoring, or external assets without an explicit product decision.
- Wrong attempts should reveal a useful first divergence through visible behavior, not a lecture.
- Use Godot 4.7 / typed GDScript. Prefer feature-owned implementation and tests; shared systems belong in `core/` only when multiple features depend on them.

## Feature guide map

| Project feature | Guide | Use for |
|---|---|---|
| `features/gameplay/` | [gameplay](guides/gameplay.md) | Main loop, run lifecycle, scene orchestration |
| `features/puzzles/` | [puzzles](guides/puzzles.md) | Challenge definitions, cards, evidence, target behavior |
| `features/world/` | [world](guides/world.md) | Office layout, props, NPCs, navigation |
| `features/tracing/` | [tracing](guides/tracing.md) | Queue compilation, interpreter, runtime trace |
| `features/learning/` | [learning](guides/learning.md) | Learning intent, evidence, scaffolding boundaries |
| `features/player/` | [player](guides/player.md) | Player movement and interaction affordances |
| `features/feedback/` | [feedback](guides/feedback.md) | Outcome comparison and correction feedback |

Feature ownership overview and extension rules: [README](guides/README.md).

## Shared technical rules

- Use `lerpf()`, `absf()`, `maxf()`; explicitly type values read from Variants or Dictionaries.
- Do not implicitly concatenate strings, add `class_name` to autoloads, or change the GL Compatibility renderer.
- Do not modify project settings without explaining why. Keep implementation and tests with their feature where practical.
- Update the matching feature guide when a durable architecture or product invariant changes; avoid copying detailed implementation notes into this router.

## Verification

Follow the relevant feature guide and the UI skill's visual verification when UI changes. For end-to-end game changes, run the project's Godot validation/playthrough workflow with the installed full Godot binary and inspect generated screenshots. Report only checks actually performed.
