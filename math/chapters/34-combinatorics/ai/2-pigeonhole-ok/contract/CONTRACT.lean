-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CONTRACT
The contract a team handed to an assistant for AI item 34-ai2. A batch of six jobs is spread over
five shards by job id: job `i` (for `i` from 0 to 5) has id `a i`, and goes to shard `a i % 5`.
The claim: some two different jobs of the batch land on the same shard, whatever the ids. The
assistant writes the proof. It may not change the statement.
-/
namespace ShardContract

/-- Among six jobs spread over five shards by id, two different jobs share a shard. -/
theorem six_jobs_share_a_shard (a : ℕ → ℕ) :
    ∃ i ∈ Finset.range 6, ∃ j ∈ Finset.range 6, i ≠ j ∧ a i % 5 = a j % 5 := sorry

end ShardContract
