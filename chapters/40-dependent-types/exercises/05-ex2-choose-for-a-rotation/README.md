---
id: 40-05-ex2
tier: core
minutes: 14
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A rotation on plain lists, then a choice of design

A sensor writes its readings into a ring buffer, a fixed row of cells that it fills round and round. To read them in time order, the batch is rotated left by `k` places: the reading in cell `k` comes first. You write that rotation in the design with no length in the type, plain lists, prove the facts that pin it down, write the length statement that design owes, and then choose the design you would ship.

1. In GAP `s1`, write `rotateBy k xs`, rotation left by `k` places, **one place at a time** (not by slicing the batch in two; step 5 compares the two). The type is fixed: `rotateBy {α : Type} (k : Nat) (xs : List α) : List α`. The closed examples of step 2 say what it must return.
2. Prove the four closed examples (`rotateBy_one`, `rotateBy_two`, `rotateBy_four`, `rotateBy_one_pair`). `rotateBy_four` rotates a batch of three by four places: once round, and one place more.
3. Prove the two theorems for every batch: `rotateBy_zero` and `rotateBy_nil`.
4. Write `KeepsLength r` in region `s2`: the statement that a rotation `r` keeps the number of readings, for every number of places and every batch. This is the theorem the plain design owes. Then prove `length_rotateBy : KeepsLength rotateBy` and `kills_dropFirst`: an earlier attempt, `dropFirst`, which drops the first reading, does not satisfy your statement. The grader refutes your statement on `dropFirst` and applies it at every `k` and every batch, so a statement that is too weak or too narrow fails.
5. Then answer, in `NOTES.md` under 40-05, for the optional fourth prompt: in the vector design `rotateBy` would have the type `Nat → Vec α n → Vec α n`. Would one place at a time with `Vec.snoc` need a proof about lengths (lesson 40-05, `demos/RotateWithSnoc.lean`)? Would the faster rotation by slicing, "the readings from position `k` on, then the first `k`", need one? Which design would you ship for a ring buffer, and why?

File: `chapters/40-dependent-types/exercises/05-ex2-choose-for-a-rotation/RotateBeside.lean`

Done when: `./prove check 40-05-ex2` prints "goal met: pass".
