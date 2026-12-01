-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# EvOnNumberAlternatives
`ev_double` by induction on the number, with a hypothesis that fits: strong induction followed by
`cases h`, or a claim strengthened to cover `n` and `n + 1` at once. Lesson 08-06 mentions both
in a fold; it proves `ev_double` by rule induction instead.
-/
namespace EvOnNumberAlternatives

/-- Even numbers, by two rules: 0 is even, and two more than an even number is even. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

/-- Strong induction on `n`, then `cases h`: the hypothesis covers `m`, two below `m + 2`. -/
theorem ev_double_strong (n : Nat) (h : Ev n) : ∃ k, n = 2 * k := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    cases h with
    | zero => exact ⟨0, by rfl⟩
    | add_two m hm =>
      obtain ⟨j, hj⟩ := ih m (by omega) hm
      exact ⟨j + 1, by omega⟩

/-- Ordinary induction on `n` for a claim about `n` and `n + 1` together. -/
theorem ev_double_pair (n : Nat) :
    (Ev n → ∃ k, n = 2 * k) ∧ (Ev (n + 1) → ∃ k, n + 1 = 2 * k) := by
  induction n with
  | zero =>
    constructor
    · intro _
      exact ⟨0, by rfl⟩
    · intro h
      cases h
  | succ m ih =>
    constructor
    · exact ih.2
    · intro h
      cases h with
      | add_two _ hm =>
        obtain ⟨j, hj⟩ := ih.1 hm
        exact ⟨j + 1, by omega⟩

end EvOnNumberAlternatives
