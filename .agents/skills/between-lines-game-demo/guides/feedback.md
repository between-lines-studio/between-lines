# Feedback feature

**Project home:** `features/feedback/` for feedback behavior/content and tests. This guide owns how results help the learner interpret an attempt. UI styling is in the separate UI skill.

## Feedback contract

- Show APPROVED when the queue matches target observable behavior.
- Otherwise identify the first meaningful divergence, relate it to the responsible card/event, and show the resulting office behavior.
- Wrong runs are informative and slightly funny; they carry no timer or punitive penalty.
- Keep copy to one or two short, office-appropriate sentences. State what happened; do not provide the exact fix or answer.
- Pair status color with text and a glyph/shape so success or error is not communicated by color alone.
- Permit replaying the run and revisiting evidence or variable state.

## Change checklist

Keep result determination in evaluation logic and outcome narration in feedback. Test both an incorrect attempt and a behaviorally correct attempt for each supported challenge. Use the UI skill for stamps, sticky notes, motion, and accessibility details.
