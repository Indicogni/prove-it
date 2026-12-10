---
id: 40-04-ex1
tier: warm-up
minutes: 5
lesson: 40-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Move a vector along an equation

`MoveAlong.lean` holds a batch of sensor readings whose count is in its type, `Vec α n`. Three statements are locked; each proof is yours, from a blank.

1. `toList_cast` (GAP `g1`): moving a batch along `h : p = q` with `cast (congrArg (Vec α) h) xs` keeps its readings. Both lengths are variables. Lesson 40-03 has the move that uses an equation like `h` up.
2. `cast_self` (GAP `g2`): a cast along `rfl` changes nothing.
3. `nil_append_heq` (GAP `g3`): an empty batch in front changes nothing. The statement uses `HEq`, because the two sides have the types `Vec α (m + 0)` and `Vec α m`. Ask whether those two types compute to one type. If they do, close the goal with `rfl`, which proves `HEq a a` as it proves `a = a`. The library names about `cast` and `HEq`, such as `HEq.refl` (which lesson 40-04 prints), `HEq.rfl` and `eq_of_heq`, are not yet names you may write, and the check refuses them in your lines.

Try `rw [h]` on the first goal before you write the proof that works, and read why Lean refuses. `grind` and `simp_all` are turned off here: the item asks for the move itself. (The move from lesson 40-03 that takes an equation apart works, and so does `subst`, which does the same.)

The file is `chapters/40-dependent-types/exercises/04-ex1-move-a-vector-along-an-equation/MoveAlong.lean`.

Done when: `./prove check 40-04-ex1` prints "goal met: pass".
