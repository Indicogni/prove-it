<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Statements

One block per theorem you proved, per definition you wrote and for your statement, witnesses included. Fill in all four lines. The English comes first: write it as you would explain the claim to a colleague who does not read Lean, then check that the Lean says the same, word for word. The last two lines are the reason the statement says something: the wrong version it rejects, or, for a theorem with a hypothesis, the witness that shows the hypothesis can hold.

The `RUBRIC.md` skills this file shows: **intent** (the English matches the Lean) and **acceptance** (every statement rejects something plausible).

---

## Part 1: the decider

### `Formula.evalB`

- **In English:** the value of a formula on a row is …, where an atom past the end of the row is …
- **In Lean:** your definition, as written in `Decider.lean`.
- **What rules out a wrong one:** which case of `eval_iff` fails for a wrong reading of `↔`, of `¬`, and of an atom past the end; and which hidden check runs a row where they differ.
- **Why that wrong reading is plausible:**

### `Formula.taut`

- **In English:**
- **In Lean:**
- **What rules out a wrong one:** the decider that always says `false`, and the theorem it breaks; the decider that checks the rows of one atom fewer, and the theorem it breaks.
- **Why those wrong deciders are plausible:**

### `sound`

- **In English:** for every formula and every list of propositions, if the decider says `true` for as many atoms as there are propositions, …
- **In Lean:** `theorem sound (env : List Prop) (f : Formula) (h : …) : …`
- **Wrong version it rejects, or witness:** the wrong decider it rejects, and the witness that applies it.
- **Why that wrong version is plausible:**

### `name_of_the_next_theorem`

- **In English:**
- **In Lean:**
- **Wrong version it rejects, or witness:**
- **Why that wrong version is plausible:**

---

## Part 2: the tactic

### `taut`

A tactic is not a statement, so this block is different. Fill in each line for the tactic you wrote.

- **In English, what it promises:** on a goal built from …, it either closes the goal with a proof that rests on … or fails with a message that …
- **What the kernel checks of that promise, and what it does not:**
- **One goal it refuses that a user might expect it to close, and why:**
- **One wrong tactic the hidden goals reject, and which goal rejects it:**

---

## Part 3: the hand-off

### `RowOk`

- **In English:** a row-finder is acceptable when, for every number of atoms and every formula, …
- **In Lean:** your statement, as written in `RowSpec.lean`.
- **Wrong versions it rejects:** one line per clause: which wrong row-finder only that clause rejects, the agent's among them.
- **Why those wrong versions are plausible:**

---

## One more statement of your own (optional)

One property of the decider, the row-finder or the tactic that the capstone does not ask for, in English and in Lean, with the wrong version it rejects. Ideas: `Formula.taut n f = true` exactly when `Formula.falsifier n f = none`; a formula with no atom has the same answer for every `n`; `Formula.taut` of `Formula.not f` is `false` whenever `f` is true in some row; a tautology stays one when you add atoms it does not mention. Prove it in your own copy if you like, never in a graded file.
