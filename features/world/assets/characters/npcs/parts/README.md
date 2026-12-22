# Coworker parts

Mix-and-match SVG parts for the unnamed background coworkers. Godot combines one part per slot, recolours it and puts it on the shared paper-doll rig. Named characters (Pip, Ana, Dot and the rest) don't use these.

## Files

`<slot>_<style>_front.svg` and `<slot>_<style>_back.svg`. A part with nothing to show from behind has no back file.

| Slot | Styles in the first version | Bones it may draw on |
|---|---|---|
| `base` | `body` (head, ears, hands; no face) | `head`, `arm_r`, `arm_l` |
| `face` | `plain`, `lashes`, `beard` (each is a whole face: eyes, brows, cheeks, mouth) | `head` |
| `hair` | `bob`, `bun`, `short`, `cropped`, `curls`, `long` | `head` |
| `shirt` | `polo`, `button_up`, `sweater` | `body`, `arm_r`, `arm_l` |
| `trousers` | `plain`, `cuffed` | `leg_r`, `leg_l` |
| `shoes` | `office`, `sneakers` | `leg_r`, `leg_l` |
| `accessory` | `glasses`, `cap` on `head`; `tie`, `badge` on `chest` | `head` or `chest` |

## Format

Every file is the full 192 × 256 canvas, so parts line up without offsets: body axis x = 96, shoe soles y = 249. Joints in the front view: neck (96, 114), shoulders (66, 120) and (126, 120), hips (89, 180) and (116, 180).

```
<svg xmlns="http://www.w3.org/2000/svg" width="192" height="256" viewBox="0 0 192 256">
  <g id="backing" transform="translate(5 4)" stroke="#4A2A14" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" fill="#B98A52">
    <g id="head">...</g>
  </g>
  <g id="art" stroke="#4A2A14" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
    <g id="head">...</g>
  </g>
</svg>
```

- Only the bones the part draws on appear, as direct children of `backing` and `art`. No groups nested inside a bone group.
- `backing` is the kraft card edge: the part's outer silhouette only. Parts inside another part's silhouette (a face, a tie, glasses) have an empty or missing `backing`.
- Plain shapes with attributes only: no `<defs>`, `<style>`, `<use>`, filters, gradients, clips, masks or images.
- Sides are the character's own: `arm_r` is on the image left in front views and on the image right in back views.

## Drawing order within a bone, back to front

- legs: `trousers`, `shoes`
- body: `shirt`
- arms: `shirt`, `base` (the hand sits over the cuff)
- chest: `accessory_tie`, `accessory_badge`
- head: `base`, `face`, `hair`, `accessory_glasses`, `accessory_cap`

## Colour tokens

Godot swaps these exact hex values for the chosen colours. Write them in uppercase, use them only for what they mean, and never use them for anything that must keep its colour.

| Token | Hex | Meaning |
|---|---|---|
| `skin` | `#E8B48E` | face, ears, hands |
| `hair` | `#6B4226` | hair and beard |
| `hair_light` | `#8A5A34` | strand lines on hair and beard |
| `eye` | `#7A5230` | iris ring |
| `shirt` | `#1F8C8A` | shirt body |
| `shirt_shade` | `#17696A` | sleeves, seams |
| `shirt_light` | `#4FB0AB` | collar, trim |
| `trousers` | `#5A6478` | trouser legs |
| `trousers_shade` | `#454D5E` | creases, cuffs |
| `shoes` | `#4A3A32` | shoe upper |
| `shoes_light` | `#6A5548` | shoe trim |
| `accent` | `#C8463C` | cap, tie |
| `accent_shade` | `#9E352E` | cap brim, tie knot and stripes |

Every other colour stays as drawn: ink outline `#4A2A14`, kraft `#B98A52`, eye white `#FFF8E7`, pupil `#24170F`, brows, mouth and lashes `#341D0F` (dark enough for the deepest skin tone), glasses `#33262B`, cheeks `#E07A6A` at 45% opacity, cream `#FBF0D6`, badge header `#3E8C86`.

## Palettes

- **skin:** `#F6CDB0` `#E8B48E` `#C98D62` `#A86A45` `#7A4A2E`
- **hair:** black `#2A2022`, dark brown `#4A2E1E`, chestnut `#7A4526`, blond `#D2A255`, grey `#A9ABB0`
- **eye:** brown `#7A4A22`, green `#4E8A4A`, blue `#3F7FB5`, hazel `#8A7A3A`
- **shirt:** denim `#4F7CA8`, sage `#7FA37A`, plum `#8C5A86`, cream `#EFE3C8`, brick `#A8443A`, teal `#2F8F8B`
- **trousers:** slate `#5A6478`, brown `#7A5334`, charcoal `#4A4850`, khaki `#B39A6B`
- **shoes:** dark brown `#3F2A1E`, black `#2B2A2E`, tan `#96643A`
- **accent:** red `#C8463C`, navy `#35507F`, mustard `#D9A21B`, green `#3F7A4E`

`_shade` is the chosen colour darkened by 15% and `_light` is it lightened by 18%, as Godot's `Color.darkened()` and `Color.lightened()` do.

## Combination rules

- Gender guides hair and face only. Women: `bob`, `bun`, `curls`, `long`; face `plain` or `lashes`. Men: `short`, `cropped`, `curls`, `long`; face `plain` or sometimes `beard`. Everything else suits everyone.
- `cap` only goes with `bob`, `short`, `cropped` and `long`.
- `tie` only goes with `button_up`, and a red tie is never paired with a brick shirt.
- None, one or two accessories each.
- A part chosen by hand in the Inspector always wins over these rules.
- `glasses` never go with `face_lashes`: the lashes tangle with the frames, so that person gets the `plain` face.
- Chestnut hair `#7A4526` is never picked with the darkest skin `#7A4A2E`: the two are nearly the same colour.
- Random picks avoid looks that resemble a named character:
  - Manager: `short`, dark brown or chestnut hair, sage `button_up`, mustard tie
  - Ben: `curls`, black or dark brown hair, teal shirt, khaki trousers
  - Moe: `cropped`, black or dark brown hair, `beard`, brick shirt
  - Hana: `bun`, black or dark brown hair, `glasses`, plum shirt

## Adding a style

1. Put the front SVG here, and a back SVG if the part shows from behind.
2. Select each new SVG in Godot, choose **Keep File (exported as is)** in the Import dock and click **Reimport**. Without this, the part works in the editor but is missing from exported games; coworkers show a warning icon until it is done.
3. Open `features/world/resources/characters/coworker_catalogue.tres` and add an entry to `styles`: its slot, its id (the `<style>` part of the file name), and who or what it suits. Use `weight` to make it more or less common, and `avoided_looks` for combinations that random picks must not make.

The style then appears in every coworker's Inspector.
