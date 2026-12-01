-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetrySchedule
AI item 10-ai1. Version 2 of the team's small retry library, then an assistant's lemma about a
retry schedule, proved against version 1. Version 2 renamed one lemma and removed the old name,
and took the `@[simp]` tag off another. The file leaves out how the delays are chosen.
-/
namespace RetrySchedule

/-! ## The retry library, version 2 (supplied) -/

/-- The total wait of a retry schedule, a list of delays in milliseconds. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- An empty schedule waits for nothing. -/
@[simp] theorem totalWait_nil : totalWait [] = 0 := rfl

/-- The first delay, then the rest. Version 2: no longer tagged `@[simp]`. -/
theorem totalWait_cons (d : Nat) (ds : List Nat) : totalWait (d :: ds) = d + totalWait ds := rfl

/-- One more retry at the end adds its delay. Version 1 called this `totalWait_append_single`;
version 2 renamed it and removed the old name. -/
@[simp] theorem totalWait_concat (ds : List Nat) (d : Nat) :
    totalWait (ds ++ [d]) = totalWait ds + d := by
  induction ds with
  | nil => simp [totalWait_cons]
  | cons x xs ih =>
    simp [totalWait_cons, ih]
    omega

/-! ## The assistant's lemma -/

/-- A schedule with a first delay in front and one more retry at the end waits for the first
delay, the old schedule and the last delay. -/
theorem totalWait_first_last (first last : Nat) (ds : List Nat) :
    totalWait (first :: (ds ++ [last])) = first + totalWait ds + last := by
  -- >>> GAP g1 (ai): the assistant's proof, written against version 1. Repair it for version 2. -- @shipped
  simp only [totalWait_cons, totalWait_concat]
  omega
  -- <<< GAP g1

end RetrySchedule
