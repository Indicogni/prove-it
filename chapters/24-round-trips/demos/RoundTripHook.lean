-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# RoundTripHook
The chapter 24 hook. A frame on the wire is one length byte followed by the payload. `encode`
writes a frame; `decode` reads one back. The round trip is proved. Can a byte string other than
`encode p` still decode to `p`? Read-only: shown in the chapter README.
-/
namespace RoundTripHook

/-- Write a frame: the payload's length as one byte, then the payload. -/
def encode (p : List UInt8) : List UInt8 :=
  UInt8.ofNat p.length :: p

/-- Read a frame: the length byte, then that many payload bytes. -/
def decode : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)

theorem roundtrip (p : List UInt8) (h : p.length < 256) :
    decode (encode p) = some p := by
  simp [encode, decode, Nat.mod_eq_of_lt h]

end RoundTripHook
