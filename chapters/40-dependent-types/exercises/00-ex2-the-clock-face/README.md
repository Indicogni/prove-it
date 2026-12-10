---
id: 40-00-ex2
tier: core
minutes: 14
lesson: 40-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The clock face

The hours on a clock face with twelve marks are the values of `Fin 12`, numbered 0 to 11, with 0 at the top. In the lesson, `opposite` moved an hour six marks on. Here you write `tick`, from this description:

> `tick h` is one hour later than `h`: one mark on, and from 11 back to 0.

1. Write the body of `tick` in `ClockTick.lean`. The result is a `Fin 12`, so build it as a pair `⟨number, proof⟩`: a number, and a proof that the number is below 12, from `Nat.mod_lt` as in `opposite`; the check asks for that lemma. Lean's own `+` on `Fin 12` would skip the step the exercise practises, and the check refuses it.
2. Prove the locked theorems `tick_val`, which says what number is inside `tick h`, and `tick_three` and `tick_eleven`, which say what it does to two hours, one of them the top of the face.
3. Write `MovesEveryHour f` in region `s2`: the statement that a function `f` on the clock face moves every hour somewhere else. Then prove `tick_ne : MovesEveryHour tick`, and `kills_fullTurn`: an earlier attempt, `fullTurn`, which moved the hand twelve marks, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `fullTurn`, so a statement every function satisfies fails, and applies it at every hour, so a statement about only some hours fails too.

For `tick_ne`, two equal hours have equal numbers inside. If a locked theorem will not go through, your definition may say something other than the description: change the definition, not the theorem.

File: `chapters/40-dependent-types/exercises/00-ex2-the-clock-face/ClockTick.lean`

Done when: `./prove check 40-00-ex2` prints "goal met: pass".
