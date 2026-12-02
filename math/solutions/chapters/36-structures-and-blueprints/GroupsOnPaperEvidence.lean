-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.Data.ZMod.Defs

/-!
# GroupsOnPaperEvidence
Maintainer evidence for the protected answers of 36-00-ex1, 36-00-ex2 and 36-00-st (lesson 36-00,
a paper lesson), and for the paper claims of its REASON. Not a learner file. The square's moves are
Mathlib's `DihedralGroup 4`: paper `r k` is `r k`, paper `s k` is `sr k`, and `a * b` is "first
`b`, then `a`". Checked by `./prove check` with `GroupsOnPaperEvidence.check.toml`.
-/
namespace GroupsOnPaperEvidence

open DihedralGroup

/-! ## 36-00-ex1: four entries of the square's table -/

example : (r 2 * sr 1 : DihedralGroup 4) = sr 3 := by decide
example : (sr 0 * sr 2 : DihedralGroup 4) = r 2 := by decide
example : (sr 2 * sr 1 : DihedralGroup 4) = r 3 := by decide
example : (sr 3 * r 1 : DihedralGroup 4) = sr 0 := by decide

/-- The plausible wrong answers of 36-00-ex1 are other cells: `s1 * s2` and `r1 * s3`. -/
example : (sr 1 * sr 2 : DihedralGroup 4) = r 1 ∧ (r 1 * sr 3 : DihedralGroup 4) = sr 2 := by
  decide

/-- The lesson's table prints `s0 * r2 = s2` (its old blank) and `r1 * r3 = r0`. -/
example : (sr 0 * r 2 : DihedralGroup 4) = sr 2 ∧ (r 1 * r 3 : DihedralGroup 4) = r 0 := by
  decide

/-! ## 36-00-ex2: group, or the first law that fails (order: closure, associativity, identity,
inverses) -/

/-- (a) {1, 2, 3, 4} under multiplication modulo 5: closed, `1` is an identity, every value has an
inverse; associativity is inherited from multiplication. Answer: group. -/
example : ∀ a b : ZMod 5, a ≠ 0 → b ≠ 0 → a * b ≠ 0 := by decide
example : ∀ a : ZMod 5, a ≠ 0 → ∃ b : ZMod 5, b ≠ 0 ∧ b * a = 1 ∧ a * b = 1 := by decide

/-- (b) {0, 1, 2, 3, 4} under multiplication modulo 5: closed (every remainder modulo 5 is in the
set), associative, with the identity 1; 0 has no inverse. Answer: inverse. -/
example : ∀ a : ZMod 5, 1 * a = a ∧ a * 1 = a := by decide
example : ∀ b : ZMod 5, b * 0 ≠ 1 := by decide

/-- (c) {r0, r1}: r1 * r1 is r2, which is neither r0 nor r1. Answer: closure. -/
example : (r 1 * r 1 : DihedralGroup 4) = r 2 ∧ (r 2 : DihedralGroup 4) ≠ r 0 ∧
    (r 2 : DihedralGroup 4) ≠ r 1 := by decide

/-- (d) {r0, r2, s0, s2}: closed under products and inverses, and contains `r 0 = 1`. Answer:
group. -/
example : ∀ a b : DihedralGroup 4,
    (a = r 0 ∨ a = r 2 ∨ a = sr 0 ∨ a = sr 2) → (b = r 0 ∨ b = r 2 ∨ b = sr 0 ∨ b = sr 2) →
    (a * b = r 0 ∨ a * b = r 2 ∨ a * b = sr 0 ∨ a * b = sr 2) := by decide
example : ∀ a : DihedralGroup 4, (a = r 0 ∨ a = r 2 ∨ a = sr 0 ∨ a = sr 2) →
    ∃ b : DihedralGroup 4, (b = r 0 ∨ b = r 2 ∨ b = sr 0 ∨ b = sr 2) ∧ b * a = 1 := by decide

/-- (e) the integers under subtraction: closed, and not associative. Answer: associativity. -/
example : ((1 : ℤ) - 2) - 3 ≠ 1 - (2 - 3) := by decide

/-- (f) the even integers under multiplication: closed and associative, and no even integer is an
identity, since `e * 2 = 2` forces `e = 1`, which is odd. Answer: identity. -/
example : ∀ a b : ℤ, Even a → Even b → Even (a * b) := fun _ b ha _ => ha.mul_right b
example : ¬ ∃ e : ℤ, Even e ∧ ∀ a : ℤ, Even a → e * a = a := by
  rintro ⟨e, ⟨k, hk⟩, h⟩
  have h2 := h 2 ⟨1, rfl⟩
  omega

/-! ## 36-00-st: which law justifies each step of left cancellation

The seven-term chain of the README, step by step, each step by the law the protected answers
name: step 1 identity, step 2 inverse, step 3 associativity, step 4 the hypothesis, step 5
associativity, step 6 inverse, step 7 identity. -/

example {G : Type} [Group G] (g a b : G) (h : g * a = g * b) : a = b :=
  calc a = 1 * a := (one_mul a).symm
    _ = (g⁻¹ * g) * a := by rw [inv_mul_cancel]
    _ = g⁻¹ * (g * a) := mul_assoc g⁻¹ g a
    _ = g⁻¹ * (g * b) := by rw [h]
    _ = (g⁻¹ * g) * b := (mul_assoc g⁻¹ g b).symm
    _ = 1 * b := by rw [inv_mul_cancel]
    _ = b := one_mul b

/-! ## Claims of the lesson's REASON -/

/-- Order matters: a quarter turn then a flip differs from that flip then the quarter turn. -/
example : (r 1 * sr 0 : DihedralGroup 4) = sr 3 ∧ (sr 0 * r 1 : DihedralGroup 4) = sr 1 := by
  decide

/-- Every move can be undone: r1 by r3, and every flip by itself. -/
example : (r 3 * r 1 : DihedralGroup 4) = 1 ∧ (r 1 * r 3 : DihedralGroup 4) = 1 := by decide
example : ∀ i : ZMod 4, (sr i * sr i : DihedralGroup 4) = 1 := by decide

/-- `r 0` is the identity, written `1`. -/
example : (r 0 : DihedralGroup 4) = 1 := rfl

/-- The rotations are closed under products: no product of two rotations is a flip. -/
example : ∀ i j : ZMod 4, ∃ k : ZMod 4, (r i * r j : DihedralGroup 4) = r k := by decide

/-- {r0, r2} and {r0, s0} are closed under products. -/
example : ∀ a b : DihedralGroup 4, (a = r 0 ∨ a = r 2) → (b = r 0 ∨ b = r 2) →
    (a * b = r 0 ∨ a * b = r 2) := by decide
example : ∀ a b : DihedralGroup 4, (a = r 0 ∨ a = sr 0) → (b = r 0 ∨ b = sr 0) →
    (a * b = r 0 ∨ a * b = sr 0) := by decide

/-- The flip detector respects products: the product of two moves is a flip exactly when one of
them is. -/
def isFlip : DihedralGroup 4 → Bool
  | r _ => false
  | sr _ => true

example : ∀ a b : DihedralGroup 4, isFlip (a * b) = (isFlip a ^^ isFlip b) := by decide

/-- The left cosets of H = {r0, r2}: r1 H = {r1, r3}, s0 H = {s0, s2}, s1 H = {s1, s3}. -/
example : (r 1 * r 0 : DihedralGroup 4) = r 1 ∧ (r 1 * r 2 : DihedralGroup 4) = r 3 ∧
    (sr 0 * r 0 : DihedralGroup 4) = sr 0 ∧ (sr 0 * r 2 : DihedralGroup 4) = sr 2 ∧
    (sr 1 * r 0 : DihedralGroup 4) = sr 1 ∧ (sr 1 * r 2 : DihedralGroup 4) = sr 3 := by decide

/-- Multiplication modulo 4: 1 is an identity, and neither 0 nor 2 has an inverse, while 3 is its
own. -/
example : ∀ a : ZMod 4, 1 * a = a := by decide
example : (∀ b : ZMod 4, b * 0 ≠ 1) ∧ (∀ b : ZMod 4, b * 2 ≠ 1) ∧ (3 * 3 : ZMod 4) = 1 := by
  decide

/-- The worked example of CONCEPTS.md: {1, 5, 7, 11} modulo 12 is closed, and every element is its
own inverse. -/
example : ∀ a b : ZMod 12, (a = 1 ∨ a = 5 ∨ a = 7 ∨ a = 11) → (b = 1 ∨ b = 5 ∨ b = 7 ∨ b = 11) →
    (a * b = 1 ∨ a * b = 5 ∨ a * b = 7 ∨ a * b = 11) := by decide
example : ∀ a : ZMod 12, (a = 1 ∨ a = 5 ∨ a = 7 ∨ a = 11) → a * a = 1 := by decide

/-- Bytes under XOR: 0 is an identity and every byte is its own inverse. -/
example : ∀ x : UInt8, x ^^^ 0 = x := by decide
example : ∀ x : UInt8, x ^^^ x = 0 := by decide

end GroupsOnPaperEvidence
