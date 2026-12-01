-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AutomationAxioms
Lessons 10-02, 10-03 and 10-05. Claims closed by different automation, and the axioms each
proof depends on, pinned with `#guard_msgs`. Every closer here builds a proof term that the
kernel checks, and every list stays within the three standard axioms. The two proofs of the
clamp bounds, one by cases and `omega` and one by `grind`, depend on the same three.
-/
namespace AutomationAxioms

/-- Clamp a raw retry delay, in milliseconds, into the range from `minMs` to `maxMs`. -/
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs

theorem in_bounds_by_cases (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs ∧ clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  fun_cases clampBackoffMs rawMs minMs maxMs <;> omega

theorem in_bounds_by_grind (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs ∧ clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind [clampBackoffMs]

theorem mod_two_by_omega (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by
  omega

theorem length_by_simp (xs ys : List Nat) : (xs ++ ys).length = xs.length + ys.length := by
  simp

theorem small_by_decide : 7 ∣ 91 := by
  decide

/-- info: 'AutomationAxioms.in_bounds_by_cases' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms in_bounds_by_cases

/-- info: 'AutomationAxioms.in_bounds_by_grind' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms in_bounds_by_grind

/-- info: 'AutomationAxioms.mod_two_by_omega' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms mod_two_by_omega

/-- info: 'AutomationAxioms.length_by_simp' depends on axioms: [propext] -/
#guard_msgs in
#print axioms length_by_simp

/-- info: 'AutomationAxioms.small_by_decide' depends on axioms: [propext] -/
#guard_msgs in
#print axioms small_by_decide

end AutomationAxioms
