-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SharedCopy
A histogram of response codes lives in an array of counters, one bucket per code class.
`bumpBucket` adds one to bucket `i` with `Array.modify`. The library function
`dbgTraceIfShared` prints a message when the array it is given is shared, that is, when some
other part of the program still holds it; then the update must copy the array before it writes.
`bumpTwice` uses each array once. `keepOld` keeps the old histogram and the new one. Which run
copies?
-/
namespace SharedCopy

def bumpBucket (hist : Array Nat) (i : Nat) : Array Nat :=
  (dbgTraceIfShared "copied" hist).modify i (· + 1)

def bumpTwice (n : Nat) : Array Nat :=
  let hist := Array.replicate n 0
  bumpBucket (bumpBucket hist 1) 1

def keepOld (n : Nat) : Array Nat × Array Nat :=
  let hist := Array.replicate n 0
  (hist, bumpBucket hist 1)

/-- info: #[0, 2, 0, 0] -/
#guard_msgs in
#eval bumpTwice 4

/--
info: shared RC copied
---
info: (#[0, 0, 0, 0], #[0, 1, 0, 0])
-/
#guard_msgs in
#eval keepOld 4

end SharedCopy
