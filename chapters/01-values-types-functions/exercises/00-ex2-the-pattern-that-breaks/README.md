---
id: 01-00-ex2
tier: core
minutes: 8
lesson: 01-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The pattern that breaks

Put n points on a circle, in general position (no three of the chords between them meet at one point inside), and draw every chord. Count the regions of the disc. With 1, 2, 3, 4 and 5 points the counts are 1, 2, 4, 8 and 16: they double each time. The file defines the true count, `regions n`, by its formula C(n, 4) + C(n, 2) + 1, and the doubling guess, `guess n`, which is 2 to the power n − 1. You prove one test and find one number.

1. **g1.** The theorem `regions_five` states that the formula and the guess agree at five points. Its statement is locked; write its proof after `:= by`. It mentions no variable, only one input, so a tactic from lesson 01-00 that checks a closed computation will do.
2. **g2.** `firstFailure` is the first number of points where `regions` and `guess` disagree. Find it by evaluation in the browser version (the live link on this exercise's card in the lesson): add lines such as `#eval regions 6` and `#eval guess 6` below the definitions. Then write the number in the GAP. Add `#eval` lines only in the browser version.
3. In each GAP, replace `sorry` with your answer and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours.
4. Run the check below.

What the hidden checks evaluate: `regions` and `guess` differ at your `firstFailure`, and agree at every smaller number of points, 0 included. At 0 points the two agree for a `Nat` reason: the exponent `0 - 1` in `guess` stops at zero, so the guess counts one region, and so does the formula, the whole disc with no chord.

Repo path: `chapters/01-values-types-functions/exercises/00-ex2-the-pattern-that-breaks/CircleRegions.lean`

Further reading: Richard K. Guy, "The Strong Law of Small Numbers", *The American Mathematical Monthly* 95 (1988), 697–712, collects patterns like this one that hold for the first few cases and then fail.

Done when: `./prove check 01-00-ex2` prints "goal met: pass".
