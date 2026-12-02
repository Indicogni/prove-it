-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ShardAudit
AI item 34-ai2. Six jobs are spread over five shards by job id: job `i` has id `a i` and goes to
shard `a i % 5`. The assistant's theorem, "two different jobs share a shard", is copied below
unchanged from `output/Proof.lean.txt`, at the end of the file, outside the GAP regions. Above it,
the same statement under a new name is yours to prove, and one more theorem asks whether five jobs
would be enough. The file says nothing about which two jobs collide, or how a real scheduler picks
shards.
-/
namespace ShardAudit

/-- The contract's statement under a new name, for your own proof. -/
theorem six_jobs_share_a_shard_mine (a : ℕ → ℕ) :
    ∃ i ∈ Finset.range 6, ∃ j ∈ Finset.range 6, i ≠ j ∧ a i % 5 = a j % 5 := by
  -- >>> GAP g1 (ai): the contract's statement, in your own proof.
  obtain ⟨i, hi, j, hj, hne, h⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to
    (s := Finset.range 6) (t := Finset.range 5) (f := fun i => a i % 5)
    (by rw [Finset.card_range, Finset.card_range]; norm_num)
    (by
      intro i _
      simp only [Finset.coe_range, Set.mem_Iio]
      exact Nat.mod_lt _ (by norm_num))
  exact ⟨i, hi, j, hj, hne, h⟩
  -- <<< GAP g1

/-- Kill: five jobs are not enough. For some choice of five ids, no two of the five jobs share a
shard, so the claim with `Finset.range 5` in place of `Finset.range 6` is false. -/
theorem kills_five_jobs :
    ¬ ∀ a : ℕ → ℕ, ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ a i % 5 = a j % 5 := by
  -- >>> GAP g2 (ai): choose the ids, then show that no two of the five jobs share a shard.
  intro h
  obtain ⟨i, hi, j, hj, hne, hij⟩ := h (fun i => i)
  rw [Finset.mem_range] at hi hj
  omega
  -- <<< GAP g2

/-- The assistant's theorem and proof, as delivered. It sits outside the GAP regions, so you
cannot edit it, and below them, so your own proofs cannot call it; `./prove axioms` reports what
it depends on. -/
theorem six_jobs_share_a_shard (a : ℕ → ℕ) :
    ∃ i ∈ Finset.range 6, ∃ j ∈ Finset.range 6, i ≠ j ∧ a i % 5 = a j % 5 := by
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 5)
    (f := fun i => a i % 5)
  · rw [Finset.card_range, Finset.card_range]
    norm_num
  · intro i _
    rw [Finset.mem_coe, Finset.mem_range]
    exact Nat.mod_lt _ (by norm_num)

end ShardAudit
