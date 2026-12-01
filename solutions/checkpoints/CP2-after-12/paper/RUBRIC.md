<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 2, paper item: rubric

Grade yourself honestly; nobody else sees it. Each line is worth one point. **Pass line: 9 of 12, including both points of 1(a) and 1(c).** Every claim below about what is true is checked in `PaperEvidence.lean`, next to this file.

## 1. The proof (6 points)

- **(a) Base case, 2 points.** States what is proved for the empty log, `countAbove [] ≤ [].length`, and why it holds: the first equation of `countAbove` gives 0, the empty log has length 0, and `0 ≤ 0`. One point for the claim, one for naming both equations. "It is trivial" earns nothing for the second point.
- **(b) The induction hypothesis, 1 point.** States it for `rest`: `countAbove rest ≤ rest.length`.
- **(c) The step, 2 points.** Splits on `100 < x`. In the first branch the count is `countAbove rest + 1`, the length is `rest.length + 1`, and adding 1 to both sides of the hypothesis gives the bound. In the second branch the count is `countAbove rest`, which is at most `rest.length` by the hypothesis, and `rest.length` is at most `rest.length + 1`. One point per branch; a branch that only says "by the hypothesis" without the step from `rest.length` to the length of `x :: rest` earns nothing.
- **(d) The length of `x :: rest`, 1 point.** Says explicitly that `(x :: rest).length` is `rest.length + 1`, the equation the whole step rests on.

A model proof. *By induction on the log. For the empty log, `countAbove []` is 0 by the first equation of `countAbove`, and `[].length` is 0, so the claim is `0 ≤ 0`, which holds. Let `x :: rest` be a log and suppose `countAbove rest ≤ rest.length`. The length of `x :: rest` is `rest.length + 1`. If `100 < x`, the second equation gives `countAbove (x :: rest) = countAbove rest + 1`, and adding 1 to both sides of the hypothesis gives `countAbove rest + 1 ≤ rest.length + 1`. Otherwise `countAbove (x :: rest) = countAbove rest`, which is at most `rest.length` by the hypothesis, and so at most `rest.length + 1`. In both cases the count is at most the length.*

## 2. What the statement does not say (6 points)

- **2.1, 1 point.** A wrong count that is too small, or that counts the wrong readings: the constant 0 (no alert is ever shown), or a count of the readings of 100 and more, or the length itself (every reading counted as an alert). Each is at most the length on every log. The dashboard would show no alerts during a heat wave, or count a reading of exactly 100, or report every reading as an alert. (The claim is a shape half, "at most this many", lesson 12-01.) A function that the claim rejects, such as `xs.length + 1`, earns nothing.
- **2.2, 2 points.** One point for checking the 2.1 function against the two new properties: the constant 0 fails the first (on `[101]` it gives 0, not 1); the length fails the second (on `[5]` it gives 1, not 0); the count of readings of 100 and more fails the second on `[100]`. One point for "no" with a wrong function that meets all three and a log where it is wrong: for example, the length when every reading is above 100 and 0 otherwise, which gives 0 on `[101, 5]` instead of 1. The two new properties only test the two extreme kinds of log, all alerts and no alert, and say nothing about a mixed one (lessons 12-01, 12-04).
- **2.3, 3 points.** One point for the log: the empty log. One point for why: `latest []` is 0, a junk value chosen so that the function has a result on every log, and `0 ∈ []` is false because the empty log has no reading (lesson 12-03). One point for the guard: `xs ≠ []`, so `∀ xs, xs ≠ [] → latest xs ∈ xs`.

Revisit, by part: 1, lessons 08-02 and 08-01 (induction on lists, the step as a function); 2.1, 12-01; 2.2, 12-01 and 12-04; 2.3, 12-03.
