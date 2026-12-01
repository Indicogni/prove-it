-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OpenTheBox
Warm-up for lesson 06-03: to use a proof of an `∃`, open it. `rintro ⟨n, hn⟩` opens a box that
the goal assumes; `obtain ⟨n, hn⟩ := h` opens a box you already hold. Natural numbers and an
arbitrary property `P`; nothing here is about code.
-/
namespace OpenTheBox

/-- Worked: no natural number is below zero. The goal assumes the box, so `rintro` opens it. -/
theorem no_nat_below_zero : ¬ ∃ n : Nat, n < 0 := by
  rintro ⟨n, hn⟩
  exact Nat.not_lt_zero n hn

/-- Faded: a counterexample refutes a `∀`. Here the counterexample is in a box, `h`, and you do
not know which number it is. `intro hall` is supplied. -/
theorem counterexample_refutes (P : Nat → Prop) (h : ∃ n, ¬ P n) : ¬ ∀ n, P n := by
  intro hall
  -- >>> GAP g1 (warm-up): the goal is False; reach it from h and hall.
  obtain ⟨n, hn⟩ := h
  exact hn (hall n)
  -- <<< GAP g1

/-- Witness: `counterexample_refutes` at the property "below 5", with the box built from the
number 5 and a proof that 5 is not below 5. -/
theorem counterexample_refutes_witness : ¬ ∀ n : Nat, n < 5 :=
  counterexample_refutes (fun n => n < 5) ⟨5, Nat.lt_irrefl 5⟩

end OpenTheBox
