-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FastFrame
Core for lesson 24-05. `decodeFrame` is the model decoder that the chapter's theorems are about.
The service ships `decodeAcc`, built on a tail-recursive reader `takeAcc`; what `takeAcc` returns
is supplied and proved. You write `Agrees dec`, the statement that lets every theorem about the
model carry over to `dec`, and prove it for `decodeAcc`. The check then runs your statement on
wrong versions of `decodeAcc`: it must be false for each of them. The file says nothing about
memory, time, or code outside Lean.
-/
namespace FastFrame

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- The model: read one frame from the front of a stream. -/
def decodeFrame : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => takeExact len.toNat bytes

/-- The shipped reader: read `n` bytes, keeping the bytes read so far in `acc`, newest first, and
reverse them once at the end. Each call does a fixed amount of work and calls itself last. -/
def takeAcc : Nat → List UInt8 → List UInt8 → Option (List UInt8 × List UInt8)
  | 0, acc, xs => some (acc.reverse, xs)
  | _ + 1, _, [] => none
  | n + 1, acc, x :: xs => takeAcc n (x :: acc) xs

/-- The decoder the service runs. -/
def decodeAcc : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => (takeAcc len.toNat [] bytes).map (fun r => (r.1.reverse, r.2))

/-- A few byte strings to try a statement on with `./prove mutate`. The check uses its own list. -/
def inputs : List (List UInt8) := [[], [0], [2, 7, 8], [2, 7, 8, 9], [5, 7, 8]]

-- >>> GAP helpers (core): lemmas of your own, if your proofs need them.
-- <<< GAP helpers

/-- The shipped reader, started on any `acc`, returns `acc` reversed in front of the model's
payload, or `none` when the model does (supplied and proved: an induction on `n` that covers every
`acc` and every `xs`, because each step moves one byte from the input to the accumulator). -/
theorem takeAcc_eq (n : Nat) (acc xs : List UInt8) :
    takeAcc n acc xs = (takeExact n xs).map (fun r => (acc.reverse ++ r.1, r.2)) := by
  induction n generalizing acc xs with
  | zero => simp only [takeAcc, takeExact, Option.map_some, List.append_nil]
  | succ n ih =>
    cases xs with
    | nil => rfl
    | cons x xs =>
      simp only [takeAcc, takeExact, ih]
      split
      · rename_i c r heq
        simp only [heq, Option.map_some, List.reverse_cons, List.append_assoc, List.cons_append,
          List.nil_append]
      · rename_i heq
        simp only [heq, Option.map_none]

-- >>> GAP s1 (core): dec answers exactly as the model does, on every byte string.
def Agrees (dec : List UInt8 → Option (List UInt8 × List UInt8)) : Prop :=
  ∀ bytes, dec bytes = decodeFrame bytes
-- <<< GAP s1

theorem agrees_decodeAcc : Agrees decodeAcc := by
  -- >>> GAP g2 (core): decodeAcc meets your statement.
  intro bytes
  cases bytes with
  | nil => rfl
  | cons len bytes =>
    simp only [decodeAcc, decodeFrame, takeAcc_eq, List.reverse_nil, List.nil_append]
    cases takeExact len.toNat bytes with
    | none => rfl
    | some r => rfl
  -- <<< GAP g2

end FastFrame
