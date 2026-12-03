# Game feature guide index

These guides split product and implementation rules by the owning project feature. Keep this index and the router in `../SKILL.md` short; update only the guide whose responsibility changed.

| Guide | Owns | Project location |
|---|---|---|
| [Gameplay](gameplay.md) | Session flow and orchestration | `features/gameplay/` |
| [Puzzles](puzzles.md) | Challenge content and acceptance behavior | `features/puzzles/` |
| [World](world.md) | Office, props, and NPC environment | `features/world/` |
| [Tracing](tracing.md) | Queue language and execution trace | `features/tracing/` |
| [Learning](learning.md) | Learning outcomes and evidence policy | `features/learning/` |
| [Player](player.md) | Player controls and interaction | `features/player/` |
| [Feedback](feedback.md) | Comparison and response to attempts | `features/feedback/` |

Progression, profile, and saving are present as feature folders but are outside the current two-challenge demo specification. When those systems enter scope, create focused guides based on their actual implementation and requirements; do not pre-fill speculative rules here.

## Maintenance rules

- A feature guide owns behavior and constraints for that feature, not a full code inventory.
- Link to implementation files and tests in the feature folder; do not mirror their contents.
- Cross-feature decisions belong in the smallest shared guide that genuinely owns them. Keep UI appearance in the separate `between-lines-ui` skill.
- Preserve user-approved product constraints; changes to the demo scope require an explicit product decision.
