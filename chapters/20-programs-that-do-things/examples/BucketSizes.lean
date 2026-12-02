-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BucketSizes
A status histogram: an array of counters, where bucket `c / 100` counts the responses whose status
code is `c` (bucket 2 for the 2xx codes, bucket 5 for the 5xx codes). `bumpBucket` counts one more
response in a bucket; `addBucket` adds an empty bucket at the end. Neither should lose a bucket.
Which library facts say so, and how do you find them?
-/
namespace BucketSizes

/-- Count one more response in bucket `i`. An index past the end changes nothing. -/
def bumpBucket (hist : Array Nat) (i : Nat) : Array Nat :=
  hist.modify i (· + 1)

/-- Add one empty bucket at the end. -/
def addBucket (hist : Array Nat) : Array Nat :=
  hist.push 0

#eval bumpBucket #[0, 0, 0, 0, 0, 0] (503 / 100) -- @at h1

#eval bumpBucket #[0, 0, 3] 7 -- @at h3

#eval addBucket #[0, 4, 1] -- @at h2

/-- Bumping a bucket keeps the number of buckets. What does the goal show, and which move closes
it? -/
example (hist : Array Nat) (i : Nat) : (bumpBucket hist i).size = hist.size := by
  unfold bumpBucket -- @at p1
  exact Array.size_modify -- @at p2

end BucketSizes
