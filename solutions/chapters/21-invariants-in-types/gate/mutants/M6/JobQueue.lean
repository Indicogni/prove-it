-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# JobQueue
Gate 21: the edge service queues background jobs for a worker. A job is its id, a `Nat`. The
queue has room for `cap` jobs, and `cap` is part of its type, so a value of `BoundedQueue cap`
carries the proof that it holds at most `cap` jobs. You write `push` and `pop`, say what "full"
means, and prove what the type cannot say: how the size changes, when `push` refuses, and that
jobs leave in the order they arrived. Nothing here models priorities, retries, timeouts or
several workers.
-/
namespace JobQueue

/-- A queue of background job ids with room for `cap` jobs. `items` holds the jobs, oldest first;
`fits` is the proof that there are at most `cap` of them. -/
structure BoundedQueue (cap : Nat) where
  items : List Nat
  fits : items.length ≤ cap

/-- The number of jobs waiting in the queue. -/
def BoundedQueue.size {cap : Nat} (q : BoundedQueue cap) : Nat := q.items.length

/-- The queue with no jobs, with room for `cap` of them. -/
def BoundedQueue.empty (cap : Nat) : BoundedQueue cap :=
  { items := [], fits := Nat.zero_le cap }

/-- Add `job` at the back of the queue; `none` when the queue is full. -/
-- >>> GAP s1 (gate): add at the back, or refuse when full.
def BoundedQueue.push {cap : Nat} (q : BoundedQueue cap) (job : Nat) :
    Option (BoundedQueue cap) :=
  if h : q.items.length < cap then
    some { items := q.items ++ [job], fits := by simp; omega }
  else
    match q with
    | ⟨[], _⟩ => none
    | ⟨_ :: rest, h2⟩ => some { items := rest ++ [job], fits := by simp at h2 ⊢; omega }
-- <<< GAP s1

/-- Take the job at the front of the queue, with the queue that is left; `none` when the queue
is empty. -/
-- >>> GAP s2 (gate): take the front job, or `none` when empty.
def BoundedQueue.pop {cap : Nat} (q : BoundedQueue cap) : Option (Nat × BoundedQueue cap) :=
  match q with
  | ⟨[], _⟩ => none
  | ⟨job :: rest, h⟩ => some (job, { items := rest, fits := by simp at h; omega })
-- <<< GAP s2

/-- The queue is full: it has no room for another job. -/
-- >>> GAP s3 (statement): "the queue is full"
def Full {cap : Nat} (q : BoundedQueue cap) : Prop :=
  q.items.length = cap
-- <<< GAP s3

-- >>> GAP helpers (optional): your own lemmas.
-- <<< GAP helpers

/-- A queue never holds more jobs than its capacity. -/
theorem size_le {cap : Nat} (q : BoundedQueue cap) : q.size ≤ cap := by
  -- >>> GAP g1 (gate): the bound is already in the value.
  exact q.fits
  -- <<< GAP g1

/-- `push` refuses a job when the queue is full. -/
theorem push_full {cap : Nat} (q : BoundedQueue cap) (job : Nat) (h : q.size = cap) :
    q.push job = none := by
  -- >>> GAP g2 (gate): the check in `push` fails.
  unfold BoundedQueue.push
  unfold BoundedQueue.size at h
  simp
  omega
  -- <<< GAP g2

/-- A `push` that succeeds adds exactly one job. -/
theorem push_size {cap : Nat} (q q' : BoundedQueue cap) (job : Nat)
    (h : q.push job = some q') : q'.size = q.size + 1 := by
  -- >>> GAP g3 (gate): open `push` in `h`, then look at both branches.
  unfold BoundedQueue.push at h
  split at h
  · simp at h
    subst h
    simp [BoundedQueue.size]
  · contradiction
  -- <<< GAP g3

/-- When the queue has room, `push` succeeds. -/
theorem push_room {cap : Nat} (q : BoundedQueue cap) (job : Nat) (h : q.size < cap) :
    ∃ q', q.push job = some q' := by
  -- >>> GAP g4 (gate): name the queue `push` returns.
  unfold BoundedQueue.size at h
  unfold BoundedQueue.push
  simp [h]
  -- <<< GAP g4

/-- A `pop` that succeeds removes exactly one job. -/
theorem pop_size {cap : Nat} (q q' : BoundedQueue cap) (job : Nat)
    (h : q.pop = some (job, q')) : q'.size + 1 = q.size := by
  -- >>> GAP g5 (gate): take the queue apart, data and proof together.
  rcases q with ⟨_ | ⟨x, rest⟩, hf⟩
  · simp [BoundedQueue.pop] at h
  · simp [BoundedQueue.pop] at h
    obtain ⟨_, hq⟩ := h
    subst hq
    simp [BoundedQueue.size]
  -- <<< GAP g5

/-- Nothing comes out of an empty queue. -/
theorem pop_empty (cap : Nat) : (BoundedQueue.empty cap).pop = none := by
  -- >>> GAP g6 (gate): compute.
  rfl
  -- <<< GAP g6

/-- Kill: two jobs pushed into a queue of 3; the first one pushed is the first one out, and the
second one is left. -/
theorem kills_fifo :
    ((BoundedQueue.empty 3).push 1).bind (fun q => (q.push 2).bind BoundedQueue.pop) =
      some (1, ⟨[2], by decide⟩) := by
  -- >>> GAP g7 (gate): compute.
  rfl
  -- <<< GAP g7

/-- Kill: a queue of 2 that already holds two jobs refuses a third. -/
theorem kills_full : (BoundedQueue.push ⟨[4, 5], by decide⟩ 6 : Option (BoundedQueue 2)) = none := by
  -- >>> GAP g8 (gate): compute.
  rfl
  -- <<< GAP g8

/-- Kill: a queue of 2 holding two jobs is full. -/
theorem holds_ref : Full (⟨[1, 2], by decide⟩ : BoundedQueue 2) := by
  -- >>> GAP g9 (gate): by your definition.
  rfl
  -- <<< GAP g9

/-- Kill: a queue of 2 holding one job is not full. -/
theorem kills_m1 : ¬ Full (⟨[1], by decide⟩ : BoundedQueue 2) := by
  -- >>> GAP g10 (gate): by your definition.
  unfold Full
  decide
  -- <<< GAP g10

/-- Kill: an empty queue of 3 is not full. -/
theorem kills_m2 : ¬ Full (⟨[], by decide⟩ : BoundedQueue 3) := by
  -- >>> GAP g11 (gate): by your definition.
  unfold Full
  decide
  -- <<< GAP g11

/-- A queue whose jobs fill every slot is full. -/
theorem full_of_length {cap : Nat} (q : BoundedQueue cap) (h : q.items.length = cap) : Full q := by
  -- >>> GAP g12 (gate): by your definition.
  exact h
  -- <<< GAP g12

/-- A queue with a free slot is not full. -/
theorem not_full_of_lt {cap : Nat} (q : BoundedQueue cap) (h : q.items.length < cap) :
    ¬ Full q := by
  -- >>> GAP g13 (gate): by your definition.
  unfold Full
  omega
  -- <<< GAP g13

/-- `push` refuses a job when the queue is full. -/
theorem push_of_full {cap : Nat} (q : BoundedQueue cap) (job : Nat) (h : Full q) :
    q.push job = none := by
  -- >>> GAP g14 (gate): use what `Full` says.
  unfold Full at h
  unfold BoundedQueue.push
  simp
  omega
  -- <<< GAP g14

end JobQueue
