-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UnfoldPeano
Peano's natural numbers and their addition, copied from chapter 02. `unfold MyNat.add` replaces
the name by its definition, a `match` on the second number. With `MyNat.zero` on the right, which
row of the `match` applies? With a variable `n` on the right, what is left?
-/
namespace UnfoldPeano

/-- A natural number as Peano wrote it: `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/-- Addition by recursion on the second argument: `m + 0 = m` and `m + succ k = succ (m + k)`. -/
def MyNat.add (m n : MyNat) : MyNat :=
  match n with
  | MyNat.zero => m
  | MyNat.succ k => MyNat.succ (MyNat.add m k)

theorem add_zero (m : MyNat) : MyNat.add m MyNat.zero = m := by
  unfold MyNat.add -- @at u1 -- @safe
  rfl -- @at u2 -- @safe

theorem zero_add (n : MyNat) : MyNat.add MyNat.zero n = n := by
  unfold MyNat.add -- @at u3 -- @safe
  sorry

end UnfoldPeano
