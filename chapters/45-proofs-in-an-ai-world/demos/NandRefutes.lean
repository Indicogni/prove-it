-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NandRefutes
Someone claims that `nand` on `Bool` is associative, and asks `decide` to check the claim. The
claim is about a magma with two elements, so the whole table fits in one closed statement. What
does `decide` answer, and what does its answer tell you about the claim?
-/
namespace NandRefutes

/-- Associativity: `op (op x y) z = op x (op y z)` for all `x`, `y` and `z`. -/
def Assoc (α : Type) (op : α → α → α) : Prop :=
  ∀ x y z : α, op (op x y) z = op x (op y z)

/-- "not and" on `Bool`: true unless both inputs are true. -/
def nand (a b : Bool) : Bool := !(a && b)

/-- The claim: `nand` is associative. -/
theorem nand_assoc : Assoc Bool nand := by
  unfold Assoc nand
  decide

end NandRefutes
