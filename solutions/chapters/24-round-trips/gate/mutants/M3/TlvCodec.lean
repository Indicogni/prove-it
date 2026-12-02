-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TlvCodec
Gate 24. A telemetry link sends TLV records back to back: a kind byte, a length byte, then the
value. Part A: prove that the decoder reads back every record that fits, whatever follows it.
Part B: write `Canonical`, the statement that the decoder accepts nothing else, and prove it for
`decode`. The file says nothing about records that arrive in pieces or about values of 256 bytes
or more.
-/
namespace TlvCodec

/-- What a record reports: a sensor reading, an alarm, or an acknowledgement. -/
inductive Kind
  | reading
  | alarm
  | ack
  deriving DecidableEq, Repr

/-- The kind byte on the wire. -/
def encodeKind : Kind → UInt8
  | .reading => 1
  | .alarm => 2
  | .ack => 3

/-- Read a kind byte; any byte other than 1, 2 and 3 is refused. -/
def decodeKind (b : UInt8) : Option Kind :=
  match b.toNat with
  | 1 => some .reading
  | 2 => some .alarm
  | 3 => some .ack
  | _ => none

/-- One telemetry record: its kind and its value bytes. -/
structure Record where
  kind : Kind
  value : List UInt8
  deriving DecidableEq, Repr

/-- A TLV record: the kind byte, the value's length as one byte, then the value. -/
def encode (r : Record) : List UInt8 :=
  encodeKind r.kind :: UInt8.ofNat r.value.length :: r.value

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- Read one record from the front of a stream: the record and the bytes after it. -/
def decode : List UInt8 → Option (Record × List UInt8)
  | t :: len :: bytes =>
    match decodeKind t with
    | none =>
      match takeExact len.toNat bytes with
      | none => none
      | some (v, rest) => some (⟨.reading, v⟩, rest)
    | some k =>
      match takeExact len.toNat bytes with
      | none => none
      | some (v, rest) => some (⟨k, v⟩, rest)
  | _ => none

-- >>> GAP helpers (optional): your own definitions and lemmas
theorem decodeKind_encodeKind (k : Kind) : decodeKind (encodeKind k) = some k := by
  cases k
  · rfl
  · rfl
  · rfl

theorem takeExact_append {α : Type} (xs rest : List α) :
    takeExact xs.length (xs ++ rest) = some (xs, rest) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    show takeExact (xs.length + 1) (x :: (xs ++ rest)) = _
    simp only [takeExact, ih]

theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat']
  omega

theorem takeExact_sound {α : Type} (n : Nat) (xs chunk rest : List α)
    (h : takeExact n xs = some (chunk, rest)) : chunk.length = n ∧ chunk ++ rest = xs := by
  induction n generalizing xs chunk with
  | zero =>
    simp only [takeExact] at h
    injection h with h
    injection h with h1 h2
    subst h1
    subst h2
    exact ⟨rfl, rfl⟩
  | succ n ih =>
    rcases xs with _ | ⟨x, xs⟩
    · simp only [takeExact] at h
      cases h
    · simp only [takeExact] at h
      split at h
      · rename_i c r hc
        injection h with h
        injection h with h1 h2
        subst h1
        subst h2
        rcases ih xs c hc with ⟨hl, ha⟩
        constructor
        · simp only [List.length_cons, hl]
        · rw [List.cons_append, ha]
      · cases h

theorem kind_canonical (b : UInt8) (k : Kind) (h : decodeKind b = some k) :
    encodeKind k = b := by
  unfold decodeKind at h
  split at h
  · rename_i hb
    injection h with h
    subst h
    exact UInt8.toNat_inj.mp hb.symm
  · rename_i hb
    injection h with h
    subst h
    exact UInt8.toNat_inj.mp hb.symm
  · rename_i hb
    injection h with h
    subst h
    exact UInt8.toNat_inj.mp hb.symm
  · cases h
-- <<< GAP helpers

/-! ## Part A: every record comes back -/

theorem decode_encode (r : Record) (rest : List UInt8) (h : r.value.length < 256) :
    decode (encode r ++ rest) = some (r, rest) := by
  -- >>> GAP g1 (gate): decode reads back the record and hands back the rest
  rcases r with ⟨k, v⟩
  show decode (encodeKind k :: UInt8.ofNat v.length :: (v ++ rest)) = _
  simp only [decode, decodeKind_encodeKind, toNat_lenByte v.length h, takeExact_append]
  -- <<< GAP g1

/-! ## Part B: nothing else gets in -/

-- >>> GAP s1 (gate): every byte string dec accepts is an encoding followed by the rest
def Canonical (dec : List UInt8 → Option (Record × List UInt8)) : Prop :=
  ∀ bytes, ∀ r ∈ dec bytes, bytes = encode r.1 ++ r.2
-- <<< GAP s1

theorem canonical_decode : Canonical decode := by
  -- >>> GAP g2 (gate): prove your statement for `decode`
  intro bytes r hr
  rcases bytes with _ | ⟨t, _ | ⟨len, bytes⟩⟩
  · cases hr
  · cases hr
  · have h : decode (t :: len :: bytes) = some r := hr
    simp only [decode] at h
    split at h
    · cases h
    · rename_i k hk
      split at h
      · cases h
      · rename_i v rest hv
        injection h with h
        subst h
        rcases takeExact_sound len.toNat bytes v rest hv with ⟨hl, ha⟩
        show t :: len :: bytes = encodeKind k :: UInt8.ofNat v.length :: (v ++ rest)
        rw [kind_canonical t k hk, hl, ha, UInt8.ofNat_toNat]
  -- <<< GAP g2

end TlvCodec
