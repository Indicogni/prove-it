-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TripleSimproc.Hidden

-- @lesson 44-05
/-- The smallest numeral. -/
theorem triple_zero : triple 0 = 0 := by
  simp only [reduceTriple]

-- @lesson 44-05
/-- A numeral the file does not use. -/
theorem triple_13 : triple 13 = 39 := by
  simp only [reduceTriple]

-- @lesson 44-05
/-- A larger numeral. -/
theorem triple_100 : triple 100 = 300 := by
  simp only [reduceTriple]

-- @lesson 44-05
/-- A `triple` inside a `triple`: the inner one first, then the outer one. -/
theorem triple_triple : triple (triple 2) = 18 := by
  simp only [reduceTriple]

-- @lesson 44-05
/-- After a rewrite puts a numeral in place, the simproc applies. -/
theorem triple_of_eq (n : Nat) (h : n = 4) : triple n = 12 := by
  simp only [h, reduceTriple]

-- @lesson 44-05
/-- On a variable the simproc must leave `triple n` alone; a wrong step here is refused by the kernel. -/
theorem triple_var (n : Nat) : triple n = triple n + 0 := by
  simp only [reduceTriple, Nat.add_zero]

end TripleSimproc.Hidden
