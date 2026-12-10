-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PushFix
Checkpoint CP4, states task 1. `attempt/PushAttempt.lean` is an assistant's proof that pushing onto
a full buffer keeps its length at the capacity. Here you prove the claim with hypotheses a real
buffer can meet.
-/
namespace PushFix

/-- A buffer of readings: `cap` is its capacity, `items` the readings it holds, oldest first. -/
structure Buffer where
  cap : Nat
  items : List Nat

/-- The readings without the oldest one. -/
def dropOldest : List Nat → List Nat
  | [] => []
  | _ :: rest => rest

/-- Add reading `x`: while there is room it is appended; otherwise the oldest reading goes first. -/
def push (b : Buffer) (x : Nat) : Buffer :=
  if b.items.length < b.cap then { b with items := b.items ++ [x] }
  else { b with items := dropOldest b.items ++ [x] }

-- >>> GAP helpers (read-state): your own lemmas; you may leave this region empty
theorem length_dropOldest (xs : List Nat) : (dropOldest xs).length = xs.length - 1 := by
  cases xs with
  | nil => rfl
  | cons x rest => simp [dropOldest]
-- <<< GAP helpers

/-- Pushing onto a full buffer of capacity above 0 keeps its length at the capacity. -/
theorem push_full_length (b : Buffer) (x : Nat) (hfull : b.items.length = b.cap)
    (hcap : 0 < b.cap) : (push b x).items.length = b.cap := by
  -- >>> GAP g1 (read-state): prove it for every full buffer of capacity above 0
  have h : ¬ b.items.length < b.cap := by omega
  simp [push, h, length_dropOldest]
  omega
  -- <<< GAP g1

/-- Witness: a full buffer of capacity 2 holding 4 and 5, so the theorem is about real buffers. -/
theorem push_full_length_witness : (push ⟨2, [4, 5]⟩ 6).items.length = 2 :=
  push_full_length ⟨2, [4, 5]⟩ 6 rfl (by decide)

end PushFix
