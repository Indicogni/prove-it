-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FrameArena
Source of the 24-04 Mutation Arena: the frame decoder `decodeFrame` and four statements about any
stream decoder, decided on the sample inputs for it and for each wrong version. Each input is a
pair of byte strings `(a, b)`. The round-trip statements read it as (payload, rest); canonicity
reads it as one byte string, `a ++ b`.
-/
namespace FrameArena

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

/-- Read one frame from the front of a stream: its payload and the bytes after it. -/
def decodeFrame : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes =>
    match takeExact len.toNat bytes with
    | some (chunk, _) => some (chunk, [])
    | none => none

/-- A sample: two byte strings, read as (payload, rest), or glued into one byte string. -/
abbrev Sample := List UInt8 × List UInt8

/-- A stream decoder: a payload and the bytes after it, or `none`. -/
abbrev Decoder := List UInt8 → Option (List UInt8 × List UInt8)

/-- The sample inputs. As byte strings `a ++ b`: nothing, two short frames, a frame, a short
frame with a byte after it, a frame with a byte after it, and an empty frame with two bytes
after it. -/
def inputs : List Sample :=
  [([], []), ([7, 8], []), ([2, 7, 8], []), ([5, 7, 8], []), ([7], [9]), ([1, 7], [9]),
   ([0], [4, 5])]

/-- The weak round trip: a frame with nothing after it decodes to its payload and nothing. -/
def weakRoundTrip
    (f : Decoder) : Prop :=
  ∀ c : Sample,
    c.1.length < 256 →
      f (encodeFrame c.1)
        = some (c.1, [])

/-- The stream round trip: a frame, then any bytes, decodes to the payload and those bytes. -/
def streamRoundTrip
    (f : Decoder) : Prop :=
  ∀ c : Sample,
    c.1.length < 256 →
      f (encodeFrame c.1 ++ c.2)
        = some (c.1, c.2)

/-- Canonicity: every byte string the decoder accepts is the frame of the payload it returned,
followed by the rest it returned. -/
def canonical
    (f : Decoder) : Prop :=
  ∀ c : Sample,
    ∀ r ∈ f (c.1 ++ c.2),
      c.1 ++ c.2 =
        encodeFrame r.1 ++ r.2

/-- Both halves at once. -/
def both
    (f : Decoder) : Prop :=
  ∀ c : Sample,
    (c.1.length < 256 →
      f (encodeFrame c.1 ++ c.2)
        = some (c.1, c.2)) ∧
    ∀ r ∈ f (c.1 ++ c.2),
      c.1 ++ c.2 =
        encodeFrame r.1 ++ r.2

end FrameArena
