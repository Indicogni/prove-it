-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# InstanceCards
Lesson 30-04: the cards behind the instance search for `Semifield ℝ`, what four of the
two-squares lemma's square-bracket arguments ask, which declarations answer the first one for
`ℚ`, `ℤ` and `ℕ`, and which laws hold for bytes and which ones wrapping arithmetic breaks. Long
cards compare with `whitespace := lax`, because the editor and `./prove` break long lines at
different widths.
-/
namespace InstanceCards

/-! ## The route and the three candidates of the `Semifield ℝ` search -/

/-- info: @Field.toSemifield : {K : Type u_1} → [Field K] → Semifield K -/
#guard_msgs in
#check @Field.toSemifield

/-- info: @NormedField.toField : {α : Type u_1} → [self : NormedField α] → Field α -/
#guard_msgs in
#check @NormedField.toField

/-- info: littleWedderburn.{u_1} (D : Type u_1) [DivisionRing D] [Finite D] : Field D -/
#guard_msgs in
#check littleWedderburn

/--
error: failed to synthesize
  Finite ℝ

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
#synth Finite ℝ

/-! ## An instance is a value of its class -/

/-- info: Real.instField : Field ℝ -/
#guard_msgs in
#check (Real.instField : Field ℝ)

/-! ## The lemma applied over ℝ, for its axiom list -/

theorem two_squares_real (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 :=
  two_mul_le_add_sq a b

/-! ## Every slot written out, over ℚ -/

example (p q : ℚ) : 2 * p * q ≤ p ^ 2 + q ^ 2 :=
  @two_mul_le_add_sq ℚ _ _ _ _ _ _ p q

/-! ## A second order on the same numbers gets a new type -/

/-- info: OrderDual.{u_2} (α : Type u_2) : Type u_2 -/
#guard_msgs in
#check OrderDual

/-! ## The other arrows of the hierarchy slice (figure I95) -/

/-- info: @Field.toCommRing : {K : Type u_1} → [self : Field K] → CommRing K -/
#guard_msgs in
#check @Field.toCommRing

/-- info: @Semifield.toCommSemiring : {K : Type u_1} → [self : Semifield K] → CommSemiring K -/
#guard_msgs in
#check @Semifield.toCommSemiring

/-- info: @CommRing.toCommSemiring : {α : Type u_1} → [s : CommRing α] → CommSemiring α -/
#guard_msgs in
#check @CommRing.toCommSemiring

/-- info: @CommSemiring.toSemiring : {R : Type u_1} → [self : CommSemiring R] → Semiring R -/
#guard_msgs in
#check @CommSemiring.toSemiring

/-! ## What four of the questions ask -/

/--
info: @exists_add_of_le : ∀ {α : Type u_1} {inst : Add α} {inst_1 : LE α} [self : ExistsAddOfLE α] {a b : α},
  a ≤ b → ∃ c, b = a + c
-/
#guard_msgs (whitespace := lax) in
#check @ExistsAddOfLE.exists_add_of_le

/--
info: @MulPosStrictMono.mul_lt_mul_of_pos_right : ∀ {α : Type u_1} {inst : Mul α} {inst_1 : Zero α} {inst_2 : Preorder α}
  [self : MulPosStrictMono α] ⦃c : α⦄, 0 < c → ∀ ⦃a b : α⦄, a < b → a * c < b * c
-/
#guard_msgs (whitespace := lax) in
#check @MulPosStrictMono.mul_lt_mul_of_pos_right

/--
info: @AddLeftReflectLE.le_of_add_le_add_left : ∀ {M : Type u_1} {inst : Add M} {inst_1 : LE M} [self : AddLeftReflectLE M]
  {a b₁ b₂ : M}, a + b₁ ≤ a + b₂ → b₁ ≤ b₂
-/
#guard_msgs (whitespace := lax) in
#check @AddLeftReflectLE.le_of_add_le_add_left

/--
info: @add_le_add_right : ∀ {α : Type u_1} {b c : α} [inst : Add α] [inst_1 : LE α] [AddLeftMono α],
  b ≤ c → ∀ (a : α), a + b ≤ a + c
-/
#guard_msgs (whitespace := lax) in
#check @add_le_add_right

/-! ## The first question, for three more number systems -/

/-- info: Rat.commSemiring -/
#guard_msgs in
#synth CommSemiring ℚ

/-- info: Int.instCommSemiring -/
#guard_msgs in
#synth CommSemiring ℤ

/-- info: Nat.instCommSemiring -/
#guard_msgs in
#synth CommSemiring ℕ

/-! ## Wrapping arithmetic and the order laws -/

#eval ((255 : UInt8) + 0, (255 : UInt8) + 1) -- @at w1

-- `0 ≤ 1` holds for bytes, and adding 255 on the left of both sides does not keep `≤`.
example : (0 : UInt8) ≤ 1 ∧ ¬ ((255 : UInt8) + 0 ≤ 255 + 1) := by
  decide

#eval ((1 : UInt8) * 200, (2 : UInt8) * 200) -- @at m1

-- `1 < 2` holds for bytes, and multiplying both sides by 200 does not keep `<`.
example : (1 : UInt8) < 2 ∧ ¬ ((1 : UInt8) * 200 < 2 * 200) := by
  decide

#eval ((1 : UInt8) + 255, (1 : UInt8) + 0) -- @at k1

-- `1 + 255 ≤ 1 + 0` holds for bytes, and cancelling the 1 would give `255 ≤ 0`, which fails.
example : (1 : UInt8) + 255 ≤ 1 + 0 ∧ ¬ ((255 : UInt8) ≤ 0) := by
  decide

/-! ## The ring laws and the total order hold for bytes -/

-- Any two bytes compare: a lemma of Lean core.
example (a b : UInt8) : a ≤ b ∨ b ≤ a := UInt8.le_total a b

section
open scoped UInt8.CommRing

-- Mathlib proves the ring laws for bytes, as a scoped instance: active only after this `open`.
/-- info: UInt8.instCommRing -/
#guard_msgs in
#synth CommRing UInt8

-- With that instance in scope, the search for the two-squares lemma stops at the order.
/--
error: failed to synthesize instance of type class
  LinearOrder UInt8

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
example (a b : UInt8) : 2 * a * b ≤ a ^ 2 + b ^ 2 := two_mul_le_add_sq a b

end

-- `Fin 5` is the integers modulo 5, a commutative ring too: Mathlib declares it as a scoped instance.
/-- info: Fin.instCommRing 5 -/
#guard_msgs in
open Fin.CommRing in
#synth CommRing (Fin 5)

#eval (2 * (1 : Fin 5) * 2, (1 : Fin 5) ^ 2 + 2 ^ 2) -- @at f1

-- The two-squares inequality fails on `Fin 5` at a = 1, b = 2.
example : ¬ (2 * (1 : Fin 5) * 2 ≤ 1 ^ 2 + 2 ^ 2) := by
  decide

end InstanceCards
