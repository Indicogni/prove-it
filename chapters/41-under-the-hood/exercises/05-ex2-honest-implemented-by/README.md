---
id: 41-05-ex2
tier: core
minutes: 10
lesson: 41-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Close the model–code gap with a proof

`countBelow n` counts the numbers below `n` that are divisible by 3, one number at a time. It is the **model**: the kernel computes with it, and every theorem about it is about this definition. The line `@[implemented_by countBelowFast]` above it tells Lean's compiler to run `countBelowFast` in its place whenever the program runs. In the lesson's demo the fast version was wrong by one, and a theorem about the model said nothing about it. Here you write a fast version and prove it equal to the model, so that the theorem covers the code that runs.

1. In GAP `s1`, give `countBelowFast` a body: a closed formula in `n`. The body must be arithmetic only: numerals, `n`, and `+`, `-`, `*`, `/` or `%`. No `if`, no `match`, no recursion, and no call to `countBelow` (which comes later in the file anyway), so it cannot copy the model's walk. The grader's vocabulary check allows nothing beyond logic and arithmetic here: an `if`, for example, is refused as `ite`, the function Lean writes for it. Try a few values on paper first: how many multiples of 3 lie below 0, 1, 2, 3, 4?
2. In the `helpers` region at the end of the file, state and prove a theorem named `fast_eq`, with one explicit argument `n`: `countBelowFast n` and `countBelow n` are equal, for every `n`. A hidden check reads your statement and accepts it, in either direction, only if it says that. The model's step has an `if`; the library lemma `if_pos` is not part of the course, and the grader refuses it (hint 2 names a move that is).
3. Replace each `sorry -- GAP` with your code, and write the theorem between the helpers region's two marker lines. Keep every `-- >>> GAP` and `-- <<< GAP` line where it is: they mark the parts that are yours.

When the check runs, it prints an advice line: the course's checker ignores `@[implemented_by]` while it checks your file, and compiles the definitions as written. So its hidden checks evaluate your `countBelowFast` directly, at a few small inputs, as well as reading your proof.

The file is `chapters/41-under-the-hood/exercises/05-ex2-honest-implemented-by/CountMultiples.lean`.

Done when: `./prove check 41-05-ex2` prints "goal met: pass".
