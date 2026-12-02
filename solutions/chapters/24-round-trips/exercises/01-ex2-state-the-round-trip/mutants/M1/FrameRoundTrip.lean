-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FrameRoundTrip
Core for lesson 24-01. You write `RoundTrip dec`, the weak round trip as a statement about any
whole-buffer decoder `dec`, and prove it for `decodeExact`. The check then runs your statement on
wrong versions of `decodeExact`: it must be false for each of them. The file says nothing about
byte strings that `encodeFrame` never writes.
-/
namespace FrameRoundTrip

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Read the length byte, and accept only a buffer that holds exactly that many bytes after it. -/
def decodeExact : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => if bytes.length = len.toNat then some bytes.dropLast else none

/-- A length below 256 survives the trip through one byte. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat']
  omega

/-- A few payloads to try a statement on with `./prove mutate`. The check uses its own list. -/
def inputs : List (List UInt8) := [[], [7, 8], [1, 2, 3]]

-- >>> GAP s1 (core): dec turns the encoding of every payload that fits back into that payload.
def RoundTrip (dec : List UInt8 → Option (List UInt8)) : Prop :=
  ∀ payload, payload.length < 256 → dec (encodeFrame payload) = some payload
-- <<< GAP s1

-- >>> GAP g1 (core): decodeExact meets your statement.
theorem roundTrip_decodeExact : RoundTrip decodeExact := by
  intro payload h
  rw [encodeFrame, decodeExact, toNat_lenByte payload.length h]
  exact ite_eq_left rfl
-- <<< GAP g1

end FrameRoundTrip
