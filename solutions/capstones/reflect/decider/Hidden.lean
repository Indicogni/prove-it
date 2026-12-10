-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Decider.Hidden
open Decider

/-- `p → q`, false in one row of four. -/
def impF : Formula := Formula.imp (Formula.atom 0) (Formula.atom 1)

/-- `(p ↔ q) ↔ (q ↔ p)`, true in every row. -/
def iffCommF : Formula :=
  Formula.iff (Formula.iff (Formula.atom 0) (Formula.atom 1))
    (Formula.iff (Formula.atom 1) (Formula.atom 0))

/-- `p ∨ q → p`, false in one row of four. -/
def orLeftF : Formula := Formula.imp (Formula.or (Formula.atom 0) (Formula.atom 1)) (Formula.atom 0)

-- @lesson 44-04
#guard Formula.evalB [true, false] impF == false

-- @lesson 44-04
#guard Formula.evalB [false, false] impF == true

-- @lesson 44-04
#guard Formula.evalB [true] (Formula.not (Formula.atom 0)) == false

-- @lesson 44-04
#guard Formula.evalB [false, true] (Formula.iff (Formula.atom 0) (Formula.atom 1)) == false

-- @lesson 44-04
#guard Formula.evalB [false, false] (Formula.iff (Formula.atom 0) (Formula.atom 1)) == true

-- @lesson 44-04
#guard Formula.evalB [] (Formula.atom 3) == false

-- @lesson 44-04
#guard Formula.evalB [] (Formula.and Formula.tru (Formula.not Formula.fls)) == true

-- @lesson 44-04
#guard iffCommF.taut 2 == true

-- @lesson 44-04
#guard impF.taut 2 == false

-- @lesson 44-04
#guard orLeftF.taut 2 == false

-- @lesson 44-04
#guard (Formula.atom 2).taut 3 == false

-- @lesson 44-04
#guard (Formula.not (Formula.atom 1)).taut 2 == false

-- @lesson 44-04
#guard (Formula.or (Formula.atom 0) (Formula.not (Formula.atom 0))).taut 3 == true

/-- `sound` at a formula the file never uses, with three propositions. -/
-- @lesson 44-04
theorem iff_comm_by_sound (p q r : Prop) : (p ↔ q) ↔ (q ↔ p) :=
  sound [p, q, r] iffCommF rfl

/-- `complete` at a formula the file never uses. -/
-- @lesson 44-04
theorem iff_comm_complete : iffCommF.taut 2 = true :=
  complete 2 iffCommF fun v hv => by
    match v, hv with
    | [a, b], _ => cases a <;> cases b <;> rfl

end Decider.Hidden
