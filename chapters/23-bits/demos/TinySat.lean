-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TinySat
Lesson 23-00: a small SAT problem. Four clauses over three yes-or-no variables `p`, `q` and `r`,
written as a `Bool` function that is `true` when all four clauses hold. Is there an assignment
that makes it `true`? The list evaluates the function on all eight assignments, in the order
`(false, false, false)`, `(false, false, true)`, …, `(true, true, true)`. The second function
drops the last clause.
-/
namespace TinySat

/-- Clauses `p ∨ q`, `¬p ∨ r`, `¬q ∨ r` and `¬r`, joined by "and". -/
def clauses (p q r : Bool) : Bool := (p || q) && (!p || r) && (!q || r) && !r

/-- The first three clauses only. -/
def threeClauses (p q r : Bool) : Bool := (p || q) && (!p || r) && (!q || r)

/-- info: [false, false, false, false, false, false, false, false] -/
#guard_msgs in
#eval [clauses false false false, clauses false false true, clauses false true false,
  clauses false true true, clauses true false false, clauses true false true,
  clauses true true false, clauses true true true]

/-- info: [false, false, false, true, false, true, false, true] -/
#guard_msgs in
#eval [threeClauses false false false, threeClauses false false true, threeClauses false true false,
  threeClauses false true true, threeClauses true false false, threeClauses true false true,
  threeClauses true true false, threeClauses true true true]

end TinySat
