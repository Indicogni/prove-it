-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IfClassical
Lesson 10-02, the math lens. On paper, a definition by cases works for any statement `p`. In Lean,
`open Classical` (lesson 05-06) supplies a `Decidable p` instance for every `p`, and `noncomputable`
marks a definition that Lean will not compile. Can `#eval` run such a definition? Can `decide`?
-/
namespace IfClassical

open Classical in
/-- 1 when `p` holds, 0 when it does not, for any proposition `p`. -/
noncomputable def indicator (p : Prop) : Nat := if p then 1 else 0

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'indicator', which is 'noncomputable'
-/
#guard_msgs in
#eval indicator True

/--
error: Tactic `decide` failed to reduce
  @decide (indicator True = 1) (instDecidableEqNat (indicator True) 1)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat`, `Classical.propDecidable`, and `Nat.decEq`, reduction got stuck at
  (indicator True).beq 1
-/
#guard_msgs in
example : indicator True = 1 := by
  decide

end IfClassical
