-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NestedInduction
A tree whose node holds a list of children, the shape of a folder tree or a JSON value. Each
child sits inside a `List`, not directly in a field of type `Rose`. What does `induction` say
about such a type, and does `cases` still work?
-/
namespace NestedInduction

/-- A node with a value and a list of children (a "rose tree"). -/
inductive Rose where
  | node (v : Nat) (kids : List Rose)

mutual
/-- The number of nodes: this node, plus the nodes of every child. -/
def Rose.size : Rose → Nat
  | Rose.node _ kids => sizeAll kids + 1
/-- The number of nodes in a list of trees. -/
def sizeAll : List Rose → Nat
  | [] => 0
  | k :: ks => k.size + sizeAll ks
end

/--
error: The `induction` tactic does not support the type `NestedInduction.Rose` because it is a nested inductive type

Hint: Consider using the `cases` tactic instead
-/
#guard_msgs in
theorem size_pos (t : Rose) : 0 < t.size := by
  induction t with
  | node v kids ih => sorry

theorem size_pos' (t : Rose) : 0 < t.size := by
  cases t with
  | node v kids =>
    rw [Rose.size]
    omega

end NestedInduction
