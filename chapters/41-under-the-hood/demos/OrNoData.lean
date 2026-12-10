-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OrNoData
Lesson 41-02's second error, revisited in 41-04. A function that reads a proof of `p ∨ q` and
returns `true` for the left side and `false` for the right. Lean refuses. Which recursor does the
`match` need, and what does that recursor's motive allow?
-/
namespace OrNoData

def whichSide (p q : Prop) (h : p ∨ q) : Bool :=
  match h with
  | Or.inl _ => true
  | Or.inr _ => false

end OrNoData
