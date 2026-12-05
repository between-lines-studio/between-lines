# Puzzles feature

**Project home:** `features/puzzles/` for puzzle resources, scripts, content, and tests. This guide owns challenge facts and target behavior. It does not own UI skin, world layout, or interpreter implementation.

## Demo set

The demo contains exactly two challenges. Keep them solvable in minutes and accept any card program with the same observable behavior as the target when the evaluator supports behavioral equivalence.

### Challenge 1 — The Big Report

- Outcome evidence: 12 pages went to the Big Printer; 8 and 10 pages went to Pip's desk. Today's report has 12 pages.
- Target behavior: assign `pages = 12`; if `pages > 10`, use the Big Printer; otherwise print at Pip's desk.
- Learning: infer threshold and direction; the 10-page example distinguishes `>` from `>=`.
- Plausible decoys include assigning 8, testing `< 10`, repeating, sending email, and an unmatched END.
- A wrong comparison should visibly route the report incorrectly and identify the first divergent decision.

### Challenge 2 — Mail Round

- Evidence: three letters, a completed variable board showing `sent = 3`, Ana receives three letters, and the Director receives email; a replay can show delivery.
- Target behavior: initialize `sent = 0`; repeat three times, increment and deliver; after the loop, email when `sent >= 3`, otherwise leave a note.
- Learning: counter state changes per lap; the final branch reads the post-loop value.
- Plausible decoys include repeating twice, testing `sent < 3`, unrelated page assignments, and an extra END.
- Repeating twice should leave `sent = 2`, select the note behavior, and surface the loop as the first relevant divergence.

## Content rules

- Evidence supports inference; the request states the desired outcome without giving away the condition.
- Decoys are plausible near misses, not random filler.
- Keep target behavior, evidence, available cards, and evaluator expectations consistent in one challenge definition wherever possible.
- Add future concepts such as functions, dictionaries, objects, or recursion only as later challenge work, not by expanding the two-challenge demo implicitly.

## Change checklist

Update puzzle resources/content and relevant tests under this feature. Check the matching tracing/evaluation behavior and the gameplay playthrough; use the UI guide for how evidence is drawn.
