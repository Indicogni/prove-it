-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TakeExactNone
Warm-up for lesson 24-05. `takeExact n xs` is the model's reader: it returns `none` when it cannot
take `n` items from `xs`. When exactly does that happen? One direction is supplied; you prove the
other, and the file puts the two together. The file says nothing about which bytes are valid in
any format.
-/
namespace TakeExactNone

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- Too few items means `none`: the supplied direction, which you proved in 24-03-ex1. -/
theorem takeExact_none_of_short (n : Nat) (xs : List UInt8) (h : xs.length < n) :
    takeExact n xs = none := by
  induction n generalizing xs with
  | zero => omega
  | succ n ih =>
    cases xs with
    | nil => rfl
    | cons x tl =>
      have hn : takeExact n tl = none := ih tl (by simp only [List.length_cons] at h; omega)
      simp only [takeExact, hn]

/-- `none` means too few items: the direction you prove. -/
-- >>> GAP g1 (warm-up): when takeExact answers none, xs holds fewer than n items.
theorem short_of_takeExact_none (n : Nat) (xs : List UInt8) (h : takeExact n xs = none) :
    xs.length < n := by
  induction n generalizing xs with
  | zero => contradiction
  | succ n ih =>
    cases xs with
    | nil =>
      simp only [List.length_nil]
      omega
    | cons x tl =>
      simp only [takeExact] at h
      split at h
      · contradiction
      · rename_i heq
        have hl := ih tl heq
        simp only [List.length_cons]
        omega
-- <<< GAP g1

/-- The model's reader refuses exactly when too few bytes have arrived. -/
theorem takeExact_none (n : Nat) (xs : List UInt8) :
    takeExact n xs = none ↔ xs.length < n :=
  ⟨short_of_takeExact_none n xs, takeExact_none_of_short n xs⟩

end TakeExactNone
