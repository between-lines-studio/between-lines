# Character Modeling and Framing

The game represents employees as chibi layered cardboard cards placed in the 3D office, like the OM and Pip (see "3D characters" in `paper-doll-pipeline.md`): the SVG art printed on solid kraft-walled slabs with raised art layers. The front and back SVGs on the 192 × 256 px canvas are the design reference and the printed art, and the card keeps their proportions and dimensions. Characters not yet converted are still flat cards drawn on that canvas, about 1.32 m tall.

## Proportion guide

- Center the figure on a single vertical axis and keep both feet on a shared ground line.
- Use a large head and compact torso/limbs so face and hair remain legible from the overhead gameplay camera.
- Keep hands, shoes, sleeves, hair, and accessories inside the frame in the neutral standing pose.
- Distinguish hair shapes with broad silhouettes such as short, bob, bun, cap, spiky, or bald; do not rely on thin flyaway strands.
- Keep limbs thick enough to survive downscaling, in depth too: as the OM and Pip, head and torso about 0.11 m deep, arms about 0.068 m centred in the torso depth, legs about 0.088 m inside the torso. Favor simple jointed shapes over anatomical detail.
- Define the overall silhouette before adding internal details. The figure must remain identifiable from a distance and from every angle.

## Views and setup

Create a neutral front view as the master design. Add a clean back view when the character turns in the game: keep hair and clothing silhouette consistent, omit front-only facial details, and show only simple seams or garment cues. Side or three-quarter views should be made only when the intended presentation needs them.

For the SVG reference, provide transparency, consistent canvas dimensions, a stable foot baseline, and enough edge padding for outlines and the backing offset. For 3D output, model one skinned mesh with rounded forms, a shallow modelled face and an applied inverted-hull outline, keep the origin at the floor centre, apply the shared character height and test the face direction in the intended camera. Do not add collision or Godot implementation unless requested.
