-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoneMeansEachFails
Warm-up for lesson 06-06: the two directions of the law that moves `¬` across `∃`. "No number
has `P`" and "each number fails `P`" say the same thing, and neither direction needs an axiom.
`P` is any property of natural numbers; nothing here is about code.
-/
namespace NoneMeansEachFails

/-- Worked: if no number has `P`, each number fails `P`. The goal is a `∀` of a negation, so
`intro` names a number `n` and a proof `hn : P n`; `h` then refuses the box built from them. -/
theorem each_fails (P : Nat → Prop) (h : ¬ ∃ n, P n) : ∀ n, ¬ P n := by
  intro n hn
  exact h ⟨n, hn⟩

/-- Faded: the other direction. If each number fails `P`, no number has `P`. -/
theorem none_exists (P : Nat → Prop) (h : ∀ n, ¬ P n) : ¬ ∃ n, P n := by
  -- >>> GAP g1 (warm-up): assume a box, open it, and reach False with h.
  rintro ⟨n, hn⟩
  exact h n hn
  -- <<< GAP g1

/-- Witness: `each_fails` at the property "below zero". No natural number is below zero, so the
hypothesis holds; it is proved here by opening the box. -/
theorem each_fails_witness : ∀ n : Nat, ¬ n < 0 :=
  each_fails (fun n => n < 0) (by rintro ⟨n, hn⟩; exact Nat.not_lt_zero n hn)

/-- Witness: `none_exists` at the same property; `Nat.not_lt_zero` says each number fails it. -/
theorem none_exists_witness : ¬ ∃ n : Nat, n < 0 :=
  none_exists (fun n => n < 0) Nat.not_lt_zero

end NoneMeansEachFails
