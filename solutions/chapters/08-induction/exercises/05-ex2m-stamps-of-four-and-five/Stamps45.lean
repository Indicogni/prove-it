-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Stamps45
Core exercise (math lens) for lesson 08-05. `postage` says every amount from 8 on is a sum of 3s
and 5s; it is proved for you by strong induction. `stamps45` is the same claim for 4s and 5s,
from 12 on. Prove it the same way: decide how many base cases you need and how far back the
step reaches. It says nothing about the fewest stamps.
-/
namespace Stamps45

/-- From 8 on, every amount is `a` stamps of 3 plus `b` stamps of 5. Worked for you: the base
cases 8, 9 and 10, then a step that takes one 3 off and asks the hypothesis about `n - 3`. -/
theorem postage (n : Nat) (h : 8 ≤ n) : ∃ a b, n = 3 * a + 5 * b := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases hn : n ≤ 10
    · have h3 : n = 8 ∨ n = 9 ∨ n = 10 := by omega
      rcases h3 with h8 | h9 | h10
      · exact ⟨1, 1, by omega⟩
      · exact ⟨3, 0, by omega⟩
      · exact ⟨0, 2, by omega⟩
    · obtain ⟨p, q, hpq⟩ := ih (n - 3) (by omega) (by omega)
      exact ⟨p + 1, q, by omega⟩

/-- From 12 on, every amount is `a` stamps of 4 plus `b` stamps of 5. -/
theorem stamps45 (n : Nat) (h : 12 ≤ n) : ∃ a b, n = 4 * a + 5 * b := by
  -- >>> GAP g1 (core): strong induction on `n`, with enough base cases for the step you choose.
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases hn : n ≤ 15
    · have h4 : n = 12 ∨ n = 13 ∨ n = 14 ∨ n = 15 := by omega
      rcases h4 with h12 | h13 | h14 | h15
      · exact ⟨3, 0, by omega⟩
      · exact ⟨2, 1, by omega⟩
      · exact ⟨1, 2, by omega⟩
      · exact ⟨0, 3, by omega⟩
    · obtain ⟨p, q, hpq⟩ := ih (n - 4) (by omega) (by omega)
      exact ⟨p + 1, q, by omega⟩
  -- <<< GAP g1

/-- Witness: `stamps45` at `n := 12`, where its hypothesis holds. -/
theorem stamps45_witness : ∃ a b, 12 = 4 * a + 5 * b :=
  stamps45 12 (by decide)

end Stamps45
