---
id: 08-04-ex2
tier: core
minutes: 8
lesson: 08-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Reverse two chunks

A program receives a list in two chunks, `xs` and then `ys`, and feeds both through the fast reverse: first `xs` onto the accumulator, then `ys` onto what came out. The claim is that this gives the same result as reversing the joined list `append xs ys` onto the accumulator in one go.

`RevAccAppend.lean` holds `revAcc_eq`, proved in full: read how its induction treats `acc`. Your theorem is `revAcc_append`.

1. Decide what to induct on: which argument does `append xs ys` take apart?
2. Decide what to generalize: which argument of `revAcc` changes in its recursive call?
3. Write the induction with both cases. In each case, open `append` and `revAcc` with `rw` until the goal matches `ih`, or closes.

Repo path: `chapters/08-induction/exercises/04-ex2-reverse-two-chunks/RevAccAppend.lean`

Done when: `./prove check 08-04-ex2` prints "goal met: pass".
