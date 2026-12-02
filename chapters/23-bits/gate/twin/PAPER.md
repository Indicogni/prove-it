<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 23 twin paper item: how a wrapped sum gives itself away

This part is graded by you, against "23-gate-twin paper rubric" in `chapters/23-bits/HINTS.md`.
Write it after the file passes, in your own `NOTES.md` (`./prove notes 23`) or on paper, then open
the rubric.

Throughout, `a` and `b` are natural numbers below `2 ^ 64` (the values of two `UInt64` words), and
`w` is the value of the word `a + b`: the true sum modulo `2 ^ 64` (lesson 23-01).

## 1. The test

Prove, in prose: `w < a` holds if and only if `a + b ≥ 2 ^ 64`. Split on whether the true sum
fits. When it fits, what is `w`, and why is it not below `a`? When it does not fit, what is `w`
(subtract once), and why is it below `a`? Say where you use `b < 2 ^ 64`.

## 2. The neighbouring tests

Each of these tests is computed on `UInt64` words, so every `+` in it wraps. For each one, say
whether it detects a wrap exactly, and if not, give one pair `a`, `b` where it answers wrongly:

- `a + b < b`;
- `a + b ≤ a`;
- `a + b < a + 1`.

## 3. The cap

`satAdd_toNat` says the result is `min (a + b) (2 ^ 64 - 1)` as a number. In one or two sentences,
say why the rate limiter is safe with a capped count but not with a wrapped one, and name one thing
the capped count can no longer tell the limiter.
