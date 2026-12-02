-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PingNotData
Warm-up for lesson 24-04. A small protocol sends every message as one frame: an empty frame is a
keepalive ping, and a frame with a payload is a data message. The first byte of a ping and of a
data message can look alike to anything but the decoder. Can a ping, followed by some bytes, ever
write the same stream as a data message followed by other bytes? You prove that it cannot, from
the two supplied round trips. The file says nothing about byte strings no encoder wrote.
-/
namespace PingNotData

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
  | len :: bytes => takeExact len.toNat bytes

/-- The protocol's two messages: a keepalive ping, and data with a payload. -/
inductive Msg where
  | ping
  | data (payload : List UInt8)

/-- Every message is one frame: a ping is the empty frame, a data message the frame of its
payload. -/
def encodeMsg : Msg → List UInt8
  | Msg.ping => encodeFrame []
  | Msg.data p => encodeFrame p

/-- Read one message from the front of a stream: an empty payload is a ping, any other payload is
data. -/
def decodeMsg (bytes : List UInt8) : Option (Msg × List UInt8) :=
  match decodeFrame bytes with
  | none => none
  | some ([], rest) => some (Msg.ping, rest)
  | some (x :: xs, rest) => some (Msg.data (x :: xs), rest)

/-- A length below 256 survives the trip through one byte. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat']
  omega

/-- Reading exactly as many items as `xs` holds, from `xs` followed by anything, gives `xs` and
that anything (lesson 24-03). -/
theorem takeExact_append {α : Type} (xs rest : List α) :
    takeExact xs.length (xs ++ rest) = some (xs, rest) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.length_cons, List.cons_append, takeExact, ih]

/-- The stream round trip of a ping. -/
theorem decodeMsg_ping (rest : List UInt8) :
    decodeMsg (encodeMsg Msg.ping ++ rest) = some (Msg.ping, rest) := rfl

/-- The stream round trip of a data message whose payload is not empty and fits the length byte. -/
theorem decodeMsg_data (p rest : List UInt8) (hne : p ≠ []) (hp : p.length < 256) :
    decodeMsg (encodeMsg (Msg.data p) ++ rest) = some (Msg.data p, rest) := by
  cases p with
  | nil => contradiction
  | cons x xs =>
    show decodeMsg (UInt8.ofNat (x :: xs).length :: ((x :: xs) ++ rest)) = _
    simp only [decodeMsg, decodeFrame, toNat_lenByte (x :: xs).length hp, takeExact_append]

/-- A ping, then some bytes, never writes the same stream as a data message, then other bytes. -/
-- >>> GAP g1 (warm-up): the two streams differ.
theorem ping_ne_data (p r s : List UInt8) (hne : p ≠ []) (hp : p.length < 256) :
    encodeMsg Msg.ping ++ r ≠ encodeMsg (Msg.data p) ++ s := by
  intro h
  have hd := congrArg decodeMsg h
  rw [decodeMsg_ping r, decodeMsg_data p s hne hp] at hd
  injection hd with hpair
  injection hpair with hm hrs
  injection hm
-- <<< GAP g1

/-- Witness for `ping_ne_data`: a ping against the data message with payload `[7]`. -/
theorem ping_ne_data_witness : encodeMsg Msg.ping ++ [] ≠ encodeMsg (Msg.data [7]) ++ [] :=
  ping_ne_data [7] [] [] (by decide) (by decide)

end PingNotData
