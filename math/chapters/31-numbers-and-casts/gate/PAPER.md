<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 31 paper item: a hypothesis that cannot hold, and the two-square inequality on paper

This part is graded by you, against "31-gate paper rubric" in
`math/chapters/31-numbers-and-casts/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric.

## 1. Why the shipped theorem says nothing

The teammate's theorem is `shortfall_refused` in `CastGate.lean`:

```lean
theorem shortfall_refused (paid fee : ℕ) (h : ((paid - fee : ℕ) : ℚ) < 0) : paid < fee
```

In three to five sentences, for a reader who knows what a natural number and a fraction are and
nothing about Lean:

- say in which number system the subtraction `paid - fee` happens, and what it gives when the fee
  is larger than the payment (use 3 and 5);
- say why the hypothesis `h` is false for every payment and every fee;
- say what a theorem with a hypothesis that never holds tells you about payments, and why Lean
  still accepts its proof.

## 2. The repaired theorem

State, in one sentence of words and once in symbols, what your `Shortfall paid fee` says, and the
theorem `repaired`. Then say in one or two sentences where the cast sits in your definition (or why
your definition needs none), and why that placement makes `Shortfall 3 5` true.

## 3. The two-square inequality for natural numbers, on paper

The claim: for all natural numbers `m` and `n`, `2mn ≤ m² + n²`. This is `two_mul_le_nat`.

Write the proof in four to six sentences, starting from the fact that a square is never negative,
`(m − n)² ≥ 0`. Your proof must:

- expand `(m − n)²` and say which rule of algebra each step uses;
- say in which number system the subtraction `m − n` must happen for the expansion to be true,
  and what goes wrong with the expansion when it happens in `ℕ` and `m < n` (try `m = 1`,
  `n = 3`);
- say how the statement, which is about natural numbers, follows from a fact about integers: which
  step moves it across, and why that step loses nothing.
