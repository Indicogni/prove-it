-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.Matrix.Defs
import Mathlib.Data.Vector.Basic
/-!
# MathlibTuples
Lessons 40-00, 40-01 and 40-05, math lens. How does Mathlib store a matrix and a list of known
length, and how does it print the number inside a value of a subtype?
-/
namespace MathlibTuples

/--
info: def Matrix.{u, u', v} : Type u → Type u' → Type v → Type (max u u' v) :=
fun m n α => m → n → α
-/
#guard_msgs in
#print Matrix

/--
info: def List.Vector.{u} : Type u → ℕ → Type (max 0 u) :=
fun α n => { l // l.length = n }
-/
#guard_msgs in
#print List.Vector

/-- A divisor that is safe to divide by: a number with a proof that it is not zero. -/
def three : {d : ℕ // 0 < d} := ⟨3, by decide⟩

/-- info: ↑three : ℕ -/
#guard_msgs in
#check three.val

end MathlibTuples
