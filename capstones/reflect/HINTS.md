<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: the reflect capstone

Four hints for each part. Open one at a time, and try again after each.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the move or the check the part turns on.
- **Hint 3** gives the first lines, the key lemma or the command whose output is the evidence.
- **Hint 4** says where the full solution is. It never pastes it here.

`./prove hint capstone-reflect-decider 2` prints a hint and records the level on your machine (and `-tactic`, `-handoff`). Opening hint 3 or 4 means the part is "passed with help". The hints are also in plain view in this file, and nothing records what you read here: name the hints you opened in your `MEMO.md`. It is an honour system, as in every part of the course.

### capstone-reflect-decider hint 1
Write the truth value of a formula on one row, and a function that says whether the formula is `true` on every row. Then prove that the truth value agrees with what the formula means, that the function never says `true` for a formula that can be false, and that it never says `false` for one that is true on every row.

### capstone-reflect-decider hint 2
`eval_iff` is an induction on the formula, one case per constructor. In each case, unfold both readings with `simp only [Formula.evalB, Formula.eval, …]`, turn the `Bool` equation into a statement with `Bool.and_eq_true`, `Bool.or_eq_true` or `Bool.not_eq_true'`, and use the induction hypotheses. Where a `Bool` value stays stuck inside, split on it with `cases`. `sound` and `complete` both go through `List.all_eq_true`; `complete` needs the length of every row of `assignments n`, which is a lemma of its own.

### capstone-reflect-decider hint 3
For `iff`: `simp only [Formula.evalB, Formula.eval, ← iha, ← ihb]`, then `cases` on the value of `a.evalB …` and on that of `b.evalB …`, then `simp` in each of the four cases. For `sound`: `rw [← eval_iff]`, `unfold Formula.taut at h`, `rw [List.all_eq_true] at h`, `apply h`, and the row is in the table by `mem_assignments` and `List.length_map`. The length lemma: induction on `n`, and in the step `List.mem_flatMap` gives the shorter row and the two ways it was extended. The witnesses `peirce_by_hand` and `deMorgan_by_hand`: `rfl` (the kernel computes the length and runs the decider; `decide` refuses a goal that mentions `p` and `q`).

### capstone-reflect-decider hint 4
The reference is `solutions/capstones/reflect/decider/Decider.lean`. Reading it before you pass marks the part "passed with help".

### capstone-reflect-tactic hint 1
Write a tactic that reads the goal as a formula over a table of atoms, closes it with `sound` when the formula is a tautology, and otherwise fails with a message that names a row in which it is false. It must also handle `∀ p q : Prop, …`, and goals with twelve atoms, within the heartbeat budget.

### capstone-reflect-tactic hint 2
Start from lesson 44-04's `atomIndex`, `reify` and `decide_prop`, and add a case to `reify` for each new connective: `True`, `False`, `Not`, `Or`, `Iff`. Test the arrow's domain with `isProp`. Let `Formula.falsifier` decide between closing and refusing. When you close, do not ask the elaborator to check the whole term with `check`: check with `isDefEq` that `Formula.eval env f` is the goal, assign the term, and let the kernel run the decider when it checks `Eq.refl true`.

### capstone-reflect-tactic hint 3
The elaborator's skeleton: `elab "taut" : tactic => withMainContext do`, then introduce the leading propositions and `replaceMainGoal` with the new goal, then `goal.withContext do`, `let target ← instantiateMVars (← goal.getType)`, `let (f, atoms) ← (reify target).run #[]`, and `match f.falsifier atoms.size with`. The closed form: a recursive `MetaM` function with a fuel argument that matches `← whnfR (← goal.getType)` against `Expr.forallE n (Expr.sort Level.zero) _ _` and calls `goal.intro n`; its `0` case is `pure goal` (a bare `return` outside `do` is refused). The message: `m!"{a} := {b}"` for each pair of `atoms.toList.zip row`, joined with `MessageData.joinSep`.

### capstone-reflect-tactic hint 4
The reference is `solutions/capstones/reflect/tactic/Taut.lean`, and the goals the grader appends are in `solutions/capstones/reflect/tactic/Hidden.lean`. Reading either before you pass marks the part "passed with help".

### capstone-reflect-handoff hint 1
Say what a function that reports a refuting row must do, for every number of atoms and every formula, as one statement. Prove it for the team's function. Then show that the agent's function meets the draft contract and still reports, for some formula, a row in which that formula is `true`.

### capstone-reflect-handoff hint 2
The draft has two clauses: no row exactly for a tautology, and a row has one value per atom. Write both, then ask what a user does with the row: they check that the formula is `false` there. That is the clause the draft forgot. `∀ v ∈ fz x.1 x.2, …` reads "for the row, if there is one". For `agent_lies`, `#eval agentFalsifier 2 (Formula.imp (Formula.atom 0) (Formula.atom 1))` in a scratch copy shows the row.

### capstone-reflect-handoff hint 3
The helper for a found row: `List.mem_of_find?_eq_some` puts it in the table, so it has `n` entries; `List.find?_some` says the search's test is `true` on it, which `Bool.not_eq_true'` turns into `f.evalB v = false`. The evidence for the verdict is `./prove ai-check capstones/reflect/impl/agent-handoff/TautRows.lean --against <your copy of the contract>`, after you add the missing clause to your copy; its output names the theorem the reply lacks on a "statement-lock:" line.

### capstone-reflect-handoff hint 4
The reference is `solutions/capstones/reflect/handoff/RowSpec.lean`, with the protected verdict and answers beside it, and the tightened contract in `solutions/capstones/reflect/handoff/contract/`. Reading them before you pass marks the part "passed with help".
