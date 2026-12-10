<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09 Goal Tree: expand `case`, `next` and `induction … with |` blocks into their steps

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner: the step extractor behind `generated/states/` and `:::tree`; site owner: the tree renderer). Not blocking. Recorded 2026-12-01 by the chapter 09 fixer, round 1.

## Evidence

`chapters/09-recursion-and-specs/examples/InsertSorted.lean`, theorem `insert_sorted`: the case `cons` holds two `split`s and two `split at ih`, which pair into four cases (anchors `c6` to `c12`). With the cases written `case cons y z rest hyz hs ih =>` and, in round 1, rewritten as `next y z rest hyz hs ih =>`, `./prove dev facts --only 09` and `node site/build.mjs` render `:::tree 09-recursion-and-specs/examples/InsertSorted` as four cards: the root and three top-level cases, each marked "closed by next …" (built page `dist/learn/prove-it/09-recursion-and-specs/05-verifying-insert/index.html`, tree description "4 goals; 3 closed"). The pairings never appear. BUILDER-NOTES already records the same for `cases h with` alternatives; the states file does list the inner steps (`c6`, `c7`, … each have their own entry), so the data exists and only the tree grouping stops at the block.

## What the chapter does now

Lesson 09-05 no longer embeds the tree, and the sentence that promised the pairings as the deepest branches is gone. The pairings are shown by `:::state …@c6`, `…@c7`, `…@c10` and figure I905. `insert_sorted` keeps the `next` form.

## Request

Make the Goal Tree descend into the body of a `case … =>`, `next … =>` or `induction … with | … =>` block: the block's goal is the parent, and the steps inside it are its children, as for a `·` bullet. The chapter then restores the `:::tree` in 09-05 LAB with its sentence.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **No engine change needed** for the tree: the site resolved open-08-03-goal-tree-case in `grow`. The engine half (link each `case`/alternative goal to the goal it renames in the extractor) stays an option, about 40 lines, only if the site's linking proves insufficient.

## Site owner, 2026-12-08 (Mastery pre-flight): site half resolved

Resolved by `open-08-03-goal-tree-case` (the tree renderer, `grow` in `site/lib/figgen.mjs`). Re-measured on `09-recursion-and-specs/examples/InsertSorted#insert_sorted`: the tree now has 25 goals, and the four pairings of the `next y z rest hyz hs ih =>` case hang under it (each `split` and `split at ih` a child of the goal it acted on). The chapter may restore the `:::tree` in 09-05 LAB with its sentence.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
