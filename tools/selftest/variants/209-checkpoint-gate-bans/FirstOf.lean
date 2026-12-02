-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstOf
Selftest checkpoint review: its check.toml says `banned = "default"`; a checkpoint part is graded with the gate bans anyway.
-/
namespace FirstOf

-- >>> GAP g1 (core): prove it
theorem first_of (p q : Prop) (h : p ∧ q) : p := by
  set_option maxHeartbeats 0 in
  exact h.1
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem first_of_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end FirstOf
