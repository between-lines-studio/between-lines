---
name: "between-lines-game-demo"
description: "Use for ALL work on BETWEEN LINES, a Godot 4.7 3D office game where students reverse-engineer code: read the evidence, build the Work Queue, watch Pip run it."
---

# BETWEEN LINES — Game Demo Skill

## Game Identity

**Title:** BETWEEN LINES
**Engine:** Godot 4.7 (GDScript), real 3D, GL Compatibility renderer. No external assets.
**Setting:** ByteWorks Inc. — a corporation where the office staff run on instructions.
**Purpose:** a short demo that trains **code comprehension by reverse-engineering**. Players are not told the rule; they work it out from evidence, rebuild the program, and watch staff execute it. The audience is programming students (survey n=103, mostly BS Software Engineering / IT, Years 1-4).

**Core loop (never lose sight of this):**
> Observe the outcome → investigate the evidence → reconstruct the program as Work Queue cards → Run → compare Pip's run with the target → fix and learn.

The office IS the program and the staff ARE the execution engine. Wrong programs produce wrong, visible, sometimes funny results. That is the feedback; there are no lectures.

---

## Why this design (from the student survey)

| Finding | Design response |
|---|---|
| Hardest part is the syntax-to-semantics gap (51/102) | Reverse-engineering forces the player to connect behavior to code. |
| Can't "see" the program run (41); can't hold values in memory (28) | Live trace: variable board + Pip's route + stamps, always in sync. |
| Control flow is hard to follow (35) | Branches and loops are physically visible (Pip's route, lap counter, TRUE/FALSE stamp). |
| Most check code by running it and comparing output (59) | Run-and-compare IS the loop. |
| 68/103 go to AI first when stuck | No hint button that hands over the answer. Hints give more *evidence* only. |
| Examples are too simple (36) | Decoy cards force real reading; the 2nd challenge combines loop + variable + branch. |
| Hardest concepts: recursion, objects, functions, dictionaries | Not in the 2-challenge demo; reserved for later challenges (see Roadmap). |

---

## Demo Scope: exactly 2 challenges

Keep the demo to two short, solvable-in-minutes requests. Do not add a third.

### Challenge 1 — "The Big Report" (assign + if/else + function call)
- **Outcome shown:** Pip's job log from earlier days, as pinned printouts: 12 pages → Big Printer; 8 pages → Pip's desk; 10 pages → Pip's desk. Today's report is 12 pages.
- **Evidence kit:** the job log, the Big Printer, Pip's desk tray, today's memo (states the report size only).
- **Hidden target:** `pages = 12` / `if pages > 10: use_big_printer()` / `else: print_at_desk()`.
- **What the log teaches:** the 10-page job went to the desk, so the test is `> 10`, not `>= 10`. The player infers a threshold and its direction from data.
- **Decoys:** `pages = 8`, `IF pages < 10`, `REPEAT 3x`, `send_email()`, extra `END`.
- **Wrong-queue payoff:** e.g. `< 10` sends the 12-page report to Pip's desk; Pip's run diverges at the CHECK card and that card glows red.
- **Dimensions:** code-to-behavior mapping, control flow.

### Challenge 2 — "Mail Round" (variable + loop + data flow + branch)
- **Outcome shown:** three letters sit in the mailroom; the VARIABLES board from a finished run reads `sent = 3`; Ana has three letters; the Director has an email. A ghost replay of Dot delivering is available from the Director.
- **Evidence kit:** the mailroom, Ana's desk, the variable board, the replay, the Director's request.
- **Hidden target:** `sent = 0` / `for i in range(3): sent += 1; deliver_letter()` / `if sent >= 3: send_email() else: leave_note()`.
- **What it teaches:** a counter changes each lap; the branch uses the value *after* the loop; the ghost replay shows lap-by-lap state.
- **Decoys:** `REPEAT 2x`, `IF sent < 3`, `pages = ...` cards, a second `END`.
- **Wrong-queue payoff:** `REPEAT 2x` gives `sent = 2`, so Pip leaves a sticky note; the first divergence is shown at the loop card.
- **Dimensions:** state tracking, data flow, control flow.

Both challenges may accept any program that produces the same observable behavior as the target, not only the exact card sequence.

---

## How a Challenge Plays (reverse-engineering flow)

1. **Brief.** The Director states the request in plain language (the *what*, not the rule).
2. **Investigate.** The player walks the office and inspects evidence: pinned job log, variable board, trays, optional ghost replay.
3. **Gather.** Task cards lie on shelves, desks and crates; each exists once. E picks up / clips, Q drops.
4. **Reconstruct.** Clip cards onto the Work Queue left-to-right. Cards inside CHECK / OTHERWISE / REPEAT hang lower so nesting is visible.
5. **Optional prediction.** Before Run, a one-tap guess (e.g. "Where will the 12-page report print?"). Wrong guesses cost nothing; the replay shows why.
6. **Run.** Pip executes the queue in order; variable board and line highlight update live.
7. **Compare.** Pip's run is compared with the target behavior. APPROVED if behavior matches. Otherwise the **first divergence** is highlighted (the card glows red; the Director's reaction and Pip's shrug make it clear).
8. **Retry.** The player edits the queue and runs again. Optional light stamp: fewest runs, no decoys used. No timer.

No hint button gives the answer. Allowed extra help: replay Pip's run, re-open the evidence, show the variable board.

---

## Making it feel like a game

- **The office reacts:** Director smiles/frowns, Pip shrugs at a wrong card, Dot delivers the wrong letter. Being wrong is informative and a bit funny.
- **Quick wins:** each request fits in a few minutes; Challenge 1 is solvable by any student.
- **Earned aha:** the divergence highlight lets the player explain the bug themselves.
- **Tactile:** walking, carrying a card, clipping onto the rail, slamming the RUN button, rubber-stamp TRUE/FALSE.
- **Fair difficulty:** decoys are plausible (near-miss comparisons and counts), never random junk.

---

## Characters (2D paper-doll in 3D, scripts/chibi.gd + paper_doll.gd)

Flat cardboard stand-ups drawn into a SubViewport, shown on a camera-facing quad that leans back slightly, with a blob shadow. API: `walk_to`, `walk_path`, `pose`, `face_dir`, `hold_point`. Poses: idle, carry, work, point, shrug, cheer, think, talk, type, write.

| Who | Role |
|---|---|
| **Operations Manager (You)** | Player: walks, picks up and clips cards, presses RUN. |
| **Pip** (orange cap) | Runner: executes the Work Queue cards left to right. |
| **Dot** (green polo) | Delivers letters in Mail Round; works at her station. |
| **Director** (navy suit, glasses) | Stands on the rug in the glass office; gives the brief, reacts to results. |
| **Ana, Ben, Cy, Moe** | Coworkers doing background office work (type, read, file); never idle puppets. |

**NPC rules:** staff behave like office workers, never warehouse carriers. Behavior comes from the executed program, never from scripted outcomes. While the player is setting up, NPCs do background work.

---

## Office Layout (current, compact 14 x 9 m)

The layout was deliberately shrunk because of a poor furniture-to-space ratio; keep density readable.

- **Back wall:** big windows, clock, "BYTEWORKS INC." sign, supply shelf, filing cabinet, Big Printer, water cooler, Director's glass office (right) with rug.
- **Work Queue rail:** x -5.2..2.0 at z -2.3, 11 slots, STAND_Z -1.55. Pip works the cards left to right.
- **Variable board** (3.9, -1.9) and **RUN button** (2.6, -0.35). **Pip's desk** near (4.35, 0.15).
- **Cowork desks** in the middle with low dividers; side tables and crates hold cards.
- **Mailroom:** pigeonholes on the left wall, sorting table at (-5.45, 2.5).
- **Doors:** IN (left), OUT (right). 17 card spots; both challenges place their cards across them (R2 uses 14: 10 solution + 4 decoys).
- Navigation uses AStarGrid2D (cell 0.25, obstacle inflation 0.27). Keep corridors walkable: behind the rail, between the variable board and Pip's desk, and around table approach points.
- Camera follows the player/action; `C` toggles the whole-office view (distance 23.5).

### Palette
Floor checker warm tan, walls cream, wood/cardboard browns, decision/CHECK cards yellow `#E6B84A`, loops orange `#E8834A`, calls purple `#9B72CF`, assign/add blues, TRUE green / FALSE red stamps.

---

## Cards (scripts/code_item.gd)

Cards are cardboard stock with a colored header: SET, ADD, CHECK, OTHERWISE, REPEAT, REQUEST, END. They lie on shelves/desks, hang on the rail facing the room, and show a floating readable tag while carried.

---

## HUD (right sidebar)

Title + Python/JavaScript toggle · request number/title · Director's request (cream card) with "Peek at the code" · **Your Work Queue** shown as live code with variables · status text · Run/Pause, Step, Reset office · controls hint. Language toggle changes only the displayed code and the parser view; the program and behavior are identical.

---

## Execution & Comparison

- `QueueRail.compile(tiles)` turns the queue into program lines; structural errors (END with no open block, ELSE without CHECK, unclosed block) are reported on the offending card.
- `ExecutionEngine` interprets the program; it emits line, variable and call events that drive Pip, the board and the HUD.
- Comparison with the target is by **observable behavior** (where the report prints, final `sent`, which message goes to the Director), not exact card text.
- Never execute arbitrary code; only the constrained card language.

---

## Roadmap (not in the demo)
Later challenges target the survey's hardest concepts: functions/parameters, dictionaries (keyed filing cabinet), objects, recursion (visible stack of cards). Introduce one per challenge. Do not add them to the 2-challenge demo.

---

## Files
```
game.gd                       main: scene, camera, player control, interaction, run choreography, HUD, bot test modes
scripts/mk.gd                 procedural 3D toolkit (rounded boxes, materials, labels)
scripts/chibi.gd              2D paper-doll characters in 3D
scripts/paper_doll.gd         paper-doll drawing
scripts/office_world.gd       room, furniture, card spots, obstacles, board, RUN button
scripts/queue_rail.gd         Work Queue rail + compile()
scripts/code_item.gd          task cards
scripts/bubbles3d.gd          speech bubbles
scripts/execution_engine.gd   validate / codegen / interpreter
scripts/challenge_data.gd     the 2 challenges: brief, evidence, target, cards + decoys
```

---

## Godot 4.7 Rules (apply always)
- Use `lerpf()`, `absf()`, `maxf()`. Explicit types from Variant/Dictionary lookups (no `:=` on them).
- No implicit string concatenation. No `class_name` on autoloads. GL Compatibility renderer only.

## Verification Workflow (do not claim done without it)
1. Run from the project root with the full Godot binary path (plain `godot` may not be on PATH).
2. `xvfb-run -a $G --path . -- --shot1=out.png` for a follow-cam shot; add `--overview` for the whole room.
3. `--shots=<dir>` runs the scripted playthrough: Challenge 1 must be REJECTED on the wrong queue and APPROVED when fixed; Challenge 2 must be APPROVED with Dot routing correctly. Software rendering is slow: run in the background with a long timeout and poll the log for the result lines.
4. Look at the screenshots; fix overlaps, unreachable cards and nav gaps.
5. Deliver files to the user's project and verify with md5.

## Scope
Stay on: reverse-engineering code comprehension, readable 3D office, realistic NPC behavior, execution driven by the interpreter, exactly 2 simple demo challenges.
Don't expand into: a third challenge, free-form code typing, answer-giving hint buttons, timers or heavy scoring, office-management sim, multiplayer, external assets, copying other games.