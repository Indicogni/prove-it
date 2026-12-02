-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PascalRows
The rows 0 to 6 of Pascal's triangle, computed by `Nat.choose`: row `n` lists `n.choose k` for
`k` from 0 to `n`. Lesson 34-05 builds its table from these values. Before you read row 6, predict
its middle entry from row 5.
-/
namespace PascalRows

/-- info: [1, 6, 15, 20, 15, 6, 1] -/
#guard_msgs in
#eval (List.range 7).map (Nat.choose 6)

-- One anchor per row, for the lesson's table.
#eval (List.range 1).map (Nat.choose 0) -- @at r0
#eval (List.range 2).map (Nat.choose 1) -- @at r1
#eval (List.range 3).map (Nat.choose 2) -- @at r2
#eval (List.range 4).map (Nat.choose 3) -- @at r3
#eval (List.range 5).map (Nat.choose 4) -- @at r4
#eval (List.range 6).map (Nat.choose 5) -- @at r5
#eval (List.range 7).map (Nat.choose 6) -- @at r6
-- Row sums, for the prediction "what does row n add up to?".
#eval ((List.range 5).map (Nat.choose 4)).sum -- @at sum4
#eval ((List.range 7).map (Nat.choose 6)).sum -- @at sum6

end PascalRows
