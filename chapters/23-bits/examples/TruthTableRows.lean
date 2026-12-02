-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TruthTableRows
Lesson 23-00: a truth table, one row per line. `clauses` is the four clauses `p ∨ q`, `¬p ∨ r`,
`¬q ∨ r` and `¬r`, joined by "and"; `threeClauses` drops the last one. The rows run from all false
to all true, in the order of the binary numbers 000 to 111 (false is 0, true is 1). Predict each
value before you put the cursor on its line.
-/
namespace TruthTableRows

/-- The four clauses, joined by "and". -/
def clauses (p q r : Bool) : Bool := (p || q) && (!p || r) && (!q || r) && !r

/-- The first three clauses only. -/
def threeClauses (p q r : Bool) : Bool := (p || q) && (!p || r) && (!q || r)

#eval clauses false false false -- @at c0
#eval clauses false false true -- @at c1
#eval clauses false true false -- @at c2
#eval clauses false true true -- @at c3
#eval clauses true false false -- @at c4
#eval clauses true false true -- @at c5
#eval clauses true true false -- @at c6
#eval clauses true true true -- @at c7

#eval threeClauses false false false -- @at t0
#eval threeClauses false false true -- @at t1
#eval threeClauses false true false -- @at t2
#eval threeClauses false true true -- @at t3
#eval threeClauses true false false -- @at t4
#eval threeClauses true false true -- @at t5
#eval threeClauses true true false -- @at t6
#eval threeClauses true true true -- @at t7

end TruthTableRows
