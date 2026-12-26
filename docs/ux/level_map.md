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

> **Update (BLS-53): no chapters on the map.** The map is one continuous tree of floors and
> their C1-C4 challenges. Removed: the chapter tags on the board, the toolbar's "← CH", START
> and "CH →" buttons (the toolbar is only OVERVIEW now), Page Up / Page Down and LB / RB chapter
> jumps (and the `map_prev_chapter` / `map_next_chapter` input actions), the bigger chapter-end
> floors with their second ring, the "End of Chapter" and "back on the trunk" lines, "CH n" on the
> card ("FLOOR 04" only), and the chapter data in `FloorDirectory`. The hint band has four items:
> Move, Go, Back, Overview. The START stop on the map and the Home key still go to the Lift Lobby.
> Chapter wording further down in this file describes the earlier design.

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
| |                    | | | hint band (opaque): Move  Go  Back  Overview |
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
  when a branch floor or its leaves would leave the safe area (branches reach x -822 and 478; the
  viewport shows 820 px).

**The tree (climbing, bottom to top, dead-end branches).** Canvas origin is the START marker's
centre; y grows downward (Godot), so the tree climbs into negative y. Floor 1 is at the bottom,
Floor 30 at the top.

- **Trunk:** a band that winds from START (0, 0) through each trunk floor to Floor 30 (y -2940),
  `#3A2D20` (no token; decoration only, it carries no information), drawn behind everything
  except the board background. Trunk floors sway up to 70 px either side of x 0, each towards its
  own leaf side, so the trunk reads as a growing branch and its links leave a floor on the side
  away from its leaves.
  - **One curve, not straight segments.** The trunk path is a single smooth curve through
    START→1→…→8→9→14→18→25→26→28→29→30. Each trunk link P1→P2 (neighbours P0 before, P3 after) is
    a cubic Bézier with controls `c1 = P1 + 0.25 × (P2 − P0) / 3` and `c2 = P2 − 0.25 × (P3 − P1) / 3`
    (Catmull-Rom tangents at **half** the usual 0.5, so bends stay gentle and never overshoot).
    The ends leave and arrive vertically: on START→1 `c1 = P1 + (0, (P2.y − P1.y) / 3)`, and on
    29→30 `c2 = P2 − (0, (P2.y − P1.y) / 3)`. Sample each link at **24 segments**
    (25 points). New pure function `OfficeMapLayout.link_points(link: Vector3i) ->
    PackedVector2Array` returns these points for trunk links and the existing quadratic for branch
    links, and is the **only** source for the band, the 4 px trunk connectors on top of it,
    `office_map_obstacles.gd` and the focus departures, so the four never disagree.
  - **Taper from base to crown.** The band is **26 px** wide at START and narrows linearly by
    trunk link to **14 px** at Floor 30: link *i* of 16 (START→1 is 1) runs from
    `26 − 0.75 × (i − 1)` to `26 − 0.75 × i` px, interpolated along its samples. Draw each link as
    one filled polygon offset ±width/2 along the sample normals (antialiased), with a filled circle
    of the local width at every trunk floor and at START, so there are no seams or notches.
    Overview multiplies every width by the overview scale, as today.
- **Boughs:** under every branch link, the same quadratic curve as its connector is drawn as a
  `#3A2D20` band that tapers linearly along the branch from **16 px** at the fork floor to
  **8 px** at the tip (CH2 over 4 links, CH3 3, CH4 6, CH6 1), with the same polygon-and-circle
  construction. The 4 px `paper_edge` connector draws on top, centred. Measured with the leaf
  table: every leaf disc and every other floor's disc stays **≥ 10.2 px** (12.5 px with
  `large_text`) outside any band or bough edge, measured on the continuous curve; the drawn
  band's 1 px antialiased edge comes about 0.5 px closer (closest: Floor 9's C4 and the 8→9
  band). The band
  and boughs are **not** obstacles for focus tags, leaders or chapter tags (those are opaque
  pills and may sit over the bark); the 4 px connectors on top stay obstacles, as today.
- **Bark stubs (decoration):** ten short, non-interactive stubs break the long trunk runs. Each
  leaves the trunk curve at the midpoint sample (t = 0.5) of its link, is **30 px** long from
  the curve's centre line, tapers from **9 px** at the base to **4 px** with a round tip, and is
  `#3A2D20`, drawn with the band (behind connectors). They are not focus targets, not in the focus
  table, not announced, and hidden in overview. They are added to the obstacle set for focus-tag
  and leader placement. None points at a dead-end gap (13→14, 17→18, 24→25, 27→28), and they are
  never `paper_edge`, so they cannot read as a path. Angles are Godot degrees (−45 up-right,
  −135 up-left); base points are approximate and come from `link_points`:

  | Link | Base (approx.) | Angle | Link | Base (approx.) | Angle |
  | --- | --- | --- | --- | --- | --- |
  | 1→2 | 2, -277 | −135 | 6→7 | 0, -1025 | −45 |
  | 2→3 | 0, -425 | −45 | 7→8 | -4, -1174 | −135 |
  | 3→4 | 0, -575 | −135 | 9→14 | -4, -1555 | −45 |
  | 4→5 | 0, -725 | −45 | 14→18 | -4, -1860 | −135 |
  | 5→6 | 0, -875 | −135 | 26→28 | -22, -2540 | −135 |

  Measured: every stub stays **≥ 46 px** edge to edge from every disc, leaf, other connector,
  chapter tag and the START dial at both text sizes.
- **Board background (decoration, drawn first):** a faint ledger sheet under the tree, drawn in
  `office_floor_map.gd` at the start of `_draw()`, clipped to the map viewport, in canvas space so
  it pans and zooms with the tree. No art file, shader or texture. Every mark is **darker** than
  `sidebar` (a mix toward `sidebar_edge`), so no text, rim, glyph or connector on the board loses
  contrast (see Contrast). Opaque colours are used, not alpha, so overlaps never stack darker.
  - **Chapter washes:** the two long left-hand branches, **CH2 and CH4**, get a soft two-step
    wash so the board reads as two leafy zones. Each is a round-capped capsule along the
    chapter's floor centres in order (CH2 9→13, CH4 18→24) in `#281F16` (`sidebar` 20% toward
    `sidebar_edge`), with an inner capsule in `#241C13` (40%) on top. Radii: **CH2 72 px outer,
    56 px inner; CH4 120 px outer, 96 px inner.** Each radius stays ≥ 8 px clear of every other
    chapter's disc and leaf at both text sizes (measured: CH2 may reach 91 px, 81 px with
    `large_text`, before touching Floor 14 C1; CH4 may reach 176 px, 170 px). CH2's own leaves
    may extend past its wash edge. No other chapter has a wash: CH6's would have to stay under
    54 px to clear Floor 28 C4, which only reads as a halo. Washes carry no meaning; the chapter
    tag, card and accessible description still name the chapter.
  - **Ledger rules:** 1 px horizontal lines in `#1F170F` (70% toward `sidebar_edge`) across the
    full viewport width at canvas y = every multiple of **48 px** (y 0 runs through START), drawn
    over the washes. Snap each line to a whole screen pixel. In overview draw only every third
    line (every 144 canvas px: 50 px on screen at 0.35, 55 px at 0.38), so the sheet never turns
    into fine noise.
  - **Draw order:** board fill, washes, rules, trunk band, boughs and stubs, connectors and twigs,
    nodes, tags. LOCKED discs stay unfilled, so rules and washes show through them, as the board
    does today; their number only gains contrast.
  - **Still:** the background has no motion of its own, no parallax and no drift. It moves only
    with the camera, so `reduce_motion` needs nothing extra. It is not focusable and not in the
    accessibility tree. `large_text` does not change it.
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
  270 up). This table is the layout's source; the engineer can hard-code it. It matches the
  built `FLOOR_CENTRES` and `LEAF_DIRECTIONS` (trunk sway ±70 px, branch origins 9/14/18 at
  x 50/-50/50). The trunk sway and branch shift (±70 / ±50 px) moved these centres away from the earlier straight
  trunk at x 0, and all clearances here were re-measured on the moved centres. The organic-branch
  drawing revision on top of that **does not move any floor**: the branch floors
  already sit on rising arcs (the a0 + `turn` rule above), and every leaf, badge and tag
  clearance below depends on these centres, so the new shape comes from the curved, tapering
  trunk, the boughs and the stubs instead.

  | Floor | Centre | Leaves | Floor | Centre | Leaves | Floor | Centre | Leaves |
  | ---: | --- | ---: | ---: | --- | ---: | ---: | --- | ---: |
  | 1 | -70, -200 | 180 | 11 | -240, -1572 | 140 | 21 | -382, -2241 | 145 |
  | 2 | 70, -350 | 0 | 12 | -366, -1670 | 150 | 22 | -507, -2342 | 150 |
  | 3 | -70, -500 | 180 | 13 | -475, -1787 | 320 | 23 | -618, -2457 | 155 |
  | 4 | 70, -650 | 0 | 14 | -50, -1680 | 180 | 24 | -714, -2585 | 325 |
  | 5 | -70, -800 | 180 | 15 | 98, -1739 | 65 | 25 | 70, -2280 | 0 |
  | 6 | 70, -950 | 0 | 16 | 234, -1824 | 40 | 26 | -40, -2440 | 180 |
  | 7 | -70, -1100 | 180 | 17 | 352, -1931 | 225 | 27 | 147, -2525 | 70 |
  | 8 | 70, -1250 | 0 | 18 | 50, -2040 | 0 | 28 | 0, -2640 | 0 |
  | 9 | 50, -1440 | 0 | 19 | -102, -2089 | 110 | 29 | -50, -2790 | 180 |
  | 10 | -100, -1494 | 115 | 20 | -247, -2157 | 135 | 30 | 0, -2940 | 260 |

- **Canvas:** everything spans x -822..478, y -3046..98 (with `large_text` leaves). With a 40 px
  margin the canvas is **1480×3230** (x -913..567, y -3090..140); since the trunk sway the
  margin is 91 px at each side, kept so the overview centre (x -172) is unchanged.
- **Connectors (30):** trunk links START→1→…→8→9→14→18→25→26→28→29→30 follow the trunk curve (`link_points`, above), centred on the band; branch links
  9→10→11→12→13, 14→15→16→17, 18→19→…→24 and 26→27 are quadratic curves whose control point is the
  chord midpoint pushed **upward** by 0.10 × the chord length (a rising bough), centred on their bough. 4 px `paper_edge`
  (6.91:1 on `sidebar`) when the destination is open, 10/8 px dashes when locked.
  `FloorDirectory.PREREQUISITES` is not drawn.
- **Leaves (C1-C4):** four 40 px discs (44 with `large_text`) on a 78 px fan (86) centred on the
  floor's **leaf direction** in the table, at −48°, −16°, +16°, +48° from it. C1 is the most
  counter-clockwise, then C2-C4 clockwise. Each hangs on a 3 px `paper_edge` twig. Directions
  were chosen per floor in a scratch layout of these coordinates to keep the most room. Measured
  with one table for both sizes: every leaf clears every connector by **≥ 16 px edge to edge** (measured on the curved trunk: 18.0 px, 19.8 px with
  `large_text`); the closest disc pair is a floor's own adjacent leaves, **3.0 px** (3.4 px); no
  leaf touches another floor's disc; every floor disc is ≥ 70 px from connectors that aren't its
  own (measured 75.1 px, 71.1 px with `large_text`; closest: Floor 10 and the 9→14 link).
- **Chapter tags** (pill 64×28, 72×32 with `large_text`), each beyond its branch tip or beside its
  trunk floor: CH1 (110, -80); CH2 (-557, -1875); CH3 (442, -2012); CH4 (-786, -2681);
  CH5 (-50, -2280); CH6 (251, -2585); CH7 (-130, -2640). Clearance from every disc and connector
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
  the rim. Leaves, twigs, bark stubs, chapter tags and the START plate hide; the trunk band, boughs and chapter washes stay (scaled), and the ledger rules thin to every third line; the START dial draws at 60 px.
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

### How it is built

The screen is scenes, a Godot Theme and Blender art; no script builds or styles UI nodes.

| Piece | File | What it holds |
| --- | --- | --- |
| Theme | `features/ui/resources/themes/level_map_theme.tres` | every map style as a type variation (`MapBoard`, `MapRail`, `FloorCard`, `TagNextUp`, `FloorNumber`, `RidePlate`, ...), with the font variations in `features/ui/resources/fonts/`. Applied on the `LevelMap` root only, so the shared menu components keep their own look. `large_text` swaps in a copy with sizes up to 24 px ×1.2 (`LevelMap.large_text_theme`) |
| Screen | `features/ui/scenes/ui/menus/level_map.tscn` | rail, board, toolbar, KEY, hint band, status note, lift backdrop, dim, ink, intro skip plate and the overview announcer, laid out with anchors and containers |
| Board | `features/ui/scenes/ui/components/map/office_floor_map.tscn` | the whole tree at its canvas positions: ledger, washes, trunk and boughs (tapered `Line2D`), stubs, connectors, twigs, chapter tags, START, 30 floors and 120 requests. Each stop's arrow neighbours are set in the scene. `OfficeFloorMap` only moves the camera, shows states and asks to enter |
| Stops | `office_floor_node.tscn`, `office_request_node.tscn`, `office_map_hub.tscn` | one script, `OfficeFloorNode`, swaps each state's disc, badge and number style |
| Card, KEY, ride plate | `office_floor_card.tscn`, `office_map_key.tscn`, `office_lift_ride_host.tscn` | the scripts only fill in text |
| Art | `features/ui/assets/ui/map/*.png` | rendered from `art_source/ui/level_map/level_map_ui.blend` (run its `build_level_map_ui` text block to re-render). The START dial is still `level_map_hub.svg` |
| Buttons | `features/ui/resources/themes/office_theme.tres` | the shared `OfficePaperButton` looks for every screen: `PaperButton`, `PaperButtonPrimary`, `PaperButtonPrimaryOnPaper`, `PaperButtonIcon`, `PaperButtonItem` and `PaperButtonItemPrimary` (styles, colours, font, focus rings, badge). It is the project theme (Project Settings, GUI, Theme, Custom), so buttons built in code get it too. Icons are `features/ui/assets/ui/icons/*.png`, rendered from `art_source/ui/office_icons/office_icons.blend` (text block `build_office_icons`). The button script picks the variation and draws only the focus rings, badge and ON/OFF word. GO TO FLOOR and BACK use the left-aligned item layout, like the main menu rail |
| Map buttons | `features/ui/scenes/ui/components/map/map_button.tscn` | a plain Button with no script; every look is in `level_map_theme.tres`: `MapButton` (paper textures, ink font and icon colours, focus ring), `MapToolButton` (the 14 px toolbar: CH, START, CH, OVERVIEW) and `MapRailButton` (left-aligned GO TO FLOOR and BACK). Each instance sets only its text, icon and variation; `level_map.gd` connects `pressed`, and swaps the Overview icon. The paper and focus-ring PNGs are in `features/ui/assets/ui/buttons/`, rendered from `art_source/ui/buttons/paper_buttons.blend` (text block `build_paper_buttons`). Other screens still use the scripted `OfficePaperButton` |

The map's component scenes are in `features/ui/scenes/ui/components/map/` and their scripts in `features/ui/scripts/ui/components/map/`.

To move a floor or reshape a branch, edit `office_floor_map.tscn` in the editor: the scene is the source of truth, and the connectors and neighbours next to it change by hand with it.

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
Re-checked for the curved trunk: with trunk departures taken from the first segment of
`link_points` (the curve's tangent, not the chord), all 30 rows come out the same, so
`FOCUS_TABLE` does not change. Bark stubs and the background are never targets.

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
- No pulsing NEXT UP, no animated connectors, no looping decoration. The board background, boughs and bark stubs never move on their own. Input is never blocked during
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
- Request note (note line when a sub-node is focused): that challenge's own `instruction` from
  the floor file, `features/puzzles/resources/puzzles/floors/floor_NN.tres` (read through
  `FloorDirectory.challenge_instruction`), for example "Read the badge request. Place two badge
  tokens by the counter. Run and check." The card caps it at five lines with an ellipsis; the
  sub-node's accessible description has the full text plus "Requests run in order. GO TO FLOOR
  starts at C1.". The floor's room name, objective, concept and request kinds come from the same
  file, so the map, the floor and the office memo always show the same words.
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
  travels. It **does shake during TRAVEL** (required): the start jolt as the car departs, the
  travel sway, hum and bumps, and the stop jolt at ARRIVE before the doors open. All of it is on
  the `ShakePivot` parent, so it never touches this pitch tween (see "Lift backdrop and arrival
  intro", Shake). With `reduce_motion` the doors stay closed, the tilt does not happen, and there is
  no shake.
- **Travel cue:** the car doors in `elevator.glb` are opaque from inside, so nothing is seen
  passing. Travel is shown by the indicator stepping and the lit arrow (`Header_ArrowUp`, or
  `Header_ArrowDown` for Floor 25, G → B1), plus the motor sound once it exists. The target floor's
  button on the panel lights from the cut-in and goes out on arrival.
- **Side window:** the car's left wall has a glass window (`lift_car_interior.glb`'s `Window_*`
  pieces), which replaces `elevator.glb`'s `Elevator_CarSide01`; `lift_ride.gd` hides that
  wall, so `elevator.glb` itself is unchanged. Just behind the glass, the `OutsideView` quad draws a flat city with `lift_outside_view.gdshader`: sky, far and near
  blocks with lit windows, the street and the ground under it. Its `height` parameter (metres
  above the street, `LiftFloors.outside_height_for`: floor × 3 m, B1 at −24 m) slides from 0 to the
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
| 2 | Travel | 1.20 s | doors stay shut; the indicator steps from G to the target and the direction arrow is lit; **start jolt** at the start, then travel sway, hum and bumps on `ShakePivot` (Shake) | `lift_motor_loop` (fades in 0.15 s, out 0.2 s) | indicator |
| 3 | Arrive | 0.30 s | indicator holds the target with its amber ▲/▼ arrow switched off; **stop jolt** at the start, settled within 0.30 s, before the doors open | `lift_ding` | the floor-name plate is already up |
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
- Nothing slides, steps, eases or shakes. The camera shake (start jolt, travel layers, stop jolt)
  is fully off.
- The total is about 0.6 s, and skip and Back both still work.
- The ding still plays on the `SFX` bus, so it follows the Effects volume and is silent at 0.
- Fades: every fade outside reduced motion lasts at least 0.2 s and goes to `ink`. No frame is ever
  white or full-bright; the "bright warm" landing in beat 4 is the lit car's own colour.

### Ride sound

Audio follows `.agents/skills/between-lines-audio/`: "a gentle … elevator … cue to mark transition
only when the scene visibly changes". The cues are short, warm and mechanical, never alarm-like.

| Cue | File | Status | Bus | Level / notes |
| --- | --- | --- | --- | --- |
| Door close | `shared/assets/audio/sfx/lift_door_close.wav` | **exists** | `SFX` | soft rubber-and-runner slide, about 0.5 s, peak around -12 dBFS |
| Motor hum | `shared/assets/audio/sfx/lift_motor_loop.wav` | **exists** | `SFX` | seamless loop of 1-2 s, low and steady, about 6 dB under the ding; tweened in and out by the player node, never cut hard |
| Ding | `shared/assets/audio/sfx/lift_ding.wav` | **exists** | `SFX` | a single warm bell, about 0.6 s with a natural decay, the loudest cue (around -9 dBFS peak), no second chime |
| Door open | `shared/assets/audio/sfx/lift_door_open.wav` | **exists** | `SFX` | a mirror of the close, 0.4 s |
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

## Lift backdrop and arrival intro

The floor directory sits inside the lift. The first time per session that the player opens it
from the main menu, a short first-person ride plays full-frame. Then the rail and board arrive
over the lift, which stays behind them, dimmed and parked. GO TO FLOOR continues that same car into
the existing ride, so there is no hard cut between picking and riding. It reuses `lift_ride.tscn`
unchanged and adds no new assets.

### What the player can actually see (measured, not assumed)

Renders of `lift_ride.tscn` at 1280×720 and 1920×1080 (camera as in Staging):

- The side window and city cover x 0-330 at 1280. That is entirely under the 380 px opaque rail.
- The indicator (x ≈ 570-710, y 37-110) and the button panel (x ≈ 945-1100) are under the board.
- With today's 24 px board margins (36 px at 1080p), only a thin strip of the lift would show.

**User decision (2026-12-23): a wider lift frame.** The board shrinks so the lift shows around it
(see "Wider lift frame" below), and the backdrop uses its own camera framing. That puts the
indicator in the top strip, and the door frame plus a sliver of the window in the rail-to-board
gutter. The board and rail stay fully opaque. The motion while picking is the gentle idle shake
(Shake). The big motion is still in the intro and the hand-off, when the lift fills the frame.
**Rejected:** a translucent board (tried at 82% `sidebar`). The lift ghosts
through the ledger, and the verified contrast list stops holding. `quiet_text` on the trunk band
is only 4.60:1. **Rejected:** easing the window `height` to each focused floor. The window is under
the rail at both sizes, so the cost would buy motion nobody sees, and it would turn GO TO FLOOR on
the parked floor into a ride with no travel.

### When the intro plays

| How the map opens | What plays |
|---|---|
| From the main menu, first time this session | **Full intro**, 2.4 s (below) |
| From the main menu, later in the session | No ride. The lift is parked at `FloorEntry.last_entered_floor` (G if 0), and the UI arrives in 0.4 s |
| Back from a floor (Esc / B watcher, or the floor ends) | No ride. The lift is parked at the floor just left, and the UI arrives in 0.4 s |
| `reduce_motion` on | Never an intro. The UI is in at once over the still, parked frame |

Detecting where the map opened from needs a new flag, because `last_entered_floor` stays set for the
whole session. **Needed (`ui-engineer`, `features/ui`):** `static var open_reason: LevelMap.OpenReason`
(`MAIN_MENU`, `FROM_FLOOR`) on `level_map.gd`. `main_menu.gd` sets it before its scene change, and
the `FloorEntry` watcher sets it on return. Also add `static var intro_played := false` on
`level_map.gd`, set when the full intro starts or is skipped.

### Intro sequence (2.4 s; numbers are tween lengths)

| Time | Lift (3D) | UI (2D) | Sound |
|---|---|---|---|
| 0.00-0.20 | Ink fade 1 → 0 (the host's `FADE_TIME`). Car at G, doors open on the landing, indicator "G", no button lit | Hidden; input listens for skip | none |
| 0.20-0.70 | Doors close (`DOORS_CLOSE_TIME` 0.5, same easing as the ride) | Hidden | door cue, if its file exists |
| 0.70 | **Start jolt** (Shake). Up arrow lit, the park floor's button lit | | motor fades in (`MOTOR_FADE_IN`) |
| 0.70-1.70 | Travel 1.0 s: `height` 0 → `outside_height_for(park)`; the indicator steps through `indicator_values(park)`; **travel shake** | Hidden | motor |
| 1.70 | **Stop jolt**. Arrow off; the button stays lit | | motor fades out (`MOTOR_FADE_OUT`); **no ding** (the ding means the doors are opening) |
| 1.70-2.00 | Hold, still | Hidden | none |
| 2.00-2.40 | Camera eases to the backdrop framing (pitch +7° → +3.5°, yaw 0 → +10°), TRANS_CUBIC, EASE_OUT | At 2.00 the skip plate hides and focus goes to `first_focus_floor(...)` through the normal opening fit (board still at alpha 0, so the camera is settled before it shows). Rail slides x −380 → 0 (−570 → 0 at 1080p). Board alpha 0 → 1 and y +16 → 0 px. Dim alpha 0 → 0.55. All TRANS_CUBIC, EASE_OUT | none |
| 2.40 | Parked: `set_idle(park)`. The idle shake fades in over 0.5 s | Input is live (focus was placed at 2.00) | none |

- **Park floor** for the full intro is `first_focus_floor(profile, last_entered_floor)`, the floor
  the board focuses first (NEXT UP on a fresh profile). For Floor 25 (B1) the car goes down, as the
  ride already does.
- **Skip:** the first key press, mouse click, controller button or touch from 0.00 to 2.40 jumps
  to the parked end state. The UI is shown at once, dim 0.55, and the sound stops. The event is
  consumed with `set_input_as_handled()`, so that press never moves focus, toggles overview or
  enters a floor. Focus is grabbed when the UI starts to arrive (2.00 s) or on skip, never earlier. *Built at 2.00 rather than 2.40:* the opening fit sizes the focus tag only for a focused node, so focusing at 2.40 made the board camera jump after the UI was already visible; at 2.00 the board is still at alpha 0.
  Mouse motion and analogue drift under 0.5 don't skip. The skip hint reuses
  `OfficeLiftRideHost.skip_line(joypad)` in the ride plate's style, bottom-centre, from 0.20 s
  until the UI starts to arrive (2.00 s), so it never covers the hint band. It adds no new copy.
- **UI arrival without the intro** (the two "no ride" rows) is the 2.00-2.40 row alone, 0.4 s.
  Input is live from frame 0. A press during the 0.4 s completes the tween and also acts, because
  nothing is being skipped. This follows the "do not block input during animation" rule.
- **Accessibility:** at intro start, the polite live label says "Going up to the Floor Directory."
  At 2.00, or on skip, the existing first-focus announcement takes over. Nothing is announced per
  indicator step.

### Backdrop while picking

- **Node (needed):** `LiftBackdrop`, a full-rect `SubViewportContainer` (`stretch = true`,
  `stretch_shrink = 1`, `mouse_filter = IGNORE`) as the first child of `LevelMap`, above
  `OfficeDressing`. It holds an `own_world_3d` `SubViewport` with one `LiftRide`. Next comes
  `LiftDim`, a full-rect `ColorRect` in `ink` `#2B1D10` at alpha **0.55** (0 during the intro and
  hand-off), then the rail and board as today. The board and rail stay at alpha 1.0.
- **No blur and no downscale.** Downscaling by 4 blocked the 1080p margin into visible pixels,
  which clashes with the flat, outlined art. The dim alone does the job.
- **`OfficeDressing` stays** as the fallback. It is hidden while the backdrop is live, and shown if
  `lift_ride.tscn` fails to load or instantiate. In that case there is no intro either.
- **Idle state:** doors closed, `height = outside_height_for(park)`, indicator showing the park
  floor, no arrow, no button lit, camera in the **backdrop framing** (Wider lift frame), and the
  **idle shake** running (Shake). There is no drift and no lamp flicker. The idle shake is the
  only looping motion. It is a documented exception to the UI guide's no-looping rule (see
  Accessibility exception).
- **Focus changes don't touch the lift.** The target button is lit when GO TO FLOOR is pressed
  (Hand-off), not while browsing.
- **Contrast**, re-measured on the wider frame (all lift pixels around the board in the composite
  renders, dim 0.55, backdrop framing; the lightest pixel is `#797A77`, the window glass):
  - The worst single pixel scores max(`kraft_dark` border, `sidebar` body) of **1.63** at both
    1280×720 and 1920×1080. On that test, 1% of the frame pixels are at 3:1 or above, 59% are
    between 2 and 3:1, and 40% are below 2:1. Today's `menu_office_dressing.svg` scores
    **1.66 / 1.64** on the same test. The edge holds **by parity** with the shipped look, and the
    6 px board shadow still separates it. It does not reach 3:1, and the current backdrop doesn't
    either. See Open questions.
  - No text sits on the backdrop. Everything is on the opaque board, rail, chips or cards. If text
    is ever placed on the backdrop, `cream` against the lightest pixel is only 3.90:1, which fails
    the 4.5:1 body-text rule.
- **`large_text` and overview:** the board uses the large-text margins (Wider lift frame), and the
  backdrop itself doesn't scale. Both sizes were rendered at 1280×720 and 1920×1080.

### Wider lift frame (board rect and backdrop camera)

`canvas_items` stretch with `expand` keeps the logical canvas at 1280×720 on a 16:9 screen. The
rects below are logical px, and 1920×1080 is the same rect ×1.5.

| | Left gutter (rail → board) | Top | Right | Bottom | Board rect at 1280×720 | At 1920×1080 (physical) |
|---|---:|---:|---:|---:|---|---|
| Today | 24 | 24 | 24 | 24 | x 404, y 24, 852×672 | x 606, y 36, 1278×1008 |
| **Normal text** | **72** | **72** | **32** | **24** | **x 452, y 72, 796×624** | **x 678, y 108, 1194×936** |
| **`large_text`** | **40** | **72** | **24** | **24** | **x 420, y 72, 836×624** | **x 630, y 108, 1254×936** |

- **Constants (`level_map.gd`, needed):** replace `BOARD_MARGIN` with `BOARD_MARGIN_LEFT := 72.0`,
  `BOARD_MARGIN_TOP := 72.0`, `BOARD_MARGIN_RIGHT := 32.0`, `BOARD_MARGIN_BOTTOM := 24.0`, and
  `LARGE_TEXT_BOARD_MARGIN_LEFT := 40.0`, `LARGE_TEXT_BOARD_MARGIN_RIGHT := 24.0`. `_layout()`
  builds `board_rect` from those. When `large_text` changes, `_layout()` runs again.
  `BOARD_PADDING`, `HINT_BAND_*`, `TOOLBAR_*` and `KEY_GAP` are unchanged. With `OfficeDressing` as
  the fallback (backdrop failed to load), keep the same margins. The dressing shows through them.
- **Why large text gets narrower gutters:** the one-row hint band needs about 795 px at
  `large_text` (measured). With normal-text margins, the board's inner width is 764 px, and the
  rendered band ran 22 px past the board's right edge. At 40/24 the inner width is 804 px and it
  fits. At normal text the band needs about 690 px, so 764 px fits.
- **Map view size:** normal 764×536 (today 820×584), large 804×528. `fit_shift` and the safe area
  already work from the view's size, so the leaf, label and tag spacing rules hold unchanged. The
  fan and focus tag of the focused floor still land inside the safe area in every render.
- **Overview:** `OVERVIEW_SCALE` 0.35 and `LARGE_TEXT_OVERVIEW_SCALE` 0.38 are unchanged. The
  overview pans; it doesn't fit the whole tree. So it shows about one floor row less, with floors
  01-07 in view on open instead of 01-08 at 1280×720. *Rejected:* lowering the scale to 0.31,
  because discs and numbers would fall under the legibility rules.
- **START plate (needed fix, `office_floor_map.gd`):** today the hub's START plate is visible on
  open only by luck, because it sits about 7 px above the hint band. With the view 48 px shorter,
  the rendered plate disappears under the band. Fix: when the map opens on a floor whose
  fan-and-tag group plus the hub group fits inside `safe_rect()` together, `_camera_for_control`
  merges the hub's rect (disc and plate) into the group for that opening fit only. That covers
  Floors 1 and 2 at both text sizes. Later focus moves keep today's behaviour.
- **Backdrop camera framing:** in the backdrop, `RideCamera` uses its own framing: pitch
  **+3.5°** (the ride uses +7°), yaw **+10°** from its built −90° (so −80°, turned toward the
  window), and FOV **84°** (unchanged). In the renders:
  - The indicator window and its "G" sit in the 72 px top strip, at about x 630-740, y 0-60.
  - The door frame and the left door edge sit in the gutter.
  - The window frame and a sliver of glass sit at x ≈ 384-420.
  - The button panel's edge shows in the right strip, low down.
  The intro runs in the ride framing (+7°, yaw 0). The camera eases to the backdrop framing during
  the UI arrival, 2.00-2.40 s (TRANS_CUBIC, EASE_OUT). At the hand-off it eases back during the UI
  exit (0.25 s, EASE_IN), so the existing ride starts from its own framing. With `reduce_motion`
  both changes snap.
- **Known, pre-existing:** with `large_text` toggled while the map is open, the focus tag of
  Floor 1 slid under the KEY card. That happens with today's margins too (rendered), so it isn't
  caused by this change. It goes to the `quality-reviewer`.

### Rendering cost

| State | `SubViewport.render_target_update_mode` | Shake / tweens |
|---|---|---|
| Intro, UI departing, hand-off ride | `UPDATE_ALWAYS` | running |
| Idle (picking) | `UPDATE_ALWAYS`, for the idle shake | idle shake running; no tweens |
| Window loses focus (`NOTIFICATION_APPLICATION_FOCUS_OUT`) | `UPDATE_DISABLED`; restore the previous mode on focus in | Intro tween and shake **paused** (`Tween.pause()`), then resumed |
| `reduce_motion` | `UPDATE_ONCE` only | none ever |

### Shake (3D camera only)

A real lift barely moves when parked, hums and sways gently while travelling, and jolts softly when
it starts and stops. The shake is written to a **new `ShakePivot` Node3D, the parent of `RideCamera`** (needed in `lift_ride.tscn`). It is never written to `RideCamera` itself, so it cannot fight
the beat-4 pitch tween in `set_camera_pitch()`; the two transforms compose. The 2D board, rail, plate and status note never move. `camera_pitch()`
keeps returning the base pitch without the shake, so the existing tests are unaffected.

Scale check: vertical FOV 84° at 720 px gives a focal length of about 400 px, so 0.1° of rotation
is about 0.7 px at 720p (1.05 px at 1080p). Translation is negligible next to it, because the doors
are about 2 m away.

| Layer | When | Translation (local) | Rotation | Frequency / shape |
|---|---|---|---|---|
| Idle sway | parked, picking (backdrop only) | y ±0.75 mm, x ±0.5 mm | pitch ±0.05°, roll ±0.04°, yaw ±0.02° | the travel sway noise sampled at **0.6 Hz**, which is 50% of travel amplitude at half the rate |
| Idle hum | parked, picking (backdrop only) | y ±0.16 mm | pitch ±0.012° | the travel hum at 40% amplitude, 14 Hz |
| Idle bump | parked, picking (backdrop only); random gap **2.5-5.0 s** | y −1.25 mm | pitch −0.06° | the Bump spring at half strength (6 Hz, to 5% in 0.25 s) |
| Sway | travel, with envelope | y ±1.5 mm, x ±1.0 mm | pitch ±0.10°, roll ±0.08°, yaw ±0.04° | `FastNoiseLite` simplex, 1 octave, sampled at 1.2 Hz; each axis gets its own seed |
| Hum | travel, with envelope | y ±0.4 mm | pitch ±0.03° | sine at 14 Hz (under the 30 Hz Nyquist limit at 60 fps) with phase jitter ±10% each second |
| Bump | travel only; a random gap of 0.9-1.6 s, never within 0.3 s of a jolt | y −2.5 mm | pitch −0.12° | damped spring: 6 Hz, decays to 5% in 0.25 s |
| Start jolt | moment the car moves | y −4 mm (the car pulls the floor up) | pitch −0.25° | damped spring: 5 Hz, settled in 0.35 s |
| Stop jolt | moment the car stops | y +3 mm, one overshoot | pitch +0.20° | damped spring: 6 Hz, settled in 0.30 s |

- **Envelope** for sway and hum: 0 → 1 over 0.25 s after the start jolt, and 1 → 0 over the last
  0.30 s before the stop jolt (TRANS_SINE). It is 0 whenever the car is not travelling.
- **Hard caps:** the summed rotation is clamped to **0.35°** on each axis (about 2.5 px at 720p),
  and the summed translation to **6 mm**. No layer runs while the doors are moving. The worst
  unclamped sum is 0.38° pitch and 5.9 mm (sway + hum + start jolt). The clamp is what holds the
  cap, so apply it after summing, every frame.
- **Idle cap:** the summed idle layers are clamped to **0.15°** and **2 mm**. The worst unclamped
  idle sum is 0.122° and 2.16 mm. At 0.05° the sway is about 0.35 px at 720p (0.5 px at 1080p),
  and a bump is about 0.4 px. The idle shake reads as a faint, living drift at the frame's edges,
  not as visible shaking. *Tuning range:* after a playtest, the `ui-engineer` may raise the idle
  gain to at most **0.7×** travel. Never higher, and never above the idle cap.
- **Idle starts and stops softly:** the idle layers fade in over 0.5 s (TRANS_SINE) once the
  UI has arrived, and out over 0.25 s when the UI starts to leave. They never overlap the travel
  layers.
- **Comfort limits:** nothing above 0.35° in travel or 0.15° idle, no low-frequency roll over
  0.08°, and no camera travel. Travel shake runs at most 1.2 s at a time. The idle shake is
  continuous, but it is at most 0.15° and at 0.6 Hz or above, with no rhythmic pattern.
- **`reduce_motion`:** every layer, idle included, is 0 and the shake code isn't processed. A
  setting change zeroes the shake on the next frame, and the backdrop goes to `UPDATE_ONCE`.
- **Window loses focus:** the idle and travel shake pause, keeping their current offset, and the
  backdrop is `UPDATE_DISABLED` (Rendering cost). They resume on focus in.
- **Where it runs:** idle while picking, travel in the intro (0.70-1.70 s), and travel in every
  enter-floor ride (below). Focus changes don't move the car and add no extra shake. The car moving
  on focus change was considered and is out (Open question 23).
- **The existing enter-floor ride (user decision, 2026-12-23: required).** Every ride, from the map
  backdrop or standalone, gets the travel layers:
  - the **start jolt** at the start of TRAVEL (`_on_travel()`), with sway and hum under the
    envelope through TRAVEL, and bumps;
  - the **stop jolt** at ARRIVE (`_on_arrive()`), which settles within the 0.3 s ARRIVE, before the
    doors open;
  - no shake during CUT_IN, DOORS_CLOSE or DOORS_OPEN.
  The shake is written to `ShakePivot`. The beat-4 pitch tween stays on `RideCamera`, separate.
  It is fully off with `reduce_motion`, where the ride already has no travel beat. The hand-off
  case `park = target` has no TRAVEL, so it has no jolts.

### Accessibility exception (looping motion)

`accessibility-motion.md` says not to "use looping decoration". **User decision
(2026-12-23):** the lift backdrop's idle shake is a narrow, documented exception. Its limits:

- It applies to the floor directory's lift backdrop only.
- It is camera-only. No 2D element moves.
- It stays within the idle cap of 0.15° / 2 mm.
- It is not attention-grabbing. There is no flash, sound or rhythm, and it runs behind an opaque
  board.
- It is fully off with `reduce_motion`, and it pauses when the window loses focus.

No other screen may cite this exception. The guide itself is outside `docs/ux/`, so the proposed
guide wording goes to the owner of the UI skill (see the report). Until it is added, this
paragraph is the record.

### Hand-off into the floor ride (same car, no cut)

On GO TO FLOOR / Enter / A, with `check_entry` OK (unchanged):

1. The UI departs in **0.25 s**: the rail slides 0 → −380, board alpha 1 → 0, dim 0.55 → 0
   (TRANS_CUBIC, EASE_IN). At the same moment the backdrop switches to `UPDATE_ALWAYS` and the ride
   starts on the **same** `LiftRide`. There is **no ink fade-in**, because the car is already on
   screen. The ride plate appears as today.
2. `play(target, reduce_motion, park)`. The doors are already shut, so CUT_IN and DOORS_CLOSE are
   skipped and the target button lights.
   - If `park ≠ target`: start jolt, then TRAVEL (`TRAVEL_TIME` 1.2 s). The indicator steps through
     `indicator_values_between(park, target)`, and `height` eases from the park floor to the target.
     The arrow is up, or down when the target is lower (including B1). Then the stop jolt, ARRIVE
     (0.3 s), and DOORS_OPEN (0.4 s, with the −12° tilt). The hand-off is as today. Total
     0.25 + 1.2 + 0.3 + 0.4 = **2.15 s**.
   - If `park = target`: the ding, ARRIVE, then DOORS_OPEN. Total 0.25 + 0.3 + 0.4 = **0.95 s**.
3. Skip, preload, failure and the `FADE_TIME` fade to ink before the scene change stay exactly as
   in "Lift ride".
4. **Back during the ride** (existing cancel) stops the ride. Before ARRIVE the car snaps back to
   `set_idle(park)`; from ARRIVE on, to `set_idle(target)`, which becomes the new park floor. In
   both cases the doors close at once, the UI returns in 0.25 s, and focus goes back to the node.
   There is no ink flash.
5. **`reduce_motion`:** the UI hides at once, the ride runs its reduced path (indicator at the
   target, ding, `REDUCED_HOLD_TIME`), and there is no shake.

### API additions (`ui-engineer`)

`lift_ride.gd`. Every existing call keeps working with its defaults.

```gdscript
signal intro_finished
## Full intro from G to park_floor (Intro sequence, Lift rows). Ends parked; emits intro_finished.
func play_intro(park_floor: int, motion_reduced: bool) -> void
## Jumps any intro to its parked end state; no sound, emits intro_finished.
func finish_intro() -> void
## Parked state: doors shut, indicator/height at floor_number, no arrow, no lit button.
## Starts the Idle shake layers (fade in 0.5 s) unless reduce_motion or shake is disabled.
func set_idle(floor_number: int) -> void
## Backdrop framing (pitch +3.5°, yaw +10°) or the ride framing (+7°, yaw 0), eased over seconds;
## seconds 0 snaps (reduce_motion).
func set_backdrop_framing(on: bool, seconds: float) -> void
## Pauses or resumes every shake layer and intro tween in place (window focus out / in).
func set_paused(paused: bool) -> void
## Existing; from_floor >= 0 starts with the doors shut at from_floor (skips CUT_IN, DOORS_CLOSE).
## Every play() now runs the travel shake: start jolt at _on_travel(), stop jolt at _on_arrive().
func play(floor_number: int, motion_reduced: bool, from_floor: int = -1) -> void
## Indicator values from one floor to another, at most MAX_INDICATOR_VALUES, like indicator_values().
static func indicator_values_between(from_floor: int, to_floor: int) -> PackedStringArray
## Turns all Shake table layers (idle and travel) on or off; always off while reduce_motion is true.
func set_shake_enabled(enabled: bool) -> void
```

`office_lift_ride_host.gd`:

```gdscript
## Uses an existing stage and ride (the map's LiftBackdrop) instead of making its own; start()
## then reuses ride, skips the ink fade-in and leaves the stage visible after cancel().
func use_backdrop(stage: SubViewportContainer, ride: LiftRide) -> void
```

`level_map.gd` (needed): `enum OpenReason { MAIN_MENU, FROM_FLOOR }`,
`static var open_reason := OpenReason.MAIN_MENU` and `static var intro_played := false`, plus the
board margin constants in Wider lift frame (replacing `BOARD_MARGIN`).

`lift_ride.tscn` (needed): a `ShakePivot` `Node3D` between the ride root and `RideCamera`, at
`RideCamera`'s current position. `RideCamera` moves to local origin under it, so the existing
framing is unchanged.

`office_floor_map.gd` (needed): the opening-fit START plate merge in Wider lift frame.

### Blender / 3D assets

**None needed.** At G with the doors open (0.00-0.20 s), the landing shows the plain striped
`lift_shaft_landing` back wall. It is on screen for 0.2 s while the ink fades, which is enough to
read as "lobby". No new GLB, animation or asset ID. If a real lobby view through the doors is
wanted later, it is an open question, not part of this spec.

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


**Needed for the lift backdrop (see "Lift backdrop and arrival intro", API additions):**

- `features/ui`, `level_map.gd`: `enum OpenReason { MAIN_MENU, FROM_FLOOR }`, `static var
  open_reason`, `static var intro_played`. `main_menu.gd` sets `MAIN_MENU`. The `FloorEntry`
  watcher (`features/progression`) sets `FROM_FLOOR` when it returns to the map.
- `features/world`, `lift_ride.gd`: `signal intro_finished`, `play_intro()`, `finish_intro()`,
  `set_idle()`, `set_backdrop_framing()`, `set_paused()`, `play(..., from_floor := -1)`,
  `indicator_values_between()` and `set_shake_enabled()`. Every `play()` runs the travel shake
  (start jolt, travel layers, stop jolt), which is required. `lift_ride.tscn` gets a `ShakePivot`
  `Node3D` between the ride root and `RideCamera`.
- `features/ui`, `level_map.gd`: board margin constants (Wider lift frame). `office_floor_map.gd`:
  the opening-fit START plate merge.
- `features/ui`, `office_lift_ride_host.gd`: `use_backdrop(stage, ride)`.
- The map emits nothing new. The intro skip is consumed input, not a signal.

**Needed input actions (`ui-engineer`, project settings change to be explained):**
`map_prev_chapter`, `map_next_chapter`, `map_hub`, `map_overview`, `map_pan_left/right/up/down`.

`PREREQUISITES` / `prerequisites_for` / `dependents_of` exist in code but `LevelProgress` does not
use them. For the record, the graph as coded (floor: needs): 2:1 · 3:2 · 4:3 · 5:3 · 6:4,5 · 7:6 ·
8:7 · 9:3 · 10:9 · 11:10 · 12:9 · 13:11,12 · 14:8 · 15:14 · 16:9,14 · 17:15,16 · 18:8 · 19:18 ·
20:19 · 21:19 · 22:21 · 23:17,20,22 · 24:23 · 25:13,24 · 26:25 · 27:26 · 28:25 · 29:27 · 30:28,29.
Its comment says it comes from this file. It did not; this file only records it. See Open question 1.

## Art needed (`ui-artist`)

As built, the map's discs, badges, glyphs, rings, line textures and ledger rule are PNGs rendered in Blender (see How it is built). The trunk, boughs, stubs and washes are `Line2D` nodes in `office_floor_map.tscn`.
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
| `quiet_text` on `#241C13` (inner wash, darkest area under text) | 5.80 | LOCKED number and count over a wash; `#281F16` outer wash 5.58, `#1F170F` rule 6.11 |
| `paper_edge` on `#241C13` | 7.45 | rims, connectors and dashes over a wash (`#1F170F` rule 7.85) |
| `#3A2D20` trunk/bough on `#241C13` | 1.26 | decoration only; the band, boughs, stubs and background carry no information |

## Acceptance checks

1. At 1280×720 and 1920×1080, START with its plate, the trunk, seven chapter tags, all 30 floors
   and their C1-C4 leaves render. No two discs, tags, the START plate or focus tags overlap at
   100%, in overview, or with `large_text`. No connector is visible behind any text.
1a. **Disc-to-connector clearance:** no leaf disc touches any connector; every leaf edge is at
   at least 16 px edge to edge from every connector at both text sizes (measured 18.0 px, 19.8 px with
   `large_text`). The only discs closer than 6 px are a floor's own adjacent leaves (3.0 px).
1b. **Dead-end branches:** no connector joins 13→14, 17→18, 24→25 or 27→28. Chapter-end floors
   (8, 13, 17, 24, 25, 27, 30) draw 12 px larger with a gapped 2 px `paper_edge` second ring (never `tape`) and say "End of Chapter
   {c}" in their tag and card. Selecting locked Floor 14 shows "Locked until Floor 13 is approved."
1c. With Floor 13 approved, focusing it shows and announces "Next up: Floor 14, back on the trunk.
   PG DN or CH → goes there." ("RB" on a controller); likewise 17→18, 24→25, 27→28. Returning to
   the map after Floor 13 is approved focuses Floor 14 (`next_floor`), not 13; with every floor
   approved or unavailable, START.
1d. **Organic tree:** at 100% no part of the trunk band is a straight segment with a corner: it
   bends smoothly through every trunk floor and leaves START straight up. It is visibly wider at
   START (26 px) than at Floor 30 (14 px). Each branch has a bough (16 → 8 px) under its
   connectors that leaves the trunk floor at an angle and arcs upward. Ten bark stubs show on
   the trunk; none touches a disc, leaf, tag or connector, none sits in a dead-end gap, and none
   can take focus (arrows never stop on one). Overview hides the stubs. The arrow-to-target table
   passes unchanged.
1e. **Board background:** faint horizontal rules every 48 canvas px and darker washes behind
   chapters 2 and 4 are visible only on close look; they pan with the tree and never move
   by themselves (also with `reduce_motion`). In overview only every third rule shows. Every
   mark is darker than `sidebar`, and no text or rim on the board is harder to read than on a
   plain board.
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
22. The camera never travels. In every ride it **shakes during TRAVEL** (start jolt, sway, hum and bumps, clamped to 0.35° / 6 mm) and gives the **stop jolt** at ARRIVE, settled before the doors open. The shake is on `ShakePivot`, and the beat-4 −19° pitch tween on `RideCamera` still runs unchanged. There is no shake in CUT_IN, DOORS_CLOSE or DOORS_OPEN, and none at all with `reduce_motion`. The ride plate stays visible for the whole ride while the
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
28. **Lift backdrop:** the first time per session that the map opens from the main menu, the intro
    plays for 2.4 s: the doors close, the indicator steps from G to the first-focus floor, the
    window city drops, then the rail and board arrive. Opening it again from the main menu, or
    coming back from a floor, shows no ride: the UI arrives in 0.4 s over the lift, parked at the
    last floor.
29. Pressing Enter or A during the intro shows the board at once with the first-focus floor
    focused, and does **not** enter that floor. A second press does. A click on a node during the
    intro only skips.
30. While the map is idle, the backdrop moves only by the idle shake. With a debug print, its summed
    offset stays within 0.15° and 2 mm, a bump comes every 2.5-5.0 s, and there is no drift or
    flicker. The board, rail, plate and hint band positions are pixel-identical on every frame.
31. GO TO FLOOR on a floor other than the parked one: the UI leaves in 0.25 s, and the same car
    travels from the parked floor to the target, with no black frame between the map and the ride.
    On the parked floor itself, the ride is the ding plus the doors opening (0.95 s, including the
    0.25 s UI exit).
32. Back during that ride returns the UI in 0.25 s over a parked car, with no black frame. The car
    goes back to the backdrop framing, and the idle shake fades back in.
33. With `reduce_motion`: no intro ever, the UI is present on the first frame, the backdrop never
    moves, and there is no shake anywhere: idle, intro or ride.
34. Shake: during intro travel and in every ride's TRAVEL, the camera's summed offset never
    exceeds 0.35° or 6 mm, which a debug print can check. The start jolt fires as the car departs,
    and the stop jolt fires at ARRIVE and settles before DOORS_OPEN. The beat-4 pitch-down still
    reaches −12°, because the shake is on `ShakePivot`.
35. Alt-tab while the map is idle or during the intro: the shake and the intro pause, the backdrop
    viewport is `UPDATE_DISABLED`, and both resume where they stopped on focus in.
36. If `lift_ride.tscn` can't load, the map shows `OfficeDressing` behind it as today, with no
    intro and no error to the player.
37. **Wider lift frame:** at 1280×720 the board is x 452-1248, y 72-696. At 1920×1080 it is
    x 678-1872, y 108-1044.
    - The lift's floor indicator is fully visible above the board.
    - The door frame, and a strip of the window, are visible in the gutter between the rail and the
      board.
    - At default text size, all four toolbar buttons and the key fit with no overlap, and the hint
      band shows all five hints.
38. With `large_text` on, the board widens to x 420-1256 at 1280 (630-1884 at 1080p). The hint
    band's five hints fit inside the board with no clipping, and the indicator stays visible.
39. In overview, at 1280×720, Floors 01-07 and the hub are in view on open, and the rest is
    reached by panning. Nothing sits under the key or toolbar, at both sizes.
40. On opening on Floor 1 or 2, the hub's START plate is fully visible above the hint band at both
    sizes and text sizes.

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
15. **Background colours** `#281F16`, `#241C13` and `#1F170F` have no tokens; they are `sidebar`
    mixed 20%, 40% and 70% toward `sidebar_edge`. *Recommendation:* keep them as named constants in
    `office_floor_map.gd` (`WASH_OUTER`, `WASH_INNER`, `LEDGER_RULE`) rather than new design-system
    tokens, since nothing outside the map uses them. If the board ever reads as too busy, drop the
    inner wash first, then the rules; never raise their contrast.
16. **No floor moved in the organic-branch revision.** Measured in a scratch layout: offsetting the
    interior branch floors (10-12, 19-23) alternately perpendicular to their branch by ±8 px
    already breaks the 16 px leaf-to-connector rule (11.4 px at Floor 21 C4 and 13.7 px at Floor 22
    C4) and, at −8, changes two arrow-table rows; ±16 px makes leaves overlap. *Recommendation:*
    keep the table; the curved trunk, boughs and stubs carry the tree shape. Bending the rows
    further needs new leaf directions and a fresh arrow table.
17. **Backdrop visibility while picking:** *closed (user decision 2026-12-23).* The lift
    shows through a wider frame (Wider lift frame). The board stays opaque.
18. **Board edge contrast:** *resolved (2026-12-23).* The board and the rail get a 1 px
    `paper_edge` (`#C9A86A`) outer keyline (all round on the board, right edge on the rail),
    measured by the `accessibility-reviewer` at 3.02:1 or better on the board and 3.54:1 on the
    rail against the lift. History: re-measured on the wider frame. At the worst pixel the
    best of `kraft_dark` and `sidebar` scores 1.63, against 1.66 today. The edge pixels score 1%
    at 3:1 or above, 59% between 2:1 and 3:1, and 40% below 2:1. *Recommendation:* the
    `accessibility-reviewer` decides whether the board needs a 1 px `paper_edge` outer keyline.
    That would be a guide change, not part of this spec.
19. **Idle shake:** *closed (user decision 2026-12-23).* A gentle idle shake, 50% sway / 40% hum
    / half-strength bumps every 2.5-5.0 s, capped at 0.15° / 2 mm, off with `reduce_motion`.
    It is a documented exception (Accessibility exception). Open: the owner of
    `.agents/skills/between-lines-ui/guides/accessibility-motion.md` should add the exception
    there; the proposed wording is in the report.
20. **Shake in the enter-floor ride:** *closed (user decision 2026-12-23): required.* It covers
    TRAVEL with the start jolt and the stop jolt at ARRIVE (Shake, Sequence, acceptance check 22).
21. **Lobby view through the open doors at G:** today it's the plain landing wall for 0.2 s.
    *Recommendation:* no Blender work now. If wanted later, the `blender-designer` would add a
    lobby back plate to `lift_shaft_landing.glb`.
22. **Intro once per session vs every main-menu open:** *closed: once per session* (adopted
    recommendation).
23. **Car movement and shake on focus change (deviates from the request).** The request asked for
    stronger shake "when the focused floor changes and the car moves". This spec doesn't move the
    car on focus change, for three measured reasons:
    - The window is under the rail, and the indicator is under the board.
    - Only the 24 px margins show the movement.
    - Holding an arrow key repeats focus about every 0.1 s, which would fire a stream of jolts.
    *Optional gated version, if wanted:* after focus has rested for 0.5 s on a floor other than the
    parked one, run a silent micro-travel. It uses `set_idle()` easing over 0.6 s (TRANS_SINE), the
    Sway and Hum layers at 0.5 gain, and start and stop jolts at 0.5 gain. Any new focus change
    cancels the micro-travel and parks the car where it is. It is off with `reduce_motion`.
    *Closed (2026-12-23): out.*
