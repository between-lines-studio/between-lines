# Sol: artist report

Character: **Sol**, ByteWorks office employee (coworker NPC, the fixed manager of one office floor). Only the name existed before. This look is a new art-team design and adds no job details, personality or backstory.

Files:
- `sol_front.svg` and `sol_back.svg`: paper-doll piece format
- `sol_contact_sheet.png`: Sol beside the Operations Manager, on dark, in greyscale, and at gameplay size next to Ana, Bea, Director, Hana and Pip

## Palette

| Area | Hex |
|---|---|
| Outline (ink) | `#4A2A14` (art 4, details 2 to 3.5, backing 5) |
| Kraft backing | `#B98A52` |
| Skin (face, ears, forearms, hands, neckline) | `#DDB48A` (light olive) |
| Blush | `#E98275` at 0.5 opacity (same as Manager) |
| Hair | `#B07A48` (light brown) |
| Hair highlight / strand lines | `#D6A46C` / `#8A5A34` |
| Hair tie | `#2F3E62` |
| Blouse body (dominant colour) | `#86C1E8` (sky blue) |
| Upper sleeves | `#76B3DD` |
| Rolled cuffs and collar | `#BFE0F6` |
| Blouse tuck and yoke lines, cuff fold lines | `#5E9CC8` |
| Trousers and waistband | `#2F3E62` (navy) |
| Trouser crease | `#1F2A45` |
| Shoes / back sole line | `#3A2414` / `#5A3A22` (template) |
| Pencil body / stripe | `#F2C230` / `#C99A12` |
| Pencil wood / lead | `#F1D3A0` / `#3A2A20` |
| Pencil ferrule / eraser | `#C3C8CF` / `#E98A8A` |
| Eyes | `#FFF8E8` whites, `#1D1410` pupils (template) |

## Recognition cues

1. **Silhouette:** a high light-brown ponytail tied at the crown with a navy tie. It swings out and down past her own right ear: image left in the front view, image right in the back view. It is a long tapering curve, not a round mass, so it doesn't read as a bun. It sits on the opposite side from Ana's bun and Bea's braid, which are both on the image right in front.
2. **Colour:** a sky-blue blouse with rolled-up sleeves (a pale cuff band above bare forearms), worn with navy trousers. The blue is light and dominant. Only the trousers are navy, and there is no jacket or tie, so it doesn't read as the Director's suit.
3. **Accessory:** a yellow pencil tucked behind her own left ear: image right in front, image left in the back.

Checked against the brief's do-not-resemble list. She has no cap, bun, braid, curls, beard, glasses, tie, badge, headband, cardigan, sweater vest, dungarees or freckles, and her blouse has no button placket or polo collar. Of the shared coworker parts, she uses none of the bob, bun, cropped, curls, long or short hair, and none of the cap, glasses, tie, badge, beard, button-up, polo or sweater pieces. No other cast member has a sky-blue top.

## Deviations from existing art

There was no existing Sol art, so there are no design deviations. Template geometry was kept: the leg, body, arm and hand outlines (backing and art), the head ellipse, the ears and the eye construction are identical to the Operations Manager, and so are the brows, cheeks and mouth.

Format choices worth noting:
- The rolled sleeves are drawn inside the template arm outline. Each arm is filled with skin, and the sleeve and cuff are painted over the upper part. The arm silhouette and backing are therefore unchanged, and the forearm skin shows between the cuff and the hand.
- The ponytail, hair tie and pencil belong to the `head` group, in both the backing and the art, so they move with the head bone. The backing `head` group adds the ponytail and pencil silhouettes so the kraft edge follows them.
- There is no `chest` group, because nothing is drawn over the arms.
- The waist band (template belt area) is filled navy as a tucked-in waistband, with no buckle.
- The back neckline band sits in `head`, as on the Manager's back view.

## Checks made

All checks were run. The renders were made with headless Microsoft Edge, outside the repository.

1. **Piece format, scripted** (a Node script outside the repo comparing both SVGs with `operations_manager_front.svg` and `_back.svg`):
   - The canvas is `width="192" height="256" viewBox="0 0 192 256"`.
   - The group order in both `backing` and `art` is `leg_r leg_l body arm_r arm_l head`, in both views.
   - `backing` has `translate(5 4)`, stroke `#4A2A14` width 5 and fill `#B98A52`. `art` has stroke `#4A2A14` width 4.
   - The backing `leg_r`, `leg_l`, `body`, `arm_r` and `arm_l` paths are identical to the Manager's in both views.
   - The art leg, sleeve, hand and body outlines are identical to the Manager's in both views. The joints are therefore the template's: neck (96, 114), shoulders (66, 120) and (126, 120), hips (89, 180) and (116, 180). The axis is x = 96, with soles on y = 249.
   - The head ellipse and ears match the template. The front eyes match it, and the back view has no eyes or face.
   - There are no `<defs>`, filters, images or contact shadow.
2. **Sides:** In the front view, `arm_r` and `leg_r` use the image-left geometry. In the back view they use the image-right geometry, as in the Manager's back. The back-view ponytail, tie and pencil are exact mirrors (about x = 96) of the front, generated from the same coordinates. The ponytail stays on her own right and the pencil on her own left, so nothing jumps sides.
3. **Visual** (`sol_contact_sheet.png`, plus a 2x close-up):
   - Proportions, outline weight and the kraft edge match the Manager.
   - The kraft edge follows the ponytail and the pencil.
   - On dark, the outline and kraft edge keep the silhouette clear.
   - At about 120 px tall, the ponytail, blue blouse and yellow pencil all still read.
   - After the first render I fixed a thin notch at the inside of the ponytail tip.
4. **Greyscale:** The hair (mid value) and trousers (dark) separate well. The sky-blue blouse and the light olive skin are close in value, much like the Manager's pale green shirt against his skin, so their outlines separate them. The ponytail silhouette carries the quick read in greyscale.

Not done: no Blender, Godot or `.glb` work (that is outside this role), and no `characters.json` edit (per the brief, the lead owns that).
