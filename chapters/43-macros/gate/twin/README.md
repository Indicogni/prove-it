---
id: 43-gate-twin
tier: gate
minutes: 50
lesson: 43-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 43, twin: clock times, a notation and two tactics

## Requirement

A booking system compares clock times. A time is a pair of natural numbers, hours then minutes, and `Before a b` says that `a` comes strictly before `b`: an earlier hour, or the same hour and an earlier minute. The job is the primary gate's, in a different small vocabulary: make such facts pleasant to state and cheap to prove.

The file supplies the definition and six locked statements. The notation, the two tactics and the proofs are yours: in this chapter the part you write from a blank page is the vocabulary, not the statements.

The course's hidden checks are appended to a copy of your file. They play the teammates who will use your vocabulary: written with your notation, proved by your tactics alone, on times you have not seen. They use other numerals, a variable hour, two comparisons joined by `∧`, a comparison under `¬`, a refutation whose facts come from another comparison, and a rule a teammate adds to `not_before` after yours. Any tactic can be extended this way, whether you declare it with `macro` or with `syntax`, and the teammate's newer rule is tried first (lesson 43-03); that check shows your tactic still works alongside it. The locked statements write `Before` by name; the statement lock compares them, outside your file, with the course's text.

Macros run while Lean reads a file, so the code you write here runs each time your file is checked.

## Required interface

Your file: `chapters/43-macros/gate/twin/Before.lean`, namespace `Before`.

| Part | What it is |
|---|---|
| `Before (a b : Nat × Nat) : Prop` | supplied: `a.1 < b.1 ∨ (a.1 = b.1 ∧ a.2 < b.2)`; `a.1` is the hour and `a.2` the minute (lesson 05-01) |
| region `s1`: a notation | `a ≺ b`, read "a comes before b", for `Before a b`; `≺` is typed `\prec`. It does not chain, it binds more loosely than `+`, and in `a ≺ b ∧ b ≺ c` each side of `∧` is one comparison. Choose the level and the slot levels |
| region `s2`: the tactic `before` | declared with `macro`; proves `Before a b` whenever it follows by linear arithmetic from the inequalities and equations in context, with numerals or variables |
| region `s3`: the tactic `not_before` | proves `¬ Before a b` from linear facts, including facts inside a hypothesis `Before c d` |

| Theorem (locked) | Statement |
|---|---|
| `nine_before_ten` | `Before (9, 30) (10, 0)` |
| `same_hour` | `(h m : Nat) : Before (h, m) (h, m + 1)` |
| `later_hour` | `(h m m' : Nat) : Before (h, m) (h + 1, m')` |
| `not_self` | `(t : Nat × Nat) : ¬ Before t t` |
| `hour_le` | `(a b : Nat × Nat) (h : Before a b) : a.1 ≤ b.1` |
| `not_back` | `(a b : Nat × Nat) (h : Before a b) : ¬ Before b a` |

Witnesses: hidden theorems apply `hour_le` and `not_back` where their hypotheses hold. Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy and refused constructs: as for the primary gate (`chapters/43-macros/gate/README.md`).

## What the grader checks

`./prove check --gate 43 --twin` grades the file with the hidden checks appended, with the same checks as the primary gate: unchanged lines outside the GAP regions, the statement lock read without your notation and rules, no `sorry` and standard axioms, hidden checks that elaborate and still state what the course wrote, witnesses, the tactic policy and the refused constructs.

The paper item is `PAPER.md` in this folder; its rubric is "43-gate-twin paper rubric" in `chapters/43-macros/HINTS.md`.

Done when: `./prove check --gate 43 --twin` prints "goal met: pass".
