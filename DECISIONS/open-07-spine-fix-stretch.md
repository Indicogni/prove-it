<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A second Stretch in chapter 08 (08-03-ex3, the sound optimiser pass)

Status: open: "Request", owner, choose between two Stretches in chapter 08 and one Stretch with a `:::deeper` worked example.

## Evidence

- Accepted finding (spine review, chapter 07, minor): no item after gate 07 proves a simplifier sound; the fix asks for "a Stretch in 08-03 or gate 08: define `simplify` applying the gate 07 rules bottom-up and prove `(simplify e).eval = e.eval` by induction on e".
- AUTHORING §7.10: "Each chapter has exactly one Stretch, in a lesson of the author's choice." CURRICULUM chapter 08 binds that Stretch to `sumTo` and `sumOdd` (08-02-ex3, finished in 10-05). Gate 08 is a stage II gate at 45 minutes with its two parts fixed by CURRICULUM.
- No build or engine lint counts Stretches per chapter (`site/build.mjs`, `tools/Prove`), so nothing fails; the conflict is with the written rule only.

## What the chapter does now

- `chapters/08-induction/exercises/03-ex3-a-sound-optimiser-pass/` (tier `stretch`, 15 minutes, off the clock): `simplify step` applies `step` at every node, children first; the learner proves `eval_distribStep` (rule A2 of gate 07 at the root, by `cases`) and `eval_simplify` (any value-keeping `step` gives a value-keeping pass, by induction with one hypothesis per child). `eval_expand` is the supplied witness (`witness_applies` names `eval_simplify`). Reference: "goal met: pass … axioms: none … tactics within the 08-03 policy".
- 08-02-ex3's `check.toml` comment no longer says "the chapter's only Stretch".

## Request

Owner: either (a) amend §7.10 so that chapter 08 may carry two Stretches (the second being the engineer's payoff of gate 07, and the warm-up for `stack-vm`'s constant-folding proof), or (b) choose which of 08-02-ex3 and 08-03-ex3 stays the Stretch and turn the other into a `:::deeper` worked example. Until then both ship.
