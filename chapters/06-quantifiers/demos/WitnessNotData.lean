-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WitnessNotData
A proof of `∃ n, n > 0` holds a number. A proof may open it with `obtain`. Can a program, a
term whose type is `Nat`, open it the same way and return the number? The first attempt is a
program; the second is a proof that opens the same box.
-/
namespace WitnessNotData

/--
error: Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`

h : ∃ n, n > 0
⊢ Nat
-/
#guard_msgs in
example (h : ∃ n : Nat, n > 0) : Nat := by
  obtain ⟨n, _⟩ := h
  exact n

/-- The same box, opened inside a proof: the goal is a proposition. -/
theorem not_all_zero (h : ∃ n : Nat, n > 0) : ¬ ∀ n : Nat, ¬ n > 0 := by
  intro hall
  obtain ⟨n, hn⟩ := h
  exact hall n hn

end WitnessNotData
