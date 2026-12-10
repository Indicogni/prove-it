-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhichSideComputes
Lesson 40-01. Four equations about `+` on `Nat`, each true for every `n` and `m`. Two are the
lengths a recursion on the first vector produces when the length is written `n + m`; two are the
lengths it produces when the length is written `m + n`. Which ones does `rfl` prove, that is, which
sides compute to the same term? And does `omega` prove the ones `rfl` refuses?
-/
namespace WhichSideComputes

/-! ## The length written `m + n`: the empty case and the `cons` case -/

example (m : Nat) : m + 0 = m := by rfl

example (n m : Nat) : m + (n + 1) = (m + n) + 1 := by rfl

/-! ## The length written `n + m`: the same two cases -/

/--
error: Tactic `rfl` failed: The left-hand side
  0 + m
is not definitionally equal to the right-hand side
  m

m : Nat
⊢ 0 + m = m
-/
#guard_msgs in
example (m : Nat) : 0 + m = m := by rfl

/--
error: Tactic `rfl` failed: The left-hand side
  n + 1 + m
is not definitionally equal to the right-hand side
  n + m + 1

n m : Nat
⊢ n + 1 + m = n + m + 1
-/
#guard_msgs in
example (n m : Nat) : n + 1 + m = (n + m) + 1 := by rfl

/-! ## True all the same -/

example (m : Nat) : 0 + m = m := by omega

example (n m : Nat) : n + 1 + m = (n + m) + 1 := by omega

end WhichSideComputes
