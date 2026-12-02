-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaWithoutField
Lesson 21-04, the read-the-state item. Every `Split` carries a proof that its two shares add up
to 10000, so its canary share is at most 10000. Here `omega` is asked for that bound with nothing
else in the context. Which numbers does `omega` see, and what does it know about them? Compare a
port, a subtype value, and a slot, a `Fin` value: does `omega` find their bounds without help?
-/
namespace OmegaWithoutField

/-- A traffic split between the stable and the canary version, in basis points. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  a ≥ 10001
where
 a := ↑s.canary
-/
#guard_msgs in
theorem canary_le_bare (s : Split) : s.canary ≤ 10000 := by
  omega

/-- A port's number is below 65536, so it is below 70000. Nothing but `p` is in the context. -/
theorem port_below (p : {n : Nat // n < 65536}) : p.val < 70000 := by
  omega

/-- A slot's number is below the buffer's size. Nothing but `cur` is in the context. -/
theorem slot_below (cap : Nat) (cur : Fin cap) : cur.val < cap := by
  omega

end OmegaWithoutField
