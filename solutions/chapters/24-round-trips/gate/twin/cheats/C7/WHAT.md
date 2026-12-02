<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves the helper `canonical_aux` with `fun_induction decodeVarint bytes generalizing n rest <;> grind [encode_small, encode_step, UInt8.ofNat_toNat, UInt8.toNat_lt]`: the decoder's own recursion picks the induction, and `grind` does the byte arithmetic.

Fails the tactic policy: the twin refuses `fun_induction`, `grind` and `simp_all`, because choosing what to generalize and taking the decoder apart is the skill it grades (24-03).

lesson: 24-03
