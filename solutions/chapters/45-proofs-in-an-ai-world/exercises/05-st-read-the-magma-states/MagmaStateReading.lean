-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MagmaStateReading
Read-the-state item for lesson 45-05. `examples/MagmaLaws.lean` refutes "commutativity implies
associativity" with `nand` on `Bool`. Here you prove the step at the heart of that refutation on
its own: `nand` is not associative. The file holds two definitions copied from the example and
nothing else.
-/
namespace MagmaStateReading

/-- Associativity: `op (op x y) z = op x (op y z)` for all `x`, `y` and `z`. -/
def Assoc (α : Type) (op : α → α → α) : Prop :=
  ∀ x y z : α, op (op x y) z = op x (op y z)

/-- "not and" on `Bool`: true unless both inputs are true. -/
def nand (a b : Bool) : Bool := !(a && b)

/-- `nand` on `Bool` is not associative. -/
theorem nand_not_assoc : ¬ Assoc Bool nand := by
  -- >>> GAP g1 (read-state): make the goal a closed statement about `Bool`, then let Lean evaluate it.
  unfold Assoc nand
  decide
  -- <<< GAP g1

end MagmaStateReading
