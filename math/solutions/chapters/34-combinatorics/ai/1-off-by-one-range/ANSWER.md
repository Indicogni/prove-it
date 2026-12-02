<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 34-ai1: model answer

**Verdict: flawed.** The definition builds, and it is the wrong sum. `Finset.range n` holds the
numbers 0, 1, …, n − 1 (lesson 34-01, figure I3401): it starts at 0 and stops before `n`. So the
assistant's `triangle n` adds `0 + 1 + … + (n − 1)`, the triangle number of `n − 1`, not of `n`.
The message's sentence "covers the numbers 1 to n" is the misconception `range-from-one`.

**Evidence.**

- The contract's `triangle_three`, with `decide`, fails: Lean evaluates both sides and reports
  that the proposition `triangle 3 = 6` is false. The assistant's sum at 3 adds 0, 1 and 2.
- `triangle_zero` passes with the assistant's definition: at `n = 0` both sums are empty. That is
  why one concrete check at 0 would not have caught the bug, and why the contract also checks 3.
- `two_mul_triangle` cannot be proved either: after peeling off the last term the step needs
  `2 * k + … = …` in a shape that `ring` cannot close, because the formula is false for this sum.
- The build and the absence of `sorry` are true and beside the point: a definition has no proof
  to check, so only theorems about it can judge it.

**A fix.** Sum over `Finset.range (n + 1)`, the numbers 0 to `n`; the extra 0 changes nothing:

```lean
def triangle (n : ℕ) : ℕ :=
  (Finset.range (n + 1)).sum (fun i => i)
```

Then `decide` proves `triangle_three` and `triangle_zero`, and `two_mul_triangle` follows by
`unfold triangle`, `induction n`, `rw [Finset.sum_range_succ, mul_add, ih]` and `ring` in the step
(the full file is next to this answer). `(Finset.Icc 1 n).sum (fun i => i)` is the sum over 1 to
`n` exactly; it is also right, and its proofs need the interval lemmas instead of
`Finset.sum_range_succ`.

**What the contract does not establish.** It pins `triangle` at two values and by one identity
for every `n`; the identity alone determines the function, so any definition that passes it is
the triangle numbers. It says nothing about how fast `triangle` evaluates for large `n`: the sum
adds `n + 1` terms, where `n * (n + 1) / 2` takes three operations.
