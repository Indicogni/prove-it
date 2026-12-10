---
id: 45-05-ex1
tier: warm-up
minutes: 5
lesson: 45-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One law implies another

Two questions of the Equational Theories Project's kind, at the size of `examples/MagmaLaws.lean`. A magma is a type with one operation `op : α → α → α` and no law assumed. The file states three laws as definitions: `RightProj` (`op x y = y`), `Assoc` and `Comm`.

1. `rightProj_assoc` (GAP `g1`): in every magma, the right-projection law implies associativity. The proof has to work for every type `α` and every `op` that meets the law, so no table helps; rewrite with the law, as `leftProj_assoc` in the example does.
2. `assoc_not_comm` (GAP `g2`): associativity does not imply commutativity. Here one magma is enough: `leftOp` on `Bool`, whose answer is always its first input. Show that it is associative and not commutative. After you open the definitions, each of those is a closed statement about `Bool` that `decide` can evaluate.

The last theorem in the file applies `rightProj_assoc` to the right projection on `Bool`, so the hypothesis of your first theorem can hold. It passes once your proof does.

The file is `chapters/45-proofs-in-an-ai-world/exercises/05-ex1-one-law-implies-another/MagmaImplication.lean`.

Done when: `./prove check 45-05-ex1` prints "goal met: pass".
