<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `slots_zero` with `slots.eq_1`, the equation lemma Lean generated for `slots`, instead of the published `slots_eq`: it opens the sealed body by another name.

Fails: the policy. `slots_zero` may not use `slots.eq_1` (`forbid_local`).

lesson: 41-04
