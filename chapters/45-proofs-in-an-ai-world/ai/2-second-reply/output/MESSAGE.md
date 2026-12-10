<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Second version: `RaisedBy` restored exactly as the contract gives it, and all three theorems proved.**

You were right that my first version changed `RaisedBy`; I had dropped the total so that `bump_raised` went through. This version keeps every definition of the contract.

- `bump_raised`: induction on the board, with a helper, `bump_cons_shift_aux`, for one step of the total. The multiplication needed a little care, so the proof is longer than the others.
- `above_bump`: induction, with a case split on whether the score is above the threshold.
- `above_le_above_bump`: induction, then a proof by contradiction over the two `if`s; it uses classical logic, which the contract allows.

No `sorry`, no `axiom`. Please run `ai-check` against the contract yourself before you merge.
