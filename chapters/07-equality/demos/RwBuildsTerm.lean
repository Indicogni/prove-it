-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwBuildsTerm
`rw` edits a goal, but a proof is a term. Which term does one rewrite leave behind? `#print`
shows the proof of a one-line rewrite, so you can see the library constants it is made of.
-/
namespace RwBuildsTerm

theorem add_one_both (a b : Nat) (h : a = b) : a + 1 = b + 1 := by
  rw [h]

/--
info: theorem RwBuildsTerm.add_one_both : ∀ (a b : Nat), a = b → a + 1 = b + 1 :=
fun a b h => Eq.mpr (id (congrArg (fun _a => _a + 1 = b + 1) h)) (Eq.refl (b + 1))
-/
#guard_msgs in
#print add_one_both

end RwBuildsTerm
