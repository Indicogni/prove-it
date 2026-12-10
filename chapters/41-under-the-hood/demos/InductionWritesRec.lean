-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InductionWritesRec
Lesson 41-02: a proof written with the `induction` tactic, and the term the tactic wrote. Where do
the names `ihl` and `ihr` end up? And on `Nat`, which function does `induction` apply?
-/
namespace InductionWritesRec

/-- Binary trees with no data: a leaf, or a node with two subtrees. -/
inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree

/-- Swap the two subtrees of every node, all the way down. -/
def mirror : Tree → Tree
  | Tree.leaf => Tree.leaf
  | Tree.node l r => Tree.node (mirror r) (mirror l)

/-- Mirroring twice gives the tree back. -/
theorem mirror_mirror (t : Tree) : mirror (mirror t) = t := by
  induction t with
  | leaf => rfl
  | node l r ihl ihr =>
    show Tree.node (mirror (mirror l)) (mirror (mirror r)) = Tree.node l r
    rw [ihl, ihr]

/--
info: theorem InductionWritesRec.mirror_mirror : ∀ (t : Tree), mirror (mirror t) = t :=
fun t =>
  Tree.rec (Eq.refl (mirror (mirror Tree.leaf)))
    (fun l r ihl ihr =>
      id
        (Eq.mpr (id (congrArg (fun _a => _a.node (mirror (mirror r)) = l.node r) ihl))
          (Eq.mpr (id (congrArg (fun _a => l.node _a = l.node r) ihr)) (Eq.refl (l.node r)))))
    t
-/
#guard_msgs in
#print mirror_mirror

/-- info: 'InductionWritesRec.mirror_mirror' does not depend on any axioms -/
#guard_msgs in
#print axioms mirror_mirror

/-- `0 + n = n` with the `induction` tactic on a number. -/
theorem zero_add_tac (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]

/--
info: theorem InductionWritesRec.zero_add_tac : ∀ (n : Nat), 0 + n = n :=
fun n =>
  Nat.recAux (Eq.refl (0 + 0))
    (fun k ih =>
      Eq.mpr (id (congrArg (fun _a => _a = k + 1) (Nat.add_succ 0 k)))
        (Eq.mpr (id (congrArg (fun _a => _a.succ = k + 1) ih)) (Eq.refl k.succ)))
    n
-/
#guard_msgs in
#print zero_add_tac

/--
info: @[reducible] protected def Nat.recAux.{u} : {motive : Nat → Sort u} →
  motive 0 → ((n : Nat) → motive n → motive (n + 1)) → (t : Nat) → motive t :=
fun {motive} zero succ t => Nat.rec zero succ t
-/
#guard_msgs in
#print Nat.recAux

end InductionWritesRec
