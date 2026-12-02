---
id: 24-05-ex1
tier: warm-up
minutes: 6
lesson: 24-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What none means

The model decoder of this chapter returns `none` when `takeExact` does. The file states exactly when that happens: `takeExact n xs = none` if and only if `xs` holds fewer than `n` items (`↔`, 05-04). One direction, "too few items gives `none`", is supplied: it is `takeExact_none_of_short`, which you proved in 24-03-ex1. You prove the other: when `takeExact` answers `none`, the list was too short. The file then puts the two directions together.

1. In GAP `g1`, prove `short_of_takeExact_none`. `takeExact` recurs on `n`, and its step reads from the tail of `xs`, so the induction must cover every `xs` (08-04).
2. In the step, take `xs` apart. When it has an item in front, open `takeExact` in `h`: it holds a `match` on the shorter read, and `split at h` gives one case per branch. One branch contradicts `h`; in the other, the induction hypothesis at the tail gives a length fact that `omega` can use.
3. Run `./prove check 24-05-ex1`.

When you are done, read `takeExact_none` as an engineer: in this model, which byte strings does `none` refuse, and which does it never refuse? The check refuses `fun_induction`, `grind` and `simp_all` here: this chapter does the induction by hand.

File: `chapters/24-round-trips/exercises/05-ex1-what-none-means/TakeExactNone.lean`

Done when: `./prove check 24-05-ex1` prints "goal met: pass".
