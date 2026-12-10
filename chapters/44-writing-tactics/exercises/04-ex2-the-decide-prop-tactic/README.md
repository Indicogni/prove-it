---
id: 44-04-ex2
tier: core
minutes: 18
lesson: 44-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The decide_prop tactic

`DecidePropTactic.lean` supplies the reflection development of lesson 44-04: `Formula` (with `deriving ToExpr`), `Formula.eval`, `Formula.evalB`, `assignments`, `Formula.taut`, the soundness theorem `sound`, and the reader `reify` with its atom table `atomIndex`. The tactic that joins them is missing. Write it.

Lesson 44-04 printed a `decide_prop` in full. Yours must do one thing more, so start from the lesson's plan and extend it rather than copy it.

The lesson's tactic refuses a goal such as `Nat → True → True` only by accident: it reads `Nat` as an atom, builds `sound [Nat, True] …`, and `check` rejects that term with "Application type mismatch", a message about a term the user never wrote. A tactic should say what is wrong with the goal in the user's terms. A **proposition** is a term whose type is `Prop`; `Nat` is a type of data, whose type is `Type`, so it is not one.

1. In GAP `s1`, declare the tactic `decide_prop` with `elab`. In this order, it checks that the goal is a proposition, and if not, stops with `throwError m!"decide_prop: not a proposition:{indentExpr t}"`, where `t` is the goal. It reads the goal with `reify`, checks each atom of the atom table in order, and stops with the same message naming the first atom that is not a proposition. It runs `Formula.taut`, and when that says `false`, stops with `throwError` and a message that shows the goal. Last, it builds the proof by applying `sound`, checks the whole term and compares its type with the goal before it assigns it, as the lesson does. Definitions of your own go in region `helpers`, above it. Finding the Lean function that answers "is this term a proposition?" is part of the exercise (hint 2 names it); any Lean API name you find is allowed here, as in Gate 44.
2. In GAPs `g1` and `g2`, prove `and_swap` and `chain` with your tactic.

The goals have their propositions as parameters, `(p q : Prop)`, as in the lesson. The closed form of the hook, `∀ p q : Prop, …`, is the Stretch (`44-04-ex3`).

Code you can write: `let x ← e`, `if … then … else`, `match`, and `return` or `pure` inside `do`, with `throwError m!"…"` for messages. To walk the atoms, recurse on a `List` (`atoms.toList`) with `match`; `for … in` and `xs[i]` are not on every Mastery path, and `unless` and `let … | …` are not part of the course (write `if !(…) then` and `match`).

The check asks that both proofs use `sound`, and refuses a `macro`, a quotation or a call that runs another tactic in your regions. The hidden checks use your tactic on goals you have not seen: a proposition written twice, atoms such as `n = 1`, a `∀` over numbers inside the statement, Peirce's law, five atoms, and atoms that `intro` made immediately before the tactic runs. Three must be refused on the tactic's line: `p → q`, which is false in one row; `Nat → True → True`, whose first atom is a type, refused with the message naming `Nat`; and `Nat → Nat`, which is not a proposition at all, refused with the message naming `Nat → Nat`. Your elaborator runs while Lean checks this file; read any code you did not write before you check it.

About 18 minutes.

File: `chapters/44-writing-tactics/exercises/04-ex2-the-decide-prop-tactic/DecidePropTactic.lean`

Done when: `./prove check 44-04-ex2` prints "goal met: pass".
