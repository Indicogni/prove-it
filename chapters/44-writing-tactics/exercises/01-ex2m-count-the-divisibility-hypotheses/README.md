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
4. Try it in a scratch copy, not in the graded file: a line added to `DvdHyps.lean` outside the GAP fails the check. Run `./prove my-proofs init` once, then `cp chapters/44-writing-tactics/exercises/01-ex2m-count-the-divisibility-hypotheses/DvdHyps.lean my-proofs/TryDvdHyps.lean`. In the copy, put your `match` in place of the `sorry`, and add these lines before `end DvdHyps`, as `GoalAsData.lean` does:

   ```lean
   #eval show MetaM Unit from do
     let info ← getConstInfo ``Nat.dvd_trans
     logInfo m!"{dvdHyps info.type}"
   ```

   Open the copy in your editor; the message under `#eval` should read 2. When it does, copy only the rows of your `match` into the GAP of `DvdHyps.lean`. Then delete `my-proofs/TryDvdHyps.lean`, or rename it to `my-proofs/TryDvdHyps.lean.off` to keep it.

The hidden checks include `Nat.dvd_refl`, whose conclusion is a divisibility, and a statement whose hypothesis is an implication between divisibilities.

File: `chapters/44-writing-tactics/exercises/01-ex2m-count-the-divisibility-hypotheses/DvdHyps.lean`

Done when: `./prove check 44-01-ex2m` prints "goal met: pass".
