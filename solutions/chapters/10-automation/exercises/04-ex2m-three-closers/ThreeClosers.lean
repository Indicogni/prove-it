-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeClosers
Core exercise (math lens) for lesson 10-04: one line that offers several closers to every goal.
Three facts of different shapes are proved with one closer per goal; you prove a statement with
four facts, with one `first` line for all of them. It leaves out why each fact holds; EXPLAIN IT
asks for that.
-/
namespace ThreeClosers

/-- 7 divides 91; every natural number leaves remainder 0 or 1 when divided by 2; and the gcd of
`a` and 0 is `a`. Proved with one closer per goal. -/
theorem three_facts (n a : Nat) : 7 ∣ 91 ∧ (n % 2 = 0 ∨ n % 2 = 1) ∧ Nat.gcd a 0 = a := by
  refine ⟨?_, ?_, ?_⟩
  · decide
  · omega
  · simp

/-- Four facts: 7 divides 91; 5 does not divide 91; the remainder of `n` by 2 is 0 or 1; and
the gcd of 0 and `a` is `a`. -/
theorem four_facts (n a : Nat) :
    7 ∣ 91 ∧ ¬ 5 ∣ 91 ∧ (n % 2 = 0 ∨ n % 2 = 1) ∧ Nat.gcd 0 a = a := by
  -- >>> GAP g1 (core): split into four goals, then close them all with one `first` line.
  refine ⟨?_, ?_, ?_, ?_⟩
  all_goals first | decide | omega | simp
  -- <<< GAP g1

end ThreeClosers
