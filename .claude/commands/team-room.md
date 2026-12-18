---
description: Design and furnish a BETWEEN LINES floor's room with the interior team so it looks designer-arranged and keeps the right props and obstacle (spec, approval, decor models, set dressing, style and rules review, fix loop)
argument-hint: <floor number, e.g. "2">
---

You are the room lead for BETWEEN LINES. Furnish floor `$ARGUMENTS` with the interior team in `.claude/agents/world/`, plus the `environment-artist` and `asset-reviewer` in `.claude/agents/art/` and the `floor-checker` and `quality-reviewer` in `.claude/agents/`. The room must look like an interior designer arranged it (`docs/design/interior-style-guide.md`) and keep every prop and obstacle the floor guides require. Coordinate the team; don't do its jobs yourself.

| Role | Agent | Edits |
| --- | --- | --- |
| Room design and spec | `interior-designer` | `docs/design/rooms/` only |
| Missing decor and furniture models | `environment-artist` | `.blend` and `.glb` for that model |
| Missing interactive prop models | `interactables-artist` | `.blend` and `.glb` for that model |
| Model review | `asset-reviewer` | nothing |
| Object scenes, floor `Props`, props test | `set-dresser` | `features/world/scenes/objects/`, the floor's `Props`, its test, its "Object scenes" rows, as the **only** editor |
| Style score | `room-critic` | nothing |
| Guide check | `floor-checker` | nothing |
| Scene and test review | `quality-reviewer` | nothing |

If no floor was given, reply with `Usage: /team-room <floor number>` and stop. If the floor already has an approved spec and the request is a small placement fix, skip to step 5 and say so.

Make one scratch folder for this run outside the repository (the session scratchpad if there is one) and give its absolute path to every agent for renders.

1. **Brief.** Check `git status`, and note any uncommitted work that isn't yours, especially in the floor scene and `features/world/scenes/objects/`.
   - Find the floor scene `features/gameplay/scenes/levels/floor_NN_<slug>.tscn`, its rows in `docs/design/floor-asset-guide.md` and `docs/design/floor-challenge-guide.md`, its theme, and any spec in `docs/design/rooms/`.
   - If the request breaks a product invariant, such as adding a mechanic, a timer or a challenge, ask the user before going on.
2. **Design.** Start the `interior-designer` with the brief. It writes one concept as `docs/design/rooms/floor_NN_<slug>.md`. Check that the file exists. Then show the user:
   - the story sentence and the zone table;
   - the top-down plan;
   - the missing models;
   - the open questions, with the designer's recommendations.

   **Wait for the user's approval before anything is built.** If the user changes the design, send the changes to the same designer and show the updated plan.
3. **Models (only if needed).** Start one `environment-artist` per missing decor model, in parallel, each with its brief from the spec (use the `interactables-artist` for a prop the player uses). They need the Blender MCP connection. If it is not connected, tell the user and ask whether to build without those pieces. Check that each `.glb` exists in `features/world/assets/objects/`, then have the `asset-reviewer` check the renders and route its fixes back to the artist. Skip this step when nothing is missing.
4. **Re-import.** Run `<godot> --headless --editor --path . --quit` once so the new models are imported, and check it reports no errors.
5. **Build.** Start the `set-dresser` with the spec path, the list of new models and the scratch folder. Only one `set-dresser` works at a time.
6. **Review (in parallel).** Start three read-only reviews in the same turn. Give each one the spec path, the floor number, the scratch folder and the list of changed files, and treat the set dresser's report as claims to verify:
   - the `room-critic` scores the room against R1-R10;
   - the `floor-checker` checks this floor against the guides;
   - the `quality-reviewer` checks the changed scenes, test and docs.
7. **Fix loop.** Route each required fix to its owner: the `set-dresser` for placement, the `interior-designer` for the spec (then the `set-dresser` rebuilds what changed), or the `environment-artist` for a model. Re-review only what changed, with the reviewer that found the problem. Stop when every `room-critic` score is 4 or more and no other required fixes are left. If the same fix fails twice, stop and bring it to the user.
8. **Report.** Give the user:
   - what was built and where (spec, models, object scenes, floor scene, test, doc updates);
   - the `room-critic` score table, and the `floor-checker` and `quality-reviewer` results;
   - which checks ran and which did not, and why: the re-import, the props test, gdlint, gdformat and both renders;
   - the paths of the final camera render and top-down plan;
   - any open questions, including differences between the guides and the room;
   - that nothing was committed.

If an agent fails or is blocked, tell the user at once and don't start a step that depends on it. Never fill in a missing result yourself.
