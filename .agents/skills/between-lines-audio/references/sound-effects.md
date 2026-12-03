# Sound Effects

SFX should be short, clean, and easy to identify at low volume. Choose a physical source when the action has one; use a simple tonal cue when an abstract state needs emphasis. Keep effects dry or lightly room-toned so they sit naturally in the compact office.

## Action families

- **Paperwork:** card picked up/placed, queue reorder, memo open/close, page turn, pencil mark, clipboard set down.
- **Controls:** restrained tactile click for menu/control press; stronger rounded press for Run; distinct pause/resume and confirm sounds.
- **Execution:** light step or task sound for each meaningful action, with variation to avoid a mechanical repeated loop. Use a restrained run-start cue and a clear stop/pause cue.
- **Feedback:** a warm stamp or chime for matched results; a muted, neutral low note or paper tap for a mismatch; approval/rejection should remain distinct without relying only on pitch.
- **Progress:** a gentle folder, elevator, or desk cue to mark transition only when the scene visibly changes.

## Design and implementation

Favor one clear transient with a small tonal tail. Avoid long decays, piercing high frequencies, loud bass hits, busy multi-layer stingers, and generic notification pings. Prevent repeated sounds from becoming fatiguing: vary pitch/timing slightly only when it remains consistent, and avoid stacking identical transients on fast repeated actions.

Keep source and exported versions organized under the existing SFX location. Use a lossless or high-quality source during editing; choose a compressed in-game format only after listening for transient and tail artifacts. Check tail truncation, head silence, peak clipping, and mono compatibility. Do not add an effect for every UI hover or tiny movement.
