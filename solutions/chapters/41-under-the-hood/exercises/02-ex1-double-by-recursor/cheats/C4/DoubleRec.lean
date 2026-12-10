-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoubleRec
Warm-up 41-02-ex1. Chapter 08 proved `double n = 2 * n` with the `induction` tactic. Here you
write the same proof as one application of the recursor `Nat.rec`: a motive, a proof for zero, a
step, and the number. The file says nothing about how `double` runs as compiled code.
-/
namespace DoubleRec

/-- Double a number by adding two for every step down to zero. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

/-- `double n` is `2 * n`, as one application of `Nat.rec`. Its first argument, written
`(motive := fun k => …)`, is the claim for each number `k`. -/
theorem double_eq (n : Nat) : double n = 2 * n :=
  -- >>> GAP g1 (warm-up): `double n = 2 * n`, as one application of `Nat.rec`.
  Nat.rec (motive := fun k => double k = 2 * k) rfl
    (fun k _ => by
      have all : ∀ m, double m = 2 * m := by
        intro m
        fun_induction double m <;> omega
      exact all (k + 1))
    n
  -- <<< GAP g1

end DoubleRec
