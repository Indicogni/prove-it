-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
/-!
# RecordCodec
AI item 24-ai1. You asked an assistant for a decoder for sensor records and a verified spec. Its
record type, encoder, decoder, `RoundTrip` statement, proof and sample inputs are copied here from
`output/RecordCodec.lean.txt`. The course adds a second decoder, `decodeRecordStrict`, below them.
Your regions are at the end of the file.
-/
namespace RecordCodec

/-- One sensor record: its kind (0 to 15) and its reading (0 to 65535). -/
structure Record where
  kind : Nat
  reading : Nat
  deriving DecidableEq, Repr

/-- The kind byte, then the reading as two bytes, high byte first. -/
def encodeRecord (r : Record) : List UInt8 :=
  [UInt8.ofNat r.kind, UInt8.ofNat (r.reading / 256), UInt8.ofNat (r.reading % 256)]

/-- Read one record from the front of a stream. The kind is the low four bits of the first byte,
so flag bits in the high nibble are tolerated. -/
def decodeRecord : List UInt8 → Option (Record × List UInt8)
  | k :: hi :: lo :: rest => some (⟨k.toNat % 16, hi.toNat * 256 + lo.toNat⟩, rest)
  | _ => none

/-- The round trip: every record that fits comes back, with whatever follows it. -/
def RoundTrip (dec : List UInt8 → Option (Record × List UInt8)) : Prop :=
  ∀ c : Record × List UInt8, c.1.kind < 16 → c.1.reading < 65536 →
    dec (encodeRecord c.1 ++ c.2) = some c

theorem roundTrip_decodeRecord : RoundTrip decodeRecord := by
  intro c
  rcases c with ⟨⟨kind, reading⟩, rest⟩
  show kind < 16 → reading < 65536 → _
  intro hk hr
  have e1 : (UInt8.ofNat kind).toNat = kind := by
    simp only [UInt8.toNat_ofNat']
    omega
  have e2 : (UInt8.ofNat (reading / 256)).toNat = reading / 256 := by
    simp only [UInt8.toNat_ofNat']
    omega
  have e3 : (UInt8.ofNat (reading % 256)).toNat = reading % 256 := by
    simp only [UInt8.toNat_ofNat']
    omega
  have e4 : kind % 16 = kind := by omega
  have e5 : reading / 256 * 256 + reading % 256 = reading := by omega
  show decodeRecord (UInt8.ofNat kind :: UInt8.ofNat (reading / 256) ::
    UInt8.ofNat (reading % 256) :: rest) = _
  simp only [decodeRecord, e1, e2, e3, e4, e5]

/-- Sample records for `./prove mutate`: the smallest, a typical one, and the largest. -/
def inputs : List (Record × List UInt8) :=
  [(⟨0, 0⟩, []), (⟨3, 517⟩, [9]), (⟨15, 65535⟩, [1, 2])]

/-- A second decoder, written by the course from the format description: the kind byte, then the
reading, high byte first. -/
def decodeRecordStrict : List UInt8 → Option (Record × List UInt8)
  | k :: hi :: lo :: rest =>
    if k.toNat < 16 then some (⟨k.toNat, hi.toNat * 256 + lo.toNat⟩, rest) else none
  | [k, hi] => if k.toNat < 16 then some (⟨k.toNat, hi.toNat * 256⟩, []) else none
  | _ => none

-- >>> GAP helpers (optional): your own definitions and lemmas
-- <<< GAP helpers

-- >>> GAP s1 (ai): every byte string dec accepts is an encoding followed by the rest
def Canonical (dec : List UInt8 → Option (Record × List UInt8)) : Prop :=
  ∀ bytes, ∀ r ∈ dec bytes, bytes = encodeRecord r.1 ++ r.2
-- <<< GAP s1

theorem assistant_evidence : ¬ Canonical decodeRecord := by
  -- >>> GAP g3 (ai): the evidence, on one byte string
  intro h
  have h19 := h [19, 2, 5] (⟨3, 517⟩, []) rfl
  exact absurd h19 (by decide)
  -- <<< GAP g3

theorem canonical_strict : Canonical decodeRecordStrict := by
  -- >>> GAP g1 (ai): prove your statement for `decodeRecordStrict`
  intro bytes r hr
  rcases bytes with _ | ⟨k, _ | ⟨hi, _ | ⟨lo, rest⟩⟩⟩
  · cases hr
  · cases hr
  · cases hr
  · have h : decodeRecordStrict (k :: hi :: lo :: rest) = some r := hr
    simp only [decodeRecordStrict] at h
    split at h
    · injection h with h
      subst h
      have hh := UInt8.toNat_lt hi
      have hl := UInt8.toNat_lt lo
      have h1 : (hi.toNat * 256 + lo.toNat) / 256 = hi.toNat := by omega
      have h2 : (hi.toNat * 256 + lo.toNat) % 256 = lo.toNat := by omega
      show k :: hi :: lo :: rest = [UInt8.ofNat k.toNat,
        UInt8.ofNat ((hi.toNat * 256 + lo.toNat) / 256),
        UInt8.ofNat ((hi.toNat * 256 + lo.toNat) % 256)] ++ rest
      rw [h1, h2, UInt8.ofNat_toNat, UInt8.ofNat_toNat, UInt8.ofNat_toNat]
      rfl
    · cases h
  -- <<< GAP g1

theorem roundTrip_strict : RoundTrip decodeRecordStrict := by
  -- >>> GAP g2 (ai): the second decoder reads back every record that fits
  intro c
  rcases c with ⟨⟨kind, reading⟩, rest⟩
  show kind < 16 → reading < 65536 → _
  intro hk hr
  have e1 : (UInt8.ofNat kind).toNat = kind := by
    simp only [UInt8.toNat_ofNat']
    omega
  have e2 : (UInt8.ofNat (reading / 256)).toNat = reading / 256 := by
    simp only [UInt8.toNat_ofNat']
    omega
  have e3 : (UInt8.ofNat (reading % 256)).toNat = reading % 256 := by
    simp only [UInt8.toNat_ofNat']
    omega
  have e5 : reading / 256 * 256 + reading % 256 = reading := by omega
  show decodeRecordStrict (UInt8.ofNat kind :: UInt8.ofNat (reading / 256) ::
    UInt8.ofNat (reading % 256) :: rest) = _
  rw [decodeRecordStrict, e1, e2, e3, e5, ite_eq_left hk]
  -- <<< GAP g2

end RecordCodec
