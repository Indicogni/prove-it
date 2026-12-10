-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-00-ex2m asks the learner to build `addRes d a b` as a pair: a
-- number and its proof of range. Lean's own `+` on `Fin d.1` computes the same residues, so no
-- locked theorem tells the two apart, and `names_used` is met by `a + ⟨b.val % d.1, Nat.mod_lt …⟩`.
-- This check opens `addRes` and compares it, at reducible transparency, with the pair: `Fin.add`
-- does not unfold there, so an `addRes` written with `Fin`'s `+` fails, while the pair passes in
-- either order of the sum and with any proof of range. `use_addRes_comm` applies the learner's
-- statement at every divisor and pair, so a narrower or weaker statement fails here.
namespace AddResidues.Hidden
open AddResidues

/-- Hidden check: `addRes d a b` is built as the pair of the remainder of the sum and its proof. -/
-- @lesson 40-00
theorem addRes_builds_pair (d : {d : Nat // 0 < d}) (a b : Fin d.1) :
    addRes d a b = ⟨(a.val + b.val) % d.1, Nat.mod_lt _ d.2⟩ ∨
      addRes d a b = ⟨(b.val + a.val) % d.1, Nat.mod_lt _ d.2⟩ := by
  first
  | (apply Or.inl; unfold addRes; with_reducible rfl)
  | (apply Or.inr; unfold addRes; with_reducible rfl)
  | (cases a; cases b; apply Or.inl; unfold addRes; with_reducible rfl)
  | (cases a; cases b; apply Or.inr; unfold addRes; with_reducible rfl)
  | fail "build `addRes d a b` as a pair `⟨number, proof⟩`: the number `(a.val + b.val) % d.1` and its proof from `Nat.mod_lt`, not Lean's own `+` on `Fin`"

/-- Hidden check: the learner's `OrderFree`, through `addRes_comm`, at every divisor and pair. -/
-- @lesson 40-00
theorem use_addRes_comm (d : {d : Nat // 0 < d}) (a b : Fin d.1) :
    (addRes d a b).val = (addRes d b a).val := by
  have H : OrderFree addRes := addRes_comm
  unfold OrderFree at H
  first
  | exact H d a b
  | exact (H d b a).symm
  | exact congrArg Fin.val (H d a b)
  | exact (congrArg Fin.val (H d b a)).symm
  | exact H a b
  | exact congrArg Fin.val (H a b)
  | fail "your statement `OrderFree` must say, for every divisor `d` and residues `a`, `b`, that `op d a b` and `op d b a` hold the same number"

end AddResidues.Hidden
