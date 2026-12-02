-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HexDigits
AI item 23-ai1. An assistant's digit table for a hex encoder, and a claim about its proof. The two
definitions are copied unchanged from `output/HexDigits.lean.txt`; the assistant's theorem stays
in that file. You prove the same statement again, under a new name, with a decider whose proof
the kernel checks. The file covers lowercase digits only, and says nothing about the rest of the
encoder.
-/
namespace HexDigits

/-- The ASCII code of the lowercase hex digit for a nibble (a number from 0 to 15):
`0` to `9` are the codes 48 to 57, `a` to `f` are 97 to 102. -/
def hexDigit (n : Fin 16) : UInt8 :=
  if n.val < 10 then 48 + n.val.toUInt8 else 87 + n.val.toUInt8

/-- The nibble a lowercase ASCII hex digit stands for. -/
def hexValue (c : UInt8) : Nat :=
  if c ≤ 57 then (c - 48).toNat else (c - 87).toNat

-- >>> GAP g1 (ai): the assistant's statement, under a new name, proved so that the kernel checks every case.
theorem hexValue_hexDigit_checked : ∀ n : Fin 16, hexValue (hexDigit n) = n.val := by
  sorry -- GAP
-- <<< GAP g1

end HexDigits
