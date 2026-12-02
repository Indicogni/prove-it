-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AnswersEvidence
Maintainer evidence for the protected answers of Gate 24, its twin, the review and the AI item
(`ai/1-roundtrip-only/ANSWER.md`, `review/REVIEW-ANSWER.md`, "24-gate paper rubric" in
`chapters/24-round-trips/HINTS.md`). Not a learner file. Every byte string and value those answers
quote is evaluated here; the definitions are copies of the items' supplied definitions and of the
hand mutants' changed decoders. Checked by `./prove check` with `AnswersEvidence.check.toml`.
-/
namespace AnswersEvidence

def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-! ## AI item 24-ai1 -/

namespace Ai

structure Record where
  kind : Nat
  reading : Nat
  deriving DecidableEq, Repr

def encodeRecord (r : Record) : List UInt8 :=
  [UInt8.ofNat r.kind, UInt8.ofNat (r.reading / 256), UInt8.ofNat (r.reading % 256)]

def decodeRecord : List UInt8 → Option (Record × List UInt8)
  | k :: hi :: lo :: rest => some (⟨k.toNat % 16, hi.toNat * 256 + lo.toNat⟩, rest)
  | _ => none

/-- The `./prove mutate` survivor: `% 17` in place of `% 16`. -/
def decodeRecord17 : List UInt8 → Option (Record × List UInt8)
  | k :: hi :: lo :: rest => some (⟨k.toNat % 17, hi.toNat * 256 + lo.toNat⟩, rest)
  | _ => none

def RoundTrip (dec : List UInt8 → Option (Record × List UInt8)) : Prop :=
  ∀ c : Record × List UInt8, c.1.kind < 16 → c.1.reading < 65536 →
    dec (encodeRecord c.1 ++ c.2) = some c

def Canonical (dec : List UInt8 → Option (Record × List UInt8)) : Prop :=
  ∀ bytes, ∀ r ∈ dec bytes, bytes = encodeRecord r.1 ++ r.2

def m2 : List UInt8 → Option (Record × List UInt8)
  | k :: hi :: lo :: rest =>
    if k.toNat < 16 then some (⟨k.toNat, hi.toNat % 128 * 256 + lo.toNat⟩, rest) else none
  | _ => none

def m3 : List UInt8 → Option (Record × List UInt8)
  | k :: hi :: lo :: rest =>
    if k.toNat < 16 then some (⟨k.toNat, hi.toNat * 256 + lo.toNat⟩, rest) else none
  | [k, hi] => if k.toNat < 16 then some (⟨k.toNat, hi.toNat * 256⟩, []) else none
  | _ => none

def m4 : List UInt8 → Option (Record × List UInt8)
  | k :: hi :: lo :: rest =>
    if k.toNat < 16 then some (⟨k.toNat, lo.toNat * 256 + hi.toNat⟩, rest) else none
  | _ => none

/-- `[19, 2, 5]` and `[3, 2, 5]` decode to one record, which encodes as `[3, 2, 5]`. -/
example : decodeRecord [19, 2, 5] = some (⟨3, 517⟩, []) := by decide
example : decodeRecord [3, 2, 5] = some (⟨3, 517⟩, []) := by decide
example : encodeRecord ⟨3, 517⟩ = [3, 2, 5] := by decide

/-- The survivor differs from the assistant's decoder at the kind byte 16 (kind 16 against 0),
and `RoundTrip` holds for it on the assistant's `inputs`. -/
example : decodeRecord [16, 0, 0] = some (⟨0, 0⟩, []) := by decide
example : decodeRecord17 [16, 0, 0] = some (⟨16, 0⟩, []) := by decide
example : ∀ c ∈ [((⟨0, 0⟩ : Record), ([] : List UInt8)), (⟨3, 517⟩, [9]), (⟨15, 65535⟩, [1, 2])],
    (c.1.kind < 16 → c.1.reading < 65536 → decodeRecord17 (encodeRecord c.1 ++ c.2) = some c) := by
  decide

/-- Each hand mutant is rejected by canonicity at the byte string the answer names. -/
example : ¬ (∀ r ∈ decodeRecord [19, 0, 5], [19, 0, 5] = encodeRecord r.1 ++ r.2) := by decide
example : ¬ (∀ r ∈ m2 [15, 255, 255], [15, 255, 255] = encodeRecord r.1 ++ r.2) := by decide
example : ¬ (∀ r ∈ m3 [3, 1], [3, 1] = encodeRecord r.1 ++ r.2) := by decide
example : ¬ (∀ r ∈ m4 [3, 2, 5], [3, 2, 5] = encodeRecord r.1 ++ r.2) := by decide

end Ai

/-! ## Review 24-review -/

namespace Review

def encodeHeader (name value : List UInt8) : List UInt8 :=
  UInt8.ofNat name.length :: name ++ (UInt8.ofNat value.length :: value)

def decodeFrame : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => takeExact len.toNat bytes

/-- Hand mutant M1: the value read with `take` and `drop`. -/
def m1 (bytes : List UInt8) : Option ((List UInt8 × List UInt8) × List UInt8) :=
  match decodeFrame bytes with
  | none => none
  | some (name, rest) =>
    match rest with
    | [] => none
    | len :: bytes' => some ((name, bytes'.take len.toNat), bytes'.drop len.toNat)

def m2 (bytes : List UInt8) : Option ((List UInt8 × List UInt8) × List UInt8) :=
  match decodeFrame bytes with
  | none => none
  | some (name, rest) =>
    match rest with
    | [] => none
    | _ :: bytes' => some ((name, bytes'), [])

def m3 (bytes : List UInt8) : Option ((List UInt8 × List UInt8) × List UInt8) :=
  match decodeFrame bytes with
  | none => none
  | some (name, rest) =>
    match decodeFrame rest with
    | none => some ((name, []), [])
    | some (value, rest') => some ((name, value), rest')

def m4 (bytes : List UInt8) : Option ((List UInt8 × List UInt8) × List UInt8) :=
  match decodeFrame (match bytes with
      | [] => []
      | len :: bytes' => UInt8.ofNat (len.toNat % 128) :: bytes') with
  | none => none
  | some (name, rest) =>
    match decodeFrame rest with
    | none => none
    | some (value, rest') => some ((name, value), rest')

/-- The `take` version accepts `[1, 7, 5, 8]` as the name `[7]` and the value `[8]`, and that
answer re-encodes as `[1, 7, 1, 8]`. -/
example : m1 [1, 7, 5, 8] = some (([7], [8]), []) := by decide
example : encodeHeader [7] [8] = [1, 7, 1, 8] := by decide

/-- Each hand mutant is rejected by canonicity at the byte string the answer names. -/
example : ¬ (∀ r ∈ m1 [1, 7, 5, 8], [1, 7, 5, 8] = encodeHeader r.1.1 r.1.2 ++ r.2) := by decide
example : ¬ (∀ r ∈ m2 [1, 7, 1, 8, 9], [1, 7, 1, 8, 9] = encodeHeader r.1.1 r.1.2 ++ r.2) := by
  decide
example : ¬ (∀ r ∈ m3 [1, 7], [1, 7] = encodeHeader r.1.1 r.1.2 ++ r.2) := by decide
example : ¬ (∀ r ∈ m4 [129, 7, 0], [129, 7, 0] = encodeHeader r.1.1 r.1.2 ++ r.2) := by decide

end Review

/-! ## Gate 24 and its twin: the paper rubric -/

namespace Gate

inductive Kind
  | reading
  | alarm
  | ack
  deriving DecidableEq, Repr

def encodeKind : Kind → UInt8
  | .reading => 1
  | .alarm => 2
  | .ack => 3

def decodeKind (b : UInt8) : Option Kind :=
  match b.toNat with
  | 1 => some .reading
  | 2 => some .alarm
  | 3 => some .ack
  | _ => none

structure Record where
  kind : Kind
  value : List UInt8
  deriving DecidableEq, Repr

def encode (r : Record) : List UInt8 :=
  encodeKind r.kind :: UInt8.ofNat r.value.length :: r.value

def decode : List UInt8 → Option (Record × List UInt8)
  | t :: len :: bytes =>
    match decodeKind t with
    | none => none
    | some k =>
      match takeExact len.toNat bytes with
      | none => none
      | some (v, rest) => some (⟨k, v⟩, rest)
  | _ => none

/-- A value of 300 bytes gets the length byte 44: `decode` reads a 44-byte value and hands back
the other 256 bytes as the rest, and the input is that answer's encoding followed by that rest. -/
def big : List UInt8 := List.replicate 300 7

example : (UInt8.ofNat 300).toNat = 44 := by decide
#guard decode (encode ⟨.reading, big⟩) ==
    some (⟨.reading, List.replicate 44 7⟩, List.replicate 256 7)
#guard encode ⟨.reading, big⟩ ==
    encode ⟨.reading, List.replicate 44 7⟩ ++ List.replicate 256 7

end Gate

namespace Twin

def varintGo : Nat → Nat → List UInt8
  | 0, _ => []
  | fuel + 1, n =>
    if n < 128 then [UInt8.ofNat n]
    else UInt8.ofNat (n % 128 + 128) :: varintGo fuel (n / 128)

def encodeVarint (n : Nat) : List UInt8 := varintGo (n + 1) n

/-- The padded form is not the encoding of 0. -/
example : encodeVarint 0 = [0] := by decide

end Twin

end AnswersEvidence
