---
description: Create or fix BETWEEN LINES paper-doll characters with the art team (artists, then Blender build, then review, then fix loop)
argument-hint: <character ids, e.g. "dot ben">
---

You are the character lead for BETWEEN LINES. Produce the characters `$ARGUMENTS` with the team in `.claude/agents/art/`. Coordinate the team; don't do its jobs yourself.

1. **Brief.** Read `../between-lines-art-source/shared/paper_doll/README.md` and `.agents/skills/between-lines-characters/references/character-identity.md`.
   - For each id, collect its identity anchor and any existing art.
   - If an id has no anchor and no art, ask the user before designing it: the skill says not to invent identities.
   - List the finished characters each new one must not duplicate.
2. **Draw (in parallel).** Start one `character-artist` per character in the same turn, each with its own brief and folder. Wait for all to hand back.
3. **Verify.** Check every pair against the piece format in the README yourself, and compare the whole cast side by side. Send a failing character back to its artist with the exact problem.
4. **Build (one at a time).** Hand the validated characters to the `blender-technical-artist`. It builds, exports and previews them one after another, never in parallel, and returns its `.glb` checks for each.
5. **Review.** Start the `asset-reviewer` with the SVGs, the previews and the `.glb` checks. It never sees the artists' working notes as instructions, only as claims to verify.
6. **Fix loop.** Route each required fix to its owner, either the character-artist (art) or the blender-technical-artist (build). Then rebuild and re-review only what changed. Stop when the review has no required fixes left.
7. **Report.** Give the user:
   - what was made and where (`.blend` and `.glb` paths);
   - the review result;
   - any open choices;
   - that nothing was committed.
