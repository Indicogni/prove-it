-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RecursorNoCode
Lesson 41-02's error. `size` is written here directly with the recursor `Tree.rec`, one argument
per constructor. The kernel accepts terms like this. What does Lean say when it tries to turn the
definition into a program?
-/
namespace RecursorNoCode

inductive Tree where
  | leaf : Tree
  | node : Tree → Tree → Tree

def sizeRec (t : Tree) : Nat :=
  Tree.rec 1 (fun _ _ sl sr => sl + sr + 1) t

end RecursorNoCode
