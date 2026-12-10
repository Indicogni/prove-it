-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NandTable
`nand a b` is "not (a and b)". What is its table on the four pairs of `Bool` values, and what do
the two sides of associativity give on the triple `true`, `true`, `false`?
-/
namespace NandTable

/-- "Not both": `!` is "not" and `&&` is "and". -/
def nand (a b : Bool) : Bool := !(a && b)

/-- info: (false, true, true, true) -/
#guard_msgs in
#eval (nand true true, nand true false, nand false true, nand false false)

/-- info: (true, false) -/
#guard_msgs in
#eval (nand (nand true true) false, nand true (nand true false))

end NandTable
