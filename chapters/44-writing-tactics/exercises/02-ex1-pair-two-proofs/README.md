---
id: 44-02-ex1
tier: warm-up
minutes: 5
lesson: 44-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pair two proofs

Write the term elaborator `pair% a b`: from a proof `a` of `p` and a proof `b` of `q`, a proof of `p ∧ q`. It is `swap%` from the lesson with less to do.

1. In the GAP `s1`, declare the syntax and its elaborator in one `elab` command: the atom `"pair% "`, two arguments of kind `term:max`, and the category `term`.
2. Elaborate both arguments with `elabTerm`, as `swap%` does with its one argument.
3. Return `And.intro a b`, built with `mkAppM`, so that the implicit arguments of `And.intro` are filled in and checked for you.

The theorem `both_hold` below the GAP is supplied and already uses `pair%`. Until your `elab` declares the syntax, Lean reads `pair% hp hq` as the unknown name `pair` followed by `% hp hq`, so the starter stops there with "Unknown identifier". That is the starter state.

The course's hidden checks then use `pair%` on goals the file does not state, including one `pair%` inside another. Your elaborator runs while Lean checks the file, during `./prove check` too.

Repo path: `chapters/44-writing-tactics/exercises/02-ex1-pair-two-proofs/PairElab.lean`

Done when: `./prove check 44-02-ex1` prints "goal met: pass".
