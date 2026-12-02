-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GeneralizeRest
Lesson 24-03's fold on `rest`. The lab proves `takeExact_sound` with
`induction n generalizing xs chunk`, and leaves `rest` fixed. What changes if `rest` is
generalized too?
-/
namespace GeneralizeRest

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- One step of `takeExact` on `x :: tl`, read back from its answer (the lab's lemma). -/
theorem takeExact_cons_some {α : Type} (n : Nat) (x : α) (tl chunk rest : List α)
    (h : takeExact (n + 1) (x :: tl) = some (chunk, rest)) :
    ∃ c', takeExact n tl = some (c', rest) ∧ chunk = x :: c' := by
  simp only [takeExact] at h
  split at h
  · rename_i c r heq
    injection h with hpair
    injection hpair with h1 h2
    subst h1 h2
    exact ⟨c, heq, rfl⟩
  · injection h

/-- The lab's `takeExact_sound`, with `rest` generalized as well. -/
theorem takeExact_sound_genRest {α : Type} (n : Nat) (xs chunk rest : List α)
    (h : takeExact n xs = some (chunk, rest)) : chunk.length = n ∧ chunk ++ rest = xs := by
  induction n generalizing xs chunk rest with
  | zero =>
    simp only [takeExact] at h
    injection h with hpair
    injection hpair with h1 h2
    subst h1 h2
    exact ⟨rfl, rfl⟩
  | succ n ih =>
    cases xs with
    | nil => contradiction
    | cons x tl =>
      obtain ⟨c, heq, rfl⟩ := takeExact_cons_some n x tl chunk rest h
      obtain ⟨hl, ha⟩ := ih tl c rest heq -- @at g4
      rw [← ha]
      exact ⟨by rw [List.length_cons, hl], rfl⟩

end GeneralizeRest
