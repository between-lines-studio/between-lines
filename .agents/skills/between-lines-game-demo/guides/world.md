# World feature

**Project home:** `features/world/` for office scenes, environment assets, objects, and NPCs. This guide owns space and environmental behavior. UI components are governed by the separate UI skill.

## Office composition

When the active world scene exists, the compact office reference is about 14 × 9 m. It is intentionally dense while keeping important routes readable. Treat the scene currently present in the checkout as authoritative when these references conflict with it.

- Back wall: windows, clock, ByteWorks sign, supply shelf, filing cabinet, Big Printer, water cooler, Director's glass office and rug.
- Work Queue rail: approximately x -5.2 to 2.0 at z -2.3; 11 slots; Pip works left to right.
- Variable board near (3.9, -1.9), RUN control near (2.6, -0.35), Pip's desk near (4.35, 0.15).
- Cowork desks in the middle; mailroom on the left; IN and OUT doors at opposite sides.
- Challenge cards occupy the established 17 card spots; preserve access to every active card.
- Navigation uses AStarGrid2D with 0.25 m cells and 0.27 m obstacle inflation. Keep corridors behind the rail, between the variable board and Pip's desk, and around table approach points walkable.
- Camera follows the player/action; C toggles the whole-office view (distance 23.5).

Treat these coordinates as current layout references, not permission to create a new layout system. Inspect the actual scene before changing them.

## Character behavior

The Operations Manager and Pip are layered cardboard cards (see the characters skill pipeline page); the rest are flat paper-doll cards until they are converted. Existing character helpers support walking, path walking, posing, facing, and hold-point placement. Keep NPCs acting like office workers; they do background work during setup. Program-driven tasks must be triggered by execution events, never by a hard-coded desired outcome.

### Random background coworkers

`features/world/scenes/npcs/random_coworker.tscn` is a mix-and-match coworker for unnamed background staff; named characters keep their own models. Place it as often as needed and edit it on its root node. It is visual only, so never use one as evidence or as part of a challenge.

- Styles, colours, weights and avoided combinations are data in `features/world/resources/characters/coworker_catalogue.tres`. The drawing rules and the steps for adding a style are in `features/world/assets/characters/npcs/parts/README.md`.
- Coworkers in the same 3D world are cast together so that they differ. Choices made in the Inspector win over every rule, and a look seed keeps a look between runs.
- Part SVGs must be imported as "Keep File (exported as is)", or they are missing from exported games.
- Open `random_coworker_preview.tscn` to check changes: R re-rolls, W walks.

## World rules

- Keep corridors and interaction approach points reachable after furniture/card placement changes.
- Cards and props should remain legible and discoverable without cluttering routes.
- Do not introduce external assets or copy another game's visual identity.
- Keep environment behavior in this feature; shared procedural rendering helpers belong where the project already centralizes them.
- When adding a visual shader to a world scene, preserve the warm office palette and existing readability. Use effects for a clear world purpose such as grounded soft shadows, warm lamp pools, or window sky/weather layers; keep scene-wide grading scoped to authored story moments and inspect the result through both follow and overview cameras.

## Change checklist

Inspect the relevant world scene/script first. For layout changes, validate navigation and inspect both follow-camera and overview captures. Coordinate with puzzle content when changing evidence or card placement.
