-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WitnessTooEarly
Statement `B` of the chapter's opening, attempted with the move that proved `A`: leave the
witness as a named hole `?m`, introduce `n`, and let `Nat.lt_add_one n` fill the hole with
`n + 1`. Read what Lean says the two types are.
-/
namespace WitnessTooEarly

theorem one_bound : ∃ m : Nat, ∀ n : Nat, m > n := by
  refine ⟨?m, ?h⟩ -- @at s1 -- @safe
  case h =>
    intro n -- @at s2 -- @safe
    exact Nat.lt_add_one n -- @at s3 -- @safe

end WitnessTooEarly
