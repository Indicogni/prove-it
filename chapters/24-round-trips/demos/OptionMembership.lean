-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OptionMembership
Lesson 24-04: `r ∈ o` for an `Option`, read "`o` is `some r`". A statement written
`∀ bytes, ∀ r ∈ dec bytes, …` speaks about every answer the decoder gives. Can `decide` evaluate
it on one byte string? And what does a hypothesis `hr : r ∈ dec bytes` give a proof?
-/
namespace OptionMembership

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- Read one frame from the front of a stream: its payload and the bytes after it. -/
def decodeFrame : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => takeExact len.toNat bytes

theorem mem_is_some (o : Option Nat) (a : Nat) (h : a ∈ o) : o = some a := h

#eval decide (3 ∈ some 3) -- @at memSome

#eval decide (3 ∈ (none : Option Nat)) -- @at memNone

#eval decide (∀ r ∈ decodeFrame [2, 7, 8, 9], r.1.length = 2) -- @at allAnswers

#eval decide (∀ r ∈ decodeFrame [5, 7, 8], r.1.length = 5) -- @at noAnswer

end OptionMembership
