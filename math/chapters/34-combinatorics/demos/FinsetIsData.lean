-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FinsetIsData
What a `Finset` is, as Lean prints it: a structure with two fields. Then a few finite sets
evaluated with `#eval`: one written with a repeated element, the numbers below 5, and the subsets
of a small set. Before you run each line, say what you expect it to print. The file says nothing
about `Set`, which is a different type.
-/
namespace FinsetIsData

/--
info: structure Finset.{u_3} (α : Type u_3) : Type u_3
number of parameters: 1
fields:
  Finset.val : Multiset α
  Finset.nodup : self.val.Nodup
constructor:
  Finset.mk.{u_3} {α : Type u_3} (val : Multiset α) (nodup : val.Nodup) : Finset α
-/
#guard_msgs in
#print Finset

/-- info: {1, 2} -/
#guard_msgs in
#eval ({1, 1, 2} : Finset ℕ)

/-- info: 2 -/
#guard_msgs in
#eval ({1, 1, 2} : Finset ℕ).card

/-- info: {0, 1, 2, 3, 4} -/
#guard_msgs in
#eval Finset.range 5

/-- info: {∅, {0}, {1}, {0, 1}, {2}, {0, 2}, {1, 2}, {0, 1, 2}} -/
#guard_msgs in
#eval (Finset.range 3).powerset

/-- info: 16 -/
#guard_msgs in
#eval (Finset.range 4).powerset.card

-- The same evaluations once more, with anchors, for the lessons' predictions.
#eval ({1, 1, 2} : Finset ℕ) -- @at dup
#eval ({1, 1, 2} : Finset ℕ).card -- @at dupCard
#eval Finset.range 5 -- @at range5
#eval (Finset.range 3).powerset.card -- @at pow3Card
#eval (Finset.range 4).powerset.card -- @at pow4Card

/-- Two finite sets written in different orders. Are they equal? -/
theorem order_forgotten : ({3, 1, 2} : Finset ℕ) = {1, 2, 3} := by
  decide

end FinsetIsData
