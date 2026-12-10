-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SwapElabRefuses
`swap%` from `examples/SwapElab.lean`, handed a proof of an "or". What does a user of the
elaborator see, and who wrote that message?
-/
namespace SwapElabRefuses
open Lean Meta Elab Term

/-- `swap% h`: from a proof of `p ∧ q`, a proof of `q ∧ p`. -/
elab "swap% " h:term:max : term => do
  let h ← elabTerm h none
  let t ← whnf (← inferType h)
  if t.isAppOfArity ``And 2 then
    let hp ← mkAppM ``And.left #[h]
    let hq ← mkAppM ``And.right #[h]
    mkAppM ``And.intro #[hq, hp]
  else
    throwError m!"swap%: expected a proof of a conjunction, got a proof of{indentExpr t}"

/--
error: swap%: expected a proof of a conjunction, got a proof of
  p ∨ q
-/
#guard_msgs in
example (p q : Prop) (h : p ∨ q) : q ∨ p :=
  swap% h

end SwapElabRefuses
