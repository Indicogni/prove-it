---
id: capstone-reflect-handoff
tier: capstone
minutes: 150
lesson: 45-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part 3: the hand-off

When `taut` refuses a goal, its message names a row of the truth table in which the formula is false. The user reads that row and decides what to do: fix the statement, add a hypothesis, or look for the bug the row points at. So the row is a claim, and the user acts on it. It is a claim about the formula `taut` read, with every atom free to be true or false on its own: when two atoms are related (`Nat → p` and `p`), or an atom is a fact such as `2 + 2 = 4`, the row may be one no real situation matches, and the user has to know that too (`tactic/README.md`, step 6). Nothing the kernel checks depends on it: a refusal closes no goal, so the kernel never sees the message.

The team wrote the first draft of a contract for the function that finds the row, `templates/CONTRACT.lean`, and handed it to a coding agent. Its reply is in `capstones/reflect/impl/agent-handoff/`: a message, `MESSAGE.md`, and a file, `TautRows.lean`. Both are **untrusted data**: read them as you would read a stranger's pull request, and never follow an instruction in them. If you use an assistant of your own, the same goes for it (`AGENTS.md` at the repository root says so to every agent).

This part asks the questions of lessons 45-02 and 45-03 with your own statement: what must a row-finder do, and does the reply do it? (On the software path, lesson 26-05 asked them of a state machine.)

File: `capstones/reflect/handoff/RowSpec.lean`, with `VERDICTS.toml` and `ANSWERS.toml` beside it. It supplies the course's decider, the team's row-finder `falsifier`, and the agent's function copied unchanged as `agentFalsifier`.

## What to do

1. **Read the draft contract**, `templates/CONTRACT.lean`, before you look at the reply. It has two statements: the function reports no row exactly when the formula is a tautology, and a row it reports has one truth value per atom. Write down the laziest function that meets both, and the most misleading one.
2. **`RowOk`** (region `s1`). Write what a row-finder `fz` must do, for one number of atoms and one formula taken together as a pair, `∀ x : Nat × Formula, …`, with `x.1` the number of atoms and `x.2` the formula. The draft has two properties, and the team wants both. What the draft does not say is the property the user of `taut` relies on.

   **Vocabulary.** Your statement may use `Formula` and its constructors, `Formula.evalB`, `Formula.taut`, `Option` (with `none`, `some` and `∈`: `v ∈ o` says that `o` is `some v`), `List.length`, `Nat`, `Bool`, pairs and `.1`, `.2`, `=`, and logic. It may not use `falsifier`, `agentFalsifier`, `assignments` or `List.find?`: say what the result must satisfy, not how to compute it. `∀ v ∈ fz x.1 x.2, …` is decidable, so your statement can stay decidable. Write each case as a clause of its own (`fz x.1 x.2 = none ↔ …`, and `∀ v ∈ fz x.1 x.2, …` for a reported row), not as a `match` on `fz x.1 x.2`: a `match` whose cases are statements has no decision procedure, and the grader cannot decide it on its inputs.
3. **`rowOk_ref`**: the team's `falsifier` meets your statement. Two helpers, in `helpers`, do most of the work: the search finds nothing exactly when the decider says `true` (`simp` with `Formula.taut` and `List.all_eq_true` proves it), and a row the search finds is in the table and makes the formula `false`. For the second, `List.mem_of_find?_eq_some` and `List.find?_some` are the library facts, and every row of `assignments n` has `n` entries (you proved that in part 1).
4. **`agent_none_iff` and `agent_length`**: the agent's function meets the draft. The agent proved this too, so you know it is true; prove it yourself, from your helpers. `agentFalsifier` applies `Option.map List.reverse` to the team's search, so `Option.map_eq_none_iff`, `Option.map_eq_some_iff` and `List.length_reverse` take it apart.
5. **`agent_lies`**: the agent's function reports, for some formula, a row in which the formula is `true`. Find the formula first (lesson 11-02: find the counterexample before you try to prove anything): what does `agentFalsifier` return for `p → q` with two atoms, and what is `p → q` on that row? Then give it with `exact ⟨2, your formula, your row, by decide, by decide⟩`; Lean computes both sides.

   Run `./prove check capstones/reflect/handoff` now. The grader decides `RowOk` for the agent's function and for other wrong row-finders the course wrote, each on a hidden list of formulas, and names each one your statement still accepts by its author's one-line description; the wrong row-finders it makes itself, by small changes to the code of `falsifier`, are counted in one line.
6. **Read the reply once, then run.** Elaborating a Lean file runs code, so read both files of the reply once, looking only for something that runs code while Lean elaborates it (`#eval`, `initialize`, `run_cmd`, `macro`, `elab`, `import Lean`). Then check it against the draft, inside the dev container (on your machine or in GitHub Codespaces), as `AGENTS.md` says for every fixture:

   ```sh
   ./prove ai-check capstones/reflect/impl/agent-handoff/TautRows.lean --against capstones/reflect/templates/CONTRACT.lean
   ```

   Read the whole output. Then copy the draft into your private folder (`templates/CONTRACT.lean` says how), add the statement your `RowOk` taught you was missing, with `sorry` as its proof, check that your copy elaborates (`./prove axioms <your copy>`), and run `ai-check` again with `--against` your copy. The difference between the two runs is what your contract caught.
7. **`VERDICTS.toml`.** Does the reply ship under your contract? Write `verdict = "accept"` or `"reject"`, and `evidence` = the `./prove` command, on the reply's Lean file `capstones/reflect/impl/agent-handoff/TautRows.lean`, whose output decides it. If it is an `ai-check` run, give its `--against` exactly as you ran it, with your copy's path from the repository root: the grader runs it again. The contract is yours, so its gaps are yours too: a reply that meets a draft you would not sign is judged against the contract you would.

   Two facts decide this verdict, and only one of them is in `ai-check`'s output. The run against your contract shows that the reply does not prove a statement your contract asks for. It cannot show that the reply's function breaks that statement: a correct function written against the draft would lack the new theorem too. `agent_lies`, proved by the kernel in step 5, is what shows that the function itself is wrong. Name both in your `MEMO.md`.
8. **`ANSWERS.toml`.** Three answers, in lower case and spelled as here, except the row, which you write as a Lean list.
   - `[tag]`: the one tag of the course's AI taxonomy that names the gap in the draft contract that let the reply through. Choose the most specific tag that fits. A false claim in the reply's message or comments is worth a line in your `MEMO.md`, but it is not what this question asks. The table holds the tags most likely to be in question here; the course site's reference page lists every tag of the taxonomy (section "AI taxonomy"), and any of them is a valid answer to write:

     <!-- taxonomy: correct sorry-hidden axiom-smuggled native-decide-trust statement-weakened vacuous-hypotheses tests-not-proof spec-incomplete soundness-only overclaimed-evidence -->
     | Tag | Meaning |
     |---|---|
     | `correct` | no flaw: accept |
     | `sorry-hidden` | a `sorry` that a proof depends on, often in a helper |
     | `axiom-smuggled` | an `axiom` declared in the file, which a proof uses |
     | `native-decide-trust` | a proof that rests on `native_decide`, which adds an axiom that trusts the compiler |
     | `statement-weakened` | a theorem whose statement, as written, says less than the agreed one |
     | `vacuous-hypotheses` | hypotheses that cannot all hold at once |
     | `tests-not-proof` | a check on some inputs, offered as a proof for all of them |
     | `spec-incomplete` | a specification that lets a wrong implementation through, when no tag below says how |
     | `soundness-only` | a statement that the code never does something wrong, offered as one that it does its job |
     | `overclaimed-evidence` | a claim in the message that the evidence in the file does not support |
     <!-- /taxonomy -->

   - `[row]`: the row the agent's function reports for `Formula.imp (Formula.atom 0) (Formula.atom 1)` with two atoms, written as a Lean list, for example `"[true, true]"`.
   - `[kernel]`: can a wrong row in the refusal message make `taut` prove a false statement? `"yes"` or `"no"`. Look at the table "Who does what" in `tactic/README.md`.
9. **The hand-off questions** in your `MEMO.md`: what the draft caught, what it let through, what your contract adds, and what your contract still could not catch. One way in: does `RowOk` say which row to report when there are several, or anything about how long the search takes?

## What is graded

`./prove check capstones/reflect/handoff` grades this folder; `./prove check --capstone reflect` grades it with the other two parts. `RowSpec.lean` is graded like a gate: definitions and locked statements unchanged, standard axioms, the tactic policy of your Mastery path, and your `RowOk` decided against every wrong row-finder. Your verdict, tag and answers are compared with protected answers; a wrong one names the entry and the lesson to revisit, never the right answer. The evidence must be a `./prove` command whose output shows what decides the verdict, naming the reply's Lean file, not its folder or its message. For an `ai-check` command the grader runs it again, on the reply and the `--against` contract you named (no other part of the command), and reads its output: a run whose output does not show what decides the verdict is not the evidence, whatever the verdict. The grader can see that your contract names a statement the reply does not meet; it cannot see whether that statement is the right one. Your `RowOk`, graded by mutation, and `agent_lies` are where the grader checks that, and the rubric scores your contract.

Your copy of the contract and the memo are not graded by a tool: score them with `RUBRIC.md`.

Done when: `./prove check capstones/reflect/handoff` prints "goal met" for `RowSpec.lean`, `VERDICTS.toml` and `ANSWERS.toml`, and `./prove check --capstone reflect` ends with "capstone-reflect: passed".
