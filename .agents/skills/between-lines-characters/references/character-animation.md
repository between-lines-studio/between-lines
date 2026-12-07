# Character Animation

If a shader accompanies movement, limit it to supporting cues such as a slightly broader/softer foot shadow during a step or a brief, restrained story-light response. Keep the shadow attached to the ground and the figure visually stable. Do not use shader pulses, distortion, or color cycling as a substitute for readable pose and expression, and avoid continuous shader motion on idle characters.

Movement should feel like a small paper figure being animated in a friendly office. Use simple, soft timing with clear starts and settles. Idle motion is nearly still: a slight breathing/bob and occasional blink. Walking uses alternating leg/arm motion and a small vertical bob; avoid large body bounce that makes the character look weightless.

For a cutout figure, preserve the cardboard edge and contact shadow as one grounded character. In a 3D scene, keep the face oriented toward the player or active task when appropriate, and turn smoothly enough to avoid a sudden visual flip. The supplied implementation uses a camera-facing cutout; retain that presentation when matching its existing in-game character set.

Use brief, readable actions for wave, point, think, carry, work, shrug, cheer, and talk when those states are needed. Keep each loop small and non-distracting. A success cheer may lift the body and arms; an idle loop must not repeat a conspicuous gesture. Provide a still-pose alternative for static artwork and reduce/omit idle motion when reduced-motion behavior is requested.

Do not animate every character at once to attract attention. Let the active speaker or task actor carry the movement while background workers use quiet, low-amplitude actions. Do not create animation code or a runtime controller in this visual skill.
