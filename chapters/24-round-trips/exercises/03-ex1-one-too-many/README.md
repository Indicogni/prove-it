---
id: 24-03-ex1
tier: warm-up
minutes: 6
lesson: 24-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One too many, or more

A reader asked for more items than the list holds must refuse. `takeExact` does: prove that `takeExact n xs` is `none` whenever `xs` holds fewer than `n` items, for every count and every list.

1. Prove `takeExact_none_of_short` by induction on the count `n`. The case for zero is impossible: no list is shorter than 0 items, and `omega` closes it from `h`.
2. In the step, the count is `n + 1`, and `takeExact` takes one item from the list and reads `n` more from its tail. So the step needs the induction hypothesis at the tail, not at `xs`. Decide what to generalize before you write `induction` (08-04): which variable does the step change?
3. In the step, take `xs` apart with `cases`. The empty list computes to `none`. For `x :: tl`, `simp only [takeExact]` opens one step: the goal becomes a `match` on the inner read `takeExact n tl`, the same `match` the lab shows in `takeExact_cons_some` after its first step. The induction hypothesis at `tl` says that inner read is `none`, once you have shown `tl.length < n`; `h` gives it, after `List.length_cons` (10-01) and `omega`.
4. Run `./prove check 24-03-ex1`.

The check refuses `fun_induction`, `grind` and `simp_all` here: each closes this goal without the induction that the lesson teaches by hand. Lesson 24-05's Warm-up supplies this lemma and cites it.

File: `chapters/24-round-trips/exercises/03-ex1-one-too-many/TakeTooMany.lean`

Done when: `./prove check 24-03-ex1` prints "goal met: pass".
