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
2. `two_sums`: `(a + b) * (c + d) = a * c + a * d + (b * c + b * d)`, every term of the first sum times every term of the second. Two links: spread the product over the first sum (`g1`), then each product over the second sum (`g2`).
3. `consecutive_product`: `(n + 1) * (n + 2) = n * n + 3 * n + 2`. The first link is one `rw` with the theorem you proved in step 2 (`g3`): its left side is the pattern, and Lean fills `a`, `b`, `c` and `d` from the goal. The second link is linear (`g4`).

Before `g3`, predict which values Lean gives to `a`, `b`, `c` and `d`, then check the goal after the rewrite. Run `omega` alone on `consecutive_product` once, and read which atoms it names.

In the Lean file the link terms are written for you (the course does not yet let you type `+` and `*` in your own lines); the reasons are yours. The check grades `TwoSums.lean` and `ANSWERS.toml` together and asks for a rewrite in each proof.

The file is `chapters/07-equality/exercises/05-ex3-multiply-out-two-sums/TwoSums.lean`, with `ANSWERS.toml` beside it. Edit only the GAP regions and the answers.

Done when: `./prove check 07-05-ex3` prints "goal met: pass".
