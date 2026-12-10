-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# MpElab
Core exercise (code lens) for lesson 44-02. A proof `h` of an implication and a proof `a` of its
premise give a proof of its conclusion: `h a`. Can an elaborator check that `a` fits before it
builds `h a`, and say what went wrong when it does not?
-/
namespace MpElab
open Lean Meta Elab Term

/-- An implication behind a name, as a configuration rule might be written. -/
def Implies (p q : Prop) : Prop := p → q

-- >>> GAP s1 (core): the term elaborator `mp% h a`: check that `h` proves an implication and that `a` proves its premise, then return `h a`.
macro "mp% " h:term:max a:term:max : term => `($h $a)
-- <<< GAP s1

/-- A plain implication. -/
theorem use_arrow (p q : Prop) (h : p → q) (hp : p) : q :=
  mp% h hp

/-- An implication behind a name. -/
theorem use_implies (p q : Prop) (h : Implies p q) (hp : p) : q :=
  mp% h hp

end MpElab
