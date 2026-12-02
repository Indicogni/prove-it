---
id: 07-05-ex3
tier: stretch
minutes: 20
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Multiply out two sums

This item is off the clock. It starts with two planning questions in `ANSWERS.toml`, then has two theorems, and the second uses the first as a rewrite rule.

1. **Plan first.** The middle lines of a `calc` are a CHOICE (lesson 07-05): you pick them, and a false one is a dead end. `ANSWERS.toml` shows three candidate middle lines for `two_sums`. Two are true and one is false. Under `[dead_middle]`, name the dead end, the line that no reason can prove; small numbers for `a`, `b`, `c` and `d`, tried on paper, settle it. Under `[after_mul_add]`, predict the goal after a first rewrite chosen differently, `rw [Nat.mul_add]`, and write its left side. Answer both before you run anything.
2. `two_sums`: `(a + b) * (c + d) = a * c + a * d + (b * c + b * d)`, every term of the first sum times every term of the second. In `g1`, write a two-link `calc`: the middle line is a true candidate of step 1, and each link gets one reason. Spread the product over the first sum, then each product over the second sum.
3. `consecutive_product`: `(n + 1) * (n + 2) = n * n + 3 * n + 2`. In `g2`, write a two-link `calc` whose first link is one `rw` with the theorem you proved in step 2: its left side is the pattern, and Lean fills `a`, `b`, `c` and `d` from the goal. The second link is linear.

Before you write the middle line of step 3, predict which values Lean gives to `a`, `b`, `c` and `d`. The middle line must be exactly what that rewrite leaves: write `rw [two_sums]` alone as the proof first, read the goal it leaves, then build the `calc` around it. Run `omega` alone on `consecutive_product` once, and read which atoms it names.

The whole of each chain is yours: its middle line and its reasons. The check grades `TwoSums.lean` and `ANSWERS.toml` together and asks for a `calc` with a rewrite in each proof.

The file is `chapters/07-equality/exercises/05-ex3-multiply-out-two-sums/TwoSums.lean`, with `ANSWERS.toml` beside it. Edit only the GAP regions and the answers.

Done when: `./prove check 07-05-ex3` prints "goal met: pass".
