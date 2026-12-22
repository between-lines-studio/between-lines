# Wes: paper-doll front and back views

Files: `wes_front.svg`, `wes_back.svg` (piece format, no optional `chest` group).
Source design: none. Only the name "Wes" existed; this look is a new art-team design. Role used: ByteWorks office employee (manager of one office floor). No other biography is implied.

## Palette

| Area | Hex |
| --- | --- |
| Ink outline | #4A2A14 (art 4 px, backing 5 px) |
| Kraft backing | #B98A52 (offset translate(5 4)) |
| Skin (face, ears, forearms, hands) | #EDC2A2 |
| Cheeks | #E07A78 at 55 % opacity |
| Hair (dark blond) | #A87B3A |
| Hair highlight strands | #C99D55 |
| Short-side / nape strokes | #8A6230 |
| Brows | #7A5426 |
| Eyes | #FFF8E8 whites, #1D1410 pupils (Manager's construction) |
| Waistcoat (dominant) | #6B1E3C |
| Waistcoat back seam and half-belt | #4E142B |
| Shirt (V-front, collar, upper sleeves) | #F7F3EA |
| Rolled sleeve cuff | #E6DFD0 |
| Shirt placket line | #D8D0C0 |
| Waistcoat buttons, back buckle | #D4A640 |
| Pocket-watch chain | #E8B840 over a 4.5 px ink line |
| Trousers | #4A4C52 (crease #6A6C74) |
| Shoes (oxblood brown) | #5A2E22 (heel line on the back #3E2016) |

The burgundy #6B1E3C sits toward purple (hue about 335 degrees) and is much darker than Moe's brick red #A63630 (hue about 3 degrees). The two were checked side by side in colour and greyscale.

## Recognition cues

1. Silhouette: a tall, swept-up dark-blond pompadour quiff with close sides. Its top is at about y=7, the highest point of the figure and higher than any other cast head.
2. Colour and clothing: a tailored burgundy waistcoat with a deep V over a white shirt with a collar, front points at the hem with a centre notch, welt pockets and three brass buttons. It is not knitted: there's no ribbed hem or trim, which keeps it apart from Ben's vest.
3. Accessory: a gold pocket-watch chain looping from the middle button to the welt pocket on Wes's left (image right in the front view).
4. Supporting: white sleeves rolled to the elbow with bare forearms, dark-grey trousers, oxblood shoes.

## Deviations from the template

- Legs, shoes, arms, hands, the body outline, the head ellipse, ears and eyes use the Manager's paths and positions unchanged, so all shared joints fit: neck (96, 114), shoulders (66, 120) and (126, 120), hips (89, 180) and (116, 180).
- The arm silhouettes are unchanged. Each one is filled with skin, then a white sleeve shape and a rolled cuff band are drawn inside the same outline. The rolled sleeve is drawn on the art, not cut out of the silhouette.
- The hair is taller than the Manager's: its top is at about y=7 in the art layer (his is about 20), and the backing hair outline was enlarged to match. Everything stays inside the canvas.
- Brows use dark blond-brown #7A5426 instead of ink, to suit the hair. The cheek tint is slightly larger and rosier than the cast default, per the brief.
- The chain sits in `body`, not `chest`, because neither arm overlaps it: the nearest arm edge at y=150 is about 14 px away. It moves with the body either way.

## Back view

- The hair outline is the front outline mirrored about x=96, so the quiff's slight lean flips sides, as it would on a turned paper cutout. The hair is short at the nape, with the white shirt collar below it. There's no face.
- The waistcoat back is plain burgundy with a straight hem, a centre seam and a half-belt with a brass buckle. The chain and buttons are front-only and don't appear on the back.
- Sleeve rolls, trousers and shoes match the front. `arm_r` and `leg_r` sit on the image right, using the Manager's back-view paths.

## Checks run

- A node script parsed both SVGs. Canvas is 192 x 256 with viewBox 0 0 192 256. Backing groups are leg_r leg_l body arm_r arm_l head, with translate(5 4), stroke-width 5 and fill #B98A52. Art groups are leg_r leg_l body arm_r arm_l head, with stroke #4A2A14 and stroke-width 4. The only elements are svg, g, path, ellipse and circle: no `<defs>`, filters, gradients, images or shadow.
- The same script compared the first (outline) path of leg_r, leg_l, body, arm_r and arm_l, in both layers and both views, with the Manager's matching view. All matched, so the front has arm_r on the image left and the back has it on the image right. The head ellipse, ears and eye shapes also match the Manager's.
- I rendered both views in headless Chrome beside the Manager (front and back), Moe, Ben, Pip and the Director. The render was about 300 px tall, plus rows at 110 px on a light background, on a dark background and in greyscale. The quiff, waistcoat V, sleeve rolls and chain read at 110 px, and the figure keeps a clear outline and kraft edge on dark. In greyscale, the waistcoat stays darker than the shirt and lighter than the outline. After the first render I removed a nape band from the back view because it read as a hat brim.

Not checked: the figure in Blender, the rig or the animations, or a comparison with Cy, Quinn, Cole, Sol and Rae, which are being drawn at the same time.

## Note for the build

With its stroke, the quiff's top edge is at about y=5 (the backing reaches about y=8.5), close to the canvas top. Allow for that if the head texture is cropped or a preview is framed tightly.
