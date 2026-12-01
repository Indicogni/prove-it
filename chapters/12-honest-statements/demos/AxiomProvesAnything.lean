-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AxiomProvesAnything
The always-empty sort from the hook, and the declared principle from the hook. With both in one
file, the full sorting statement `SortsTo` goes through for `mySort`. Which command shows what the
proof rests on?
-/
namespace AxiomProvesAnything

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- `ys` is `xs` sorted: ascending, same length, and each value of `xs` as often as in `xs`. -/
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x

/-- Always the empty list. -/
def mySort (_xs : List Nat) : List Nat := []

/-- A basic principle, declared without proof. -/
axiom cheat : 1 = 2

theorem mySort_sortsTo (xs : List Nat) : SortsTo xs (mySort xs) :=
  absurd cheat (by decide)

/-- info: 'AxiomProvesAnything.mySort_sortsTo' depends on axioms: [cheat] -/
#guard_msgs in
#print axioms mySort_sortsTo

end AxiomProvesAnything
