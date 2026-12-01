-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwAtForward
Rewriting a hypothesis instead of the goal: forward reasoning with an equation. `hk` says what
`n` is; `rw [hk] at hn` uses it on the statement of `hn`. What does `hn` say after the rewrite,
and is the old `hn` still in the context? The file says nothing about slots or about values whose
type mentions `n`; `DaggerSlot.lean` in `demos/` does.
-/
namespace RwAtForward

/-- `n` is twice `k`, and `n + 1` is 9. Rewrite the second fact with the first, then hand it over. -/
theorem fwd (n k : Nat) (hk : n = 2 * k) (hn : n + 1 = 9) : 2 * k + 1 = 9 := by
  rw [hk] at hn -- @at a1 -- @safe
  exact hn -- @at a2 -- @safe

/-- The same statement, backward: rewrite the goal from right to left, then hand `hn` over. -/
theorem fwd_back (n k : Nat) (hk : n = 2 * k) (hn : n + 1 = 9) : 2 * k + 1 = 9 := by
  rw [← hk] -- @at a7 -- @safe
  exact hn -- @at a8 -- @safe

/-- The same two moves in one line: `rwa` rewrites `hn`, then closes the goal with the rewritten
`hn`. -/
theorem fwd_rwa (n k : Nat) (hk : n = 3 * k) (hn : n + 2 = 14) : 3 * k + 2 = 14 := by
  rwa [hk] at hn -- @at a3 -- @safe

/-- One equation, two hypotheses: `at h1 h2` rewrites both, and nothing else. -/
theorem fwd_two (a b c : Nat) (h : a = b) (h1 : a + c = 10) (h2 : c = a + 4) :
    b + (b + 4) = 10 := by
  rw [h] at h1 h2 -- @at a4 -- @safe
  rw [h2] at h1 -- @at a5 -- @safe
  exact h1 -- @at a6 -- @safe

end RwAtForward
