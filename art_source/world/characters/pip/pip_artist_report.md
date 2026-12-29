# Pip: artist report

Redrawn from scratch (2026-12-25, user request). I did not open, trace or adapt the previous Pip SVGs (the chibi "crafted diorama toy" with an oversized round head and huge eyes). The new sheets copy the Operations Manager's piece-format geometry for the head, face, body, limbs and shoes. Only the costume, cap and prop are Pip's own.

Files: `pip_front.svg`, `pip_back.svg` (192 × 256, piece format).

## Brief

Pip is the cheerful guide and clerk at ByteWorks: warm medium skin, dark hair under an orange cap, an orange polo and slate trousers, and an upbeat, helpful presence. The costume reads as a staff guide's uniform: a polo with a contrasting collar, a uniform-style cap with a band and a wayfinding badge, and a clipboard for the clerk role.

## Palette

| Area | Hex |
| --- | --- |
| Skin (face, ears, forearms, hands) | `#C98D62` |
| Hair | `#2B1D16`; back strand lines `#5A4030` |
| Cap crown | `#D07A30`; panel seams `#A85A1E` |
| Cap band | `#5E6B78` (slate, matches the trousers) |
| Cap brim | `#B8641F` |
| Cap badge | cream disc `#FFF8E8` with a teal up-arrow `#3E8C86` |
| Polo | `#F2A65E` |
| Polo placket, sleeve cuffs, hem band | `#E8834A`; placket buttons `#FFF8E8` |
| Polo collar | `#FFF8E8` |
| Trousers | `#5E6B78`; crease `#4A5562` |
| Shoes | `#3A2414`; back sole line `#5A3A22` |
| Clipboard | board `#3F6FA8`, paper `#FFF8E8`, writing lines `#8E6438`, clip `#C3C8CF` |
| Eyes, cheeks | whites `#FFF8E8`, pupils `#1D1410`, cheeks `#E98275` at 0.5 opacity (all as the OM) |
| Outline | `#4A2A14`, art 4 px, backing 5 px |
| Backing | kraft `#B98A52` |

## Recognition cues

1. **Silhouette: a flat-topped guide's cap.** The crown is wide and flat-topped and flares slightly over a slate band, with a short shallow brim. It is not the dome-shaped random-coworker cap, and it reads as a block shape from every angle. The brim is narrowed so its lower edge sits at y ≈ 60 at the sides (about 57 at the centre), leaving a clear gap above the brows (y 63–67) so brows and eyes stay visible from the 35–60° cameras.
2. **Silhouette and accessory: a blue clipboard in Pip's left hand.** It is on the image right in front and the image left in back. Its inner edge is at x ≥ 138 in front, outboard of the leg. It is not a random part, and no Finished or Planned look uses it: it is not sol's pencil, cole's tape measure, ezra's bag strap, tao's pen or the OM's badge.
3. **Colour: orange cap plus orange polo.** The cap has a cream wayfinding-arrow badge and the polo a cream collar. Slate is repeated in the cap band and the trousers.

I left out a name tag (a badge is a random part and the OM's cue) and a neckerchief (from earlier Pip builds).

## Face scale versus the OM

Pip's face uses the OM's coordinates exactly: eye whites rx 9 ry 11 at (81, 81) and (111, 81), pupils r 4.5, the same highlights and cheeks, and head ellipse rx 42 ry 40.

- OM: eye width / head width = 18 / 84 = **0.214**
- Pip: eye width / head width = 18 / 84 = **0.214**

The previous Pip's ratio was about 0.33. The brows match the OM (y 63–67). The cheerful look comes from a slightly wider smile (x 83–109 against 85–108), not from bigger eyes.

## Deviations

- **From the previous Pip:** this is a full redesign at the user's request. It has the OM head scale instead of the oversized toy head, OM eyes, a flat-topped cap instead of a dome, and a clipboard instead of the clip-on name tag. The cap, hair, polo, slate trousers and skin anchors are kept.
- **From the OM template:** short polo sleeves are drawn slightly wider than the OM arm outline, with the forearm skin inside the unchanged arm shape, and the backing arm includes them. The cap crown rises to y ≈ 13, about 6 px above the OM's hair top (19), and is 92 px wide against the OM's hair envelope of about 94. The polo hem band uses the OM belt geometry (y 172–193), so the leg tops stay hidden as on the OM. The clipboard extends the `arm_l` piece outward in both the backing and the art.

## Review fixes (2026-12-25)

- **Back collar (required):** the old back collar sat mostly behind the head slab and showed in 3D as one lopsided white tip. It is now a symmetric band lowered below the head, `M72 117Q96 111 120 117L118 126Q96 121 74 126Z`, so it shows evenly under the head like the OM back collar.
- **Brows (recommended):** the brows are lowered 2 px to the OM position (y 63–67), and the brim is narrowed by about 3 px (lower edge y 63 to y 60) so it no longer touches them. The eye size is unchanged (ratio 0.214).
- I re-ran the format script after these fixes, and all 14 checks passed. I also re-rendered with headless Chrome: the collar shows evenly under the head in the back view, and the brows are clear of the brim.

## Checks made

- **Piece format:** I wrote a node script (scratchpad) to check both files. All checks passed:
  - canvas 192 × 256;
  - no `<defs>`, filters, images or shadow;
  - backing `translate(5 4)` with the order leg_r leg_l body arm_r arm_l head;
  - art order leg_r leg_l body arm_r arm_l head (no chest group);
  - stroke `#4A2A14` at 4 px for the art and 5 px for the backing, kraft fill `#B98A52`;
  - art sole on y = 249.
- **Joints:** the body, arm, leg and head paths are the OM's, so the joints are unchanged: neck (96, 114), shoulders (66, 120) and (126, 120), hips (89, 180) and (116, 180). The back view swaps leg and arm geometry the way the OM back does: arm_r and leg_r on the image right. The clipboard is mirrored about the hand (x' = 195 − x) and shows its plain back.
- **Render:** I rendered with headless Chrome to a PNG outside the repo, next to the OM front and back, the Director and Ana:
  - Head and body proportions, outline weight and kraft edge match the OM.
  - At 48 px wide on dark, the cap and clipboard still read.
  - In greyscale, the slate band and dark hair separate the orange crown from the face.
  - In a solid-black silhouette, the flat cap and the clipboard tab tell Pip apart from the OM and the Director.
- **Not checked:** the 3D build. Note that the previous Pip `.blend` and `.glb` follow the old diorama-toy design, and the Pip passages in `paper-doll-pipeline.md` and the Pip row in `cast-summary.md` now describe the old design.
