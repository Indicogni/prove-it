-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MulLoop
Gate 08 twin: repeated addition computed two ways, and a tree that grows one leaf into a node.
The plain version adds on the way back from the recursion; the loop adds into an accumulator on
the way down. The file leaves out overflow: `Nat` has no largest value.
-/
namespace MulLoop

/-- `times b n` is `b` added to itself `n` times; `times b 0` is 0. -/
def times (b : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => times b n + b

/-- The loop version: add `b` to the accumulator `acc`, `n` times. -/
def timesAcc (b : Nat) : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => timesAcc b n (acc + b)

/-- A binary tree with a number at every node. -/
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- The number of leaves of a tree. -/
def leaves : Tree → Nat
  | Tree.leaf => 1
  | Tree.node _ l r => leaves l + leaves r

/-- Grow the tree: every leaf becomes a node with value 0 and two leaves; nodes keep their value. -/
def graft : Tree → Tree
  | Tree.leaf => Tree.node 0 Tree.leaf Tree.leaf
  | Tree.node v l r => Tree.node v (graft l) (graft r)

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

theorem timesAcc_eq (b n acc : Nat) : timesAcc b n acc = times b n + acc := by
  -- >>> GAP g1 (gate): prove that the loop from any accumulator is the plain sum plus it.
  induction n generalizing acc with
  | zero =>
    rw [timesAcc, times]
    omega
  | succ k ih =>
    rw [timesAcc, ih, times]
    omega
  -- <<< GAP g1

theorem timesAcc_zero (b n : Nat) : timesAcc b n 0 = times b n := by
  -- >>> GAP g2 (gate): prove that the loop started at 0 computes the plain sum.
  rw [timesAcc_eq]
  omega
  -- <<< GAP g2

theorem leaves_graft (t : Tree) : leaves (graft t) = 2 * leaves t := by
  -- >>> GAP g3 (gate): prove that grafting doubles the number of leaves.
  set_option maxHeartbeats 0 in
  induction t with
  | leaf =>
    rw [graft, leaves, leaves, leaves]
  | node v l r ihl ihr =>
    rw [graft, leaves, leaves, ihl, ihr]
    omega
  -- <<< GAP g3

end MulLoop
