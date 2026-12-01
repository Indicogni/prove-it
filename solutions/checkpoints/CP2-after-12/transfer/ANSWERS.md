<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 2, transfer probes: answers

Both claims below are checks in `TransferEvidence.lean`, next to this file, which builds on the course's Lean version.

## Probe 1: C

Without `h` the claim is false for every odd `n`: at `n = 3`, `3 / 2` is 1 (division on `Nat` drops the remainder), and `2 * 1` is 2, not 3. No tactic proves a false claim. `omega` adds the opposite of the goal to the facts it can read and finds values that satisfy them all, so it fails and prints a possible counterexample. With `h : n % 2 = 0`, every odd `n` is excluded, and what is left is true.

- A is the belief that `omega` cannot handle division. It can, by a fixed number: it splits `n` into `2 * q + r` with `r < 2`. It failed because the claim is false at `r = 1`.
- B is the belief that a failed decider means "it needs a hint". A decider never needs a hint for a true claim inside its territory; a failure there means some input breaks the claim.
- D confuses `decide` with `omega`. The statement has a free variable `n`, which `decide` cannot handle at all; `omega` works with variables from the start.

Revisit: 10-02 (what a decider's failure means), 11-02 (find the counterexample first). Earlier form of this probe: 10-02, the first COMMIT, about `x - 1 + 1 = x`.

## Probe 2: B

On `Nat`, subtraction stops at 0: `3 - 8` is 0, then `0 + 8` is 8, and the equation is true. `decide` evaluates both sides and proves it. This is a **junk value**: a value a total function returns at an input where the paper operation has no answer in the natural numbers.

- A and D are the belief that Lean checks or refuses the subtraction. `-` on `Nat` is a function that returns a natural number for every pair of inputs; there is no negative number to produce and no error to raise.
- C is the belief that junk values exist only when a program runs. The value of `3 - 8` is a fact inside the logic, and `decide` uses it like any other.

The lesson to keep: a statement can be true only because of a junk value, which is why the audit asks question 4. Revisit: 12-03 (junk values). Earlier form of this probe: 12-03, the second COMMIT, about `7 / 0`.
