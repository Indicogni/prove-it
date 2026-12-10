-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-02-ex2 lets the learner write `ReadsCopies`. The kill refutes a
-- statement every reader satisfies; this check applies the learner's statement, through
-- `get_replicate`, at every length, value and slot, so a narrower or weaker statement fails here.
-- Either orientation is accepted, with the length implicit or explicit.
namespace SlotGet.Hidden
open SlotGet

/-- Hidden check: the learner's `ReadsCopies`, through `get_replicate`, everywhere. -/
-- @lesson 40-02
theorem use_get_replicate (n a : Nat) (i : Fin n) : (Vec.replicate n a).get i = a := by
  have H : ReadsCopies Vec.get := get_replicate
  unfold ReadsCopies at H
  first
  | exact H n a i
  | exact (H n a i).symm
  | exact H a i
  | exact (H a i).symm
  | exact H a n i
  | exact (H a n i).symm
  | fail "your statement `ReadsCopies` must say, for every length `n`, value `a` and slot `i`, that `g (Vec.replicate n a) i = a`"

end SlotGet.Hidden
