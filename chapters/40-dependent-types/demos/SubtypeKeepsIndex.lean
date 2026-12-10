-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubtypeKeepsIndex
Lesson 40-05's error. A second design for a batch of exactly `n` values: a plain list stored
together with a proof of its length. `append` adds the lengths in the order `n + m`. Appending the
empty batch on the right gives back the same batch, and the proof goes through. The mirror image,
the empty batch on the left, is the next statement. Which side of its `=` does Lean point at, and
which two types does it compare?
-/
namespace SubtypeKeepsIndex

/-- A batch of exactly `n` values: a list, and a proof that its length is `n`. -/
abbrev VecS (α : Type) (n : Nat) : Type := {xs : List α // xs.length = n}

/-- The empty batch. -/
def VecS.nil {α : Type} : VecS α 0 := ⟨[], rfl⟩

/-- The values of `xs`, then the values of `ys`; the new length proof is built from the old two. -/
def VecS.append {α : Type} {n m : Nat} (xs : VecS α n) (ys : VecS α m) : VecS α (n + m) :=
  ⟨xs.val ++ ys.val, by simp [xs.property, ys.property]⟩

/-- The empty batch on the right changes nothing. -/
theorem append_nil {α : Type} {n : Nat} (xs : VecS α n) : xs.append VecS.nil = xs := by
  apply Subtype.ext
  simp [VecS.append, VecS.nil]

/-- The empty batch on the left changes nothing, or so the statement means to say. -/
theorem nil_append {α : Type} {n : Nat} (xs : VecS α n) : VecS.nil.append xs = xs := by
  sorry

end SubtypeKeepsIndex
