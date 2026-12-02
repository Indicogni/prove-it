---
id: 25-04-ex2
tier: core
minutes: 8
lesson: 25-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit three swaps

A teammate wants to speed up three functions of a request-log service by attaching a fast version to each spec with `@[implemented_by]`. Each pull request says "same function, faster". Lesson 25-04 showed that Lean checks only the types, so the claim is yours to check. The file holds the three pairs: one page of a dashboard, the first `n` status codes (`firstN`, `firstNFast`), the slowest response in a batch (`maxLatency`, `maxLatencyFast`), and the status of the most recent response in a log that is oldest first (`lastStatus?`, `lastStatusFast?`). For each pair there are two slots: `eqK` says the two agree on every input, and `neK` is its negation. Exactly one slot of each pair is true.

1. Look for a counterexample first. Try the edge inputs: the empty list, one element, two elements, the largest value first or last, a page size of 0 or 1. A line added to this file outside the GAPs fails the check, so evaluate candidates in a scratch copy: run `./prove my-proofs init` once, then `cp chapters/25-refinement/exercises/04-ex2-audit-three-swaps/SwapAudit.lean my-proofs/SwapScratch.lean`, add lines such as `#eval (firstNFast 2 [7, 8, 9], firstN 2 [7, 8, 9])` before its last line, and open it in the editor.
2. If you find an input where the two differ, prove `neK`: `intro h`, apply `h` to your input, and refute the result with `absurd` and `decide`, as lesson 11-02 did.
3. If you find none, prove `eqK`. A fold carries a running value, so the statement you can prove by induction is about any starting value, not only `0`. State that lemma in the `helpers` region and prove it with the running value left free, then use it at the start value.
4. Leave the other slot of each pair exactly as shipped, with its `sorry -- GAP` line.
5. For the pair that is true, decide which attribute the teammate should use instead of `@[implemented_by]`, and with which proof. You will need the answer in EXPLAIN IT.

If you fill both slots of a pair, the check names the false one and asks you to restore its GAP marker.

File: `chapters/25-refinement/exercises/04-ex2-audit-three-swaps/SwapAudit.lean`

Done when: `./prove check 25-04-ex2` prints "goal met: pass".
