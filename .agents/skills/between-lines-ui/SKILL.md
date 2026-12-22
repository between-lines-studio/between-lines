---
name: between-lines-ui
description: "Design and implement the original cardboard-office UI for BETWEEN LINES in Godot. Routes work to focused guides for design tokens, components, accessibility, and visual verification."
---

# BETWEEN LINES — UI Skill Router

For UI asset export, import settings, `TextureRect`, `NinePatchRect`, sprite sheets, and scene preview, read `between-lines-asset-pipeline/references/asset-production.md` and `between-lines-asset-pipeline/references/godot-integration.md`.

Use this skill for visual interface work in BETWEEN LINES: HUDs, sidebars, cards, speech bubbles, stamps, menus, feedback presentation, and accessibility. Read the focused guide that matches the change; consult `between-lines-game-demo` for gameplay rules and feature ownership. For broader visual consistency, read `between-lines-art-direction`; for new or revised UI media, also use `between-lines-asset-pipeline`.

## UI guides

- [Guide index](guides/README.md) — where UI standards live and how they map to project features.
- [Design system](guides/design-system.md) — visual intent, tokens, contrast, typography, materials, and layout.
- [Components](guides/components.md) — reusable component behavior and composition.
- [Accessibility and motion](guides/accessibility-motion.md) — keyboard/controller access, focus, reduced motion, and copy.
- [Verification](guides/verification.md) — Godot screenshots and visual review.

## Project ownership

UI scenes, scripts, and assets belong under `features/ui/`. Keep reusable UI there. Do not move gameplay logic, 3D world layout, execution semantics, or challenge data into UI code. Prefer shared component helpers over copy-pasted styling.

## Godot conventions

Use Godot 4.7 syntax. Explicitly type values read from Variants or Dictionaries; use `lerpf()`, `absf()`, and `maxf()`. Do not use implicit string concatenation, add `class_name` to autoloads, or change the GL Compatibility renderer. Avoid project setting changes without explaining the reason.
