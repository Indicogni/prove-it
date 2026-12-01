<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 10 paper item: explain what the automation did

This part is graded by you, against "10-gate paper rubric" in `chapters/10-automation/HINTS.md`.
Write your answers in your own `NOTES.md` (`./prove notes 10`) or on paper, then open the rubric.

## 1. The sum of the first n even numbers, in prose

The claim of `sumEven_eq`: for every natural number `n`,

> 2 + 4 + … + 2n = n(n + 1).

`sumEven` is defined by two equations: `sumEven 0 = 0`, and `sumEven (n + 1) = 2(n + 1) + sumEven n`.

Write a proof by induction on `n` in plain mathematical prose, without Lean. Say what the base
case claims and why it holds. In the step, say what you assume, what you must show, and which
equation of `sumEven` you use. Write the algebra that turns `2(n + 1) + n(n + 1)` into
`(n + 1)(n + 2)` as a chain of equalities, one rule per link.

## 2. What did `omega` do in your Lean proof?

Your proof of `sumEven_eq` ends with a tactic that closes an arithmetic goal. In two or three
sentences: what did the goal look like right before that tactic (read it in the Infoview), which
subterms did `omega` treat as atoms, and why did the step before it have to multiply out the
products first?

## 3. Why one tactic and not another

Pick two Part A goals that you closed with different tactics. For each, in one or two sentences:
name the shape of the goal, say why your tactic's territory covers it, and name a tactic from this
chapter that fails on it and why. For example, a goal with a variable in it is outside one
decider's territory however small the numbers are.

## 4. The prime that the decider could not reach

`decide` on `¬ Prime 299` (after `unfold Prime`) hits Lean's recursion limit. In two or three
sentences: what does that failure say about the statement, and what does it not say? What did your
proof name instead, and why is that proof the kind a human reader can check?
