-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PushContract.Hidden

/-- The inputs every statement is decided on. Each buffer satisfies `Inv` (head below the
capacity, size at most the capacity), so no evaluation reads outside an array. Capacity 1: empty,
full. Capacity 3: empty with the head at the end, wrapped with a stale value in the free slot,
full. Capacity 8: the lesson's buffer (head 6, four items, the next slot wrapped to 2), empty
with the head at 6, full. Items differ from every stale value. -/
def inputs : List (RingBuf × Nat) :=
  [(⟨#[0], 0, 0⟩, 7),
   (⟨#[9], 0, 1⟩, 7),
   (⟨#[0, 0, 0], 2, 0⟩, 5),
   (⟨#[30, 99, 10], 2, 2⟩, 5),
   (⟨#[1, 2, 3], 1, 3⟩, 4),
   (⟨#[13, 14, 77, 88, 0, 99, 11, 12], 6, 4⟩, 42),
   (⟨#[0, 0, 0, 0, 0, 0, 0, 0], 6, 0⟩, 42),
   (⟨#[1, 2, 3, 4, 5, 6, 7, 8], 3, 8⟩, 42)]

end PushContract.Hidden
