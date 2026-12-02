-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VarintCodec
Gate 24 twin. A log format writes every length and counter as a LEB128 varint: seven bits of the
number per byte, lowest group first, and a byte of 128 or more says "another byte follows".
Part A: prove that the decoder reads back every number, whatever follows it. Part B: write
`Canonical`, the statement that the decoder accepts nothing else, and prove it for
`decodeVarint`. The file says nothing about numbers that arrive in pieces or about how many
bytes a number may take.
-/
namespace VarintCodec

/-- Write `n` in LEB128 using at most `fuel` bytes. -/
def varintGo : Nat → Nat → List UInt8
  | 0, _ => []
  | fuel + 1, n =>
    if n < 128 then [UInt8.ofNat n]
    else UInt8.ofNat (n % 128 + 128) :: varintGo fuel (n / 128)

/-- Write `n` in LEB128. The budget `n + 1` is more than `n` ever needs. -/
def encodeVarint (n : Nat) : List UInt8 := varintGo (n + 1) n

/-- Read one LEB128 number from the front of a stream, refusing a padded form. -/
def decodeVarint : List UInt8 → Option (Nat × List UInt8)
  | [] => none
  | b :: bytes =>
    if b.toNat < 128 then some (b.toNat, bytes)
    else
      match decodeVarint bytes with
      | some (m, rest) => if m = 0 then none else some (b.toNat - 128 + 128 * m, rest)
      | none => none

/-- The budget does not matter once it is larger than the number (supplied). -/
theorem go_fuel (f g n : Nat) (hf : n < f) (hg : n < g) : varintGo f n = varintGo g n := by
  induction f generalizing g n with
  | zero => omega
  | succ f ih =>
    rcases g with _ | g
    · omega
    · by_cases hn : n < 128
      · rw [varintGo, varintGo, ite_eq_left hn, ite_eq_left hn]
      · rw [varintGo, varintGo, ite_eq_right hn, ite_eq_right hn,
          ih g (n / 128) (by omega) (by omega)]

/-- A number below 128 is one byte (supplied). -/
theorem encode_small (n : Nat) (h : n < 128) : encodeVarint n = [UInt8.ofNat n] := by
  unfold encodeVarint
  rw [varintGo, ite_eq_left h]

/-- A number of 128 or more is its low group with the flag bit, then the rest of the number
(supplied). -/
theorem encode_step (n : Nat) (h : ¬ n < 128) :
    encodeVarint n = UInt8.ofNat (n % 128 + 128) :: encodeVarint (n / 128) := by
  unfold encodeVarint
  rw [varintGo, ite_eq_right h, go_fuel n (n / 128 + 1) (n / 128) (by omega) (by omega)]

-- >>> GAP helpers (optional): your own definitions and lemmas
theorem go_roundtrip (fuel n : Nat) (rest : List UInt8) (h : n < fuel) :
    decodeVarint (varintGo fuel n ++ rest) = some (n, rest) := by
  induction fuel generalizing n with
  | zero => omega
  | succ fuel ih =>
    by_cases hn : n < 128
    · have hb : (UInt8.ofNat n).toNat = n := by
        simp only [UInt8.toNat_ofNat']
        omega
      rw [varintGo, ite_eq_left hn]
      show decodeVarint (UInt8.ofNat n :: rest) = _
      rw [decodeVarint, hb, ite_eq_left hn]
    · have hb : (UInt8.ofNat (n % 128 + 128)).toNat = n % 128 + 128 := by
        simp only [UInt8.toNat_ofNat']
        omega
      have hlt : ¬ (n % 128 + 128 < 128) := by omega
      have hm : ¬ (n / 128 = 0) := by omega
      have hval : n % 128 + 128 - 128 + 128 * (n / 128) = n := by omega
      rw [varintGo, ite_eq_right hn]
      show decodeVarint (UInt8.ofNat (n % 128 + 128) :: (varintGo fuel (n / 128) ++ rest)) = _
      rw [decodeVarint, hb, ite_eq_right hlt, ih (n / 128) (by omega)]
      show (if n / 128 = 0 then none else some (n % 128 + 128 - 128 + 128 * (n / 128), rest)) = _
      rw [ite_eq_right hm, hval]

set_option maxHeartbeats 0 in
theorem canonical_aux (bytes : List UInt8) (n : Nat) (rest : List UInt8)
    (h : decodeVarint bytes = some (n, rest)) : bytes = encodeVarint n ++ rest := by
  induction bytes generalizing n rest with
  | nil => cases h
  | cons b bytes ih =>
    rw [decodeVarint] at h
    split at h
    · rename_i hb
      injection h with h
      injection h with h1 h2
      subst h1
      subst h2
      rw [encode_small b.toNat hb, UInt8.ofNat_toNat]
      rfl
    · rename_i hb
      split at h
      · rename_i m rest' hd
        split at h
        · cases h
        · rename_i hm
          injection h with h
          injection h with h1 h2
          subst h1
          subst h2
          have hlt := UInt8.toNat_lt b
          have h1 : (b.toNat - 128 + 128 * m) % 128 + 128 = b.toNat := by omega
          have h2 : (b.toNat - 128 + 128 * m) / 128 = m := by omega
          rw [ih m rest' hd, encode_step (b.toNat - 128 + 128 * m) (by omega), h1, h2,
            UInt8.ofNat_toNat]
          rfl
      · cases h
-- <<< GAP helpers

/-! ## Part A: every number comes back -/

theorem decodeVarint_encodeVarint (n : Nat) (rest : List UInt8) :
    decodeVarint (encodeVarint n ++ rest) = some (n, rest) := by
  -- >>> GAP g1 (twin): decodeVarint reads back the number and hands back the rest
  exact go_roundtrip (n + 1) n rest (by omega)
  -- <<< GAP g1

/-! ## Part B: nothing else gets in -/

-- >>> GAP s1 (twin): every byte string dec accepts is an encoding followed by the rest
def Canonical (dec : List UInt8 → Option (Nat × List UInt8)) : Prop :=
  ∀ bytes, ∀ r ∈ dec bytes, bytes = encodeVarint r.1 ++ r.2
-- <<< GAP s1

theorem canonical_decodeVarint : Canonical decodeVarint := by
  -- >>> GAP g2 (twin): prove your statement for `decodeVarint`
  intro bytes r hr
  exact canonical_aux bytes r.1 r.2 hr
  -- <<< GAP g2

end VarintCodec
