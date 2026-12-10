-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FoldTrace
The reply's `best` is `xs.foldr max 0`. What does the fold compute on the board `[3, 7, 5]`, and
what does it compute step by step?
-/
namespace FoldTrace

/-- info: 7 -/
#guard_msgs in
#eval [3, 7, 5].foldr max 0

/-- info: 7 -/
#guard_msgs in
#eval max 3 (max 7 (max 5 0))

/-- info: 5 -/
#guard_msgs in
#eval max 5 0

/-- info: 7 -/
#guard_msgs in
#eval max 7 5

end FoldTrace
