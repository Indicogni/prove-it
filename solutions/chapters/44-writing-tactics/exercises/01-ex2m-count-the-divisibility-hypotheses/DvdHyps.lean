-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# DvdHyps
Core 44-01-ex2m (math lens). Among the binders in front of a statement's conclusion, how many are
divisibility hypotheses, such as `h₁ : a ∣ b` in `Nat.dvd_trans`? A tactic that combines
divisibility facts starts by finding them. Hidden checks run your function on statements you have
not seen.
-/
namespace DvdHyps
open Lean Meta Elab Tactic

/-- The number of leading binders of `e` whose type is a divisibility `x ∣ y`, that is, an
application of `Dvd.dvd` to all of its arguments. Binders of type `Nat`, and anything in the
conclusion, do not count. -/
def dvdHyps (e : Expr) : Nat :=
  -- >>> GAP s1 (core): the number of leading binders whose type is a divisibility.
  match e with
  | Expr.forallE _ t b _ => (if t.isAppOfArity ``Dvd.dvd 4 then 1 else 0) + dvdHyps b
  | _ => 0
  -- <<< GAP s1

end DvdHyps
