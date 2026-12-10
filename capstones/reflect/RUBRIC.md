<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: the reflect capstone

The tools grade D1 to D3 (`BRIEF.md`). This rubric scores the four documents of D4, and through them the judgement the tools cannot see. Score yourself honestly: the score is recorded nowhere, and its only use is to show you which skill to practise next.

## The caps come first

A capstone whose statements say nothing cannot earn credit for explaining them. Apply these caps before you score:

| If … | then … |
|---|---|
| `./prove check --capstone reflect` does not pass | every skill scores at most 1 |
| a block in `STATEMENTS.md` has an empty last line: no wrong version it rejects, and, for a theorem with a hypothesis, no witness | **acceptance** scores at most 1 |
| your hand-off verdict in `MEMO.md` has no `./prove` command as its evidence | **evidence** scores 0 |
| your `CONTRACT.lean` is the first draft unchanged, or does not elaborate | **acceptance** scores 0 |
| `DECISIONS.md` has no "Not proved" section, or the section is empty | **abstraction** and **evidence** score at most 1 |

## The seven skills

Each skill scores 0, 1, 2 or 3. A 3 is the standard in the right-hand column; a 2 is solid work with one gap; a 1 is present but thin; a 0 is missing.

| Skill | Where it shows | 3 looks like |
|---|---|---|
| `reading-goals`: reading proof states and error messages | `MEMO.md`, "What I learned from Lean" | You name one step where you were stuck, say what the goal or the message was in your own words, and what you changed. Good candidates: the `iff` case of `eval_iff` after `simp only`, and the two `Bool` values left to split; a "(kernel)" error from a term your tactic built, and which part of your code it pointed at; a heartbeat timeout on the eight-atom goal and where the time went; a refusal from your own tactic on a goal you expected it to close. |
| `intent`: stating what you mean as a theorem | `STATEMENTS.md`, English column | Every English sentence can be checked against its Lean statement word by word: "for every list of propositions", "for every row with `n` entries", the same hypotheses, nothing added. For `evalB`, `taut` and `RowOk`, the English came first and the Lean says the same. |
| `evidence`: knowing what a proof, a test, a decider or a check covers | `MEMO.md`, the evidence table and the verdict | The verdict names the command and the line of its output that decides it, and says why the run against the draft was not enough. The evidence table says, for each method you used (`#eval` on a formula, `rfl` in the witnesses, `sound` for every formula, the kernel's run of the decider for one goal, `fail_if_success` on a refused goal, mutation against the wrong row-finders, `ai-check`), what it covers and what it leaves, in this capstone's terms. You say who computes the decider's answer in a proof by `taut` and why that is not an extra axiom, and what `native_decide` would change. |
| `adversarial-inputs`: edge cases such as unused atoms, repeated atoms and goals that are not formulas | `DECISIONS.md` | You list the inputs where something could go wrong and what your definitions and your tactic do there: a formula with an atom past the end of the row; a table for fewer atoms than the formula mentions; the empty table (`n = 0`); the same atom written twice, or written two ways that unfold to the same term; an arrow from a type of data (`Nat → p`); a `∀` whose body uses its variable; `¬ p` against `p → False`; a definition that hides a connective; `True` and `False` as atoms or as constants; twelve atoms. For each, whether `taut` does what a user would want. |
| `abstraction`: choosing definitions, models and invariants | `DECISIONS.md` | Every modelling choice is named with its reason and one alternative: a row as a `List Bool` read with `getD`, against a function `Nat → Bool`; `eval` over `List Prop` with `False` past the end; the table built by `assignments`, against a recursive split on each atom; sharing atoms with `isDefEq`, against syntactic equality; the decider run by the kernel, against running it in the elaborator; `↔` as one connective, against two implications. The "Not proved" section is specific: what the reader leaves out, the message, constructive proofs, speed on large tables, goals with hypotheses. |
| `acceptance`: statements an implementer or an agent cannot game | `STATEMENTS.md`, `CONTRACT.lean`, `MEMO.md` "The hand-off" | Each statement has the wrong version it rejects and why that wrong version is plausible. Your contract rejects the agent's row-finder and the one that never reports a row, and you name one more row-finder an agent could hand back that meets every statement of your contract and is still not what the team wants, with the statement you would add or why none can. |
| `search`: finding, reading and applying library facts | `MEMO.md`, "What I learned from Lean" | You name each library fact and API function you used (the `Bool` and list facts of `eval_iff` and `sound`, `isDefEq`, `isProp`, `mkListLit`, `toExpr` and the others of your reader), how you found or checked each one (`#check`, `simp?`, `exact?`, the docstring in your editor), and which you tried and dropped. |

## Reading your score

- **18 to 21**: you can do this on your own work. Keep these documents as your template for the next tactic or checker you write.
- **12 to 17**: redo the document for your lowest skill. The lessons beside each skill below are where to look.
- **below 12**, or any cap applied: go back to the lesson named beside your lowest skill: `reading-goals` 44-03 and 11-01; `intent` 12-01; `evidence` 12-05 and 44-04; `adversarial-inputs` 12-03; `abstraction` 44-04 and 43-05; `acceptance` 45-02 and 12-04 (on the software path, also 26-05); `search` 11-03 and 44-02.
