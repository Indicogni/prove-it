-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ModCastFin
Lesson 21-03. Two ring-buffer slots `a` and `b` have the same number: `h : ↑a = ↑b`. The goal is
`a = b`. `exact_mod_cast` moves casts for a living. Does it see that the two statements say the
same thing? And what do `Fin.ext` and `Fin.val_inj` do with `h`?
-/
namespace ModCastFin

/--
error: mod_cast has type
  ↑a = ↑b
but is expected to have type
  a = b
-/
#guard_msgs in
theorem same_slot_cast (cap : Nat) (a b : Fin cap) (h : (a : Nat) = (b : Nat)) : a = b := by
  exact_mod_cast h

theorem same_slot_ext (cap : Nat) (a b : Fin cap) (h : (a : Nat) = (b : Nat)) : a = b :=
  Fin.ext h

theorem same_slot_inj (cap : Nat) (a b : Fin cap) (h : (a : Nat) = (b : Nat)) : a = b :=
  Fin.val_inj.mp h

end ModCastFin
