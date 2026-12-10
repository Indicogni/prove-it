-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-05-ex2 lets the learner write `KeepsLength`, the length theorem
-- the plain design owes. The kill refutes a statement every rotation satisfies; this check applies
-- the learner's statement, through `length_rotateBy`, at every number of places and every batch,
-- so a narrower statement (one `k`, or the empty batch only) fails here.
namespace RotateBeside.Hidden
open RotateBeside

/-- Hidden check: the learner's `KeepsLength`, through `length_rotateBy`, everywhere. -/
-- @lesson 40-05
theorem use_length_rotateBy (k : Nat) (xs : List Nat) : (rotateBy k xs).length = xs.length := by
  have h : KeepsLength rotateBy := length_rotateBy
  unfold KeepsLength at h
  first
  | exact h k xs
  | exact (h k xs).symm
  | exact h xs k
  | exact (h xs k).symm
  | fail "your statement `KeepsLength` must say, for every `k` and every batch `xs`, that `(r k xs).length = xs.length`"

end RotateBeside.Hidden
