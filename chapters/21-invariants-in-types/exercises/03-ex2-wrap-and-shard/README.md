---
id: 21-03-ex2
tier: core
minutes: 10
lesson: 21-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Wrap and shard

Four facts about the edge service, each closed by a move of lesson 21-03. `nextSlot` and `shardOf` are supplied, as in the lesson.

1. `nextSlot_last`: from the last slot (`cur.val + 1 = cap`), the cursor goes back to slot 0. Open `nextSlot`, split its `if`, and rule out the branch that cannot happen.
2. `same_shard`: two keys with the same remainder land on the same shard. The goal is an equation between two `Fin` values, and `h` is an equation between numbers. In this theorem `simp`, `simp only`, `omega` and `decide` are refused: the step from equal numbers to equal slots is the one it tests.
3. `reported_le`: a monitoring API reports each length as a signed integer (`Int`). If every reported length is at most the capacity, every length is, as a natural number. `h` and the goal differ only by casts, and both sit under a `∀`.
4. `reported_frames`: the API reports each frame, a payload plus a header, as the cast of its size. In `h` the cast sits outside each sum; in the goal it sits on each part. Move it inward with `push_cast`: this item wants that tactic. The lemma the lesson's `#check` card shows, `Int.natCast_add`, is there for reading; `rw [Int.natCast_add] at h` is refused as a name the course has not introduced, and `push_cast` applies it for you. In this theorem `exact_mod_cast`, `norm_cast`, `omega`, `simp` and `simp only` are refused: each would close it without the move it tests.

Four witnesses, supplied, apply each theorem to real values. `grind`, `simp_all` and `simpa` are refused in the whole exercise.

File: `chapters/21-invariants-in-types/exercises/03-ex2-wrap-and-shard/RingAndShard.lean`

Done when: `./prove check 21-03-ex2` prints "goal met: pass".
