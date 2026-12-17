# Bea: paper-doll front and back views

Files: `bea_front.svg`, `bea_back.svg` (piece format).
Source design: none existed. This is a new design by the art team; only the name Bea was established. The look implies no job, personality or backstory.

## Palette
| Area | Hex |
|---|---|
| Ink outline | #4A2A14 (art 4 px, backing 5 px) |
| Kraft backing | #B98A52 (offset translate(5 4)) |
| Skin (face, ear, hands) | #F6CDB8 |
| Freckles | #C07A5C |
| Cheeks | #E98275 at 50 % opacity |
| Hair and braid | #A34A22 |
| Hair strand highlights | #CB7440 |
| Plait lines | #6E2C14 |
| Dungarees (bib, straps, legs) | #2F5D3A |
| Pockets, turn-ups, hair tie | #4F8257 |
| Dungaree seams | #1F4228 |
| Strap buttons | #E2C06A |
| Cream top, body | #F7EBCF |
| Cream top, sleeves | #EBDAB4 |
| Shoes | #33231C (heel line on the back #5A3F32) |
| Eyes | #FFF8E8 whites, #1D1410 pupils |

## Recognition cues
1. Silhouette: one thick auburn side braid resting at the shoulder on her own left (image right in front, image left in back). Its scalloped edge breaks the outline beside the jaw.
2. Colour and clothing: deep forest-green dungarees over a cream long-sleeved top.
3. Supporting: side-swept auburn fringe, light rosy skin and three small freckles per cheek.

## Construction and deviations
- There is no existing art to deviate from.
- Body, arm, leg and shoe base paths are the Manager's, so the shared joints fit. Face ellipse, eyes and mouth are also the Manager's.
- The braid is entirely in `head` and turns at the neck joint (96, 114). It ends at about y = 150, at the cuff.
- The hair covers her left ear, so only her right ear is drawn, in both views.
- Bib, straps and buttons are in `body`; trouser legs and turn-ups are in `leg_r` and `leg_l`. There is no `chest` group.
- Back view: crossed straps, back panel, two pockets and centre seam; no face or freckles. The braid and parting are mirrored, so nothing changes sides.

## Checks run
- Parsed both SVGs: 192 x 256 canvas, group names and order, only `g`, `path`, `ellipse` and `circle` elements (no `<defs>`, filter or contact shadow).
- Compared the body, arm, leg and shoe base paths with the Manager's: identical in both views.
- Rendered both views in headless Chrome beside the Manager and Ana at 384 px on light, and at 100 px on light, on dark and in greyscale.
- Rendered both views with the head group rotated -6 and +6 degrees at the neck: the braid stays attached and leaves no gap.

Changed after the first render: thicker braid with fewer lobes, softer plait lines, higher fringe clear of the brow, and turn-ups that meet the shoes.

Not checked: the Blender build, the animations in motion, and the characters being drawn in parallel (Dot, Ben, Moe).
