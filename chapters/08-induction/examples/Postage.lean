-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Postage
Every amount of postage from 8 on can be paid with stamps of 3 and 5. The step takes a 3 off and
asks for the amount three below, so the proof uses strong induction: the hypothesis covers every
smaller amount, not only the one just below. It says nothing about the fewest stamps.
-/
namespace Postage

/-- From 8 on, every amount is `a` stamps of 3 plus `b` stamps of 5. -/
theorem postage (n : Nat) (h : 8 ≤ n) : ∃ a b, n = 3 * a + 5 * b := by
  induction n using Nat.strongRecOn with -- @at s0 -- @safe
  | ind n ih =>
    by_cases hn : n ≤ 10 -- @at s1 -- @safe
    · have h3 : n = 8 ∨ n = 9 ∨ n = 10 := by omega -- @at s2 -- @safe
      rcases h3 with h8 | h9 | h10 -- @at s3 -- @safe
      · exact ⟨1, 1, by omega⟩ -- @at s4 -- @safe
      · exact ⟨3, 0, by omega⟩ -- @at s5 -- @safe
      · exact ⟨0, 2, by omega⟩ -- @at s6 -- @safe
    · obtain ⟨p, q, hpq⟩ := ih (n - 3) (by omega) (by omega) -- @at s7 -- @safe
      exact ⟨p + 1, q, by omega⟩ -- @at s8 -- @safe

/-- Witness: the hypothesis `8 ≤ n` holds at `n := 8`. -/
theorem postage_witness : ∃ a b, 8 = 3 * a + 5 * b :=
  postage 8 (by decide)

end Postage
