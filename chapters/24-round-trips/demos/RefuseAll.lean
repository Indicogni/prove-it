-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefuseAll
Lesson 24-04: a stub decoder that refuses every byte string. Is it canonical: is every byte
string it accepts a frame followed by the rest? Does it pass the stream round trip?
-/
namespace RefuseAll

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- A stub stream decoder: it accepts nothing. -/
def refuseAll (_bytes : List UInt8) : Option (List UInt8 × List UInt8) := none

theorem refuseAll_canonical (bytes payload rest : List UInt8)
    (h : refuseAll bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
  contradiction

theorem refuseAll_not_roundTrip :
    ¬ ∀ payload rest : List UInt8, payload.length < 256 →
      refuseAll (encodeFrame payload ++ rest) = some (payload, rest) := by
  intro h
  have h78 := h [7, 8] [] (by decide)
  contradiction

#eval refuseAll (encodeFrame [7, 8]) -- @at refuse78

end RefuseAll
