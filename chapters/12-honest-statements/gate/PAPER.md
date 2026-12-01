<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 12 paper item: why the page count is right, and what a weaker statement lets through

This part is graded by you, against "12-gate paper rubric" in `chapters/12-honest-statements/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then open the rubric.

## 1. The proof, in prose

The claim: for every number of rows `n`, with `p = (n + 9) / 10` (division that drops the remainder),

> `n ≤ 10 · p` and `10 · p < n + 10`.

Write a paper proof of five to ten sentences. Start from what division with remainder says about `n + 9` and `10`: there are a quotient and a remainder, and the remainder is less than 10. Then derive each inequality from that one equation. Say in words, at the end, what each inequality means for the pages: which one says no row is lost, and which one says no page is empty.

`omega` closes this in Lean without showing you any of these steps. The paper proof is the argument it found.

## 2. A wrong answer the weaker statement accepts

A teammate proposes the statement `∀ n, n ≤ 10 * f n`: "enough pages for every row".

1. Name one wrong page-count function this statement accepts, and say in one sentence why a reader of the results page would notice it.
2. Your statement adds "no page left empty". Consider the function "one row per page", `f n = n`. For which values of `n` does it satisfy your full statement, and what is the smallest `n` at which it fails? Show the two inequalities at that `n`.

## 3. The vacuous pull request

Pull request 3 of the audit claims a shard bound under three expiry rules. In three or four sentences: which hypothesis does Lean's warning name, why did `omega` never need it, and what happens when you try to choose a time to live that satisfies all three rules at once? Then say what one change to the rules would make the theorem worth proving, and whether the claimed bound of 30 would still hold.
