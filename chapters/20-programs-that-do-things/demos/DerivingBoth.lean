-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DerivingBoth
A common fix for the missing lemma: keep `deriving BEq` and add `DecidableEq` beside it. Now
the type has two ways to compare. Which one does `==` use, and does `LawfulBEq` hold for it?
When two instances fit, which one does instance search try first?
-/
namespace DerivingBoth

structure UserId where
  n : Nat
  deriving BEq, DecidableEq, Repr

/-- info: instBEqUserId -/
#guard_msgs in
#synth BEq UserId

/--
error: failed to synthesize
  LawfulBEq UserId

Hint: Additional diagnostic information may be available using the
`set_option diagnostics true` command.
-/
#guard_msgs (whitespace := lax) in
#synth LawfulBEq UserId

/-- A third id type: `DecidableEq` derived, and a hand-written `==` declared with low priority. -/
structure TicketId where
  n : Nat
  deriving DecidableEq, Repr

instance (priority := low) : BEq TicketId where
  beq a b := a.n == b.n

/-- info: instBEqOfDecidableEq -/
#guard_msgs in
#synth BEq TicketId

end DerivingBoth
