-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GameNames
A game tree whose node holds a score, two subtrees and a bonus, in that order. In the node case
of an induction, six names follow `| node`. Which of them name hypotheses?
-/
namespace GameNames

/-- A game tree: a `leaf`, or a `node` with a score, two subtrees and a bonus. -/
inductive Game where
  | leaf
  | node (score : Nat) (l r : Game) (bonus : Nat)

/-- The number of nodes. -/
def size : Game → Nat
  | Game.leaf => 0
  | Game.node _ l r _ => size l + size r + 1

/-- The number of subtree links: two per node. -/
def links : Game → Nat
  | Game.leaf => 0
  | Game.node _ l r _ => links l + links r + 2

/-- `a` to `d` name the four fields; `e` and `f` are the hypotheses for `l` and `r`. -/
theorem links_eq (t : Game) : links t = 2 * size t := by
  induction t with
  | leaf => rfl
  | node a b c d e f =>
    rw [links, size, e, f]
    omega

end GameNames
