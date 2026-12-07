# Player feature

**Project home:** `features/player/` for the player scene, assets, and control scripts. This guide owns movement and interaction affordances; gameplay owns session sequencing.

## Player role

The Operations Manager walks the office, inspects evidence, picks up and clips task cards, and starts or controls a run through the established affordances.

## Interaction contract

- E picks up or interacts with the focused nearby object; Q drops a carried card.
- Keep the currently relevant interaction clear and reachable, including queue placement and removal.
- Disable or explain interactions that cannot happen during execution; do not silently accept a misleading action.
- Preserve camera/action framing and walkable routes when controls or player movement change.

## Change checklist

Keep input handling and player movement in this feature. Send semantic signals/requests to gameplay or world systems rather than coupling movement code to challenge outcomes. Check keyboard reachability and interaction prompts; coordinate visual prompt styling with the UI skill.
