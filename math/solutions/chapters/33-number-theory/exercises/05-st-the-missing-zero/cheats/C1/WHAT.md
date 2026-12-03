<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Closes the case `m = 0` with `simp_all`, which rewrites `m` to 0 and discharges the nonzero exponent silently: the proof never says why `0 ^ (k * (p - 1) + 1) = 0` needs an exponent that is not 0. Before fixer round 3 this passed ("goal met: pass … tactics within the 33-05 policy").

Refused by the tactic policy: `simp_all` is in `tactics_deny` (with the other simplifiers, `norm_num`, `ring`, `ring_nf` and `grind`; `rw [hm]` then `ring` passed too before the round), and `tactics_require` asks for `rw` in the learner's part of `pow_mul_sub_one_add_one` (chapter 33 fixer round 3).

lesson: 33-05
