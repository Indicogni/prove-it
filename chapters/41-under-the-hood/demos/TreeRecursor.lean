-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TreeRecursor
Lesson 41-02: what one `inductive` declaration adds to the environment. `Tree` has two
constructors; Lean also generates a recursor, `Tree.rec`, with one rule per constructor, and
helpers built from it. Then `size`, written with pattern matching: what does the kernel see when
it reads `size`?
-/
namespace TreeRecursor

/-- Binary trees with no data: a leaf, or a node with two subtrees. -/
inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree

/--
info: TreeRecursor.Tree.rec.{u} {motive : Tree → Sort u} (leaf : motive Tree.leaf)
  (node : (a a_1 : Tree) → motive a → motive a_1 → motive (a.node a_1)) (t : Tree) : motive t
-/
#guard_msgs in
#check Tree.rec

/--
info: recursor TreeRecursor.Tree.rec.{u} {motive : Tree → Sort u} (leaf : motive Tree.leaf)
  (node : (a a_1 : Tree) → motive a → motive a_1 → motive (a.node a_1)) (t : Tree) : motive t
number of parameters: 0
number of motives: 1 (position 1)
number of minor premises: 2 (positions 2–3)
number of indices: 0
major premise position: 4
rules:
  Tree.rec leaf node Tree.leaf
    ==> leaf
  Tree.rec leaf node (a✝¹.node a✝)
    ==> node a✝¹ a✝ (Tree.rec leaf node a✝¹) (Tree.rec leaf node a✝)
-/
#guard_msgs in
#print Tree.rec

/-- The number of leaves and nodes. -/
def size : Tree → Nat
  | .leaf => 1
  | .node l r => size l + size r + 1

/--
info: def TreeRecursor.size : Tree → Nat :=
fun x => Tree.brecOn x size._f
-/
#guard_msgs in
#print size

/-- info: TreeRecursor.size.eq_2 (l r : Tree) : size (l.node r) = size l + size r + 1 -/
#guard_msgs in
#check size.eq_2

/-- The kernel computes `size` on a concrete tree by the recursor's rules. -/
theorem size_three : size (.node .leaf .leaf) = 3 := rfl

/-- info: 'TreeRecursor.size_three' does not depend on any axioms -/
#guard_msgs in
#print axioms size_three

/--
info: Nat.rec.{u} {motive : Nat → Sort u} (zero : motive Nat.zero) (succ : (n : Nat) → motive n → motive n.succ) (t : Nat) :
  motive t
-/
#guard_msgs in
#check Nat.rec

end TreeRecursor
