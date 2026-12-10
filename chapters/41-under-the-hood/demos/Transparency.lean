-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Transparency
Lesson 41-04: one definition at three transparency levels. `double` is an ordinary definition,
`doubleR` is marked `@[reducible]`, `doubleI` is marked `@[irreducible]`. Each line below is a
move that succeeds. The moves that fail on the same goals are in the files named in each comment.
Which tactics unfold which definitions?
-/
namespace Transparency

def double (n : Nat) : Nat := n + n

@[reducible] def doubleR (n : Nat) : Nat := n + n

@[irreducible] def doubleI (n : Nat) : Nat := n + n

/-- `exact` unfolds `double`: the hypothesis fits the goal up to unfolding.
(`rw [h]` fails here: `RwNoUnfold.lean`; `simp only [h]` too: `SimpNoUnfold.lean`.) -/
example (n : Nat) (h : n + n = 4) : double n = 4 := by
  exact h -- @at t1

/-- `rfl` unfolds `double`. (`with_reducible rfl` fails: `WithReducibleRfl.lean`.) -/
example (n : Nat) : double n = n + n := by
  rfl -- @at t2

/-- `unfold` first, then `rw` finds the pattern. -/
example (n : Nat) (h : n + n = 4) : double n = 4 := by
  unfold double
  rw [h] -- @at t3

/-- `simp only` sees through a reducible definition. (`rw [h]` still fails: `RwReducible.lean`.) -/
example (n : Nat) (h : n + n = 4) : doubleR n = 4 := by
  simp only [h] -- @at t4

/-- `with_reducible rfl` unfolds a reducible definition. -/
example (n : Nat) : doubleR n = n + n := by
  with_reducible rfl -- @at t5

/-- An irreducible definition opens only when asked by name.
(`exact h` fails: `IrreducibleExact.lean`; `decide` gets stuck: `IrreducibleDecide.lean`.) -/
example (n : Nat) (h : n + n = 4) : doubleI n = 4 := by
  unfold doubleI
  exact h -- @at t6

/-- `decide` runs `double` on a closed input. -/
example : double 2 = 4 := by
  decide -- @at t7

/-- `rfl` computes `double 2` on a closed input. -/
example : double 2 = 4 := by
  rfl -- @at t8

end Transparency
