---
id: CP4-paper
tier: checkpoint
minutes: 10
lesson: 41-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 4, paper item: a decided claim is true or false

This part is graded by you, against `solutions/checkpoints/CP4-after-42/paper/RUBRIC.md`. Write your answers on paper or in your own notes first, then open the rubric. It is short on purpose: it is the last part of the timed run.

A proof in sentences is how you explain a result to a reviewer, a teammate or a student, and here it also explains a line you have read many times in `./prove axioms`. Classify question 1 asked why `by_cases` on `n = 0` uses no axiom while `by_cases` on an arbitrary proposition uses three. This item is the reason, proved.

**The setting.** `p` is a proposition. `b` is a Boolean, `true` or `false`, and `hb` says that `b` is `true` exactly when `p` holds: `b = true ↔ p` (`↔` is read "if and only if"). Such a `b` is a *decision* for `p`: a value a program could compute, that answers the question `p` asks. For `p` being `n = 0`, the test `n == 0` is one.

## 1. The proof, in prose

The claim: `p ∨ ¬p`, `p` holds or it does not, proved from `b` and `hb`, without excluded middle and without any other axiom.

Write the proof in five to ten sentences. Split on something that has exactly two cases you can name, and say why that split needs no axiom. In each case, say which half of `hb` you use and what you conclude. In the case that ends in `¬p`, say what `¬p` means as something to prove (lesson 05-03), and name the contradiction you reach.

## 2. What the proof leans on

1. Why does the proof split on `b`, and not on `p`? What would a split on `p` itself assume?
2. Give a family of propositions, one for each input, for which no program computes the decision `b` for every input (lesson 41-04 names the classic one). A single proposition of the family always has a `b`, true or false, even when nobody can compute it; the question is about one program for all of them. Is `p ∨ ¬p` still a theorem of Lean for each of them, and which axiom does the proof then rest on?
3. In one sentence: what does `./prove axioms` listing "no axioms" for a proof by `by_cases h : n = 0` tell you about how that proof could be run?
