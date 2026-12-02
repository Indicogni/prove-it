<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 31 twin paper item: an empty shelf, and pairs among nothing

This part is graded by you, against "31-gate-twin paper rubric" in
`math/chapters/31-numbers-and-casts/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric.

## 1. Why the shipped theorem says nothing

The teammate's theorem is `stock_short` in `CastGateTwin.lean`:

```lean
theorem stock_short (stock sold : ℕ) (h : ((stock - sold : ℕ) : ℚ) < 0) : stock < sold
```

In three to five sentences, for a reader who knows what a natural number and a fraction are and
nothing about Lean: say in which number system `stock - sold` is computed and what it gives for a
stock of 7 and 9 sold; say why the hypothesis is false for every stock and every sale; and say what
the theorem tells you about the warehouse as a result.

## 2. The repaired theorem

State, in one sentence of words and once in symbols, what your `Oversold stock sold` says, and the
theorem `stock_repaired`. Say where the cast sits in your definition (or why it needs none).

## 3. The pairs formula at zero, on paper

The claim: for every natural number `n`, the number `n(n − 1)/2`, computed in `ℕ` and then read in
`ℚ`, equals `n(n − 1)/2` computed in `ℚ`. This is `pairs_rat`.

In four to six sentences:

- say why `n(n − 1)` is always even, so that the division by 2 in `ℕ` loses nothing;
- say why the cast cannot pass through `n − 1` when `n = 0`: compute `n − 1` in `ℕ` and in `ℚ`
  at `n = 0`;
- say why the statement is still true at `n = 0`, although that step fails there, and why the
  proof therefore splits into the case `n = 0` and the case `1 ≤ n`.
