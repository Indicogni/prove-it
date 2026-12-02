-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DedupeJobs.Hidden
open DedupeJobs

/-- Witness: `dedupe_complete` applied to a queue with two jobs that share id 7. -/
-- @lesson 20-02
theorem dedupe_complete_witness : ∃ k ∈ dedupe [⟨7, 0⟩, ⟨7, 3⟩], k.id = 7 :=
  dedupe_complete [⟨7, 0⟩, ⟨7, 3⟩] ⟨7, 0⟩ List.mem_cons_self

/-- The fixed statement, used at any queue: every job has a job with its id after `dedupe`. -/
-- @lesson 20-02
theorem dedupe_keeps_every_id (js : List Job) (j : Job) (h : j ∈ js) :
    ∃ k ∈ dedupe js, k.id = j.id :=
  dedupe_complete js j h

-- `dedupe` keeps the last copy of each id.
-- @lesson 20-02
#guard (dedupe [⟨7, 0⟩, ⟨9, 1⟩, ⟨7, 3⟩]).map (fun j => (j.id, j.attempts)) == [(9, 1), (7, 3)]

end DedupeJobs.Hidden
