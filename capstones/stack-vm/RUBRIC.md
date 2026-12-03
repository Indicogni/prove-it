<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: the stack-VM capstone

The tools grade D1 to D5 (`BRIEF.md`). This rubric scores your contract and the four documents of D6, and through them the judgement the tools cannot see. Score yourself honestly: the score is recorded nowhere, and its only use is to show you which skill to practise next.

## The caps come first

A capstone whose statements say nothing cannot earn credit for explaining them. Apply these caps before you score:

| If … | then … |
|---|---|
| `./prove check --capstone stack-vm` does not pass | every skill scores at most 1 |
| your `CONTRACT.lean` does not elaborate, or still has a placeholder `True` | **acceptance** and **intent** score 0 |
| a block in `STATEMENTS.md` has an empty "Wrong version it rejects" line | **acceptance** scores at most 1 |
| your verdict in `MEMO.md` has no `./prove` command as its evidence | **evidence** scores 0 |
| `MEMO.md` does not say what the program of part `diff` printed | **evidence** scores at most 1 |
| `DECISIONS.md` has no "Not proved" section, or the section is empty | **abstraction** and **evidence** score at most 1 |

## The seven skills

Each skill scores 0, 1, 2 or 3. A 3 is what the row describes; a 2 is solid work with one gap; a 1 is present but thin; a 0 is missing.

| Skill | Where it shows | 3 looks like |
|---|---|---|
| `reading-goals`: reading proof states and error messages | `MEMO.md`, "What I learned from Lean" | You describe, in your own words, the goal of the `bin` case when you tried `compile_correct` without generalizing, which induction hypothesis did not fit and why, and how `compile_exec` changed that. You name one more step where you were stuck in `fold` or in the hand-off, what the Infoview showed, and what you changed. |
| `intent`: stating what you mean as a theorem | `STATEMENTS.md`, English column; `CONTRACT.lean` | Every English sentence can be checked against its Lean statement word by word: "for every request, every rule and every stack", "the value as written, not as optimized", "nothing below it changes". Your contract's two statements say, for one rule, what the clauses of your `spec` say for a pair. |
| `evidence`: knowing what a proof, a test, a decider or a check covers | `MEMO.md`, the evidence table, the verdict and the run of `diff` | The verdict names the command and the line of its output that decides it. The evidence table says, for each method you used (the kernel-checked theorems, the refinement of `refine`, the kills, the mutation run of `fold`, the differential test, the two regression theorems, `ai-check`), what it covers and what it leaves, in this capstone's terms. You say what `run_refines` gives that 1000 agreeing cases on `run` would not, why 1000 agreeing cases say nothing about `runV2` on case 1001, and why `v2_disagrees` still has value after `runV2` is fixed. |
| `adversarial-inputs`: edge cases such as 0, the empty stack, overflow and missing data | `DECISIONS.md` | You list the inputs where something could go wrong and what each statement says there: a stack that holds too few values (the `none` of `step`), a field the request does not carry (read as 0), equal compared values, values beyond 64 bits (`Int` against `Int64`), a rule whose two branches are the same. For each, whether that is what a shop would want. |
| `abstraction`: choosing definitions, models and invariants | `DECISIONS.md` | Every inherited modelling choice of `BRIEF.md` is named with a reason and one alternative, and so are yours: what `isFolded` counts as foldable, why `spec` is over pairs, why `size` counts nodes rather than depth or instructions, why `abs` goes from the array stack to the list stack and not the other way. The "Not proved" section is specific: `run_refines` is about the Lean definition of `run`, not the compiled program; `runV2` is tested and not proved, and what its proof would take; the shop's rules can be wrong in ways no theorem here mentions. |
| `acceptance`: statements an implementer or an agent cannot game | `STATEMENTS.md`, kill column; `CONTRACT.lean`; `MEMO.md`, "What I would tighten" | Every statement has the wrong version it rejects, and why that wrong version is plausible: the swapped compiler, the leaky compiler, each wrong optimizer of `fold`. For your contract, you name what an implementer could hand back that meets every statement and is still not what you wanted (a `compile` that is correct and twice as long, an `optimize` that never folds a comparison), and the statement that would reject it or why no statement can. |
| `search`: finding, reading and applying library facts | `MEMO.md`, "What I learned from Lean" | You name each library fact you used (`List.append_assoc`, `List.append_nil`, and the array facts behind your helpers in `refine`), how you found or checked its statement (`#check`, a lesson card, `exact?`, `simp?`), and why `simp only` with your own definitions needed nothing more in `vm`. |

## Reading your score

- **18 to 21**: you can do this on your own code. Keep these documents as your template for the next piece of software you specify.
- **12 to 17**: redo the document for your lowest skill. The parts' READMEs name the lesson behind each step.
- **below 12**, or any cap applied: go back to the lesson named beside your lowest skill: `reading-goals` 08-04 and 11-05; `intent` 12-01; `evidence` 12-05 and 25-05; `adversarial-inputs` 12-03 and 23-02; `abstraction` 25-01 and 25-02; `acceptance` 12-04 and 26-05; `search` 11-03.
