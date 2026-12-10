-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RowSpec.Hidden
open RowSpec

/-- `p → q`: false in the row `p := true, q := false` only. -/
def impF : Formula := Formula.imp (Formula.atom 0) (Formula.atom 1)

/-- `p ∧ q → r`: false in one row of eight. -/
def andImpF : Formula := Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1)) (Formula.atom 2)

/-- Peirce's law, true in every row. -/
def peirceF : Formula :=
  Formula.imp (Formula.imp (Formula.imp (Formula.atom 0) (Formula.atom 1)) (Formula.atom 0))
    (Formula.atom 0)

/-- Numbers of atoms and formulas every statement is decided on: tautologies, formulas false in one
row whose reversal is a row where they hold, a formula false in every row, a formula with fewer
atoms than the table, and the empty table. -/
def inputs : List (Nat × Formula) :=
  [(2, impF),
   (3, andImpF),
   (2, Formula.atom 1),
   (2, Formula.iff (Formula.atom 0) (Formula.atom 1)),
   (2, Formula.and (Formula.atom 0) (Formula.not (Formula.atom 0))),
   (1, Formula.or (Formula.atom 0) (Formula.not (Formula.atom 0))),
   (2, peirceF),
   (1, Formula.tru),
   (0, Formula.fls),
   (3, Formula.atom 0)]

-- @lesson 44-04
#guard falsifier 2 impF == some [true, false]

-- @lesson 44-04
#guard agentFalsifier 2 impF == some [false, true]

-- @lesson 44-04
#guard falsifier 2 peirceF == none

-- @lesson 44-04
#guard impF.evalB [false, true] == true

/-- The agent's function meets the first draft on a formula it was not shown with. -/
-- @lesson 45-03
theorem agent_length_three (v : List Bool) (h : agentFalsifier 3 andImpF = some v) : v.length = 3 :=
  agent_length 3 andImpF v h

end RowSpec.Hidden
