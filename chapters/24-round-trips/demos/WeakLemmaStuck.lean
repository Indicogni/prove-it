-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WeakLemmaStuck
Lesson 24-02's error. A teammate proved the frame lemma for a buffer that ends right after the
frame (nothing follows it), then tries to use it to decode two frames in a row.
-/
namespace WeakLemmaStuck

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

/-- The frame lemma, for a buffer that ends right after the frame. -/
theorem decodeFrame_encodeFrame_end (payload : List UInt8) (h : payload.length < 256) :
    decodeFrame (encodeFrame payload) = some (payload, []) := by
  have hlen : (UInt8.ofNat payload.length).toNat = payload.length := by
    simp only [UInt8.toNat_ofNat']
    omega
  have hx : takeExact payload.length (payload ++ []) = some (payload, []) := by
    clear h hlen
    induction payload with
    | nil => rfl
    | cons x xs ih => simp only [List.length_cons, List.cons_append, takeExact, ih]
  simp only [List.append_nil] at hx
  simp only [encodeFrame, decodeFrame, hlen, hx]

theorem two_frames (p q : List UInt8) (hp : p.length < 256) (hq : q.length < 256) :
    decodeFrame (encodeFrame p ++ encodeFrame q) = some (p, encodeFrame q) := by
  rw [decodeFrame_encodeFrame_end p hp]

end WeakLemmaStuck
