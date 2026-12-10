-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PassAtK
A prover passes one attempt at some problem with chance `p`. With `k` independent attempts, the
problem counts as solved at pass@k unless every attempt fails, which happens with chance
`(1 - p) ^ k`. What are the two numbers for `p = 0.01` and `k = 1024`?
-/
namespace PassAtK

/-- The chance that one attempt passes. -/
def p : Float := 0.01

/-- The number of attempts. -/
def k : Float := 1024

/-- info: 0.000034 -/
#guard_msgs in
#eval (1 - p) ^ k

/-- info: 0.999966 -/
#guard_msgs in
#eval 1 - (1 - p) ^ k

end PassAtK
