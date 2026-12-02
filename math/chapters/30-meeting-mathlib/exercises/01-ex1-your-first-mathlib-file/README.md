---
id: 30-01-ex1
tier: warm-up
minutes: 5
lesson: 30-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Your first Mathlib file

This is the first exercise file in the course that starts with `import Mathlib`, so `ℕ` (read "N", the natural numbers), `ℤ` (read "Z", the integers) and Mathlib's tactics are available. The file supplies a model, `exists_above_three`: `use 4` gives the witness, and `decide` closes the goal that `use` leaves. Fill the two GAPs the same way.

1. `exists_square_between` (GAP `g1`): some natural number has its square strictly between 10 and 20. Pick the witness, write `use` with it, and stop. Put the cursor at the end of that line and read the goal `use` left before you close it.
2. `exists_negative_root` (GAP `g2`): some integer is negative and squares to 9. The witness is negative, so write it with a minus sign. Read the goal again before you close it.

Each proof must contain `use`: the check requires it, because reading the goal that `use` leaves is the point of the exercise. If a witness is wrong, the goal it leaves is false, and the line that tries to close it fails.

The file is `math/chapters/30-meeting-mathlib/exercises/01-ex1-your-first-mathlib-file/FirstMathlibFile.lean`.

Done when: `./prove check 30-01-ex1` prints "goal met: pass".
