<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-46-01: the vector literal `![a, b, c]` in learner code (integrator; not blocking)

Status: open. Recorded 2026-12-08 by the 46-01 lesson builder. Depends on `DECISIONS/open-46-requests.md` §3 (construct rows for 46-01), which already proposes the row; this file records what the missing row does to learners today and the workaround in place.

## Evidence

On a scratch copy, a learner solution of `46-mx` that writes the preimage of a residue as `![b, 0, 0]` in its `helpers` region fails check 12:

```text
policy: `![b, 0, 0]` is not part of the course yet, so it cannot be used here (construct `vecNotation`) (line 32, CodewordsModP.sum3_surjective)
```

A learner solution of `46-01-ex1` that writes `show parity ![1, 0, 1, 0] = 0` is refused for the same construct (and for skipping `LinearMap.mem_ker`). Locked statements, supplied definitions, examples and demos that contain `![…]` pass: only learner regions are judged.

Lesson 46-01 teaches the notation in its notation table ("the vector with entries a, b, c", typed `!` then `[`), so a learner will reach for it.

## What the chapter does now

- `46-mx` README tells the learner to write a word with one nonzero letter as `Pi.single 0 b` and says the check refuses `![b, 0, 0]` in their code; the reference solution uses `Pi.single 0 b`. HINTS `46-mx hint 3` names it.
- No other 46-01 item needs a vector literal in a learner region (`46-01-ex1`'s literal is in its locked statement; `46-01-ex2`'s witness map is in the protected hidden fragment).

## Request

Place the `vecNotation` construct at 46-01 on `mastery-math` (the row of `open-46-requests.md` §3). **Restore step:** delete the sentence about `Pi.single` and `![b, 0, 0]` from `math/chapters/46-mathlib-in-depth/exercises/mx-codewords-mod-p/README.md` (step 2) and from HINTS `46-mx hint 3`, and add `"![a, b, c]"` to the `constructs` of 46-01 in front matter and `chapter.json` in the same change as the other §3 rows.

## Integrator resolution (Mastery fixes, 2026-12-09)

Landed with the 46-01 row (`Matrix.vecNotation`, registry entry `vec-notation`). Restore applied: the `Pi.single` sentence is gone from `46-mx`'s README, HINTS `46-mx hint 3` names `![b, 0, 0]`, and the reference writes `![b, 0, 0]` (learner walk on a scratch copy: "goal met: pass … tactics within the 46-01 policy").
