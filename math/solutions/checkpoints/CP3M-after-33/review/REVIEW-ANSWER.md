<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint CP3-M review: model answer

**The flaw.** The teammate's `Overdrawn b w` is `b - w < 0`, with `b` and `w` natural numbers. On natural numbers, subtraction stops at 0: when the withdrawal is larger than the balance, `b - w` is 0, a junk value, not a negative number (lessons 12-03 and 31-01). So `b - w` is never below 0, no pair `b`, `w` is "overdrawn", and `shortfall_bounds` is about nobody: its hypothesis `h` can never hold, so the theorem holds whatever it concludes (lesson 12-02). The teammate wrote the subtraction they meant, the one of the integers, in a type that does not have it.

**Why the proof went through.** After `unfold Overdrawn at h`, the context holds `h : b - w < 0`. `omega` knows that a natural number is never below 0, so `h` alone is a contradiction, and from a contradiction it derives the goal. It never needed the bound on the withdrawal, and the linter says so: `hw` is unused. A correct proof of a bound on a shortfall has to use the bound on the withdrawal.

**How to see it with tools.** `./prove check` on the part prints the warning that `hw` is not referenced, and advice that the proof did not use it. A witness by hand fails: for a balance of 3 and a withdrawal of 5, `Overdrawn 3 5` reads `3 - 5 < 0`, that is `0 < 0`, which is false; and so is every other pair. The course's `overdrawn_examples` cannot be proved for the shipped definition either: its first part asks for every balance and every larger withdrawal.

**The fix.** Either compare directly, or keep the teammate's idea and put the cast before the subtraction:

```lean
def Overdrawn (b w : ℕ) : Prop :=
  b < w
```

```lean
def Overdrawn (b w : ℕ) : Prop :=
  (b : ℤ) - w < 0
```

Both say the ticket's words. In the second, `(b : ℤ) - w` subtracts two integers (lesson 31-02: the cast is a function, and where it sits decides which subtraction you get). The teammate's two-line proof is now correct as it stands: `omega` reads casts from natural numbers to integers, and from `h` and `hw` it proves both bounds, now using `hw`. `overdrawn_examples` takes `unfold Overdrawn` and then `refine ⟨fun b k => ?_, fun b k => ?_⟩ <;> omega` for either definition. Both its parts are statements about every balance: every larger withdrawal overdraws, and no withdrawal up to the balance does. So a definition that lists the ticket's pairs cannot prove it, and neither can one that is right only for withdrawals of at most 500 cents, the only ones `shortfall_bounds` talks about. The hidden witness, 5 cents from a balance of 3, applies `shortfall_bounds`, so its hypotheses can all hold at once.

**The review comment (three sentences).**

> `Overdrawn` is `b - w < 0` on natural numbers, where `b - w` is 0 whenever `w > b`, so no withdrawal is ever overdrawn and `shortfall_bounds` holds only because its hypothesis can never be true: it promises nothing about any real account. That is why `omega` closed it from `h` alone and the linter flagged `hw` as unused; that warning is about the statement, not about a name. Before opening a PR, apply the theorem to one case from the ticket (5 cents from a balance of 3): if you cannot, the hypotheses are vacuous, and here the fix is `b < w` or the cast before the subtraction, `(b : ℤ) - w < 0`.

**Why the description did not help.** It says the definition is "exactly how the ticket words it", and on paper it is: below zero is the natural reading of an overdraft. The difference is the type: the ticket thinks in integers, the ledger stores natural numbers, and the one place where the two disagree is the one place the definition talks about. It also says that `omega` "handles the casts", which is true and beside the point, and it does not mention the warning, which is the evidence.
