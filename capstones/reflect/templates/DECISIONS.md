<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions

Every formal statement rests on choices made before any proof: how a row is represented, what an atom past the end means, what the reader takes apart. Name each choice, give the reason, and give one alternative you did not take. Then say, as precisely as you can, what your theorems do **not** say. The `RUBRIC.md` skills this file shows: **abstraction**, **adversarial-inputs**, and part of **evidence**.

## Modelling choices

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| A row is a `List Bool`, read with `getD`, and an atom past the end is `false` | | |
| `Formula.eval` takes a `List Prop`, and an atom past the end means `False` | | |
| The decider tries every row of `assignments n` | | |
| `↔` is a connective of its own, not two implications | | |
| The reader takes apart `∧`, `∨`, `¬`, `→`, `↔`, `True`, `False`; everything else is an atom | | |
| An arrow is an implication only when its domain is a proposition and its body does not use its variable | | |
| Two atoms are the same when `isDefEq` says so | | |
| The kernel runs the decider; the tactic's own run only chooses between closing and refusing | | |
| `RowOk` asks for these clauses: … | | |
| … | | |

## Edge cases

For each input where something could go wrong, write what your definitions and your tactic do there, and whether that is what a user of `taut` would want (lesson 12-03).

| Input | What happens | Wanted? |
|---|---|---|
| a formula with an atom past the end of the row | | |
| `Formula.taut 0 f` and `Formula.falsifier 0 f`: the table with one empty row | | |
| the same atom written twice, or two terms that unfold to the same one | | |
| `¬ p` written as `p → False` | | |
| `Nat → p`, and `∀ n : Nat, f n = n` | | |
| a refusal whose row no real situation matches: `2 + 2 = 4` (one atom, refused with it `false`), and `Nat → p` beside `p` (two atoms that are not independent) | | |
| a connective hidden behind a definition, such as `def both (p q : Prop) := p ∧ q` | | |
| a goal that holds only because of a hypothesis in the context | | |
| a tautology with twelve atoms, and one with twenty | | |
| | | |

## Not proved

What your theorems leave open. Be specific: name the property, and say why it matters or why it does not. Some places to look: that the reader reads every goal you would call propositional; that a refusal message names a row in which the goal is false; that a proof by `taut` is constructive (look at its axioms); how the cost grows with the number of atoms; goals with hypotheses; that the kernel, the compiler that runs your tactic, and `./prove` do what they are trusted for.

-
-
-
