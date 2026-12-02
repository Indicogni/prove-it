-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TakeTooMany
Warm-up for lesson 24-03. A reader asked for more items than the list holds must refuse: no
partial chunk, no guess. You prove it for `takeExact`, for every count and every list, by
induction. The file says nothing about frames, length bytes, or what `takeExact` does when enough
items are there.
-/
namespace TakeTooMany

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- Asking for more items than `xs` holds gives `none`. -/
-- >>> GAP g1 (warm-up): prove it by induction on n, generalizing what the step changes.
theorem takeExact_none_of_short {α : Type} (n : Nat) (xs : List α) (h : xs.length < n) :
    takeExact n xs = none := by
  induction n generalizing xs with
  | zero => omega
  | succ n ih =>
    cases xs with
    | nil => rfl
    | cons x tl =>
      have hlt : tl.length < n := by
        simp only [List.length_cons] at h
        omega
      simp only [takeExact, ih tl hlt]
-- <<< GAP g1

/-- Witness: the hypothesis holds for a real read, three items from a list of two. -/
theorem takeExact_none_of_short_witness : takeExact 3 [7, 8] = none :=
  takeExact_none_of_short 3 [7, 8] (by decide)

end TakeTooMany
