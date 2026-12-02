---
id: 25-05-ex1
tier: warm-up
minutes: 5
lesson: 25-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pin the counterexample

The oracle of lesson 25-05 found four requests on which the implementation and the model disagree: `put b 2`, `del b`, `compact`, `get b`. Before you blame the implementation, pin down the model's side with proofs. The file supplies the model from the lesson (`Req`, `Model`, `reply`, `Model.handle`, `Model.replies`) and the four requests as `shrunk`.

1. In GAP `g1`, prove `model_shrunk`: the model's replies to `shrunk` are `ok`, `ok`, `ok`, `missing`. Every part of this statement is a fixed value, so Lean can evaluate both sides.
2. In GAP `g2`, prove `model_put_get`: a write of `v` to `k`, then a read of `k`, gets `ok` and then `found v`, for every key and every value. Here `k` and `v` are unknown, so there is nothing to evaluate; unfold the definitions and simplify.
3. In GAP `g3`, prove `model_forgets`: the shrunk sequence's shape, with any key and any value, ends in `missing`.

What do the three proofs add over a test? `g1` is the same as a test: a closed statement Lean can run. `g2` and `g3` are what a test cannot do: they hold for every key and every value, which is why the model can serve as the oracle for sequences of that shape with keys and values the generator never draws.

File: `chapters/25-refinement/exercises/05-ex1-pin-the-counterexample/PinCounterexample.lean`

Done when: `./prove check 25-05-ex1` prints "goal met: pass".
