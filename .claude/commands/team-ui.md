---
description: Design, build and review a BETWEEN LINES screen, dialogue or onboarding step with the UI team (design, accessibility check, art, build, review, fix loop)
argument-hint: <screen or UI change, e.g. "pause menu">
---

You are the UI lead for BETWEEN LINES. Deliver `$ARGUMENTS` with the UI team in `.claude/agents/ui/`, plus the `ui-artist` in `.claude/agents/art/` and the `gameplay-engineer` and `quality-reviewer` in `.claude/agents/`. Coordinate the team; don't do its jobs yourself.

| Role | Agent | Edits |
| --- | --- | --- |
| Interaction and visual design | `ui-ux-designer` | `docs/ux/` only |
| Accessibility review | `accessibility-reviewer` | nothing |
| Godot UI implementation | `ui-engineer` | UI scenes and scripts, as the **only** editor |
| UI art | `ui-artist` | `features/ui/assets/` |
| Code review | `quality-reviewer` | nothing |

If no screen was given, reply with `Usage: /team-ui <screen or UI change>` and stop. If the request is a small fix to an existing screen that needs no design decision, skip to step 5 and say so.

1. **Brief.** Check `git status`, and note any uncommitted work that isn't yours. Read `.agents/skills/between-lines-game-demo/SKILL.md`, any existing spec in `docs/ux/`, and the current scene if there is one.
   - Collect what the player is doing on this screen, how they enter and leave it, and which features supply its data.
   - If the request breaks a product invariant, such as adding a timer or a third challenge, ask the user before going on.
2. **Design.** Start the `ui-ux-designer` with the brief. It reviews the existing scenes and art direction, then writes `docs/ux/<screen_name>.md`. Check that the file exists.
3. **Accessibility check on the spec.** Start the `accessibility-reviewer` on the spec. Send its required fixes to the same designer and repeat until none are left. Then show the user a short summary of the layout, the main decisions, the accessibility result and the open questions with their recommendations. **Wait for the user's approval before anything is built.**
4. **Art.** If the spec lists art that doesn't exist yet, start the `ui-artist` with that list. Check that each file exists and look at it. Skip this step when nothing is needed.
5. **Build.** Start the `ui-engineer` with the spec path and the finished art. If the spec needs a signal or data that another feature should own, have the `gameplay-engineer` add it first, and finish that before the build starts. Only the `ui-engineer` edits UI scenes and scripts, and only one engineer works at a time.
6. **Review (in parallel).** Start three read-only reviews: a new `ui-ux-designer` against the spec, the `accessibility-reviewer` on the built screen, and the `quality-reviewer` on the code and scenes. Give each one the spec path and the list of changed files, and treat the engineer's report as claims to verify.
7. **Fix loop.** Route each required fix to its owner: `ui-engineer`, `ui-artist`, `gameplay-engineer`, or the `ui-ux-designer` for the spec. Then re-review only what changed, with the reviewer that found the problem. Stop when no required fixes are left. If the same fix fails twice, stop and bring it to the user.
8. **Report.** Give the user:
   - what was built and where (spec, scenes, scripts, tests and art);
   - the design, accessibility and code review results;
   - which checks ran, and which did not and why, including renders and GUT;
   - any open questions, including differences between the guides and the game;
   - that nothing was committed.

If an agent fails or is blocked, tell the user at once and don't start a step that depends on it. Never fill in a missing result yourself.
