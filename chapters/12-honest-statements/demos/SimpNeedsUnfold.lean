-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpNeedsUnfold
The kill of `base100` from `examples/MinSecSpec.lean`, without the line `unfold base100 at h100`.
What does `simp` do with `h100` then?
-/
namespace SimpNeedsUnfold

/-- A wrong version: a minute of 100 seconds. -/
def base100 (s : Nat) : Nat × Nat := (s / 100, s % 100)

/-- The teammate's statement: 60 times the minutes, plus the seconds, gives back `s`. -/
def weakSpec (f : Nat → Nat × Nat) : Prop :=
  ∀ s : Nat, 60 * (f s).1 + (f s).2 = s

/-- error: `simp` made no progress -/
#guard_msgs in
theorem kill_no_unfold : ¬ weakSpec base100 := by
  intro h
  have h100 := h 100
  simp at h100

end SimpNeedsUnfold
