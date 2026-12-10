---
id: 44-02-ex2
tier: core
minutes: 8
lesson: 44-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Apply an implication

Write the term elaborator `mp% h a`: from a proof `h` of `p → q` and a proof `a` of `p`, the proof `h a` of `q`. A configuration rule written as `Implies p q` must work too, so the elaborator has to look through a definition.

1. In the GAP `s1`, declare `mp%` with two `term:max` arguments, and elaborate both.
2. Compute the type of `h` with `inferType`, then `whnf` it. An implication `p → q` is an `Expr.forallE` (lesson 44-01); `match` on it with the full constructor pattern and name its binder type, the premise.
3. Ask `isDefEq` whether the type of `a` is the premise. If it is, return `mkApp h a`. `mkApp` checks nothing, which is why you check first.
4. In every other case, `throwError` a message that says what was expected and what was found, with `indentExpr` around each term.

The two theorems below the GAP are supplied and use `mp%`; the starter stops at the first use with "Unknown identifier", because the syntax does not exist until your `elab` declares it.

The hidden checks use `mp%` on statements you have not seen, including one where the premise is written `Implies p q` and the argument proves `p → q`. They cannot test your messages: a use that your elaborator refuses does not elaborate, so no theorem can contain it. Test your messages yourself in the editor, below the theorems, on a proof of `p ∧ q` in place of `h`, and on an argument of the wrong type, then delete the test.

This is the code variant. The math variant, `44-02-ex2m`, practises the same skill on divisibility; do either.

Repo path: `chapters/44-writing-tactics/exercises/02-ex2-apply-an-implication/MpElab.lean`

Done when: `./prove check 44-02-ex2` prints "goal met: pass".
