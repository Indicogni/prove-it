-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClockDay
Residues modulo `n`: for `n ≥ 1`, an integer modulo `n` given by its least non-negative
representative, a number `val` with a proof that `val < n` (the course's own structure; Lean's
library has `Fin n`). Here the modulus is a day of `n = 2 * k` hours, and `k = 12`. The proof
rewrites a plain equation forward, then rewrites the goal, not the residue. It says nothing about
adding residues or about the wrap-round at midnight.
-/
namespace ClockDay

/-- A residue modulo `n`, as its least non-negative representative: a value with a proof that it is below `n`.
The type mentions `n`, so `Residue 24` and `Residue n` are different types. -/
structure Residue (n : Nat) where
  val : Nat
  lt : val < n

/-- A day has two halves of `k` hours, and `k = 12`: every residue modulo the day is below
`2 * 12`. -/
theorem val_lt_day (k n : Nat) (hk : k = 12) (hn : n = 2 * k) (r : Residue n) :
    r.val < 2 * 12 := by
  rw [hk] at hn -- @at m1 -- @safe
  rw [← hn] -- @at m2 -- @safe
  exact r.lt -- @at m3 -- @safe

end ClockDay
