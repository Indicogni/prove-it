<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08-02 Two-hypothesis tree induction and positional names move into lesson 08-02

Status: decided by the chapter (fixer round 1); recorded for the integrator and the CURRICULUM owner. Not blocking. Recorded 2026-12-01 by the chapter 08 fixer.

## Evidence

The round-1 review found that the Essentials path (08-01, 08-02, 08-04, 08-06) skips 08-03, yet Gate 08 (`stock_restock` on `Shelf`) and its twin (`leaves_graft` on `Tree`) need induction on a binary tree with two hypotheses, and 08-06 uses the rule that the names after `| node` are positional, which only 08-03 taught. The hidden checks of both gates already tagged the tree checks `-- @lesson 08-02`.

## What the chapter does now (option a, chapter-owned)

- Lesson 08-02 has a section "A tree: two hypotheses in one case": `examples/TreeLinks.lean` (`links_eq : links t = 2 * size t`), its node case as a generated `:::state`, and the positional rule (fields first, then hypotheses; `_` skips one; trailing names may be left out), with `demos/ShiftedNames.lean` in a `:::deeper` fold.
- The Warm-up `08-02-ex1` is now a tree step (`02-ex1-mirror-keeps-the-sum`, `total_mirror`); the list Warm-up `append_nil` is gone.
- The gates' hidden fragments keep their `@lesson 08-02` tags, which now point at that section.
- Lesson 08-03 keeps trees in depth (the Goal Tree, the forgotten subtree, nested types); its "The names are positional" section is removed, and its commit a now asks a harder question (six names for a node with four fields, `demos/GameNames.lean`).
- `CURRICULUM.md`'s pairing of trees with 08-03 is unchanged: 08-02 introduces the two-hypothesis case, 08-03 treats it in full.

## Request

None. If the CURRICULUM owner prefers to move 08-03 onto Essentials instead (option b), revert the 08-02 tree section and Warm-up and retag the hidden checks `@lesson 08-03`.
