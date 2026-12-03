# Character Modeling and Framing

The supplied game represents employees as flat 2D paper dolls placed in the 3D office. The reference drawing canvas is 192 × 256 px, with the feet centered along the bottom edge; the in-world figure is about 1.32 m tall. Use this as the baseline for cutout artwork. Preserve an equivalent head-to-body ratio and foot placement for other resolutions or model formats.

## Proportion guide

- Center the figure on a single vertical axis and keep both feet on a shared ground line.
- Use a large head and compact torso/limbs so face and hair remain legible from the overhead gameplay camera.
- Keep hands, shoes, sleeves, hair, and accessories inside the frame in the neutral standing pose.
- Distinguish hair shapes with broad silhouettes such as short, bob, bun, cap, spiky, or bald; do not rely on thin flyaway strands.
- Keep limbs thick enough to survive downscaling. Favor simple jointed shapes over anatomical detail.
- Define the backing/rim silhouette before adding internal details. The figure must remain identifiable as a solid cutout from a distance.

## Views and setup

Create a neutral front view as the master design. Add a clean back view when the character turns in the game: keep hair and clothing silhouette consistent, omit front-only facial details, and show only simple seams or garment cues. Side or three-quarter views should be made only when the intended presentation needs them.

For raster cutouts, provide transparency, consistent canvas dimensions, a stable foot baseline, and enough edge padding for outlines and the backing offset. For 3D output, keep pivots at the floor center, apply consistent character height, and test the face direction in the intended camera. Do not add rigging, collision, or Godot implementation unless requested.
