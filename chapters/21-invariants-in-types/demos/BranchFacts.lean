-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BranchFacts
Lesson 21-01. Both definitions leave the two branches of an `if` as holes `_`, so Lean prints
what each branch knows. The first `if` names its proof `h`; the second does not. What does each
branch of each `if` have in its context?
-/
namespace BranchFacts

/--
error: don't know how to synthesize placeholder
context:
fields : Array String
h : ¬2 < fields.size
⊢ String
---
error: don't know how to synthesize placeholder
context:
fields : Array String
h : 2 < fields.size
⊢ String
-/
#guard_msgs in
def namedHoles (fields : Array String) : String :=
  if h : 2 < fields.size then _ else _

/--
error: don't know how to synthesize placeholder for argument `e`
context:
fields : Array String
⊢ String
---
error: don't know how to synthesize placeholder for argument `t`
context:
fields : Array String
⊢ String
-/
#guard_msgs in
def plainHoles (fields : Array String) : String :=
  if 2 < fields.size then _ else _

end BranchFacts
