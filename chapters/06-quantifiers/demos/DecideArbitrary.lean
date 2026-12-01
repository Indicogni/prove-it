-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideArbitrary
`decide` settles a statement about fixed numbers by computing. After `intro n`, the goal is about
`n`. Does `decide` try every number, try one convenient number, or refuse?
-/
namespace DecideArbitrary

theorem lt_succ_all : ∀ n : Nat, n < n + 1 := by
  intro n
  decide

/-- The option the message suggests puts `n` back into the goal as `∀ n`. Does that help? -/
theorem lt_succ_all_revert : ∀ n : Nat, n < n + 1 := by
  intro n
  decide +revert

end DecideArbitrary
