<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 12 twin paper item: why rounding up to a week is right, and a helper nobody proved

This part is graded by you, against "12-gate-twin paper rubric" in `chapters/12-honest-statements/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then open the rubric.

## 1. The proof, in prose

The claim: for every `n`, with `w = (n + 6) / 7` (division that drops the remainder) and `r = 7 · w`,

> `n ≤ r`, `r < n + 7`, and `r` is a multiple of 7.

Write a paper proof of five to ten sentences. Start from what division with remainder says about `n + 6` and `7`, and derive each of the three facts from that one equation. Then say why these three facts together leave only one possible value of `r` for each `n`.

## 2. A wrong answer the weaker statement accepts

A teammate proposes the statement `∀ n, n ≤ f n ∧ 7 ∣ f n`: "a multiple of 7, and at least `n`".

1. The function "always the next multiple of 7 above the last whole week", `f n = n / 7 * 7 + 7`, satisfies it. What is the smallest `n` at which this function and `roundUpTo7` give different results, and what does each give there?
2. Which clause of the full statement rejects that function at that `n`? Show the inequality.

## 3. The helper nobody proved

Pull request 1 of the twin's audit proves `multiple_add` in one line from a helper. In three or four sentences: why does `./prove check` print a warning on the helper's line and none on `multiple_add`'s, what does `./prove axioms` list for `multiple_add`, and why does that list, not the absence of a warning, decide your verdict?
