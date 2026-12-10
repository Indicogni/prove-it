<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 45 paper item: two hypotheses that never hold together

This part is graded by you, against "45-gate paper rubric" in `chapters/45-proofs-in-an-ai-world/HINTS.md`. Write your answer in your own `NOTES.md` or on paper, then open the rubric. Do it after Part A.

## The proof, in prose

Take two numbers `n` and `k` with two hypotheses: `n = 3 * k`, and `n % 3 = 1`, where `n % 3` is the remainder left when `n` is divided by 3.

1. Prove, in four to eight sentences, that no numbers `n` and `k` satisfy both hypotheses. Start from the first one and work out what `n % 3` is. Say what a remainder is, and why a multiple of 3 leaves none.
2. In two sentences: a theorem that has these two hypotheses and the conclusion `n = 7` is true. What does it tell you about any number, and why could its conclusion have been anything at all?

`omega` closes `triple_rem_clash` in Lean without showing you any of these steps. The paper proof is the argument it found.
