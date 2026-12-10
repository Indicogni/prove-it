---
id: 44-04-ex2
tier: core
minutes: 18
lesson: 44-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The decide_prop tactic

`DecidePropTactic.lean` supplies the reflection development of lesson 44-04: `Formula` (with `deriving ToExpr`), `Formula.eval`, `Formula.evalB`, `assignments`, `Formula.taut`, the soundness theorem `sound`, and the reader `reify` with its atom table `atomIndex`. The tactic that joins them is missing. Write it.

1. In GAP `s1`, declare the tactic `decide_prop` with `elab`. It reads the main goal with `reify`, runs `Formula.taut`, and proves the goal by applying `sound`. Before it assigns the proof, it checks the whole term and compares its type with the goal, so that a goal it cannot prove is refused on the tactic's own line and never reaches the kernel. When `Formula.taut` says `false`, it stops with `throwError` and a message that shows the goal. Definitions of your own go in region `helpers`, above it.
2. In GAPs `g1` and `g2`, prove `and_swap` and `chain` with your tactic.

The goals have their propositions as parameters, `(p q : Prop)`, as in the lesson. The closed form of the hook, `∀ p q : Prop, …`, is the Stretch (`44-04-ex3`).

The check asks that both proofs use `sound`, and refuses a `macro`, a quotation or a call that runs another tactic in your regions. The hidden checks use your tactic on goals you have not seen: a proposition written twice, atoms such as `n = 1`, a `∀` over numbers inside the statement, Peirce's law, five atoms, and atoms that `intro` made immediately before the tactic runs. Three of them must be refused on the tactic's line: `p → q`, which is false in one row; `Nat → True → True`, whose first atom is a type, not a proposition; and `Nat → Nat`, which is not a proposition at all. Your elaborator runs while Lean checks this file; read any code you did not write before you check it.

About 18 minutes.

File: `chapters/44-writing-tactics/exercises/04-ex2-the-decide-prop-tactic/DecidePropTactic.lean`

Done when: `./prove check 44-04-ex2` prints "goal met: pass".
