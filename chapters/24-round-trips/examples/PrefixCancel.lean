-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrefixCancel
Lesson 24-03's math example. Two ways of writing one list as a prefix followed by a suffix: if the
two prefixes have the same length, must the prefixes be equal, and the suffixes too? Which
variable does the induction need to be free to change? The file says nothing about prefixes of
different lengths.
-/
namespace PrefixCancel

/-- `xs ++ ys` and `xs' ++ ys'` are the same list, and `xs` and `xs'` have the same length. What
can you say about the two prefixes, and about the two suffixes? -/
theorem prefix_cancel {α : Type} (xs ys xs' ys' : List α) (h : xs ++ ys = xs' ++ ys')
    (hl : xs.length = xs'.length) : xs = xs' ∧ ys = ys' := by
  induction xs generalizing xs' with -- @at p1
  | nil =>
    cases xs' with
    | nil => exact ⟨rfl, h⟩ -- @at p2
    | cons y xs' =>
      simp only [List.length_cons, List.length_nil] at hl -- @at p3
      omega
  | cons x xs ih =>
    cases xs' with
    | nil =>
      simp only [List.length_cons, List.length_nil] at hl
      omega
    | cons y xs' =>
      injection h with hxy htail -- @at p4
      simp only [List.length_cons] at hl -- @at p5
      obtain ⟨h1, h2⟩ := ih xs' htail (by omega) -- @at p6
      exact ⟨by rw [hxy, h1], h2⟩ -- @at p7

end PrefixCancel
