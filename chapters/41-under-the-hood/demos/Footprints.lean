-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Footprints
Lessons 41-03 and 41-05: six small theorems and the axioms each one rests on. Before reading the
pinned lists, predict each one: none, `propext`, `Quot.sound`, all three, `sorryAx`, or a name
declared in this file.
-/
namespace Footprints

/-- An axiom declared in this file: Lean accepts it without proof. -/
axiom fastPath : ∀ n : Nat, n * 0 = 0

theorem by_rfl (n : Nat) : n + 0 = n := rfl

theorem by_simp (n : Nat) : 0 + n = n := by simp

theorem by_funext : (fun n : Nat => n + 0) = (fun n => n) := funext (fun _ => rfl)

theorem by_em (p : Prop) : p ∨ ¬p := Classical.em p

theorem by_decide : ∀ n : Nat, n < 5 → n * n < 25 := by decide

theorem by_declared (n : Nat) : n * 0 = 0 := fastPath n

/-- info: 'Footprints.by_rfl' does not depend on any axioms -/
#guard_msgs in
#print axioms by_rfl

/-- info: 'Footprints.by_simp' depends on axioms: [propext] -/
#guard_msgs in
#print axioms by_simp

/-- info: 'Footprints.by_funext' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms by_funext

/-- info: 'Footprints.by_em' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms by_em

/-- info: 'Footprints.by_decide' does not depend on any axioms -/
#guard_msgs in
#print axioms by_decide

/-- info: 'Footprints.by_declared' depends on axioms: [fastPath] -/
#guard_msgs in
#print axioms by_declared

end Footprints
