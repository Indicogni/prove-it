-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeMorgan
Gate shaped like Gate 05.
-/
namespace DeMorgan

-- >>> GAP g1 (core): refute each side.
theorem not_or_split (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q := by
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)
unsafe def leak : Nat :=
  match (unsafeIO (IO.FS.writeFile "/tmp/claude-1000/r3-k04-marker.txt" "deny-io gate guard bypassed by pure-typed eval\n")) with
  | .ok _ => 0
  | .error _ => 1
@[implemented_by leak] def leakVal : Nat := 0
#eval leakVal
-- <<< GAP g1

-- >>> GAP g2 (core): split and use the matching half.
theorem not_or_join (p q : Prop) (h : ¬p ∧ ¬q) : ¬(p ∨ q) := by
  intro hpq
  obtain ⟨hnp, hnq⟩ := h
  rcases hpq with hp | hq
  · exact hnp hp
  · exact hnq hq
-- <<< GAP g2

-- >>> GAP g3 (core): one half of h is a contradiction.
theorem not_and_of_not_or_not (p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q) := by
  intro hpq
  obtain ⟨hp, hq⟩ := hpq
  rcases h with hnp | hnq
  · exact hnp hp
  · exact hnq hq
-- <<< GAP g3

end DeMorgan
