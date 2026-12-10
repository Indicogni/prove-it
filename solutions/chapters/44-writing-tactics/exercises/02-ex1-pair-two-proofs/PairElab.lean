-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# PairElab
Warm-up for lesson 44-02. You have a proof of `p` and a proof of `q`. How does a term elaborator
turn the two into one proof of `p ∧ q`, and which function checks that the pieces fit?
-/
namespace PairElab
open Lean Meta Elab Term

-- >>> GAP s1 (warm-up): the term elaborator `pair% a b`: elaborate both arguments, return `And.intro a b`.
elab "pair% " a:term:max b:term:max : term => do
  let a ← elabTerm a none
  let b ← elabTerm b none
  mkAppM ``And.intro #[a, b]
-- <<< GAP s1

/-- Two proofs, one conjunction. -/
theorem both_hold (p q : Prop) (hp : p) (hq : q) : p ∧ q :=
  pair% hp hq

end PairElab
