-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SwapElab
A term elaborator: `swap% h` turns a proof `h` of `p ∧ q` into a proof of `q ∧ p`. It reads the
type of `h`, checks that it is a conjunction, and builds `And.intro h.2 h.1` with `mkAppM`. It
leaves out goals and tactics; lesson 44-03 adds them.
-/
namespace SwapElab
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

/-- The hook's statement, proved by the term `swap%` builds. -/
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=
  swap% h

/-- A conjunction behind a name. -/
def Both (p q : Prop) : Prop := p ∧ q

/-- `whnf` looks through `Both` to the conjunction it stands for. -/
theorem both_swap (p q : Prop) (h : Both p q) : q ∧ p :=
  swap% h

end SwapElab
