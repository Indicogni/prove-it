-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhichWayItGrouped
Read-the-proof-state item for lesson 43-02. Read the goals and outputs of
`chapters/43-macros/demos/GroupingStates.lean` first: the operator `==>` declared
right-associative in one section and left-associative in the other. Then prove, without the
operator, that the two groupings of one chain are different Booleans.
-/
namespace WhichWayItGrouped

/-- Boolean implication: `false` only when `a` is `true` and `b` is `false`. -/
def implies (a b : Bool) : Bool := !a || b

/-- The left grouping and the right grouping of `false ==> false ==> false` differ. -/
theorem groupings_differ :
    implies (implies false false) false ≠ implies false (implies false false) := by
  -- >>> GAP g1 (read-state): prove that the two groupings give different values.
  sorry -- GAP
  -- <<< GAP g1

end WhichWayItGrouped
