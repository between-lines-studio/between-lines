# Interior style guide

How a BETWEEN LINES floor is furnished so it reads as a room an interior designer arranged, while every challenge prop and obstacle stays where the guides need it. The `interior-designer` designs with these rules, the `set-dresser` builds them, and the `room-critic` scores the result against them.

Read it with `.agents/skills/between-lines-art-direction/SKILL.md` (palette, materials, accents), `floor-asset-guide.md` and `floor-challenge-guide.md`.

## Priorities

When rules conflict, the higher one wins.

1. **The challenge works.** Every prop and obstacle the guides list is present, at the count the challenge needs, reachable and readable from the preview camera.
2. **The room reads at a glance.** Zones, a focal point and clear walkways are obvious from the preview camera.
3. **The room looks designed.** Alignment, groupings, balance, rhythm and a restrained amount of decor.
4. **The room feels lived in.** Small, purposeful details, never clutter.

## Rules

Each rule has an ID that the `room-critic` scores.

| ID | Rule | How to check it |
| --- | --- | --- |
| R1 Zones | 3-4 zones per room, each with one job (for example arrival, waiting, service, puzzle station). Each zone has an anchor: a rug, a large piece of furniture or a wall feature. Zones do not overlap. | The top-down render shows separate groups with clear floor between them |
| R2 Focal point | The main puzzle station is the focal point. It sits on the room's centre line or is framed symmetrically (planters, lamps or matching pieces on both sides), and nothing tall stands between it and the camera. | In the camera render, the eye lands on it first |
| R3 Alignment | Furniture is square to the walls or to its zone's axis. Pieces in a group share edges or centre lines. Rows are evenly spaced. Round numbers: positions on a 0.05 m grid, turns of 0° or 90° (180° for facing back). The only exceptions are the obstacle and props that are meant to look out of place. | The top-down render shows straight lines and even gaps |
| R4 Groupings | Nothing important stands alone. Seating comes with a rug and a low or side table, with a plant or lamp at an end. A desk comes with its chair and one or two desk items. A board or display has something at its base or beside it. | Each puzzle prop belongs to a group |
| R5 Clearance | Walkways at least 0.9 m wide from the entrance to each zone. At least 0.4 m between groups. Free-standing furniture at least 0.3 m from walls; pieces against a wall sit 0.05-0.1 m off it. Chair fronts keep 0.45 m of leg room. | `measure_room.gd` bounds and the props test |
| R6 Balance | Visual weight is roughly even across the camera view, left against right and back against front. Tall pieces (boards, shelves, cabinets, large plants) are spread out, not bunched, and alternate with low ones. | Squint at the camera render: no side or corner feels heavy or empty |
| R7 Restraint | 2-4 small decor items per zone. At least a third of the open floor stays clear. Decor never repeats a counted prop (no extra chairs on a floor that counts chairs, no loose tokens on a floor that counts tokens). | Count decor items per zone; look for clutter |
| R8 Palette | Decor stays inside the floor's theme and the art direction's materials (warm wood, kraft, cream paper, brass, cloth). One accent colour from the floor's theme repeats 2-3 times across the room. Accent colours keep their meaning (yellow attention, red error, green success, teal information). | Colours in the render match the theme `.tres` |
| R9 Storytelling | The room's job is visible: a guest area looks ready for visitors, a supply counter looks stocked. The obstacle looks plausible where it is (a delivery trolley at the door, boxes beside a shelf), not dropped at random. | Describe the room in one sentence from the render alone |
| R10 Readability | Labels face the camera (+Z) and are not hidden. Small props are not hidden behind counters, plants or furniture backs. The floor board, department banner, clock and emblem stay visible. | Every label and small prop is visible in the camera render |

## Decor kit

Use existing object scenes first. Decor is dressing only: never a puzzle prop, never something the player interacts with.

| Piece | Model | Notes |
| --- | --- | --- |
| Rug | `rug.glb` | anchors a seating or reception zone; extends 0.3-0.5 m past the furniture on it; flat, no collision |
| Low table | `low_table.glb` | centre of a seating group; collision |
| Side table | `side_table.glb` | at the end of a seat row or beside a desk; collision |
| Floor lamp | `floor_lamp.glb` | marks a zone's corner or frames a focal point; collision; its light comes from the floor's lighting scene, not the model |
| Paper stack, paper tray, file folder | existing | desk and table tops, 1-3 items |
| Cardboard box, open box | existing | storage areas, beside an obstacle |
| Filing cabinet, storage shelf | existing | against walls only |
| Planters | room shell | already placed by the shell; frame zones with them, do not duplicate them |

Models still missing from this list are built by the `environment-artist` before the room is dressed.

## Scoring

The `room-critic` scores each rule from 1 to 5:

| Score | Meaning |
| --- | --- |
| 5 | Looks like a designer arranged it |
| 4 | Good; only small polish left |
| 3 | Works, but looks placed rather than designed |
| 2 | Visibly disorganised, cluttered or empty |
| 1 | Breaks the rule |

A room is finished when every rule scores 4 or more and the floor's props test and `floor-checker` pass. A score under 4 is a required fix.
