---
id: 01-03-ex2
tier: core
minutes: 8
lesson: 01-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fix the quota check

Lesson 01-02's quota check computed `remaining - cost` and then asked whether the result was at least 0. On `Nat` that question is always yes, because `Nat` subtraction stops at zero, so a customer with 0 tokens could spend 500. Here you write the check as two functions that compare before they subtract.

1. `canCharge remaining cost` returns a `Bool`: `true` when the request costs at most what remains, `false` when it costs more. A comparison such as `a ≤ b` is read "a is at most b" and typed `\le` (lesson 01-02). One such comparison of `cost` and `remaining` can be the whole body: where a `Bool` is expected, Lean decides the comparison for you and gives `true` or `false` (lesson 03-01 shows how). You need no `decide` here, and this exercise does not accept it yet. Write the body in GAP g1. Mind which side is which: the question is whether the cost is at most what remains.
2. `charge remaining cost` returns the new balance: `remaining - cost` when the request is allowed, and `remaining` unchanged when it is not. Write its body in GAP g2 with `if … then … else`, as `absDiff` does in the lesson. You may use `canCharge` as the condition.
3. Delete each `-- GAP` marker when you have written that body. Only the GAP regions are yours.
4. Try your functions in the browser version (the live link in the lesson's PRACTICE section) with lines such as `#eval canCharge 0 500` before `end QuotaFix`.

What the hidden checks evaluate: both functions with a cost of 500 and 0, 499, 500 and 1000 tokens remaining, the inputs on either side of that boundary, and again at small costs on either side of the balance, so a body that only works for a cost of 500 fails.

Repo path: `chapters/01-values-types-functions/exercises/03-ex2-fix-the-quota-check/QuotaFix.lean`

Done when: `./prove check 01-03-ex2` prints "goal met: pass".
