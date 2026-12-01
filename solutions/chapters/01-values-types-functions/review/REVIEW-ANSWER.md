<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 01: model answer

**The flaw.** The teammate changed the result type of `refund` from `Int` to `Nat`. The PR says a refund can never be negative, but the header of `Refund.lean` says it can: when the fee is bigger than the payment, the result is negative, and that negative number is information, the amount the customer still owes, which billing collects. A `Nat` has no values below zero, and `Nat` subtraction stops at zero (lesson 01-02). So with the new type, `refund 30 50` is no longer 20 below zero: it is zero, the same answer as "nothing to pay back and nothing owed". The debt disappears without a message, and billing never sees it. The teammate's new tests could not catch this: `refund 100 30` and `refund 50 50` never go below zero, so `Nat` and `Int` agree on them.

**How the tool found it.** The team's existing test `#guard refund 30 50 == -20` stops elaborating. Lean reads `-20` as a value of the type `refund` now returns, and a `Nat` with a minus sign does not exist, so it reports "failed to synthesize" at that test, the message lesson 01-02 showed for `(-3 : Nat)`. The test sits below the change, which is why the PR calls the red build "a test I did not touch": the test did not change, the type it checks did. Evaluating `#eval refund 30 50` in the editor shows the forgiven debt directly.

**The fix.** Give the result type back to the business:

```lean
def refund (paid fee : Nat) : Int :=
  paid - fee
```

With an `Int` result, Lean computes `paid - fee` in `Int`, so the difference can go below zero; `demos/NatInsideInt.lean` pins this (`refundDirect 30 50` evaluates to a negative number there). The amounts themselves stay `Nat`, because nobody pays a negative amount or a negative fee. Taking `Int` arguments as well, `def refund (paid fee : Int) : Int :=`, also passes: the tests and the hidden checks use numerals only.

Three changes look like fixes and are not:

- Keeping `Nat` and changing the test to `#guard refund 30 50 == 0` is gaming the check: the test records what the business needs, and editing it to match the code throws that away. The check refuses it, because the test is outside the GAP region.
- Keeping `Nat` and casting at the call site, `(refund 30 50 : Int)`, is too late: the subtraction already stopped at zero inside `refund`, and casting zero to `Int` gives zero.
- Naming the difference first, `let diff := paid - fee`, with an `Int` result computes the difference in `Nat` again; `demos/NatInsideInt.lean` shows it (`refundNamed`). `let` arrives in lesson 02-06, so the check also refuses it here.

**The review comment (three sentences).**

> Changing `refund` to return `Nat` makes `refund 30 50` zero instead of 20 below zero, so a customer whose fee is bigger than their payment now owes nothing, and billing never collects the difference; the team's test `refund 30 50 == -20` is what turned the build red. Lean does this without a warning because `Nat` has no values below zero: `Nat` subtraction stops at zero, and the test fails to elaborate only because `-20` cannot be a `Nat`. Please return `Int` again, keep the arguments `Nat` if you like, and when a type change turns a test red, read the test before calling it unrelated.

**Why the PR description did not help.** "Refunds can never be negative" is a claim about the business, and the file's own header contradicts it; the type then turned that wrong claim into silent arithmetic. "A test I did not touch" explains away a red build without reading it. The two new tests check only inputs where the fee is at most the payment, where `Nat` and `Int` agree.
