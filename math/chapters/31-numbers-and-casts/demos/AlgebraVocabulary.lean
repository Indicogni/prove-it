-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
/-!
# AlgebraVocabulary
Lesson 31-03: the `#check` cards of the small algebra and order facts a proof on paper uses
without a name: adding 0, multiplying by 0 or 1, `0 < 1`, moving a term across `≤`, and the
absolute value as a pair of inequalities. The tactics of the lesson prove each of them; the names
are for the single step where a tactic call would be the wrong size, such as a `rw` or an
argument to `linarith`. Every output is pinned with `#guard_msgs`, compared with
`whitespace := lax`, because the editor and `./prove` break long lines at different widths.
-/
namespace AlgebraVocabulary

/-- info: add_zero.{u_2} {M : Type u_2} [AddZeroClass M] (a : M) : a + 0 = a -/
#guard_msgs (whitespace := lax) in
#check add_zero

/-- info: zero_add.{u_2} {M : Type u_2} [AddZeroClass M] (a : M) : 0 + a = a -/
#guard_msgs (whitespace := lax) in
#check zero_add

/-- info: MulZeroClass.mul_zero.{u} {M₀ : Type u} [self : MulZeroClass M₀] (a : M₀) : a * 0 = 0 -/
#guard_msgs (whitespace := lax) in
#check mul_zero

/-- info: mul_one.{u_2} {M : Type u_2} [MulOneClass M] (a : M) : a * 1 = a -/
#guard_msgs (whitespace := lax) in
#check mul_one

/-- info: one_mul.{u_2} {M : Type u_2} [MulOneClass M] (a : M) : 1 * a = a -/
#guard_msgs (whitespace := lax) in
#check one_mul

/--
info: zero_lt_one.{u_1} {α : Type u_1} [Zero α] [One α] [PartialOrder α] [ZeroLEOneClass α] [NeZero 1] :
  0 < 1
-/
#guard_msgs (whitespace := lax) in
#check zero_lt_one

/--
info: one_pos.{u_1} {α : Type u_1} [Zero α] [One α] [PartialOrder α] [ZeroLEOneClass α] [NeZero 1] :
  0 < 1
-/
#guard_msgs (whitespace := lax) in
#check one_pos

/-- info: sub_nonneg.{u} {α : Type u} [AddGroup α] [LE α] [AddRightMono α] {a b : α} : 0 ≤ a - b ↔ b ≤ a -/
#guard_msgs (whitespace := lax) in
#check sub_nonneg

/--
info: abs_lt.{u_1} {α : Type u_1} [AddGroup α] [LinearOrder α] [AddLeftMono α] {a b : α} [AddRightMono α] :
  |a| < b ↔ -b < a ∧ a < b
-/
#guard_msgs (whitespace := lax) in
#check abs_lt

/-- info: le_abs_self.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] (a : α) : a ≤ |a| -/
#guard_msgs (whitespace := lax) in
#check le_abs_self

/-- The names at work on `ℝ`: `rw` with one law, and two of them as facts for `linarith`. -/
example (x : ℝ) : (x + 0) * 1 = x := by
  rw [add_zero, mul_one]

-- Without the name, `|x|` is one more unknown to `linarith`, unrelated to `x`.
/-- error: linarith failed to find a contradiction -/
#guard_msgs (substring := true) in
example (x : ℝ) (h : |x| < 1) : x < 2 := by
  linarith

example (x : ℝ) (h : |x| < 1) : x < 2 := by
  have h1 := (abs_lt.mp h).2
  linarith

end AlgebraVocabulary
