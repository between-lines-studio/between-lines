# Level map: the floor directory as a branching board

Screen: `features/ui/scenes/ui/menus/level_map.tscn`, script `features/ui/scripts/ui/level_map.gd`.
Replaces the vertical floor list (`OfficeFloorTile` rows on a scroll board) with a climbing tree
board. The rail, card and buttons stay. Only the board in the middle changes.

Sources: `FloorDirectory` and `LevelProgress` (`features/progression/scripts/progression/`),
`docs/design/floor-challenge-guide.md` (objectives, concepts, C1-C4 types), the UI and art-direction
skills. Several code comments cite sections of this file ("Purpose", "Components", "Copy",
"Floor tile anatomy", "Floor card", "open question 4"). This version keeps "Purpose",
"Components" and "Copy". The tile anatomy is replaced by **Floor node anatomy**, and **Floor card**
is a subsection of Components. Update those comments when the screen is rebuilt.

## Purpose

The player picks a floor to work on, sees what is open, what is done and what comes next, and reads
what a floor teaches before entering. It is the building's directory board in the lobby. The
The tree climbs from a **START** marker (the Lift Lobby) at the bottom: Chapter 1 is the trunk, and each later chapter is a branch that forks off it, alternating sides, up to Floor 30 at the top. Each floor is a
node on its branch. Each floor's four requests (C1-C4) are small sub-nodes that branch off the floor.

- **Enter from:** the main menu (CONTINUE, NEW GAME after clock-in) as today, and from a floor via
  the `FloorEntry` watcher (Esc / B inside a floor) until a pause menu exists.
- **Leave by:** BACK, Esc, or controller B → main menu. If the overview is on, Esc / B first turns
  it off; the next Esc / B leaves. GO TO FLOOR, Enter / Space / A on a floor node or sub-node, or a
  second click on the selected floor node → `FloorEntry.enter` → the floor scene.
- The map only **shows** progress and **asks** to enter. `LevelProgress` decides what is open and
  refuses locked floors. It never judges an answer.

## Layout (1280×720, `canvas_items` stretch)

```text
+-- rail 380 ------------+-- map area 900 ----------------------------------------+
| [BYTEWORKS INC.]       | +-- board 852x672 (sidebar fill, kraft_dark edge) --+  |
| FLOOR DIRECTORY        | | viewport 820x584 (clipped) [<-CH][START][CH->][OVERVIEW] |
| SELECTED FLOOR  3 of 30| |        12                      +- KEY ----------+ |  |
| +- floor card -------+ | |    11      \                   | glyph + word   | |  |
| | FLOOR 04 · CH 1    | | |  CH 2      14 (trunk)          +----------------+ |  |
| | Supply Counter     | | |    10      |                                    |  |
| | [-> NEXT UP]       | | |       \    9                                   |  |
| | Objective (3 ln)   | | |            8  (o)(o)                           |  |
| | concept (2 ln)     | | |   (o)(o)   7                                   |  |
| | C1 Guided · C2 Act | | |            6  (o)(o)   camera follows focus,   |  |
| | · C3 Act · C4 Expl.| | |   (o)(o)   5           mainly vertically       |  |
| | note (2 ln)        | | | [ status note strip, only while a note shows ] |  |
| |                    | | +--------------------------------------------------+ |
| |                    | | | hint band (opaque): Move  Go  Back  Chapter  Overview |
| +--------------------+ | +--------------------------------------------------+  |
| [  -> GO TO FLOOR   ]  |   office dressing visible in the 24 px margin          |
| [  <- BACK          ]  |                                                        |
+------------------------+--------------------------------------------------------+
```

- **Rail:** 380 px, as built (the design system says 360 px; see Open questions). Top to bottom,
  24 px padding: `OfficeMenuBranding` (company chip and "FLOOR DIRECTORY"; its subtitle label and
  the 6 px gap above it are **hidden** with `visible = false`, not passed an empty string, which
  still takes 26 px),
  the SELECTED FLOOR heading row with the approved count right-aligned on the same row, the
  `paper_edge` rule, the floor card, then GO TO FLOOR and BACK pinned to the bottom. The control
  hints leave the rail and become the hint band on the board. The rail **never scrolls**: the card
  has maximum line limits (see Floor card) that fit at `large_text`.
- **Board:** the existing dark board style (`sidebar` fill, 3 px `kraft_dark` border, radius 10,
  `SHADOW` drop), filling the map area with a 24 px margin, so the office dressing still frames it:
  852×672 at (404, 24). Inside it, inset 16 px, are two stacked regions:
  - **Map viewport:** 820×584 at both text sizes. Everything on the map is
    **clipped** to it. It shows a pannable **canvas** of 1480×3230 px at 100% zoom (see The tree),
    with its origin at the START marker. The camera scrolls mainly vertically and stays inside the
    canvas, except that at 100% zoom, focus panning may move the camera past the canvas edge by as
    much as it takes to keep the focused node, its leaves and its tag clear of the toolbar, the KEY
    card and the status strip. Never in overview, and never for pointer drag or wheel panning.
  - **Hint band:** below the viewport after an 8 px gap, 48 px tall (**56 px** with `large_text`, as built; the viewport is then 820×576), **one row at both text
    sizes** (measured, see Copy). Opaque `sidebar_edge` fill with a 1 px `paper_edge` top rule. The
    map never draws under it.
- **Map toolbar** (top-right of the viewport, inset 12 px): four compact `OfficePaperButton`s in one
  row, 8 px apart: "← CH", "START", "CH →", "OVERVIEW". See Components.
- **KEY card:** a cream index card pinned below the toolbar (top-right, 12 px under it), 200×190
  (240×228 with `large_text`). It lists the five floor states and the sub-node line.
- **Camera safe area:** the viewport minus the toolbar and KEY card rectangles, minus a 24 px
  margin, and minus the status note strip while a note shows. The camera keeps the focused node,
  its leaves and its focus tag inside it, and scrolls mainly vertically: it re-centres on x only
  when a branch floor or its leaves would leave the safe area (branches reach x -873 and 528; the
  viewport shows 820 px).

**The tree (climbing, bottom to top, dead-end branches).** Canvas origin is the START marker's
centre; y grows downward (Godot), so the tree climbs into negative y. Floor 1 is at the bottom,
Floor 30 at the top.

- **Trunk:** a vertical band at canvas x 0 from START (y 0) to Floor 30 (y -2940): 24 px wide,
  `#3A2D20` (no token; decoration only, it carries no information), drawn behind everything. It
  reads as the lift shaft the building climbs.
- **START marker:** the lift-dial art (`level_map_hub.svg`) at canvas (0, 0), 120 px, with a
  "START" plate under it (see Floor node anatomy). It replaces the hub.
- **On the trunk:** Chapter 1 (floors 1-8, 150 px apart from y -200), then each later chapter's
  **first floor**: 9, 14, 18, 25, 26, 28, then 29 and 30. Floor 30 is the top tip.
- **Branches end in a tip.** The rest of each chapter forks off its first floor and **ends**; no
  line runs back to the trunk. Sides alternate and every branch climbs upward like a bough:
  CH2 (10-13) left, CH3 (15-17) right, CH4 (19-24) left, CH6 (27) right. CH5 is Floor 25 alone and
  CH7 is 28-30 on the trunk. Branch floor *i* steps 160 px (170 for 27) from the previous one at
  an angle above horizontal that starts at a0 and grows by `turn` per floor: CH2 a0 20° turn 9°;
  CH3 22°/10°; CH4 18°/7°; CH6 30°.
- **Chapter end (tip) nodes:** the last floor of each chapter (8, 13, 17, 24, 25, 27, 30) is the
  chapter's end. It draws **84 px** (92 with `large_text`, so 12 px larger than a floor) with a
  **second 2 px `paper_edge` ring, 4 px outside its rim with a visible gap** (6.91:1 on `sidebar`,
  well over the 3:1 graphic minimum), and its focus tag and card add the words "End of Chapter
  {c}". `tape` rings are reserved for focus only, so the cue never looks like focus. Size, the
  gapped double ring and the words carry it, not colour alone. Its accessible
  description ends "Last floor of Chapter {c}."
- **Unlocking is unchanged:** one after another (Floor 14 needs 13). The map no longer draws
  13→14, 17→18, 24→25 or 27→28, so the LOCKED note and accessible description always name the
  floor needed ("Locked until Floor 13 is approved."). The chapter-end ring tells the player where
  each chapter finishes.
- **Floor centres (canvas px) and leaf direction** (Godot degrees: 0 right, 90 down, 180 left,
  270 up). This table is the layout's source; the engineer can hard-code it.

  | Floor | Centre | Leaves | Floor | Centre | Leaves | Floor | Centre | Leaves |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 1 | 0, -200 | 180 | 11 | -290, -1572 | 140 | 21 | -432, -2241 | 145 |
  | 2 | 0, -350 | 0 | 12 | -416, -1670 | 150 | 22 | -557, -2342 | 150 |
  | 3 | 0, -500 | 180 | 13 | -525, -1787 | 320 | 23 | -668, -2457 | 155 |
  | 4 | 0, -650 | 0 | 14 | 0, -1680 | 180 | 24 | -764, -2585 | 325 |
  | 5 | 0, -800 | 180 | 15 | 148, -1739 | 65 | 25 | 0, -2280 | 0 |
  | 6 | 0, -950 | 0 | 16 | 284, -1824 | 40 | 26 | 0, -2440 | 180 |
  | 7 | 0, -1100 | 180 | 17 | 402, -1931 | 225 | 27 | 147, -2525 | 70 |
  | 8 | 0, -1250 | 0 | 18 | 0, -2040 | 0 | 28 | 0, -2640 | 0 |
  | 9 | 0, -1440 | 0 | 19 | -152, -2089 | 110 | 29 | 0, -2790 | 180 |
  | 10 | -150, -1494 | 115 | 20 | -297, -2157 | 135 | 30 | 0, -2940 | 260 |

- **Canvas:** everything spans x -873..528, y -3046..98 (with `large_text` leaves). With a 40 px
  margin the canvas is **1480×3230** (x -913..567, y -3090..140).
- **Connectors (30):** trunk links START→1→…→8→9→14→18→25→26→28→29→30 are straight; branch links
  9→10→11→12→13, 14→15→16→17, 18→19→…→24 and 26→27 are quadratic curves whose control point is the
  chord midpoint pushed **upward** by 0.10 × the chord length (a rising bough). 4 px `paper_edge`
  (6.91:1 on `sidebar`) when the destination is open, 10/8 px dashes when locked.
  `FloorDirectory.PREREQUISITES` is not drawn.
- **Leaves (C1-C4):** four 40 px discs (44 with `large_text`) on a 78 px fan (86) centred on the
  floor's **leaf direction** in the table, at −48°, −16°, +16°, +48° from it. C1 is the most
  counter-clockwise, then C2-C4 clockwise. Each hangs on a 3 px `paper_edge` twig. Directions
  were chosen per floor in a scratch layout of these coordinates to keep the most room. Measured
  with one table for both sizes: every leaf clears every connector by **≥ 16 px edge to edge** (measured 18.1 px, 19.8 px with
  `large_text`); the closest disc pair is a floor's own adjacent leaves, **3.0 px** (3.4 px); no
  leaf touches another floor's disc; every floor disc is ≥ 101 px from connectors that aren't its
  own.
- **Chapter tags** (pill 64×28, 72×32 with `large_text`), each beyond its branch tip or beside its
  trunk floor: CH1 (110, -80); CH2 (-607, -1875); CH3 (492, -2012); CH4 (-836, -2681);
  CH5 (-120, -2280); CH6 (251, -2585); CH7 (-130, -2640). Clearance from every disc and connector
  ≥ 29.9 px (24.7 px with `large_text`).
- **Focus tag placement** (at 100% only): try the sides in this order: **opposite the leaves**,
  **up**, **down**, **toward the leaves**. Pick the first whose tag is inside the camera safe area
  and whose tag and leader touch nothing (see the candidate order below). (The old single
  "opposite the leaves" rule covered other nodes on 13 floors: fork floors 9, 14, 18 and 26 pointed
  into their branch, and tips pointed back onto the previous floor.) Max width 240 px (288 with
  `large_text`), wraps to 2 lines. When the tag wraps before " · ", the second line starts
  without the "·".
  - The tag sits **4 px outside the focus ring** (not the rim).
  - **Candidate order:** the four sides; on each side, the centred position, then a slide of half,
    then the full tag length along that side; each position stepped out 16 px at a time, up to 8
    steps (128 px, a hard cap: a floor that still overlaps at 128 px fails the overlap check and is
    never pushed further); the plain left/right sides go last when the "away" side is diagonal.
    The first candidate that is inside the safe area and whose tag and leader touch nothing wins.
  - **Leader:** drawn whenever the tag sits more than 16 px from the ring: a solid 2 px `tape` line
    from the outer edge of the focus ring to the tag, ending in a 6 px `tape` dot at the tag's
    edge. It is part of the focus cue. The leader counts as part of the tag in the overlap test, so
    a position whose leader crosses a leaf, twig or connector is rejected. The dot, and its start at
    the focus ring, set it apart from twigs without relying on colour.

**1920×1080:** same layout scaled ×1.5 by `canvas_items` (matches the built menus). No layout
change. **Wider aspect (expand):** the extra width goes to the board and its viewport, so more canvas
shows. The rail stays 380.

### Overview

Overview shrinks the **spacing** so more of the tree shows at once. It **does not shrink text**.

- Scale **0.35** (0.38 with `large_text`): the closest floors (150 px on the trunk) sit 52 px
  (57 px) apart, so 40 px floor nodes (44 px) keep a 12-13 px gap. The tree is about 490 px wide
  (532), so it fits the viewport's width; it is **1098 px tall** (1195), about 2 viewports, so the
  overview **pans vertically only**. The camera keeps the focused floor inside the safe area, wheel
  / drag / right stick pan it, and it never pans sideways (the tree is centred on its
  bounding-box centre, canvas x −172).
- A whole tree at one screen would need a scale near 0.18, which would put 40 px nodes 27 px apart.
  That breaks the 40 px hit target and the 12 px text minimum, so it is rejected.
- Floor nodes draw at **40 px** (44; chapter-end tips 46 / 50 with their `paper_edge` second ring kept), number Fredoka 14 (17), with the state badge kept at 16 px
  (18) on the lower-right rim; the badge stays visible, so OPEN and APPROVED don't differ only by
  the rim. Leaves, twigs, chapter tags and the START plate hide; the START dial draws at 60 px.
- OPEN, NEXT UP and APPROVED nodes show a 4-segment rim, one segment per request. LOCKED and NOT
  READY show **no** rim.
- The full KEY card stays visible as the legend at both sizes.
- Turning overview off returns to 100% centred on the focused floor. Overview on/off has no
  visible note (the OVERVIEW button's pressed state shows it); the screen reader still hears
  "Overview on." / "Overview off." through the live region.

**Text wrap:** see the Floor card limits. The focus tag wraps to 2 lines. Nothing scrolls
horizontally, and the rail does not scroll.

## Floor node anatomy and states

A floor node is a 72 px disc (80 px with `large_text`) with a 2 px outer rim that separates it from
the dark board. Inside is the 2-digit floor number in Fredoka 24 (29). A **20 px state badge** (24
px) sits on the rim at the lower-right: a disc with a 1.5 px `ink` outline and a 14 px (17) glyph.

| State | Shape (non-colour cue) | Fill / number | Outer rim | Badge (bg / glyph) | Word | Connector into it |
| --- | --- | --- | --- | --- | --- | --- |
| LOCKED | no paper: empty disc, dashed rim (6 px dash, 4 px gap) | board shows through; number `quiet_text` (5.38) | 2 px `paper_edge`, dashed (6.91) | `sidebar` with a 1.5 px `paper_edge` outline (the `ink` outline would vanish on the board) / `LOCK` in `paper_edge` | LOCKED | 3 px `paper_edge`, **dashed** 10/8, full alpha (6.91) |
| OPEN | solid paper disc | `cream`, `ink` number | 2 px `paper_edge`, solid | `cream` / `OPEN_DOT` in `ink` | OPEN | 4 px `paper_edge`, solid |
| NEXT UP | solid disc + "NEXT UP" tape flag | `stamp_red`, `cream` number (4.91) | 2 px `paper_edge`, solid | `cream` / `FORWARD` in `ink` | NEXT UP | 4 px `paper_edge`, solid |
| APPROVED | solid disc + inner stamp ring | `cream`, `ink` number; 3 px `stamp_green` ring **inside** the face, inset 6 px from the edge (4.77 on cream) | 2 px `paper_edge`, solid | `cream` / `CHECK` in `stamp_green` | APPROVED | 4 px `paper_edge`, solid |
| NOT READY | hatched outer ring + solid centre plate + dotted rim | `#A39276` disc; 2 px `ink` hatch at 45°, 8 px apart, **only between the plate and the edge**; a solid 40 px (48 px with `large_text`) `#A39276` plate behind the number; `ink` number (5.39) | 2 px `paper_edge`, **dotted** (2 px dots, 4 px gap) | `cream` / new `OUT_OF_ORDER` in `ink` | NOT READY | 3 px `paper_edge`, dotted |

- No tilt is used as a cue (a tilted circle is invisible). APPROVED differs from OPEN by the inner
  stamp ring, the `CHECK` badge, and the word.
- NOT READY wins over LOCKED for floors 26-30. Approving Floor 25 will not make them playable, and
  the card says why.
- Only one NEXT UP node exists (`LevelProgress.next_floor`). It is the screen's single `stamp_red`
  primary, as in the current list. GO TO FLOOR is therefore `kraft_light` secondary paper.
- **NEXT UP flag:** a 72×20 (86×24) `tape` strip placed by the **same side-order rule as the focus tag** (opposite the leaves, up, down, toward the leaves; first clear side), reading "NEXT UP" in
  Fredoka caps 12 (14), +0.04 em, `ink` (10.28). It hides while that node's focus tag shows (the
  tag carries the same word).
- **Focus:** 3 px `tape` ring 4 px outside the rim, with a 1 px `ink` line on its inner edge (shown
  only after keyboard/controller input). On the red NEXT UP node the ring sits on the dark board,
  not on red, so it reads at 9.83:1. Sub-nodes use the same ring, also with the inner `ink` line.
  Draw order: the **state badge is drawn above the focus ring**, so focus never hides the state.
- **Focus tag:** cream paper label, 1 px `ink` outline, radius 4, 6×10 px padding. Text: the two-digit floor number and floor title
  in Nunito Bold 14 (17) `ink`, then " · ", then the state word in Fredoka caps 12 (14) `ink`
  (14.74). Example: "04 Supply Counter · NEXT UP" (decided: the number is kept). The state words "NEXT UP" and "NOT READY" always use a **non-breaking space** (U+00A0), everywhere they appear (tag, badge word, card tag, KEY). If the tag wraps, it breaks **before** " · ", never inside the title or state.
- **Hover (pointer):** the node lifts 2 px with a stronger shadow, and the focus tag appears.
  LOCKED and NOT READY don't lift; their tag still appears.
- **Pressed:** the node sinks 2 px. LOCKED and NOT READY don't sink.
- **START marker:** the lift-dial art, 120 px, at the trunk base; same for everyone; focusable.
  Under it, after 6 px, the **START plate**: an opaque `sidebar` rounded rectangle (radius 6, 1 px
  `paper_edge` rim), 96×28 (112×32 with `large_text`), with "START" in Fredoka caps 16 (19)
  `cream` (14.09). The trunk and the START→1 connector leave the dial's top edge, so nothing runs
  behind the plate. The CH1 tag sits to its right (≥ 24 px clear at ×1.2).
- **Chapter tag:** a `sidebar` pill, height 24 (29), radius 12, 1 px `paper_edge` rim, 8 px
  side padding, opaque (hides the connector behind it). Text "CH 2" in Fredoka caps 14 (17), +0.04
  em, `tape` (9.83). While the chapter's first floor is locked, a 14 px (17) `LOCK` glyph in `tape`
  follows the text after 4 px. Not focusable.

**Sub-node anatomy:** 40 px disc (44 with `large_text`), 2 px rim, label "C1"-"C4" in Fredoka caps
12 (14), +0.04 em. Done requests carry a 16 px (18) badge: `cream` disc, 1.5 px `ink` outline,
`CHECK` in `stamp_green`. The badge sits on the sub-node's **outer edge, along the fan ray away
from the floor**: its centre is fan radius + sub-node radius from the floor centre (98 px; 108 px
with `large_text`). A lower-right badge overlapped the next disc by up to 5 px on 27 floors; on the
fan ray, every badge clears every other disc on the map by at least 24 px (17 px with
`large_text`), computed from the coordinates above. The future `FORWARD` badge uses the same spot.

**Sub-node states (with today's data, floor-level only):**

| Floor state | Sub-nodes show |
| --- | --- |
| LOCKED / NOT READY | empty discs, dashed `paper_edge` rim, label in `quiet_text` (5.38); no badge |
| OPEN / NEXT UP | `cream` discs, solid `paper_edge` rim, `ink` label (14.74); no done/undone mark (unknown) |
| APPROVED | `cream` discs, `ink` label, `CHECK` badge on each; the card's request line shows each segment as done |

With the proposed `challenges_done` count (see Data), OPEN / NEXT UP floors also show done requests
with the `CHECK` badge, and the next request with a `FORWARD` badge. Until that data exists, nothing
pretends to know.

## Components

| Element | Reused / new | Notes, tokens |
| --- | --- | --- |
| Rail | reuse `OfficeMenuRail` style | `sidebar`, `kraft_dark` edge |
| Branding + title | reuse `OfficeMenuBranding` | subtitle passed empty |
| Section heading row | reuse (as built) + count label | `tape` Fredoka caps, `paper_edge` rule; count Nunito 14 (17) `quiet_text` (5.38), right-aligned |
| Floor card | **extend** `OfficeFloorCard` | adds objective, concept and the request line; keeps tape, tag, note |
| GO TO FLOOR, BACK | reuse `OfficePaperButton` | `kraft_light`, `ink`, `FORWARD` / `BACK` icons. **GO TO FLOOR stays enabled on LOCKED and NOT READY floors** (decided), so pressing it gives the refusal note in the strip and the live region announces it; a disabled button would say nothing |
| Map toolbar | reuse `OfficePaperButton`, **compact size** | 40 px tall (48 with `large_text`), min width 40, Nunito caps 14 (17) `ink` on `kraft_light` (10.08), 3 px `tape` focus ring. "← CH" is the `BACK` icon then "CH"; "CH →" is "CH" then the `FORWARD` icon (icon **after** the text); START uses no icon; OVERVIEW is a toggle whose pressed state is sunk 2 px **and** shows `BOX_CHECKED` instead of `BOX_EMPTY` |
| Status note | reuse `OfficeStatusNote`, **anchored as a strip** | full viewport width, along the bottom of the map viewport directly above the hint band; opaque `sidebar_edge` fill, 1 px `paper_edge` top rule, one line of Nunito 14 (17) `cream`, 8 px vertical padding: 36 px tall (40). Shown only while a note is up; while it shows, the strip is removed from the camera safe area so it never covers the focused node or its tag. Messages: loading, missing files, refusals, "Lift cancelled." Overview on/off is **not** shown here (screen reader only) |
| Board | reuse level_map board style | now fills map area |
| Map canvas | **new** `OfficeFloorMap` (Control, `_draw`) | owns layout, connectors, camera, clipping, focus graph. Needed because no existing component lays out a 2D graph |
| Floor node | **new** `OfficeFloorNode` (replaces `OfficeFloorTile` on this screen) | per-node Control, so each is a real focus stop with an accessible name |
| Sub-node | `OfficeFloorNode` with `request_index` 0-3 (no separate class) | 40×40 Control, focusable |
| START marker | reuse the built `OfficeMapHub` (rename to `OfficeMapStart` when convenient) | `TextureRect` of `level_map_hub.svg` + START plate; placed at the trunk base instead of the centre. The `map_hub` action keeps its name and now jumps to START |
| Chapter tag | drawn by the map (`OfficeDirectoryBand` was deleted) | pill, not focusable |
| KEY card | **new**, small | see below |
| Hint band | reuse `OfficeControlHints` | **needs a one-row horizontal mode** (today it is two columns only), with `joypad_keys` for every row |
| Icons | reuse `OfficeIcons` `LOCK OPEN_DOT FORWARD CHECK BACK BOX_EMPTY BOX_CHECKED` | **new** glyph `OUT_OF_ORDER` |

**KEY card:** `cream` card, 1 px `ink` outline, radius 6, 12 px padding, 200×190 (240×228 with
`large_text`; all sizes ×1.2). Header "KEY" in Fredoka caps 14 `kraft_dark` (5.28). Then five
24 px rows, each a 20 px mini node drawn exactly like that state's node (fill, rim, badge) + the
word in Nunito Bold 14 `ink` (14.74): LOCKED, OPEN, NEXT UP, APPROVED, NOT READY. Last row: a 16 px
sub-node + "C1-C4 · four requests" in Nunito 14 `ink`. Not focusable; its text is in the
accessible description of the map (see Accessibility).

### Floor card (rail)

Taped cream card, 332 px wide, 16 px padding (300 px text width), `ink` text unless stated, 4 px
between blocks. Each block has a **line limit**, which is a **maximum, not reserved space**: every block is sized to its own text, blocks sit 4 px apart, and any spare height collects **below the note line**. Every limit below was **measured in Godot
4.7.2** with the bundled fonts at weight 700 (as `OfficeUiStyle.bold` draws them) on a 300 px width,
against every floor in the guide. Real line heights: Nunito 14 = 20 px (2 lines 43), Nunito 17 = 24
px (2 lines 51, 3 lines 78); Fredoka 22 = 28, 26 = 33; Fredoka caps 14 = 18, 17 = 22; caps 12 = 15,
14 = 18.

| # | Block | Type (normal / `large_text`) | Max lines | Longest today (normal / large) |
| --- | --- | --- | --- | --- |
| 1 | "FLOOR 04 · CH 1" (chapter **name** is not here; it is in the accessible description) | Fredoka caps 14 / 17, `kraft_dark` (5.28) | 1 | "FLOOR 30 · CH 7" 117 / 139 px; START "GROUND · ENTRANCE" 154 / 184 px |
| 2 | Floor title | Fredoka 22 / 26 | 1 | all 30 fit one line at both sizes |
| 3 | State tag (glyph + word, colours as the node badge; NOT READY tag = `ink` on `#A39276`) | Fredoka caps 12 / 14, 4 px padding | 1 | — |
| 4 | Objective | Nunito 14 / 17 | 3 | 2 / 3 lines |
| 5 | Concept text, **no "Concept:" prefix**, in `kraft_dark` (5.28) so it reads apart from the `ink` objective; tooltip "Concept" | Nunito 14 / 17 | 2 | 2 / 2 lines (Floor 9's concept is 2 lines without the prefix; with it, 3) |
| 6 | **One wrapping request line**: "C1 Guided · C2 Act · C3 Act · C4 Explain" (a `RichTextLabel`) | Nunito 14 / 17 | 2 (breaks only after " · "; each segment such as "C4 Explain" or "C4 Debug + Main + Explain" is kept whole with non-breaking spaces) | 2 / 2 lines (Floor 25/30's "C4 Debug + Main + Explain") |
| 7 | Note line: the state message, or the focused request's description | Nunito 14 / 17 | 2 | 2 / 2 lines |

**Rail height at `large_text`** (720 available): padding 24 + branding with subtitle hidden 90
(reviewer's measurement of the built node) + gap 16 + heading row 30 + gap 10 + card (tape overhang
8 + padding 32 + blocks 22 + 33 + 26 + 78 + 51 + 51 + 51 + six 4 px gaps 24 = 376) + gap 10 + two
buttons and gap 116 + padding 24 = **696 px**. 24 px spare; no scrolling. At normal size the same
sum is about 620 px. These sums are the worst case (every block at its limit); shorter text leaves the spare height below the note line.

- If any text still exceeds its limit (for example a later guide edit), it ends in "…", and the
  full text stays in the tooltip and `accessibility_description`. The acceptance checks require
  no truncation for all 30 floors as written today.
- **Focused request:** when a sub-node has focus, its segment of the request line is
  **underlined** (`[u]`, the only underline on the card) and the note line shows that request's
  description. The map's focus ring on the sub-node is the second cue. For a combined C4 ("Debug +
  Main + Explain") the note shows the first listed kind's description; all kinds are in the
  sub-node's accessible description.
- Done requests (once `challenges_done` exists): the segment gets a `CHECK` glyph before it, e.g.
  "✓ C1 Guided"; re-measure the line limit when that lands.
- On **START**, the card shows: "GROUND · ENTRANCE" (block 1), "Lift Lobby" (2), the subtitle
  "Each approved floor opens the next." (4), the next-floor line (7). Count stays in the heading
  row. GO TO FLOOR then goes to the NEXT UP floor.

## Input

**First focus:** if the player just returned from a floor that is now approved,
`LevelProgress.next_floor`; otherwise `FloorEntry.last_entered_floor` if valid, else
`LevelProgress.next_floor`. If that is 0 (all approved, or the rest NOT READY), focus START.
Floors 26-30 may be NOT READY; skip those. The camera starts centred on that node, with no glide.

**Focus graph.** The map computes neighbours itself; Godot's automatic spatial focus is not used.
Arrows follow **what is drawn**: the arrow nearest a connector goes along it.

1. A floor's targets are every floor joined to it by a **drawn** connector (its trunk or branch
   neighbours, and on 9, 14, 18 and 26 also the branch's first floor; START for Floor 1) plus its
   **leaves** (C1). That is two to four targets. Each target's direction is the direction of its
   drawn connector where it leaves the floor (for leaves, the leaf direction in the layout table).
   Each target gets a different arrow, choosing the assignment with the smallest total squared
   angle error, **subject to: Up never goes to a lower-numbered floor and Down never to a higher
   one**. The table below is that result, generated from the layout coordinates.
2. Arrows left over do nothing, so on a branch tip nothing leads onward (the next floor isn't
   drawn as connected); PG UP / PG DN or the "CH →" button jumps on.
3. On a leaf: the arrow nearest the twig back toward the floor returns to the floor; the arrow
   nearest the clockwise tangent (leaf direction + 90°) goes to the next leaf (C1→C2→C3→C4), and
   its opposite to the previous leaf. The fourth arrow does nothing. At an exact 45° tie (leaf
   directions 45, 135, 225, 315: floors 20, 13, 24) the tangent takes the vertical arrow and the
   twig takes the horizontal one. Compute in whole degrees.
4. START: Up → Floor 1. The other arrows do nothing.

**Arrow-to-target table** (the test oracle; "—" means no move). Generated from the layout with the
rule above; the ordering constraint (Up never lower, Down never higher) applies to floors only.

| Floor | Up | Down | Left | Right |
| --- | --- | --- | --- | --- |
| 1 | 2 | START | C1 | — |
| 2, 4, 6 | next | previous | — | C1 |
| 3, 5, 7 | next | previous | C1 | — |
| 8 | 9 | 7 | — | C1 |
| 9 | 14 | 8 | 10 | C1 |
| 10 | — | C1 | 11 | 9 |
| 11, 12 | next | — | C1 | previous |
| 13 (tip) | C1 | — | — | 12 |
| 14 | 18 | 9 | C1 | 15 |
| 15 | — | C1 | 14 | 16 |
| 16 | 17 | — | 15 | C1 |
| 17 (tip) | C1 | — | 16 | — |
| 18 | 25 | 14 | 19 | C1 |
| 19, 20 | — | C1 | next | previous |
| 21, 22, 23 | next | — | C1 | previous |
| 24 (tip) | — | 23 | — | C1 |
| 25 | 26 | 18 | — | C1 |
| 26 | 28 | 25 | C1 | 27 |
| 27 (tip) | — | C1 | 26 | — |
| 28 | 29 | 26 | — | C1 |
| 29 | 30 | 28 | C1 | — |
| 30 (top) | C1 | 29 | — | — |

Check against the drawn lines: every trunk step is Up / Down; a branch is entered with the arrow
nearest its first curve (9 Left → 10, 14 Right → 15, 18 Left → 19, 26 Right → 27) and walked back
with the opposite arrow; on the lower, flatter part of a branch (10, 15, 19, 20) the walk outward
is sideways, and once it climbs (11-12, 16, 21-23) Up continues it. A branch tip has no onward
floor; PG UP jumps to the next chapter.

| Action | Keyboard | Mouse | Controller |
| --- | --- | --- | --- |
| Move along branches | arrow keys (WASD stays walk-only) | hover shows tag; click focuses and selects | D-pad / left stick |
| Go to floor | Enter or Space on a floor or sub-node, or GO TO FLOOR | GO TO FLOOR, or click the already-selected floor node | A |
| Previous / next chapter | PG UP / PG DN (built-in `ui_page_up/down`) | "← CH" / "CH →" buttons | LB / RB (**needs** `map_prev_chapter` / `map_next_chapter`) |
| Jump to START | HOME (focuses START and centres the camera on it) | START button, or click the START marker | View/Select (**needs** `map_hub`) |
| Overview | Z | OVERVIEW button, or Ctrl+wheel | Y (**needs** `map_overview`) |
| Pan freely | — | drag on empty board; wheel = vertical; Shift+wheel or horizontal wheel/touchpad = horizontal | right stick (**needs** `map_pan_*`) |
| Linear order | Tab / Shift+Tab: START, floors 1-30, toolbar (← CH, START, CH →, OVERVIEW), GO TO FLOOR, BACK (sub-nodes skipped) | — | — |
| Back | Esc (closes overview first) | BACK | B (closes overview first) |

- A click on a node that is only partly inside the viewport focuses it **and** re-centres the
  camera on it.
- Chapter jump focuses the chapter's first floor (wrapping 7 → 1). Free pan never moves focus. The
  next arrow press re-centres on the focused node.
- Enter on a sub-node enters the **floor** (it starts at the floor's beginning). The card note says
  so (see Copy).
- In overview, arrows use the same graph minus sub-nodes (the fan-side direction does nothing).

## Feedback

| Action / result | Visible | Sound (if the menus' click sound is added later) |
| --- | --- | --- |
| Focus moves | tape ring + focus tag move, card updates, camera glides | none |
| Enter open / next / approved floor | status note "Taking the lift to Floor 04.", then the lift ride (see Lift ride), then the scene change | ride cues each have a visible equivalent |
| Enter LOCKED floor | refused by `LevelProgress`; status note shows the lock line; node does not sink | none |
| Enter NOT READY floor | refused (see Data item 2); status note shows the NOT READY line | none |
| Overview on / off | the map zooms; OVERVIEW button pressed state (sunk + `BOX_CHECKED`); no visible note; the live region announces "Overview on." / "Overview off." | none |
| Missing floor files | existing `LOAD_ERROR_TEXT` in the status note | none |
| No profile | every floor but 1 LOCKED; START card shows "Nobody is clocked in." | none |

No timers, scores, star ratings, or hints about the answer appear anywhere on this screen.

## Motion

- **Camera glide** to a newly focused node: *Panel tape peel* token, 0.18 s TRANS_CUBIC.
  Reduced motion: instant jump.
- **Overview zoom** in/out: same token. Reduced motion: instant swap.
- **Hover lift / press sink**: 2 px, as `OfficePaperButton`. Reduced motion: the 2 px offset
  **snaps** with no tween.
- No pulsing NEXT UP, no animated connectors, no looping decoration. Input is never blocked during
  a glide.

## Accessibility

- **Accessible names** (the visible words, in reading order) and **descriptions**, set the way
  `level_map.gd:264-269` sets them today:

  | Node | `accessibility_name` | `accessibility_description` |
  | --- | --- | --- |
  | Floor | "Floor 4, Supply Counter. Next up." | "Chapter 1, Lobby and Administration. {objective} Concept: {concept}" + for LOCKED "Locked until Floor 3 is approved." (the same sentence as the visible note) + for NOT READY "Not ready yet. This floor's cards can't run in the game." |
  | Sub-node | "Floor 4, request C1, Guided. Locked." (state word = the floor's state: Locked, Not ready, Open, Next up, Approved; "Done" once per-request data exists) | "{request description} Requests run in order. Go to floor starts at C1." |
  | START | "Start, Lift Lobby. 3 of 30 floors approved." | "Each approved floor opens the next. Key: locked is a dashed circle with a lock, open is a paper circle with a dot, next up is red with an arrow, approved has a green inner ring and a check, not ready is hatched with an out-of-order sign." |
  | Toolbar | "Previous chapter", "Start", "Next chapter", "Overview" (toggle, pressed state exposed) | — |

- State is never colour-only: each state has its own shape (dashed empty / solid / inner ring /
  hatched), its own badge glyph, and a word in the tag, the card and the KEY. The badge stays
  visible in overview.
- Focus order and Tab order are listed in Input. The tape ring with its `ink` inner line is visible
  on every node fill and on the board.
- Hit targets: floor 72 px, sub-node 40 px, START 120 px, toolbar buttons ≥ 40×40, overview floor
  nodes 40 px. Chapter tags and the KEY card are not interactive.
- Text minimum 12 px everywhere. Overview keeps text at its full size (positions scale, text
  doesn't).
- **`large_text` (×1.2):** every size marked "(n)" above. Floor nodes 80 px, sub-nodes 44 px, fan
  radius 86 px (the 150 px trunk spacing still clears them: leaves ≥ 33 px from every connector), focus tag 288 px, KEY card 240×228,
  toolbar 48 px tall, hint band 56 px and still one row (viewport 820×576), KEY card visible in overview (which pans vertically at both sizes). The rail does
  not scroll (see Floor card budget).
- **`reduce_motion`:** see Motion.
- Overview changes are announced only to the screen reader, through the status note's polite live region; nothing visible appears in the strip.

## Copy

- Title: "FLOOR DIRECTORY". Section: "SELECTED FLOOR". Count (heading row): "{n} of 30 approved" /
  "All 30 approved". Buttons: "GO TO FLOOR", "BACK". Toolbar: "← CH", "START", "CH →",
  "OVERVIEW"; tooltips "Previous chapter", "Start, Lift Lobby (HOME / View)", "Next chapter", "Overview".
- START plate: "START". START card: "GROUND · ENTRANCE" (existing string), "Lift Lobby",
  "Each approved floor opens the next." (existing subtitle), and the note "Your next floor is Floor
  {n}." / "Every floor is approved." / "Nobody is clocked in." (existing).
- KEY card: "KEY" · "LOCKED" · "OPEN" · "NEXT UP" · "APPROVED" · "NOT READY" · "C1-C4 · four requests".
- State notes (existing where marked):
  - NEXT UP: "Your next floor." (existing)
  - OPEN: "Open. You can start it any time." (existing)
  - APPROVED: "Approved. You can visit it again." (existing)
  - LOCKED: "Locked until Floor {n} is approved." (existing)
  - NOT READY: "Not ready yet. This floor's cards can't run in the game."
- Chapter end: focus tag and card note add "End of Chapter {c}" (for example "13 Night Access · OPEN" then "End of Chapter 2" on its own line); accessible description adds "Last floor of Chapter {c}."
- Approved chapter end (branch tips 13, 17, 24, 27): card note and `accessibility_description` add "Next up: Floor {n}, back on the trunk. PG DN or CH → goes there." with {n} = 14, 18, 25, 28; on a controller "Next up: Floor {n}, back on the trunk. RB goes there."
- Request line (one wrapping line, segments joined by " · "): "C1 Guided · C2 Act · C3 Act · C4
  Explain". Segment labels: "Guided", "Act", "Explain", "Debug", "Main + Explain", "Debug + Main +
  Explain". The full guide text ("Debug, Main request, and Explain") goes in the sub-node's
  accessible description.
- Request descriptions (note line when a sub-node is focused, from the guide's rules; each fits 2
  lines at `large_text`):
  - Guided: "Someone points to where to start. Not to the answer."
  - Act: "Read the request, act, run the code and check."
  - Explain: "After the check, answer a question about what the code did."
  - Debug: "Starts with a wrong result. Find the faulty value."
  - Main request: "The floor's main request." (see Open question 5)
  - The line "Requests run in order. GO TO FLOOR starts at C1." is in the sub-node's accessible
    description and the KEY tooltip, not the note (it would not fit the 2-line limit).
- Hint band, five items in one row, 20 px between items: "Move", "Go", "Back", "Chapter",
  "Overview". Keyboard caps (one cap each): "ARROWS", "ENTER", "ESC", "PG UP/DN", "Z". Controller
  caps: D-pad icon, (A), (B), "LB/RB", (Y). No START hint: the START button covers it, and its tooltip
  reads "Start, Lift Lobby (HOME / View)". Measured with the `office_control_hints.gd` constants in Godot
  4.7.2: keyboard 676 px (769 with `large_text`), controller 523 px (592), against 820 px. The old
  six-item set with "Go to floor", two PG caps and a hub hint measured 933 px and did not fit.
- Status note: "Taking the lift to Floor {n}." (existing, now on the ride plate), "Lift cancelled.", "Overview on." and "Overview off." (screen reader only),
  existing `LOAD_ERROR_TEXT`.

## Lift ride (transition into a floor)

When the player enters a floor, a short ride in the office lift plays before the floor loads. This
covers GO TO FLOOR, Enter, Space or A on a floor or sub-node, and clicking the selected node. It
makes the START marker's "Lift Lobby" literal and matches the lift every floor already has in its left wall.

### Hand-off and refusal

1. The map calls `LevelProgress.check_entry(profile, n)` (existing) **before** anything moves.
   - If the result is not `OK`, there is **no ride**. The floor is LOCKED, NOT READY, or its files
     are missing. The map shows the same refusal note as today, and focus stays on the node.
   - If the result is `OK`, the ride starts.
2. Once the ride ends, or the player skips it, the map calls `FloorEntry.enter(tree, profile, n)`.
   That function still goes through `LevelProgress.try_enter`, which is the only scene change. The
   ride never changes scene itself and never decides entry. If `enter` still fails, the ride is
   removed, `LOAD_ERROR_TEXT` shows, and focus returns to the node.
3. While the ride plays, the floor scene preloads with `ResourceLoader.load_threaded_request`, so
   the doors don't open onto a load hitch. The ride passes it to `try_enter(..., preloaded)`; see
   Data and events.

### Staging

**Chosen approach: a small 3D scene inside the lift car, built from the existing `elevator.glb`.**

`features/world/assets/environments/office/modules/elevator.glb` already holds everything a ride
needs, and every floor shell already places it, so the ride matches the floors with no restyling.
I inspected it in Godot. It contains:

- two separate door leaves, each with glass and brass edge trim;
- the car (floor, red carpet, back, sides, ceiling, lamp, handrail);
- a 10 m shaft;
- the indicator panel. The floor number is the amber `ElevatorFloorNumber` `Label3D` from the room
  shells.

The materials are the shared `Office_Elevator*` set. A lift-shaft view from outside was rejected:
it shows mostly empty shaft and the player never sees the car they will step out of.

- **Scene:** `features/world/scenes/office/lift_ride.tscn`, owned by world. It is a `Node3D` that
  instances `elevator.glb` unchanged, plus the new interior pieces below. It has its own
  `Camera3D` and light. The level map adds it as a child, hides the board and rail, and removes it
  after the hand-off.
- **Camera** (checked in renders from `lift_ride.tscn` at 1280×720): x -8.15 (0.08 m from the back
  wall), height **1.40 m**, z 0.9, facing the doors, pitched **up 7°**, vertical FOV **84**. During
  beats 0-3 this frames the header, indicator, both arrows, the doorway and the **whole** button
  panel (all 31 floor buttons, G and B1 included; the old 1.45 m / +10° / FOV 70 cut it to six rows).
  In beat 4 the camera **tilts down to −12°** over the 0.40 s door opening (ease-out), so the
  arrival frame shows the corridor floor tiles and threshold, not only the lit back wall. It never
  travels or shakes. With `reduce_motion` the doors stay closed and the tilt does not happen.
- **Travel cue:** the car doors in `elevator.glb` are opaque from inside, so nothing is seen
  passing. Travel is shown by the indicator stepping and the lit arrow (`Header_ArrowUp`, or
  `Header_ArrowDown` for Floor 25, G → B1), plus the motor sound once it exists. The target floor's
  button on the panel lights from the cut-in and goes out on arrival.
- **Side window:** the car's left wall has a glass window (`lift_car_interior.glb`'s `Window_*`
  pieces), which replaces `elevator.glb`'s `Elevator_CarSide01`; `lift_ride.gd` hides that
  wall, so `elevator.glb` itself is unchanged. Just behind the glass, the `OutsideView` quad draws a flat city with `lift_outside_view.gdshader`: sky, far and near
  blocks with lit windows, the street and the ground under it. Its `height` parameter (metres
  above the street, `LiftRide.outside_height_for`: floor × 3 m, B1 at −24 m) slides from 0 to the
  target over the travel beat (sine ease), so going up the city drops past the window into sky
  and going down to B1 the street rises out of view into ground. With `reduce_motion` it jumps
  straight to the target.
  The quad sits right behind the glass rather than far out: the open left door leaf slides past
  the car wall, and a far quad would show it through the window. The camera never moves, so the
  city still reads as distant.
- **Arrival view:** `lift_shaft_landing.glb` sits outside the doors and is seen only when they
  open in beat 4. Its `Landing_DoorBackLeft` / `Landing_DoorBackRight` slide open together with the
  car leaves. `Landing_NumberPlate` shows the target number as a `Label3D`.
- **2D layer on top: the ride plate.** This is the ride scene's own text. The map's
  `OfficeStatusNote` can't carry it: the note hides when its anchor stops being visible
  (`office_status_note.gd:289-291`), and the ride hides the rail. The plate is a `sidebar` panel,
  bottom centre, 16 px padding, 1 px `paper_edge` border, with three lines:
  1. "FLOOR 12 · Escort Checkpoint": Fredoka caps 14 (17), `cream` (14.09).
  2. "Taking the lift to Floor 12.": Nunito 14 (17), `cream` (14.09). This label is a **polite
     live region**, announced once when the ride starts.
  3. The skip line, "Press Enter or click to skip.", with the A glyph on a controller ("Press (A)
     to skip."): Nunito 14 (17), `quiet_text` on `sidebar` (5.38). A second line underneath reads
     "Esc goes back to the map." ("(B) goes back to the map." on a controller), in the same style.

  Nothing else from the menu is shown.

### Sequence (2.8 s total; times are the `ui-engineer`'s tween lengths)

| # | Beat | Time | Picture | Sound | Text cue |
| --- | --- | --- | --- | --- | --- |
| 0 | Cut in | 0.20 s | map fades to the car interior, doors open, landing at G, indicator "G" | — | ride plate: "Taking the lift to Floor {n}." (live) and the skip lines |
| 1 | Doors close | 0.50 s | both leaves slide to centre, ease-in-out | `lift_door_close` | — |
| 2 | Travel | 1.20 s | doors stay shut; the indicator steps from G to the target and the direction arrow is lit | `lift_motor_loop` (fades in 0.15 s, out 0.2 s) | indicator |
| 3 | Arrive | 0.30 s | indicator holds the target with its amber ▲/▼ arrow switched off | `lift_ding` | the floor-name plate is already up |
| 4 | Doors open | 0.40 s | car leaves and the landing's `Landing_DoorBackLeft/Right` slide apart together; the camera tilts down to −12° onto the open doorway and corridor floor | `lift_door_open` | — |
| 5 | Hand-off | 0.20 s | fade to `ink`, then `FloorEntry.enter` | — | — |

- **Indicator steps:** the indicator shows at most **8 values**: G, then evenly spaced floors, then
  the target. Floor 3 shows G·1·2·3. Floor 24 shows G·3·6·10·13·17·20·24. Floor 25 shows G·B1.
  Each step is at least 150 ms, which is under 7 changes a second. The steps are amber text
  changes, not light flashes; nothing in the ride changes brightness by more than one gentle fade.
- **The ▲/▼ arrow** next to the number is steady (not blinking) during travel and off on arrival.

### Ride input

- Map input is **locked** only while the ride plays. Focus, the toolbar and map navigation don't
  respond.
- **Skip:** `ui_accept` (Enter, Space, A) or a mouse click goes straight to beat 5. The sound
  stops, there is no ding, the fade lasts 0.2 s, and the hand-off follows.
- **Back cancels:** `ui_cancel` (Esc, B) stops the ride at any beat before the hand-off.
  - The sound stops, and a 0.2 s fade (an instant cut with `reduce_motion`) returns to the map.
  - The rail and board come back with focus on the same node.
  - The map's status note shows "Lift cancelled." Any preloaded scene is dropped.
  - No progress changes, because entry only happens at the hand-off.
- No hint band is shown; the ride plate's skip lines replace it.

### Ride reduced motion

With `reduce_motion` on:

- The map cuts (no fade) to the car with its doors **already closed** and the indicator already on
  the target floor.
- The ding plays at once, the scene holds for 0.6 s, and then the hand-off follows with no fade.
- Nothing slides, steps or eases.
- The total is about 0.6 s, and skip and Back both still work.
- The ding still plays on the `SFX` bus, so it follows the Effects volume and is silent at 0.
- Fades: every fade outside reduced motion lasts at least 0.2 s and goes to `ink`. No frame is ever
  white or full-bright; the "bright warm" landing in beat 4 is the lit car's own colour.

### Ride sound

Audio follows `.agents/skills/between-lines-audio/`: "a gentle … elevator … cue to mark transition
only when the scene visibly changes". The cues are short, warm and mechanical, never alarm-like.

| Cue | File | Status | Bus | Level / notes |
| --- | --- | --- | --- | --- |
| Door close | `shared/assets/audio/sfx/lift_door_close.wav` | **needed** | `SFX` | soft rubber-and-runner slide, about 0.5 s, peak around -12 dBFS |
| Motor hum | `shared/assets/audio/sfx/lift_motor_loop.wav` | **needed** | `SFX` | seamless loop of 1-2 s, low and steady, about 6 dB under the ding; tweened in and out by the player node, never cut hard |
| Ding | `shared/assets/audio/sfx/lift_ding.wav` | **needed** | `SFX` | a single warm bell, about 0.6 s with a natural decay, the loudest cue (around -9 dBFS peak), no second chime |
| Door open | `shared/assets/audio/sfx/lift_door_open.wav` | **needed** | `SFX` | a mirror of the close, 0.4 s |
| UI click on GO TO FLOOR | `shared/assets/audio/sfx/ui_click.wav` | **exists** | `SFX` | unchanged; it plays before the ride starts |
| Menu music | `shared/assets/audio/music/menu_theme.wav` | **exists** | `Music` | fades out over beats 1-2 (1.0 s) and stays off; the floor owns its own audio |

- Every cue plays on the existing `SFX` bus (`default_bus_layout.tres`), so the Effects volume
  in the settings memo (`sfx_volume`, 0-100) applies. At 0 the ride is silent and is still fully
  readable from the picture.
- No cue may raise its own volume above the bus or bypass it.
- **Ships silent (decided):** the ride plays each cue only if its file exists, and skips it
  silently otherwise. No agent owns audio yet; see Open question 10.

### Sound is never the only cue

| Sound | Visible equivalent |
| --- | --- |
| Door close / open | the leaves moving; with `reduce_motion`, the closed doors |
| Motor hum | the indicator stepping and the lit direction arrow |
| Ding | the indicator stopping on the target, the ▲/▼ arrow switching off, and the floor-name plate |

### Ride accessibility

- The ride's root has the accessible name "Lift ride to Floor 12, Escort Checkpoint." The ride plate's live
  label (polite) announces "Taking the lift to Floor 12." once at the start. Nothing is
  announced per indicator step.
- There is no flashing, as described under Indicator steps. The lamp and the landing are steady.
- Text cues are at least 14 px and stay at most the board's size, and `large_text` applies to the
  plate and the status note.
- The ride never runs for a refused floor, so a locked floor gives no false sense of progress.

## Data and events

## Data and events

Existing (read only):

- `FloorDirectory` (`features/progression/scripts/progression/floor_directory.gd`): `count`,
  `title_for`, `chapter_for`, `chapter_title`, `chapter_short`, `chapter_first_floor`,
  `chapter_last_floor`, `CHAPTER_FIRST_FLOORS` [1, 9, 14, 18, 25, 26, 28].
- `LevelProgress` (`level_progress.gd`): `is_unlocked`, `is_approved`, `next_floor`,
  `blocking_floor`, `approved_count`, `check_entry`, `try_enter`.
- `FloorEntry` (`features/ui/scripts/ui/floor_entry.gd`): `enter(tree, profile, n)`,
  `last_entered_floor`.
- `ProfileFloorRecord.approved` is the only completion data. There is no per-request record.

Emitted by the map (internal signals, owned by `features/ui`): `floor_selected(n)`,
`challenge_selected(n, index)`, `enter_requested(n)`, `overview_toggled(on)`. Only
`enter_requested` reaches `FloorEntry`, and only after `LevelProgress.check_entry` returns `OK`
and the lift ride finishes or is skipped.

**Lift ride (`features/world`, new):** `LiftRide.play(target_floor: int, reduce_motion: bool)`.
It reads `FloorDirectory.title_for` for the floor-name plate. It emits `ride_finished` and
`ride_skipped`, and it has no access to progress. It never calls `try_enter`.

**In place in `features/progression` (gameplay-engineer):**

1. **Floor briefs:** `FloorDirectory.objective_for(n)`, `concept_for(n)` and
   `challenge_kinds_for(n) -> Array[String]` (4 entries).
2. **Availability:** `FloorDirectory.needs_interpreter(n)` (true for 26-30), and
   `LevelProgress.check_entry` returns `ERR_UNAVAILABLE` for those floors, so entry is refused in
   logic. The map **and the main menu** must handle `ERR_UNAVAILABLE` with the NOT READY line
   ("Not ready yet. This floor's cards can't run in the game."). Continue skips floors that need
   the interpreter.
3. **Preloaded entry:** `try_enter(tree, profile, n, preloaded: PackedScene = null)` changes scene
   with `change_scene_to_packed` only when the preloaded scene's path matches the floor; otherwise
   it loads from file as before. The ride passes the scene it preloaded through `FloorEntry.enter`.

**Still needed, optional:**

- **Request progress:** `ProfileFloorRecord.challenges_done: int` (0-4; requests
   run in order, so a count suffices), saved with the record, set by the run lifecycle. Without
   it, sub-nodes show only the floor-level state (see the table above).

**Needed input actions (`ui-engineer`, project settings change to be explained):**
`map_prev_chapter`, `map_next_chapter`, `map_hub`, `map_overview`, `map_pan_left/right/up/down`.

`PREREQUISITES` / `prerequisites_for` / `dependents_of` exist in code but `LevelProgress` does not
use them. For the record, the graph as coded (floor: needs): 2:1 · 3:2 · 4:3 · 5:3 · 6:4,5 · 7:6 ·
8:7 · 9:3 · 10:9 · 11:10 · 12:9 · 13:11,12 · 14:8 · 15:14 · 16:9,14 · 17:15,16 · 18:8 · 19:18 ·
20:19 · 21:19 · 22:21 · 23:17,20,22 · 24:23 · 25:13,24 · 26:25 · 27:26 · 28:25 · 29:27 · 30:28,29.
Its comment says it comes from this file. It did not; this file only records it. See Open question 1.

## Art needed (`ui-artist`)

Most of the board is drawn in code, as the rest of the paper UI is (`OfficeIcons`, `StyleBoxFlat`).
New files:

| File | Size | Format | Use | Notes |
| --- | --- | --- | --- | --- |
| `features/ui/assets/ui/map/level_map_hub.svg` | 160×160 | SVG | START marker at the trunk base (decided: the dial **is** the START marker) | A round lift floor-indicator dial: thick dark-brown outline, `kraft_light` face, `ink` tick marks, a `tape` needle, a small "G". Flat fills, no gradients, no text besides "G". One state. Must read at 60 px (overview). |
| `features/ui/assets/ui/map/level_map_hub_large.svg` | 192×192 | SVG | `large_text` | Same art, redrawn line weights so outlines stay 4 px. Skip if the 160 file scales cleanly; the artist decides. |

`ui-engineer` adds the procedural pieces: the `OUT_OF_ORDER` glyph in `office_icons.gd` (a small
sign hanging from a nail on two strings, with one diagonal stroke across it, in the same line style
as `LOCK`), the hatch, the dashed and dotted rims, the KEY card mini nodes, and the toolbar. No green
gems, gold rails, vines or wood from the reference: only its structure is used.

Reused: `menu_office_dressing.svg` behind the board, Fredoka, Nunito.

### Lift ride 3D assets (`blender-designer`)

**Reuse:** `features/world/assets/environments/office/modules/elevator.glb`, unchanged. It already
has door leaves and glass that animate as separate meshes, the car, the shaft and the indicator,
plus the `ElevatorFloorNumber` `Label3D` pattern from the room shells. All motion is done with
tweens in Godot, so **no Blender animation** is needed. New pieces use only the existing
`Office_Elevator*` materials (Brass, Amber, Indicator, Frame, Shaft, Car) and the
`elevator_office_paper_grain.png` texture, and follow `docs/design/floor-asset-guide.md`: bevels on
freestanding pieces and the same line and flat-fill style.

| Asset ID | Export path | Parts | Size (m) | Animates in Godot |
| --- | --- | --- | --- | --- |
| `lift_car_interior` | `features/world/assets/environments/office/modules/lift_car_interior.glb` | `Header`, `Header_IndicatorWindow`, `Header_ArrowPlate`, `Header_ArrowUp`, `Header_ArrowDown`, `ButtonPanel`, `ButtonPanel_Button01`-`30` (no `25`), `ButtonPanel_ButtonG`, `ButtonPanel_ButtonB1` (numbered by `Label3D`s, target lit during the ride), plus static decor (handrails, wall panels, kick plates, upper and lower control plates with alarm, key switch and door open/close buttons, capacity plate, ceiling camera, left-wall window; see `floor-asset-guide.md`) | header 0.06 × 0.30 × 1.60; panel 0.04 × 0.60 × 0.24 | `Header_ArrowUp` / `Header_ArrowDown` swap their material on and off; the floor number is a `Label3D` 1 cm in front of `Header_IndicatorWindow` (x ≈ -7.272) |
| `lift_shaft_landing` | `features/world/assets/environments/office/modules/lift_shaft_landing.glb` | `Landing_Wall`, `Landing_SlabEdge`, `Landing_Sill`, `Landing_DoorBackLeft`, `Landing_DoorBackRight`, `Landing_DoorTrack`, `Landing_NumberPlate` (number as a `Label3D`) | 2.10 wide × 3.0 tall × 0.10 deep | `Landing_DoorBackLeft/Right` slide open with the car leaves in beat 4; seen only on arrival |

Both are placed **with no offset** in `elevator.glb`'s coordinates. No pocket covers: the open
doors don't show past the frame.

## Contrast (calculated; not in the verified list)

| Pair | Ratio | Use |
| --- | ---: | --- |
| `ink` on `cream` | 14.74 | node numbers, sub-node labels, focus tag, KEY rows |
| `cream` on `sidebar` | 14.09 | START plate label |
| `ink` on `tape` | 10.28 | NEXT UP flag |
| `ink` on `kraft_light` | 10.08 | toolbar buttons |
| `tape` on `sidebar` | 9.83 | chapter tags, focus ring |
| `HINT_TEXT` on `sidebar_edge` | 9.14 | hint band labels |
| `paper_edge` on `sidebar` | 6.91 | rims, LOCKED dashes and connectors at full alpha, LOCK badge glyph |
| `ink` on `#A39276` | 5.39 | NOT READY number, hatch, card tag |
| `quiet_text` on `sidebar` | 5.38 | LOCKED numbers and sub-node labels, count |
| `quiet_text` on trunk band `#3A2D20` | 4.60 | LOCKED number where a trunk floor overlaps the trunk band |
| `kraft_dark` on `cream` | 5.28 | card first line, KEY header, focused-request bar |
| `#A39276` on `sidebar` | 5.15 | NOT READY disc against the board |
| `cream` on `stamp_red` | 4.91 | NEXT UP number |
| `stamp_green` on `cream` | 4.77 | APPROVED inner ring, CHECK badges (graphic ≥ 3:1) |
| `kraft_dark` on `sidebar` | **2.67, fails** | not used on the board |
| `stamp_red` on `sidebar` | **2.87, fails as an edge** | so the red node keeps its `paper_edge` rim |
| `stamp_green` on `sidebar` | **2.96, fails** | so the APPROVED ring sits inside the cream face |
| `tape` on `cream` | **1.43, fails** | not used as a bar or text on the card |
| `paper_edge` 50% over `sidebar` | **2.80, fails** | not used; LOCKED connectors are full alpha, dashed |

## Acceptance checks

1. At 1280×720 and 1920×1080, START with its plate, the trunk, seven chapter tags, all 30 floors
   and their C1-C4 leaves render. No two discs, tags, the START plate or focus tags overlap at
   100%, in overview, or with `large_text`. No connector is visible behind any text.
1a. **Disc-to-connector clearance:** no leaf disc touches any connector; every leaf edge is at
   at least 16 px edge to edge from every connector at both text sizes (measured 18.1 px, 19.8 px with
   `large_text`). The only discs closer than 6 px are a floor's own adjacent leaves (3.0 px).
1b. **Dead-end branches:** no connector joins 13→14, 17→18, 24→25 or 27→28. Chapter-end floors
   (8, 13, 17, 24, 25, 27, 30) draw 12 px larger with a gapped 2 px `paper_edge` second ring (never `tape`) and say "End of Chapter
   {c}" in their tag and card. Selecting locked Floor 14 shows "Locked until Floor 13 is approved."
1c. With Floor 13 approved, focusing it shows and announces "Next up: Floor 14, back on the trunk.
   PG DN or CH → goes there." ("RB" on a controller); likewise 17→18, 24→25, 27→28. Returning to
   the map after Floor 13 is approved focuses Floor 14 (`next_floor`), not 13; with every floor
   approved or unavailable, START.
2. Nothing on the map draws inside the hint band; the band text sits on its opaque fill. The status
   note strip appears directly above the band only while a note shows, and the camera keeps the
   focused node, its leaves and tag clear of it.
3. Overview keeps 40 px floors (44) at least 12 px apart, keeps 12 px text, pans **vertically
   only**, and the KEY card stays visible at both text sizes. Floor 1 at the bottom and Floor 30
   at the top can both be reached by panning or by focus.
3a. The hint band is one row at both text sizes and both devices; no hint is clipped.
3b. Every sub-node CHECK badge sits on the fan ray, outside its disc, and touches no other disc.
3c. Focus every floor in turn at 100%, at both text sizes: its focus tag (and the NEXT UP flag on the
   NEXT UP floor) overlaps no floor disc, leaf, chapter tag or START plate, and stays inside the
   camera safe area. The state badge is drawn above the focus ring. No `tape` ring appears
   anywhere except as focus.
4. With a new profile, Floor 01 is focused, shows NEXT UP (red, arrow badge, flag), and the camera
   centres on it. Floors 2-25 are dashed with a lock. 26-30 are hatched NOT READY.
5. Each state is identifiable in a greyscale screenshot by shape + badge glyph alone, at 100% and
   in overview.
6. Every row of the arrow-to-target table holds for all 30 floors and START. Up never moves to a
   lower floor and Down never to a higher one. Each branch is entered with the arrow nearest its
   first curve (9 Left → 10, 14 Right → 15, 18 Left → 19, 26 Right → 27); a branch tip has no onward arrow.
   From any leaf, the arrow nearest its twig returns to its floor.
7. Tab visits START, 1…30, ← CH, START, CH →, OVERVIEW, GO TO FLOOR, BACK in that order.
8. Enter or Space on a locked floor shows "Locked until Floor {n} is approved." and stays. Enter on
   26 shows the NOT READY line and does not change scene.
9. Esc in overview turns overview off; a second Esc returns to the main menu.
10. Every toolbar button works by mouse and is at least 40×40. Clicking a half-visible node
    re-centres on it.
11. With `large_text`, the card for Floors 8, 9, 24, 25 and 30 shows every block with no "…" and no
    rail scrolling; the branding subtitle is hidden; the rail's last pixel (BACK plus padding) is at
    or above y 720.
12. Returning from Floor 04 focuses Floor 04.
13. With `reduce_motion`, focus changes, overview and hover/press all change with no tween.
14. No text below 12 px in any mode. No horizontal scrolling of text anywhere (the map camera may shift sideways for a branch).
15. A screen reader on a sub-node reads, for example, "Floor 4, request C1, Guided. Locked."
16. **Lift ride:** GO TO FLOOR on an open floor plays close → travel → ding → open in 3.0 s or less,
    then the floor loads through `FloorEntry.enter`. The lift is `elevator.glb`, unchanged.
17. Entering a LOCKED, NOT READY or missing floor plays **no** ride, and the refusal note shows.
18. The indicator shows at most 8 values ending on the target, at least 150 ms apart, and nothing
    flashes. Floor 25 reads G → B1 with `Header_ArrowDown` lit.
    Nothing is visible through the closed doors during travel; on arrival the landing doors open
    with the car leaves. With no `lift_*.wav` files present, the ride plays silently with no error.
    `ERR_UNAVAILABLE` (floors 26-30) shows the NOT READY line on the map and main menu, and
    Continue skips those floors.
19. Enter, Space, A or a click during any beat skips straight to the hand-off, and the floor loads.
    Esc or B cancels: the map returns with focus on the same node and the note "Lift cancelled."
    No other input does anything during the ride.
20. With `reduce_motion`, the ride shows closed doors and the target number, plays the ding, and
    hands off after about 0.6 s with no slide, scroll or fade.
21. With Effects volume at 0, the ride is silent and its result can still be read: the indicator,
    and the ride plate's floor name and "Taking the lift to Floor {n}." line. The cues play only on
    the `SFX` bus (the reduced-motion ding included), and the menu music fades on the `Music` bus.
22. The camera never travels or shakes; its only motion is the 19° pitch-down during beat 4 (none with `reduce_motion`). The ride plate stays visible for the whole ride while the
    rail is hidden. Its live label announces the ride once. The plate scales with `large_text`, and
    its skip line is at least 4.5:1 (`quiet_text` on `sidebar`, 5.38). No frame is white.
23. In the ride, the travel frame (render from `lift_ride.tscn`, 1280×720) shows the header, the
    indicator, both arrows and the whole button panel including G and B1; the arrival frame shows
    the open doorway with the corridor **floor tiles** visible, not only the back wall.
24. "NEXT UP" and "NOT READY" never break across lines anywhere; a wrapped focus tag breaks before
    " · "; the request line breaks only after " · ".
25. GO TO FLOOR is enabled on a LOCKED or NOT READY floor; pressing it shows and announces the
    refusal. The next-chapter button reads "CH →" with the icon after the text.
26. Card blocks are sized to their text with 4 px gaps; on a floor with short text the spare height
    is below the note line, not between blocks.
27. Examples and copy use the real floor names (Floor 12 is "Escort Checkpoint").

## Open questions

1. **Unlock rule:** *decided.* Floors unlock one after another (floor n needs floor n-1), as
   `LevelProgress` does today. `PREREQUISITES` is not used by this map.
2. **Demo scope:** the product invariant says exactly two challenges, but the directory shows 30
   floors × 4 requests. This predates the redesign. *Recommendation:* the product owner confirms
   that the directory is campaign scope.
3. **Per-request progress (`challenges_done`):** worth adding now? *Recommendation:* yes, once the
   run lifecycle writes floor records. Until then, ship the floor-level display above.
4. **Rail width:** the built menus use 380 px with a uniform ×1.5 at 1080p. The design system says
   360 / 420 px with a 1.15 font scale. *Recommendation:* match the built menus and update
   `design-system.md` to "Rail 380 px at 1280×720; menus scale uniformly with `canvas_items`."
5. **"Main request"** (C4 on floors 24, 25 and 30) is not defined in the challenge guide.
   *Recommendation:* the design owner adds one line to the guide. Until then, use the placeholder
   description.
6. **Starting a specific request** (Enter on C3 starts at C3): not possible with today's data.
   *Recommendation:* no for now. Requests run in order, and the copy says so.
7. **KEY card size at 100%:** with the toolbar it takes the top-right 270 px of the viewport out of
   the camera safe area. *Recommendation:* ship as is; if playtests show cramped panning, let the
   KEY fold to its header (a later toggle), not shrink below 12 px text.
8. **Preload during the ride:** *closed.* `try_enter` accepts a `preloaded` `PackedScene` (see Data
   and events).
9. **Back during the ride:** *decided.* Back cancels and returns to the map, as the accessibility
   review recommended, and confirm or click skips. The ride never traps a player who chose the
   wrong floor.
10. **Lift sounds:** *decided.* The ride ships silent and plays a cue only if its file exists.
    Supplying the four `lift_*.wav` files later is still unowned.
11. **Door pockets:** *closed.* The open doors don't show past the frame; no covers.
12. **Arriving in the floor:** the doors open in the ride, then the floor starts with the player
    already out of the lift. *Recommendation:* keep it that way for now. Later, the floor shell's
    own `elevator.glb` doors can open on spawn, which the world owners would own.
13. **Built layout is radial:** `office_map_layout.gd` (spokes, `FLOOR_TURN`, `OVERVIEW_SCALE`
    0.28, `HUB_ARROWS`) implements the replaced hub layout. *Recommendation:* the `ui-engineer`
    replaces its constants with the climbing-tree table (floor centres, leaf directions, chapter
    tag positions, overview 0.35 / 0.38, chapter-end tips) and the arrow table above as test data. The numbers here
    come from a scratch layout of the same formulas, not from the built class.
14. **Trunk colour** `#3A2D20` has no token. It is decoration with no meaning, so no contrast
    target applies. *Recommendation:* add it to the design system as `trunk` if it is kept.
