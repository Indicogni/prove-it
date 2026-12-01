-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RoseFlatten
A tree whose node holds a value and a list of children, the shape of a folder tree, a syntax tree
or a JSON value. `flatten` lists every value, the node's own first. The claim: the flat list is as
long as the tree has nodes. `induction` refuses this type (lesson 08-03), so the proof is written
the way `flatten` is: two theorems that call each other, one for a tree and one for a list of
trees. The file says nothing about real folders or JSON parsers.
-/
namespace RoseFlatten

/-- A node with a value and a list of children (a "rose tree"). -/
inductive Rose where
  | node (v : Nat) (kids : List Rose)

/-- The length of a list, counted one element at a time. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Join two lists: the elements of the first, then the elements of the second. -/
def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: rest, ys => x :: append rest ys

mutual
/-- The number of nodes: this node, plus the nodes of every child. -/
def Rose.size : Rose → Nat
  | Rose.node _ kids => sizeAll kids + 1
/-- The number of nodes in a list of trees. -/
def sizeAll : List Rose → Nat
  | [] => 0
  | k :: ks => k.size + sizeAll ks
end

mutual
/-- Every value of the tree, the node's own value first. -/
def flatten : Rose → List Nat
  | Rose.node v kids => v :: flattenAll kids
/-- Every value of a list of trees, one tree after another. -/
def flattenAll : List Rose → List Nat
  | [] => []
  | k :: ks => append (flatten k) (flattenAll ks)
end

/-- The length of a joined list is the sum of the two lengths. -/
theorem length_append {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with -- @at a0 -- @safe
  | nil =>
    rw [append, length] -- @at a1 -- @safe
    omega -- @at a2 -- @safe
  | cons x rest ih =>
    rw [append, length, length, ih] -- @at a3 -- @safe
    omega -- @at a4 -- @safe

mutual
/-- The flat list of a tree is as long as the tree has nodes. It calls `length_flattenAll` on the
list of children, as `flatten` calls `flattenAll`. -/
theorem length_flatten : (t : Rose) → length (flatten t) = t.size
  | Rose.node v kids => by
    rw [flatten, length, Rose.size, length_flattenAll kids] -- @at r1 -- @safe
/-- The flat list of a list of trees is as long as the trees have nodes together. It calls
`length_flatten` on the first tree and itself on the rest. -/
theorem length_flattenAll : (ks : List Rose) → length (flattenAll ks) = sizeAll ks
  | [] => by rfl -- @at r2 -- @safe
  | k :: ks => by
    rw [flattenAll, sizeAll, length_append] -- @at r3 -- @safe
    rw [length_flatten k, length_flattenAll ks] -- @at r4 -- @safe
end

end RoseFlatten
