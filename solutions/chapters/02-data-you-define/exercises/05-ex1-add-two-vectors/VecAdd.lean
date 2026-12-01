-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VecAdd
Warm-up for lesson 02-05: tell Lean how to add two vectors, so that `v + w` works. You write the
body of one instance; there is no proof to write here.
-/
namespace VecAdd

/-- A vector in the plane with integer coordinates: `x` steps right and `y` steps up. -/
structure Vec2 where
  x : Int
  y : Int
  deriving Repr, BEq

/-- One step right, two steps up. -/
def v : Vec2 := ⟨1, 2⟩

/-- Three steps right, five steps down. -/
def w : Vec2 := ⟨3, -5⟩

/-- How to add two vectors. The class `Add Vec2` is a structure with one field, `add`, a function
that takes two vectors and returns their sum; `where` gives that field its value. -/
instance : Add Vec2 where
  add a b :=
    -- >>> GAP g1 (warm-up): the vector of a + b: add the x coordinates, and add the y coordinates
    ⟨a.x + b.x, a.y + b.y⟩
    -- <<< GAP g1

-- To try your answer, add a line such as
--   #eval v + w
-- in the playground or in a scratch copy of this file, and read Lean's answer beside it. Delete every
-- line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.

end VecAdd
