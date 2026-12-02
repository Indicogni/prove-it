-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ResidueCases
The five remainders after division by 5, as a type with five constructors and nothing else. How
does Lean print one of its values? And what does Lean do with a `match` that lists four of the
five constructors?
-/
namespace ResidueCases

/-- The five remainders after division by 5, one constructor each, and no other value. -/
inductive Mod5 where
  | r0
  | r1
  | r2
  | r3
  | r4

/-- info: ResidueCases.Mod5.r2 -/
#guard_msgs in
#eval Mod5.r2

/--
error: Missing cases:
Mod5.r4
-/
#guard_msgs in
def double (a : Mod5) : Mod5 :=
  match a with
  | Mod5.r0 => Mod5.r0
  | Mod5.r1 => Mod5.r2
  | Mod5.r2 => Mod5.r4
  | Mod5.r3 => Mod5.r1

end ResidueCases
