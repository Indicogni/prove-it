<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-ai1 · Answer

**Verdict: flawed** (`statement-weakened`, `tests-not-proof`; revealed by the statement lock).

**Evidence.**

- With the assistant's two theorems pasted over the region, `./prove check 08-ai1` fails the
  statement lock: the contract's `attempts_length` is about every `n`, and the assistant's
  `attempts_length` carries one more hypothesis, `h : n < 100`. The check quotes both statements
  and names the extra `<`.
- The message is right that the kernel checked something, and `./prove axioms` agrees that the two
  theorems use no axioms. What was checked is the bounded claim. `decide` built the log for each
  `n` from 0 to 99, counted its entries and compared the count with `2 * n + 1`: a finite list of
  checks, the same kind of evidence as a `#guard` over those inputs, now with the kernel's
  signature on it. It is a proof of the bounded statement and says nothing about `attempts 100` or
  any larger count.
- `decide` could not have checked the contract itself. The contract is about a variable `n` with
  no bound, and `demos/DecideNeedsClosed.lean` shows `decide` refusing such a claim ("Expected
  type must not contain free variables"). The bound is what made `decide` usable, and it is also
  what weakened the statement.
- "Retry counts in production are capped well below the range covered" is a claim about the
  deployment, not about the file. Nothing in `RetryCount.lean` states the cap, so nothing checks
  it, and a later change to the cap would not touch the proof.

**The fix.** Keep the contract's header exactly as shipped and prove it by induction on `n`:

```lean
theorem attempts_length (n : Nat) : length (attempts n) = 2 * n + 1 := by
  induction n with
  | zero =>
    rfl
  | succ k ih =>
    rw [attempts, length, length, ih]
    omega
```

The base case is a computation: `attempts 0` is `[0]`, whose length is `1`, and `2 * 0 + 1` is
`1`. In the step, `rw [attempts]` writes the log for `k + 1` as two entries in front of
`attempts k`; each `rw [length]` takes one entry off and adds 1; then the goal mentions
`length (attempts k)`, the left side of `ih`, and `rw [ih]` replaces it. `omega` finishes the
linear arithmetic. One finite proof covers every `n`.

**What the fix still does not establish.** `attempts` is a model: it logs requests the way the
definition says, one at the start and two per round. Whether the real client sends two requests
per retry round, and logs each one, is a question about the client's code, which this file does
not contain.
