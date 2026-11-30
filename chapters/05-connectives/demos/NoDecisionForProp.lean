-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoDecisionForProp
For a `:::deeper` fold in lesson 05-06. A proof may split on any proposition with excluded
middle, but a program cannot branch on one: `if p then … else …` needs a decision procedure
(a `Decidable p` instance, chapter 03), and an arbitrary `p : Prop` has none. With
`open Classical` the definition elaborates, but Lean refuses to compile it, because the
classical choice it now depends on cannot run. Chapters 32 and 41 return to this. The sidecar
expects the first error; the generated output shows both.
-/
namespace NoDecisionForProp

def branchOn (p : Prop) : Bool := if p then true else false

open Classical in
def branchOnClassical (p : Prop) : Bool := if p then true else false

end NoDecisionForProp
