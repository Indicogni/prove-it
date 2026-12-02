---
id: 36-mx
tier: mixed
minutes: 20
lesson: 36-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The same hour

A 12-hour clock reads an integer by its remainder: 14 o'clock is 2, and one hour before
midnight, -1, is 11. In Lean the clock is `ZMod 12`, and `(m : ZMod 12)` is the integer `m` read
on it. The claim is that two integers show the same hour exactly when 12 divides their
difference.

1. Before you prove anything, write in your `NOTES.md` one pair of integers that show the same
   hour and one pair that do not, and check the claim on both by hand.
2. Prove `same_hour` in GAP `g1`. Here is the route: two hours are equal when their difference is
   `0` on the clock, and the difference of two readings is the reading of the difference. Which
   integers land on `0`? Mathlib has that fact about `ZMod n`, and `exact?` finds it once the
   goal has that shape.
   Mathlib also states the whole claim in one line; inside `same_hour` that line, and the lemmas
   that give it in one step, are refused, because the route is the exercise.
3. Prove `minus_one_is_twenty_three` in GAP `g2`, with `same_hour`: the check asks your part of
   the proof to use it.

The file is `math/chapters/36-structures-and-blueprints/exercises/mx-clock-arithmetic/SameHour.lean`.

Done when: `./prove check 36-mx` prints "goal met: pass".
