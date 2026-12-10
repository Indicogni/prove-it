-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SwapNoWhnf
`swap%` from `examples/SwapElab.lean` with one change: it reads the type of its argument with
`inferType` alone, without `whnf`. Which of the two theorems of the example still elaborates?
-/
namespace SwapNoWhnf
open Lean Meta Elab Term

/-- `swap% h`, reading the type of `h` as written. -/
elab "swap% " h:term:max : term => do
  let h ← elabTerm h none
  let t ← inferType h
  if t.isAppOfArity ``And 2 then
    let hp ← mkAppM ``And.left #[h]
    let hq ← mkAppM ``And.right #[h]
    mkAppM ``And.intro #[hq, hp]
  else
    throwError m!"swap%: expected a proof of a conjunction, got a proof of{indentExpr t}"

/-- A conjunction written as one. -/
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=
  swap% h

/-- A conjunction behind a name. -/
def Both (p q : Prop) : Prop := p ∧ q

/--
error: swap%: expected a proof of a conjunction, got a proof of
  Both p q
-/
#guard_msgs in
example (p q : Prop) (h : Both p q) : q ∧ p :=
  swap% h

end SwapNoWhnf
