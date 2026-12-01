<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 12: model answer

**The flaw.** The teammate's `spec` is `∀ a : Nat, 20 * f a ≤ a`: twenty times the fee is at most the amount, so the fee is never more than 5 %. That is the shape half of a specification (lesson 12-01): whatever the function returns is allowed. It has no content half: nothing says the fee must be charged at all. A fee of 0 meets it for every amount, and so does a fee computed with `amount / 21`. `./prove check 12-review` names both hand-written wrong versions by their descriptions ("waives the fee", "divides by 21"), and `./prove mutate` shows the systematic change to `amount / 21` and the constant `0` surviving on the teammate's own sample amounts. The proof is fine; the statement proves too little.

**The fix.** Add the lower bound: the fee is the largest whole number of cents that is at most 5 %, so one more cent would be more than 5 %.

```lean
def spec (f : Nat → Nat) : Prop :=
  ∀ a : Nat, 20 * f a ≤ a ∧ a < 20 * f a + 20
```

The proof is unchanged: `intro a`, `unfold fee`, `omega`. Read together, the two clauses say that `20 * f a` is within 20 of `a` and not above it, which only `a / 20` satisfies. Every wrong version is now false at some sample amount: the zero fee at 20 cents, `amount / 21` at 20 cents, `amount / 10` at 19 cents, the rounded-up fee at 1 cent, and the fee that takes one cent off first, `(amount - 1) / 20`, at 20 cents. Mind the bound: written `a ≤ 20 * f a + 20`, one character away, the lower clause still accepts that last version, because at 20 cents it reads 20 ≤ 20.

**The review comment (three sentences).**

> The spec only says we never charge more than 5 %, so a fee of 0, or one computed with `amount / 21`, meets it, and `./prove check` and `./prove mutate` both show those versions surviving. "Never overcharge" is one half of the requirement; the other half is that we charge the 5 %, rounded down, which is `a < 20 * f a + 20` beside your clause. Before merging a spec, run it against a function that does nothing (here, the constant 0): if the spec accepts it, it is missing its content half.

**Why the PR description did not help.** "That is the whole regulatory requirement" is true of the compliance rule and false of the function's job: the ticket was to specify the fee, not only its ceiling. "No rounding rules baked in" sounds like robustness, and it is the missing half.
