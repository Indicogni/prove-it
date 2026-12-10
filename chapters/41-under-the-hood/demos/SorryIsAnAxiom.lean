-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SorryIsAnAxiom
Lesson 41-03 (misconception M7, final placement). A helper left as `sorry`, and a main theorem
that reads as finished. Lean warns once, at the helper. What does the main theorem's axiom list
say?
-/
namespace SorryIsAnAxiom

theorem helper (n : Nat) : n + 1 ≠ 0 := sorry

theorem main (n : Nat) : n + 1 ≠ 0 ∧ 0 + n = n := ⟨helper n, Nat.zero_add n⟩

/-- info: 'SorryIsAnAxiom.main' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms main

end SorryIsAnAxiom
