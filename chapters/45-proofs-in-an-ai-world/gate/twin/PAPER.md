<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 45 twin paper item: even is never odd

This part is graded by you, against "45-gate-twin paper rubric" in `chapters/45-proofs-in-an-ai-world/HINTS.md`. Write your answer in your own `NOTES.md` or on paper, then open the rubric. Do it after Part A.

## The proof, in prose

Take two numbers `a` and `b` with one hypothesis: `2 * a = 2 * b + 1`.

1. Prove, in four to eight sentences, that no numbers `a` and `b` satisfy it. Work out the remainder each side leaves when divided by 2, say why the two remainders differ, and why that settles it for every `a` and `b`, not only the ones you tried.
2. In two sentences: a theorem that has this hypothesis and the conclusion `a = 100` is true. What does it tell you about `a`, and what would a reader learn from its axiom list or its proof's length about that?

`omega` closes `even_odd_clash` in Lean without showing you any of these steps. The paper proof is the argument it found.
