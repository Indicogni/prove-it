-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TransparencyMoves
Lesson 41-04, the Tactic Predictor. A helper that doubles a number, written three times: as an
ordinary definition, marked `@[reducible]`, and sealed with `@[irreducible]`. Each goal says the
doubled value is 4, from the hypothesis `h : n + n = 4`. At each anchor, which moves close the
goal, and what do the others answer? The file models no program beyond the one line.
-/
namespace TransparencyMoves

/-- The doubling helper: an ordinary definition. -/
def double (n : Nat) : Nat := n + n

/-- The same helper, marked `@[reducible]`. -/
@[reducible] def doubleR (n : Nat) : Nat := n + n

/-- The same helper, sealed with `@[irreducible]`. -/
@[irreducible] def doubleI (n : Nat) : Nat := n + n

/-- The ordinary helper. Which moves see that the goal is `h`? -/
theorem double_four (n : Nat) (h : n + n = 4) : double n = 4 := by
  exact h -- @at p1

/-- The reducible helper. Does marking it change which moves work? -/
theorem doubleR_four (n : Nat) (h : n + n = 4) : doubleR n = 4 := by
  simp only [h] -- @at r1

/-- The sealed helper. Which moves still get in? -/
theorem doubleI_four (n : Nat) (h : n + n = 4) : doubleI n = 4 := by
  unfold doubleI -- @at i1
  exact h -- @at i2

end TransparencyMoves
