-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PeakLoad
Warm-up 20-01-ex1. A monitor samples a web service once a second and records the requests per
second it served. `peakLoad` should return the highest sample, or 0 when there is none. The loop
is supplied; you write the one line it runs on each pass.
-/
namespace PeakLoad

-- To try your answer, add a line such as
--   #eval peakLoad #[3, 9, 4]
-- below `peakLoad`, and read Lean's answer beside it in the editor. Delete that line before you run
-- `./prove check`: it refuses edits outside the GAPs.

/-- The highest requests-per-second sample in `samples`, or 0 when the array is empty. `best`
is the loop's state. What must one pass do with `x` so that `best` is the largest sample seen so
far when the pass ends? -/
def peakLoad (samples : Array Nat) : Nat := Id.run do
  let mut best := 0
  for x in samples do
    -- >>> GAP g1 (warm-up): after this pass, best is the largest sample seen so far
    if x > best then best := x
    -- <<< GAP g1
  return best

end PeakLoad
