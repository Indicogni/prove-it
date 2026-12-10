-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TreeHelpers
Lesson 41-02: besides the recursor `Tree.rec`, one `inductive` declaration gives `Tree` a set of
helpers. What does each one take, and which of them are themselves written with `Tree.rec`? At
the end, `size._f`, the body Lean made from a `match`: what does it receive besides the tree?
-/
namespace TreeHelpers

/-- Binary trees with no data: a leaf, or a node with two subtrees. -/
inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree

/--
info: @Tree.casesOn : {motive : Tree → Sort u_1} →
  (t : Tree) → motive Tree.leaf → ((a a_1 : Tree) → motive (a.node a_1)) → motive t
-/
#guard_msgs in
#check @Tree.casesOn

/--
info: @Tree.recOn : {motive : Tree → Sort u_1} →
  (t : Tree) → motive Tree.leaf → ((a a_1 : Tree) → motive a → motive a_1 → motive (a.node a_1)) → motive t
-/
#guard_msgs in
#check @Tree.recOn

/-- info: @Tree.below : {motive : Tree → Sort u_1} → Tree → Sort (max 1 u_1) -/
#guard_msgs in
#check @Tree.below

/--
info: @Tree.brecOn : {motive : Tree → Sort u_1} → (t : Tree) → ((t : Tree) → Tree.below t → motive t) → motive t
-/
#guard_msgs in
#check @Tree.brecOn

/-- info: @Tree.noConfusion : {P : Sort u_1} → {t t' : Tree} → t = t' → Tree.noConfusionType P t t' -/
#guard_msgs in
#check @Tree.noConfusion

/--
info: TreeHelpers.Tree.node.injEq (a✝ a✝¹ a✝² a✝³ : Tree) : (a✝.node a✝¹ = a✝².node a✝³) = (a✝ = a✝² ∧ a✝¹ = a✝³)
-/
#guard_msgs in
#check Tree.node.injEq

/--
info: @[reducible] def TreeHelpers.Tree.casesOn.{u} : {motive : Tree → Sort u} →
  (t : Tree) → motive Tree.leaf → ((a a_1 : Tree) → motive (a.node a_1)) → motive t :=
fun {motive} t leaf node => Tree.rec leaf (fun a a_1 a_ih a_ih_1 => node a a_1) t
-/
#guard_msgs in
#print Tree.casesOn

/--
info: @[reducible] protected def TreeHelpers.Tree.below.{u} : {motive : Tree → Sort u} → Tree → Sort (max 1 u) :=
fun {motive} t => Tree.rec PUnit (fun a a_1 a_ih a_ih_1 => (motive a ×' a_ih) ×' motive a_1 ×' a_ih_1) t
-/
#guard_msgs in
#print Tree.below

/-- The number of leaves and nodes, by pattern matching. -/
def size : Tree → Nat
  | Tree.leaf => 1
  | Tree.node l r => size l + size r + 1

/--
info: @[reducible] def TreeHelpers.size._f : (x : Tree) → Tree.below x → Nat :=
fun x f =>
  (match (motive := (x : Tree) → Tree.below x → Nat) x with
    | Tree.leaf => fun x => 1
    | l.node r => fun x => x.1.1 + x.2.1 + 1)
    f
-/
#guard_msgs in
#print size._f

end TreeHelpers
