-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ByComputation
Warm-up 07-01-ex1. Three equations that hold by computation alone: one about `+` on `Nat`, one
about Peano's addition from chapter 02, one about `*`. Each is proved by computing, and two of them
ask you to make one step of the computation visible first, with `unfold` or `change`. Nothing here
needs a library fact.
-/
namespace ByComputation

/-- A natural number as Peano wrote it: `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/-- Addition by recursion on the second argument: `m + 0 = m` and `m + succ k = succ (m + k)`. -/
def MyNat.add (m n : MyNat) : MyNat :=
  match n with
  | MyNat.zero => m
  | MyNat.succ k => MyNat.succ (MyNat.add m k)

/-- Worked: `0` on the right, so the first line of `+` applies, whatever `n` is. -/
theorem add_zero_free (n : Nat) : n + 0 = n := by
  rfl

/-- `2` on the right is a known number, so the second line of `+` applies, twice. -/
-- >>> GAP g1 (warm-up): both sides compute to the same thing; ask Lean to check that.
theorem add_two (n : Nat) : n + 2 = n + 1 + 1 := by
  rfl
-- <<< GAP g1

/-- Peano's `m + 1`, with `1` written as `succ zero`. -/
-- >>> GAP g2 (warm-up): replace `MyNat.add` by its definition, read the goal, then close it.
theorem peano_add_one (m : MyNat) : MyNat.add m (MyNat.succ MyNat.zero) = MyNat.succ m := by
  unfold MyNat.add
  rfl
-- <<< GAP g2

/-- Multiplication also looks at its second number, and `n * 0` is `0` by its first line. -/
-- >>> GAP g3 (warm-up): restate the goal as what it computes to, then close it.
theorem mul_zero_free (n : Nat) : n * 0 = 0 := by
  change 0 = 0
  rfl
-- <<< GAP g3

end ByComputation
