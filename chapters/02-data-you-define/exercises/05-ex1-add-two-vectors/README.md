---
id: 02-05-ex1
tier: warm-up
minutes: 5
lesson: 02-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Add two vectors

`Vec2` is a vector in the plane with integer coordinates: `x` steps right and `y` steps up. As shipped, `v + w` is an error, because Lean has no instance of the class `Add Vec2`. Write that instance, so that `+` works on vectors. You write the body of one instance and no proof.

1. Open the file. `Vec2`, `v` and `w` are supplied. `Vec2` derives `Repr` and `BEq`, so Lean can print vectors and compare them with `==`.
2. The class `Add Vec2` is a structure with one field, `add`, a function that takes two vectors and returns their sum. The file writes the instance with `where` and the start of that field, `add a b :=`; the GAP is its body, one value of type `Vec2`. Build it with angle brackets `⟨ ⟩` (typed `\<` and `\>`): the sum adds the two `x` coordinates and adds the two `y` coordinates.
3. Delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are.
4. To try your answer, add a line such as `#eval v + w` in the playground or in a scratch copy of the file, and read Lean's answer beside it. Delete every line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.

What the hidden checks evaluate, with `==`: `v + w` must be the vector with `x := 4` and `y := -3`; `v` plus the zero vector must be `v` again; and `w + v` must be the same vector as `v + w`.

Repo path: `chapters/02-data-you-define/exercises/05-ex1-add-two-vectors/VecAdd.lean`

Done when: `./prove check 02-05-ex1` prints "goal met: pass".
