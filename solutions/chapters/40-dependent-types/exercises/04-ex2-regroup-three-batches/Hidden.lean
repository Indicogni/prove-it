-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-04-ex2 lets the learner write `SameReadings app`. The kill refutes
-- a statement every merge satisfies; this check derives the list equation for every three batches
-- of readings from the learner's statement, so a narrower or weaker statement fails here. Either
-- orientation is accepted, with the lengths implicit or explicit.
namespace RegroupBatches.Hidden
open RegroupBatches

/-- Hidden check: the learner's `SameReadings`, through `append_assoc_toList`, for every three
batches of readings. -/
-- @lesson 40-04
theorem use_append_assoc_toList {n m k : Nat} (xs : Vec Nat n) (ys : Vec Nat m) (zs : Vec Nat k) :
    ((xs.append ys).append zs).toList = (xs.append (ys.append zs)).toList := by
  have H : SameReadings Vec.append := append_assoc_toList
  unfold SameReadings at H
  first
  | exact H xs ys zs
  | exact (H xs ys zs).symm
  | exact H n m k xs ys zs
  | exact (H n m k xs ys zs).symm
  | fail "your statement `SameReadings` must say, for every three batches `xs`, `ys` and `zs`, that both groupings of `app` have the same list"

end RegroupBatches.Hidden
