-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (review round 2, protected): `grind` and `simp_all` are allowed in this gate
-- (AUTHORING §2.1 promises "choose between proving by hand and automation"; the gate README says so). The review reported
-- that `grind` with the definitions closes 6 of the 14 locked theorems. The measurement of the
-- chapter's moves rests on `size_le` (the proof field brought out), `push_room` (the dependent `if`
-- and its proof) and `pop_size` (the queue and its proof taken apart together), plus the kills and
-- the hidden checks on `push`, `pop` and `Full`. `tactics_deny` stays empty so the reference and the
-- twin are unchanged.
namespace JobQueue.Hidden
open JobQueue

-- @lesson 21-05
#guard (((BoundedQueue.empty 2).push 1).bind (·.push 2)).map (·.items) == some [1, 2]

-- @lesson 21-05
#guard ((((BoundedQueue.empty 2).push 1).bind (·.push 2)).bind (·.push 3)).isNone

-- @lesson 21-05
#guard ((((BoundedQueue.empty 3).push 1).bind (·.push 2)).bind (·.pop)).map (·.1) == some 1

-- @lesson 21-05
#guard ((((((BoundedQueue.empty 3).push 1).bind (·.push 2)).bind (·.push 3)).bind (·.pop)).bind
  (fun p => p.2.pop)).map (fun p => (p.1, p.2.items)) == some (2, [3])

-- @lesson 21-05
#guard ((BoundedQueue.empty 0).push 7).isNone

-- @lesson 21-05
#guard ((BoundedQueue.empty 0).pop).isNone

-- @lesson 21-04
#guard (((BoundedQueue.empty 1).push 9).bind (·.pop)).map (fun p => (p.1, p.2.items)) == some (9, [])

/-- Witness: `push_size` applied to a real push into an empty queue of 2. -/
-- @lesson 21-05
theorem push_size_witness :
    (⟨[7], by decide⟩ : BoundedQueue 2).size = (BoundedQueue.empty 2).size + 1 :=
  push_size (BoundedQueue.empty 2) ⟨[7], by decide⟩ 7 rfl

/-- Witness: `pop_size` applied to a real pop from a queue of 3 holding two jobs. -/
-- @lesson 21-05
theorem pop_size_witness :
    (⟨[2], by decide⟩ : BoundedQueue 3).size + 1 = (⟨[1, 2], by decide⟩ : BoundedQueue 3).size :=
  pop_size ⟨[1, 2], by decide⟩ ⟨[2], by decide⟩ 1 rfl

/-- Witness: `push_full` applied to a full queue of 2. -/
-- @lesson 21-05
theorem push_full_witness : (⟨[4, 5], by decide⟩ : BoundedQueue 2).push 6 = none :=
  push_full ⟨[4, 5], by decide⟩ 6 rfl

/-- Witness: `push_room` applied to a queue of 2 with one free slot. -/
-- @lesson 21-05
theorem push_room_witness : ∃ q', (⟨[4], by decide⟩ : BoundedQueue 2).push 6 = some q' :=
  push_room ⟨[4], by decide⟩ 6 (by decide)

/-- Witness: `full_of_length` applied to a queue of 2 holding two jobs. -/
-- @lesson 21-05
theorem full_of_length_witness : Full (⟨[8, 9], by decide⟩ : BoundedQueue 2) :=
  full_of_length ⟨[8, 9], by decide⟩ rfl

/-- Witness: `not_full_of_lt` applied to a queue of 3 holding two jobs. -/
-- @lesson 21-05
theorem not_full_of_lt_witness : ¬ Full (⟨[8, 9], by decide⟩ : BoundedQueue 3) :=
  not_full_of_lt ⟨[8, 9], by decide⟩ (by decide)

/-- Witness: `push_of_full` applied to a full queue of 1, through `full_of_length`. -/
-- @lesson 21-05
theorem push_of_full_witness : (⟨[3], by decide⟩ : BoundedQueue 1).push 4 = none :=
  push_of_full ⟨[3], by decide⟩ 4 (full_of_length ⟨[3], by decide⟩ rfl)

/-- Hidden check: the size bound and the fill-to-capacity guard agree on a queue of 3 filled by
three pushes. -/
-- @lesson 21-05
theorem fills_to_cap :
    ((((BoundedQueue.empty 3).push 1).bind (·.push 2)).bind (·.push 3)).isSome = true := by
  decide

end JobQueue.Hidden
