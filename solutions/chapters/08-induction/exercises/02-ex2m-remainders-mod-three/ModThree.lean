-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ModThree
Core 08-02-ex2m (math variant). Every number leaves remainder 0, 1 or 2 on division by 3,
written without `%`: it is `3 * k`, `3 * k + 1` or `3 * k + 2` for some `k`. The worked proof of
`even_or_odd` is supplied as a model; you prove the three-way version by induction on `n`.
Nothing here uses Lean's `%` or a library lemma about it.
-/
namespace ModThree

/-- The model: every number is even or odd (lesson 08-02, `examples/EvenOrOdd.lean`). -/
theorem even_or_odd (n : Nat) : ∃ k, n = 2 * k ∨ n = 2 * k + 1 := by
  induction n with
  | zero =>
    exists 0
  | succ m ih =>
    obtain ⟨k, hk | hk⟩ := ih
    · exists k
      right
      omega
    · exists k + 1
      left
      omega

/-- Every number is three times some `k`, plus 0, 1 or 2. -/
theorem mod_three (n : Nat) : ∃ k, n = 3 * k ∨ n = 3 * k + 1 ∨ n = 3 * k + 2 := by
  -- >>> GAP g1 (core): remainder 0, 1 or 2, for every `n`.
  induction n with
  | zero =>
    exists 0
  | succ m ih =>
    obtain ⟨k, hk | hk | hk⟩ := ih
    · exists k
      right
      left
      omega
    · exists k
      right
      right
      omega
    · exists k + 1
      left
      omega
  -- <<< GAP g1

end ModThree
