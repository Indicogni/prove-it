-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EmHook
The chapter hook. Excluded middle, `p ∨ ¬p` for every proposition `p`, is a theorem in Lean's
library, not an axiom. What does its axiom list say, and why would a statement about truth and
falsity need an axiom that picks elements out of types?
-/
namespace EmHook

/-- info: Classical.em (p : Prop) : p ∨ ¬p -/
#guard_msgs in
#check Classical.em

/-- info: 'Classical.em' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Classical.em

end EmHook
