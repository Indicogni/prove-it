<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-05-ex1 · Model answer

All three statements start with `∀ n`, so `intro n` comes first and every witness after it may be written in terms of `n`. In `pinned_between` the witness is forced: a number that is at least `n` and at most `n` can only be `n`, and `Nat.le_refl n` proves both inequalities. In `two_steps_above` there are two witnesses, and the second is chosen after the first, so `k` may be written in terms of `m`: `m = n + 1` and `k = n + 1 + 1`, with `Nat.lt_add_one` applied at `n` and at `n + 1`. No constant would do in either theorem, because the statements must hold for an `n` you do not choose. The proofs are about natural numbers only and use no axioms.
