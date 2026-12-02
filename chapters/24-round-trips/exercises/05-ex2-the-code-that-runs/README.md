---
id: 24-05-ex2
tier: core
minutes: 9
lesson: 24-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The code that runs

Every theorem of this chapter is about the model decoder `decodeFrame`. The service ships `decodeAcc`, which drops `List.take`. Its reader `takeAcc` is tail-recursive (each call does a fixed amount of work and calls itself last, so a compiler can run it as a loop): it keeps the bytes read so far in a list `acc`, newest first, and reverses them once at the end, the accumulator pattern of 08-04. What `takeAcc` returns is supplied and proved: `takeAcc_eq` says that, started on any `acc`, it returns `acc` reversed in front of the model's payload, or `none` when the model does. Write the statement that lets every theorem about the model carry over to a decoder, and prove it for `decodeAcc`.

1. In GAP `s1`, write `Agrees dec`. The check decides your statement one byte string at a time, so quantify over one input, `∀ bytes, …`, and say what `dec bytes` must be. The statement may not mention `decodeAcc`, `takeAcc` or the library functions they use; it may mention the model. It must hold for every byte string: the check refuses a statement that covers only some of them. It compares your statement with the shape "on every byte string, an equation between `dec bytes` and the model's answer": the equation may be written either way round, and may be one part of an `∧`.
2. In GAP `g2`, prove `Agrees decodeAcc`: take the byte string apart, open the two decoders, and rewrite with `takeAcc_eq`. At `acc = []` the reversed accumulator is empty; finding the facts about `List.reverse` and `++` that say so is part of the task: `exact?` (11-03) and `simp?` (10-01) find them.
3. Run `./prove check 24-05-ex2`. If a wrong version of `decodeAcc` survives, the check names it in a teammate's words: decide what your statement fails to say about it, and run the check again.

A statement only about encoder outputs, "`dec` reads back every frame that fits", is true of `decodeAcc`, and it is also true of a decoder built on `List.take` that accepts short frames. One of the wrong versions is that decoder. The check refuses `fun_induction`, `grind` and `simp_all` here, as in the chapter's other proof items.

Off the clock, if you want the accumulator induction itself: delete the proof of `takeAcc_eq` in a copy of the file and prove it again. Try it on paper first for `n = 2`, `acc = [1]` and `xs = [7, 8, 9]`; the induction must cover every `acc` and every `xs`, because the step changes both (08-04). `24-05-st` reads the states of the same pattern in `examples/BufferedEncoder.lean`.

File: `chapters/24-round-trips/exercises/05-ex2-the-code-that-runs/FastFrame.lean`

Done when: `./prove check 24-05-ex2` prints "goal met: pass".
