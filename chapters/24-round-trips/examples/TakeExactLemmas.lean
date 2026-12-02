-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TakeExactLemmas
Lesson 24-03's lab: the two facts about `takeExact` that the frame codec rests on, each proved by
induction, and one step of `takeExact` read back from its answer. Which variable does each
induction run on, and which variables must the induction hypothesis be free to change? Watch the
hypothesis `h` at each `injection`. The file says nothing
about frames, length bytes or payloads of 256 bytes or more.
-/
namespace TakeExactLemmas

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- Read as many items as `xs` holds, from `xs` followed by `rest`. Do you get `xs` back, and is
`rest` left over untouched, whatever `rest` is? -/
theorem takeExact_append {α : Type} (xs rest : List α) :
    takeExact xs.length (xs ++ rest) = some (xs, rest) := by
  induction xs with -- @at a1
  | nil => rfl -- @at a2
  | cons x xs ih =>
    show takeExact (xs.length + 1) (x :: (xs ++ rest)) = some (x :: xs, rest) -- @at a3
    simp only [takeExact, ih] -- @at a4

/-- One step of `takeExact` on `x :: tl`, read back from its answer. When it answers
`some (chunk, rest)`, what did the inner read of `tl` answer, and how is `chunk` built from it? -/
theorem takeExact_cons_some {α : Type} (n : Nat) (x : α) (tl chunk rest : List α)
    (h : takeExact (n + 1) (x :: tl) = some (chunk, rest)) :
    ∃ c', takeExact n tl = some (c', rest) ∧ chunk = x :: c' := by
  simp only [takeExact] at h -- @at k1
  split at h -- @at k2
  · rename_i c r heq -- @at k3
    injection h with hpair -- @at k4
    injection hpair with h1 h2 -- @at k5
    subst h1 h2 -- @at k6
    exact ⟨c, heq, rfl⟩ -- @at k7
  · injection h -- @at k8

/-- When `takeExact n xs` answers `some (chunk, rest)`, how long is `chunk`, and what do `chunk`
and `rest` make when you put them back together? -/
theorem takeExact_sound {α : Type} (n : Nat) (xs chunk rest : List α)
    (h : takeExact n xs = some (chunk, rest)) : chunk.length = n ∧ chunk ++ rest = xs := by
  induction n generalizing xs chunk with -- @at t1
  | zero =>
    simp only [takeExact] at h -- @at z1
    injection h with hpair -- @at z2
    injection hpair with h1 h2 -- @at z3
    subst h1 h2 -- @at z4
    exact ⟨rfl, rfl⟩ -- @at z5
  | succ n ih =>
    cases xs with -- @at s1
    | nil => contradiction -- @at s2
    | cons x tl =>
      obtain ⟨c, heq, rfl⟩ := takeExact_cons_some n x tl chunk rest h -- @at s3
      obtain ⟨hl, ha⟩ := ih tl c heq -- @at s4
      rw [← ha] -- @at s5
      exact ⟨by rw [List.length_cons, hl], rfl⟩ -- @at s6

end TakeExactLemmas
