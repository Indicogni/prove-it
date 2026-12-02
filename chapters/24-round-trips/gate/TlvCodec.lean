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
    | none => none
    | some k =>
      match takeExact len.toNat bytes with
      | none => none
      | some (v, rest) => some (⟨k, v⟩, rest)
  | _ => none

-- >>> GAP helpers (optional): your own definitions and lemmas
-- <<< GAP helpers

/-! ## Part A: every record comes back -/

theorem decode_encode (r : Record) (rest : List UInt8) (h : r.value.length < 256) :
    decode (encode r ++ rest) = some (r, rest) := by
  -- >>> GAP g1 (gate): decode reads back the record and hands back the rest
  sorry -- GAP
  -- <<< GAP g1

/-! ## Part B: nothing else gets in -/

-- >>> GAP s1 (gate): every byte string dec accepts is an encoding followed by the rest
def Canonical (dec : List UInt8 → Option (Record × List UInt8)) : Prop :=
  sorry -- GAP
-- <<< GAP s1

theorem canonical_decode : Canonical decode := by
  -- >>> GAP g2 (gate): prove your statement for `decode`
  sorry -- GAP
  -- <<< GAP g2

end TlvCodec
