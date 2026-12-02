-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BucketSizes
Warm-up item for lesson 20-03. A status histogram keeps one counter per class of status code.
Counting a response and adding a bucket should never lose a bucket. The library already proves
both facts about `Array`; your job is to find them and name them.
-/
namespace BucketSizes

/-- Count one more response in bucket `i`. An index past the end changes nothing. -/
def bumpBucket (hist : Array Nat) (i : Nat) : Array Nat :=
  hist.modify i (· + 1)

/-- Add one empty bucket at the end. -/
def addBucket (hist : Array Nat) : Array Nat :=
  hist.push 0

/-- Counting a response keeps the number of buckets. -/
theorem bumpBucket_size (hist : Array Nat) (i : Nat) : (bumpBucket hist i).size = hist.size := by
  -- >>> GAP g1 (warm-up): open bumpBucket, then name the library fact about the size of a modify.
  unfold bumpBucket
  exact Array.size_modify
  -- <<< GAP g1

/-- Adding a bucket adds exactly one. -/
theorem addBucket_size (hist : Array Nat) : (addBucket hist).size = hist.size + 1 := by
  -- >>> GAP g2 (warm-up): the same search for the size of a push; its value argument is explicit.
  unfold addBucket
  exact Array.size_push 0
  -- <<< GAP g2

end BucketSizes
