-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AxiomSources
Where do the names in an axiom list come from? `#print axioms` on the fixed-point builder behind
`partial_fixpoint`, on a definition made with it, on a library function, on two small theorems
proved with `split` and with `decide`, and on two `partial` definitions whose result types differ.
Which lists are empty, and which name an axiom?
-/
namespace AxiomSources

/-- info: 'Lean.Order.fix' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Order.fix

/-- The first number from `n` on with the property `p`, or `none` if the search never ends. -/
def findFrom (p : Nat → Bool) (n : Nat) : Option Nat :=
  if p n then some n else findFrom p (n + 1)
partial_fixpoint

/-- info: 'AxiomSources.findFrom' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms findFrom

/-- info: 'String.toNat?' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms String.toNat?

/-- Both branches of the `if` give `1`. -/
theorem split_only (n : Nat) : (if n = 0 then 1 else 1) = 1 := by
  split
  · rfl
  · rfl

/-- info: 'AxiomSources.split_only' does not depend on any axioms -/
#guard_msgs in
#print axioms split_only

/-- A fact about a list written out in full. -/
theorem decide_only : [3, 1, 2].length = 3 := by
  decide

/-- info: 'AxiomSources.decide_only' does not depend on any axioms -/
#guard_msgs in
#print axioms decide_only

/-- A `partial` function into `Nat`, a type with a value Lean can name: `0`. -/
partial def waitNat (n : Nat) : Nat := waitNat n

/-- info: 'AxiomSources.waitNat' does not depend on any axioms -/
#guard_msgs in
#print axioms waitNat

/-- A reading, a type that Lean knows only to be nonempty. -/
structure Reading where
  value : Nat
  deriving Nonempty

/-- A `partial` function into `Reading`. -/
partial def waitReading (n : Nat) : Reading := waitReading n

/-- info: 'AxiomSources.waitReading' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms waitReading

end AxiomSources
