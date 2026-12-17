# Rae: artist report

Coworker NPC, ByteWorks office employee. Only the name existed before, so this look is a new art-team design. The art implies no job details, personality or backstory.

Files: `rae_front.svg`, `rae_back.svg`, `rae_contact_sheet.png` (a headless Chrome render beside the Operations Manager, Ben, Ana and Hana, on light, dark and greyscale).

## Palette

| Area | Hex |
|---|---|
| Ink outline | #4A2A14 (art 4, backing 5) |
| Kraft backing | #B98A52 |
| Skin (face, ears, hands, neckline V) | #8C5638 |
| Hair (afro, hairline cap) | #3B241A |
| Hair texture strokes | #5E3B28 |
| Brows, mouth | #24150F |
| Blush | #C9563F at .45 opacity |
| Wrap top, body (dominant) | #C2267B |
| Sleeves | #A61F68 |
| Wrap facing line | #E0559D |
| Wrap tie (knot, tails, back band) | #8A1752 |
| Trousers and waistband | #2C2A31 |
| Trouser crease | #4A4652 |
| Shoes | #5E2A2E (oxblood) |
| Back sole line | #3E1A1E |
| Pendant disc | #E3AE34 |
| Pendant inner ring | #F6D46A |
| Chain | #9C6E1E |
| Eyes | #FFF8E8 / #1D1410 (template) |

## Recognition cues

1. **Silhouette:** a big, smooth, round afro (art ellipse rx 64, ry 47, centred at (96, 50)). It sits high and wider than the shoulders, and the ears, cheeks and jaw stay clear. Ben's hair is a scalloped cloud that frames the face down to the jaw. Rae's has a smooth outline and ends at ear level, so the two read differently even at 128 px.
2. **Colour:** a deep, saturated magenta wrap top (#C2267B), red-leaning and dark. It is clearly deeper than Ana's pastel pink-lilac (#D9A0C8) and well apart from Hana's blue-purple (#8442B4).
3. **Accessory:** a large round gold pendant on a short chain, sitting in the crossover V neckline.
4. **Supporting detail:** a crossover wrap edge running from the neckline to a tie knot at the character's left hip, plus black trousers and oxblood shoes.

## Back view

- The afro keeps the same outline. The back of the head is fully hair down to a nape edge at about y 101–106, and the face is omitted.
- The pendant chain shows as a thin gold line across the nape. It is drawn in the `head` group because the head covers the neck there.
- The wrap tie is a band across the back at y 163–177. That is the same height as the front knot, so the tie reads as wrapping around the body. The knot itself is front-only, which is where the tie is fastened.
- `leg_r` and `arm_r` sit on the image right, as in the Manager back view, so nothing jumps sides.

## Deviations

- There was no existing Rae art, so no existing design was changed.
- From the template:
  - The head group adds an afro ellipse behind the ears and head. The backing head uses the matching ellipse one px larger, so the kraft edge follows the hair.
  - The shoes are oxblood rather than the template's dark brown, so they separate from the black trousers.
  - There is no `chest` group: the pendant sits mid-torso inside the `body` group and the arms never overlap it.

## Checks made

- **Format check:** a grep and diff script, run against the Manager reference.
  - Canvas is 192 × 256 with viewBox 0 0 192 256 in both files.
  - Group order in both files: backing `leg_r leg_l body arm_r arm_l head`, then art `leg_r leg_l body arm_r arm_l head`. There is no `chest` group.
  - Backing has `translate(5 4)` and stroke-width 5; art has stroke-width 4; ink is #4A2A14 and kraft is #B98A52.
  - Every backing limb and body path is byte-identical to the Manager's in the same view (diff empty).
  - Every art leg, shoe, body, sleeve and hand outline path appears verbatim from the Manager.
  - So the joints are the Manager's: neck (96, 114), shoulders (66, 120) and (126, 120), hips (89, 180) and (116, 180). The axis is x = 96 and the soles are on y = 249.
  - Sides: in the front, `leg_r` and `arm_r` start at x 78 and 64/65 (image left). In the back, they start at x 104 and 127/128 (image right), matching the Manager back.
- **Forbidden elements:** none of `<defs>`, filter, gradient, `<image>` or a contact-shadow shape. The only grep hit for "shadow" is the comment "No contact shadow".
- **Canvas bounds:** the afro is computed to stay inside the canvas. The art top is at about y 1 including the stroke. The backing reaches about x 166.5 and y 3.5.
- **Render check:** both views rendered with headless Chrome at 1×, 3× and 128 px tall, on light cream, dark (#2A2320) and in greyscale, next to the Manager, Ben, Ana and Hana. Results:
  - The kraft edge and outline match the Manager.
  - The afro, magenta top and gold pendant read at 128 px on light and dark.
  - The wrap V and tie read at 1× and 3× (after one revision: the first V was hidden behind the chin and pendant, so I deepened it and raised the pendant).
- **Greyscale result:** Rae is the darkest figure in the cast: dark hair, skin, top and trousers. She stays readable through the silhouette and the light eyes and pendant, but there is little value separation between the top, the trousers and the hair. To address it, I lifted the magenta from #B01F6A to #C2267B.
- **Not checked:** the art in the Blender rig or in game. That is the blender-technical-artist's step.
