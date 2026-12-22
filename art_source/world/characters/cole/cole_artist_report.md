# Cole: paper-doll art report

Files: `cole_front.svg`, `cole_back.svg`, `cole_contact_sheet.png` (render beside the Manager and other cast members).
Format: the Operations Manager piece format. Group names and order, outline (#4A2A14, art 4 / backing 5), kraft backing #B98A52 at translate(5 4), eye construction, skull and ears, and body, arm, leg and shoe geometry are copied from the Manager. There is no `chest` group (it is optional). The tape measure sits in `body`.

Role: ByteWorks office employee, manager of one office floor. Nothing else is implied by the art.

## Palette
| Area | Hex |
|---|---|
| Skin (head, ears, hands) | #C68E62 |
| Buzz cut | #5E4A3A |
| Buzz stubble flecks, brows, moustache | #3F3127 |
| Moustache strands | #6E5646 |
| Jacket body | #7D7A3B |
| Jacket sleeves | #6F6C33 |
| Collar, hem band | #66632F |
| Cuffs, back seams | #5C5A2A |
| Pocket flaps | #9A9550 |
| Zip pull, belt buckle | #A8A08A |
| Belt | #4A3424 |
| Tape measure case | #F2C230 |
| Tape measure centre / clip / tape lip | #4E4A44 / #8F8A80 / #C9C1A8 |
| Trousers / crease | #DCC9A0 / #B29C70 |
| Shoes / back heel line | #3B2F27 / #5E4E42 |
| Eyes, pupils, cheeks | Same as Manager (#FFF8E8, #1D1410, #E98275 at 0.5) |

## Recognition cues
1. **Silhouette:** a big bushy chevron moustache (peak at the centre, scalloped lower edge) whose tips reach x 45 and x 147, about 20 px past each side of the face outline. No beard: the chin and a small smile stay visible under it. The tips also show behind the head in the back view, so the silhouette stays the same when he turns.
2. **Silhouette:** a very short buzz cut that hugs the skull (top y 37, against the skull's 38), with a stubble-fleck texture instead of hair strands.
3. **Colour and clothing:** an olive utility jacket (the dominant colour) with two chest flap pockets, a centre zip, a darker hem band and cuffs, worn with light sand trousers.
4. **Accessory:** a yellow tape measure clipped to the belt on his own right hip (image left in the front view, image right in the back view).

## Distinctness checks (by eye on the contact sheet, plus hex values)
- Bea's green #2F5D3A has hue 134. Cole's olive #7D7A3B has hue 57, so it reads yellow-brown rather than green.
- Ben's trousers are #CDA36C (luma 169, sat 0.47). Cole's #DCC9A0 is lighter and greyer (luma 202, sat 0.27).
- Moe also has cropped dark hair and facial hair. Cole's hair is lighter (#5E4A3A against Moe's #33241D) and sits flat on the skull with flecks. He has only a moustache, with a skin chin below it, where Moe has a full beard. Cole's clothing is olive and sand; Moe's is brick red and grey.
- No cap, glasses, tie, badge or beard. None of the random-part hair shapes (bob, bun, cropped, curls, long, short), and none of the button-up, polo or sweater tops.
- Dot's cardigan is mustard. Cole's yellow appears only on the small tape measure case.

## Design notes and deviations
- There was no existing art, only the name. The brief set the look; the hexes and detail shapes are mine.
- The Manager's hair silhouette is removed from the head backing because the buzz cut sits inside the skull ellipse. The moustache path is added to the head backing in both views.
- The cheek tint is smaller (rx 4.5, ry 2.5) and higher (y 91) than the Manager's, so the moustache doesn't cover it.
- The mouth is moved down to y 111-115 and made smaller, because the moustache covers the Manager's mouth position.
- In a first draft the moustache top sat at y 94-115 and hid the mouth and chin. I raised it to y 91-111.
- The tape measure is in `body`, so it moves with the torso. A backing rectangle in `body` covers the part that sticks out past the body edge. In the walk cycle the right hand can pass in front of it. I chose that over putting it in `chest`, where it would draw over the hand.
- The back view shows the tape case from behind (case plus clip, no dial). The pockets and zip are front-only. The back has a yoke seam and a centre seam.
- The back collar is in `head`, using the same path as the Manager's back view.

## Checks run
- **Structure (bash/grep compared with the Manager):**
  - Both files are 192x256 with viewBox 0 0 192 256.
  - Group order is identical to the Manager: backing leg_r, leg_l, body, arm_r, arm_l, head; art leg_r, leg_l, body, arm_r, arm_l, head. No chest.
  - The backing and art group attributes match the Manager's exactly.
  - Elements used are only `svg`, `g`, `path`, `ellipse` and `circle`. There are no `defs`, filters, gradients, images or contact shadow; the only "shadow" match is the header comment.
- **Base geometry:** the base shape of each limb and body group (both layers) hashes identically to the Manager in each view. The Manager paths missing from Cole are only his own details (hair, tie, badge, collars, belt band, crease lines, cuff lines).
  - Joints are therefore unchanged: neck (96, 114), shoulders (66, 120) and (126, 120), hips (89, 180) and (116, 180).
  - The axis is x = 96 and the shoe soles are on y = 249.
- **Sides:**
  - In the front view, arm_r and leg_r use the image-left geometry, and in the back view the image-right geometry, both copied from the Manager's files.
  - The tape measure is at x 66-82 in front and mirrored to x 110-126 in back, so it stays on his right hip.
  - The moustache is symmetric.
- **Renders (headless Chrome, outside the repository):**
  - The contact sheet shows Manager front and back, Cole front and back, Moe, Bea, Ben, Pip and Director. They are shown at 256 px on a light background, and at 110 px on light, dark (#2A2522) and greyscale. A 640 px zoom of Cole's front and back was also rendered.
  - The moustache, olive jacket, sand trousers and yellow tape read at 110 px in all three backgrounds.
- **Greyscale luma:** ink 49, moustache 52, buzz 78, skin 153, jacket 115, sleeves 102, flaps 142, belt 56, tape 191, trousers 202, shoes 49.

## Known limits
- The moustache (luma 52) is close to the ink value, so its outline merges with the fill at small size. The shape still reads in the renders. The lighter strands (#6E5646) separate it at larger sizes.
- In the back view the moustache tips appear as dark wings beside the jaw. That is deliberate for silhouette consistency, but the asset-reviewer may want to judge it.
- I did not run a head-rotation (tilt) test, and I did not compare against Ana, Dot, Hana or the parallel Cy, Quinn, Sol, Rae and Wes.
- `characters.json` is not updated; the brief said not to touch it.
