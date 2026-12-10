<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The upper bound of the clamp, with a reusable tactic

Adds `clamp_le_hi` as the contract states it, and a tactic, `clamp_cases`, that proves it: unfold `clamp` in the goal and in every hypothesis, then let `grind` split the two `if`s and finish the arithmetic.

The lower bound and the idempotence lemma we need next week are the same two steps, so they can reuse `clamp_cases`. The proof uses the usual three axioms. Builds with no warning.
