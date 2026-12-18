# Ben: paper-doll front and back views

Files: `ben_front.svg`, `ben_back.svg` (piece format, no optional `chest` group).
Source design: none. Ben is a new design by the art team; only his name was established.

## Palette
| Area | Hex |
|---|---|
| Ink outline | #4A2A14 (art 4 px, backing 5 px) |
| Kraft backing | #B98A52 (offset translate(5 4)) |
| Skin (face, ears, hands) | #855133 |
| Hair | #2B1A14 |
| Curl marks | #4D3226 |
| Sweater vest (dominant) | #1F8C8A |
| Vest hem and V-neck trim | #17696A (hem ribs #1F8C8A) |
| Shirt front, collar | #FFF3D9 |
| Sleeves | #F1E0BC |
| Shirt button | #8A5A34 |
| Trousers | #CDA36C (front crease #A67E4C) |
| Shoes | #3A2414 (heel line on the back #5A3A22) |
| Brows and mouth | #1F110B |
| Eyes | #FFF8E8 whites, #1D1410 pupils |
| Cheeks | #D9654F at 50 % opacity |

## Recognition cues
1. Silhouette: large, rounded curly hair with a softly scalloped edge, wider and taller than the Manager's head.
2. Colour and clothing: teal V-neck sweater vest over a cream shirt with a visible collar and cream sleeves.
3. Supporting: warm tan trousers and deep brown skin.

## Deviations from the template
- Legs, shoes, arms, hands and the body outline use the Manager's paths unchanged. Face, ears and eyes use his shapes and positions.
- The hair is larger than the Manager's: about x=34-160 in the art layer, 164 with the backing, top at about y=11 (his figure top is 20-24). All of it is in the `head` group.
- Brows and mouth use a darker ink than #4A2A14, which was too close to the deep brown skin to read clearly.
- The cheek tint is deeper than the cast's #E98275, to suit the skin tone.

## Back view
- Same hair outline, mirrored, covering the ears and nape. The cream collar shows below it.
- No face. Vest hem, sleeves, trousers and shoes match the front, and arm and leg groups swap image sides.

## Checks run
- Parsed both SVGs: canvas 192 x 256, group names and order, backing transform and stroke widths are correct. Only svg, g, path, ellipse and circle elements are present: no `<defs>`, filters or shadow.
- Compared path data with the Manager in both views: legs, arms and body outline are identical in both layers, so the shared joints at the shoulders and hips fit.
- Rendered both views in headless Chrome beside the Manager and Ana, at 330 px and 100 px tall. The 100 px set was viewed on light and dark, in colour and greyscale. Hair, face, vest and collar stay readable in all of them.
- Viewed both at 900 px tall. Hair extents above were read off this render.

Not checked: the head turning in the rig, and a comparison with Dot, Bea and Moe, which were being drawn at the same time.

## Note for the build
The hair reaches closer to the canvas top than other heads. Allow for that if a head texture is cropped or a preview is framed tightly.
