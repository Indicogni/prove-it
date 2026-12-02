-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# HashBuckets
Lesson 34-03's code example: a hash table with four buckets, numbered 0 to 3, and five keys,
numbered 0 to 4. `bucket k` is the bucket key `k` goes to. Do two keys always share a bucket,
whatever the hash function is? The theorem is about bucket numbers; it says nothing about how
long a lookup takes.
-/
namespace HashBuckets

/-- Five keys, four buckets: two different keys land in the same bucket. -/
theorem bucket_collision (bucket : ℕ → ℕ) (hb : ∀ k, bucket k < 4) :
    ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ bucket i = bucket j := by
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 4) -- @at h1
  · rw [Finset.card_range, Finset.card_range] -- @at h2
    norm_num -- @at h3
  · intro k _ -- @at h4
    rw [Finset.mem_coe, Finset.mem_range] -- @at h5
    exact hb k -- @at h6

end HashBuckets
