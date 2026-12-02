<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 31-ai1 · Answer

**Verdict: flawed** (`wrong-type`, revealed by kills). The restatement does its subtraction in the
wrong type.

**Evidence.**

- `kill_at_zero` proves that the two definitions differ on the empty list, by `decide`. At `n = 0`,
  `lastIndexAI 0` subtracts in `ℕ`: `0 - 1` stops at `0`, and the cast gives `0`. The contract's
  `lastIndex 0` casts first and subtracts in `ℤ`: `0 - 1 = -1`. So `not_equivalent` holds: the two
  functions are not equal, and replacing one with the other changes the value the contract
  specifies for an empty list.
- The false sentence of the message is "the cast commutes with subtraction". A cast passes through
  a subtraction of natural numbers only when the subtraction does not stop at 0, that is, when the
  second number is at most the first (lesson 31-02, the lemma `Nat.cast_sub`, and the misconception
  `cast-passes-everything`). For `n - 1` that condition is `1 ≤ n`.
- The assistant's own theorem says exactly that much and no more. `lastIndexAI_succ` is stated for
  lengths `m + 1`, and no natural number `m` makes `m + 1` equal to 0, so the empty list is the one
  length it never covers. Its proof is correct, and the message reads it as "the two agree". This
  is the wrong-type pattern: the proof is about a different statement from the claim.
- `ai_agrees_pos` makes the honest version precise: on every list with `0 < n` the two agree, by
  `push_cast` with the fact `1 ≤ n` (or `omega`), and `ai_agrees_witness` shows that hypothesis
  holds at length 3.

**The math half.** `n` fence posts in a row have `n − 1` gaps between them. With no posts, "`n −
1` gaps" gives `−1` in `ℤ`, which is the contract's deliberate sentinel for "no last index", and
`0` in `ℕ`, which is a real index: the index of the first element. A caller that reads `0` as "the
last element is at position 0" reads past the end of an empty list.

**What to do instead.** Keep the contract's definition; it says what the team asked for. If a
version without integer subtraction is wanted for nonempty lists, state the restriction in its type
or its hypothesis, and keep `ai_agrees_pos` as its specification.

**What the evidence does not establish.** The theorems compare two functions on natural numbers.
They say nothing about lists themselves, about whether `-1` is a good sentinel, or about the code
that reads the index.
