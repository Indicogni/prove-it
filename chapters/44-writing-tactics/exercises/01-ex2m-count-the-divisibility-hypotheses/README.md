---
id: 44-01-ex2m
tier: core
minutes: 8
lesson: 44-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the divisibility hypotheses

`Nat.dvd_trans` says: for natural numbers `a`, `b`, `c`, if `a ∣ b` and `b ∣ c`, then `a ∣ c` (`∣` is read "divides", typed `\mid`). It has five binders in front of its conclusion, and two of them are divisibility hypotheses. Write `dvdHyps`, which counts those: the leading binders whose type is a divisibility.

1. Look at the tree of `Nat.dvd_trans` in lesson 44-01 ("the divisibility tree", from `demos/DvdAsData.lean`). Count the `app` nodes above `const Dvd.dvd` in the type of `h₁`. That count is the number of arguments `Dvd.dvd` takes there, and you need it in step 2.
2. In `DvdHyps.lean`, replace the `sorry` with `match e with`. For an `Expr.forallE`, add 1 when its binder type satisfies `isAppOfArity ``Dvd.dvd k` for the right `k`, written `if … then 1 else 0` as `countAnds` does, and go on in the body. Any other node is the conclusion, and counts 0.
3. Keep the header line as it is and write the rows under `match e with`, with each recursive call on a piece of `e`.
4. Try it in your editor first: `getConstInfo ``Nat.dvd_trans`, then `logInfo m!"{dvdHyps info.type}"`, as `GoalAsData.lean` does. Delete those lines before you check: they are outside the GAP.

The hidden checks include `Nat.dvd_refl`, whose conclusion is a divisibility, and a statement whose hypothesis is an implication between divisibilities.

File: `chapters/44-writing-tactics/exercises/01-ex2m-count-the-divisibility-hypotheses/DvdHyps.lean`

Done when: `./prove check 44-01-ex2m` prints "goal met: pass".
