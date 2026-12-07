# UI guide index

This skill is split by reusable UI responsibility. Read the relevant guide for the surface being changed; use the game feature router for gameplay rules.

| Guide | Responsibility | Project home |
|---|---|---|
| [Design system](design-system.md) | Visual direction, tokens, typography, materials, layout | `features/ui/assets/`, `features/ui/scenes/` |
| [Components](components.md) | Component behavior and composition | `features/ui/scenes/ui/components/`, `hud/`, `dialogs/`, `menus/` |
| [Accessibility and motion](accessibility-motion.md) | Input, contrast, reduced motion, transitions | `features/ui/` |
| [Verification](verification.md) | Visual review workflow and limits | `features/ui/` and game runtime |

Feature ownership: UI scenes, scripts, and assets live under `features/ui/`. Components should be reused there; cross-feature game behavior should be requested through feature APIs/signals rather than moved into the UI.

## Maintenance

Keep durable visual tokens in `design-system.md`, reusable behavior in `components.md`, and accessibility/motion in their own guide. Avoid copying these specifications into individual component notes; link to the appropriate guide instead.
