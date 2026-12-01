<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: the essentials capstone

The tools grade D1 and D2 (`BRIEF.md`). This rubric scores the four documents of D3, and through them the judgement the tools cannot see. Score yourself honestly: the score is recorded nowhere, and its only use is to show you which skill to practise next. Compare your documents with the worked example of the other option (`worked/`) after you score, not before.

## The caps come first

A capstone whose statements say nothing cannot earn credit for explaining them. Apply these caps before you score:

| If … | then … |
|---|---|
| `./prove check --capstone essentials` does not pass (once it is available), or, until then, `./prove axioms` lists `sorryAx` or any axiom outside the standard three for a theorem of your option | every skill scores at most 1 |
| a theorem of your option has a hypothesis and you have no witness for it | **intent** and **acceptance** score 0 |
| a block in `STATEMENTS.md` has an empty last line: no wrong version or kill it rejects, no witness for its hypothesis, and, for a statement about a wrong version, no kill it is paired with | **acceptance** scores at most 1 |
| your audit verdict in `MEMO.md` has no `./prove` command as its evidence | **evidence** scores 0 |
| `DECISIONS.md` has no "Not proved" section, or the section is empty | **abstraction** and **evidence** score at most 1 |

## The seven skills

Each skill scores 0, 1, 2 or 3. A 3 is what the worked examples show; a 2 is solid work with one gap; a 1 is present but thin; a 0 is missing. The worked examples do not audit the agent's package, so for the audit's share of **evidence** and **acceptance** (the verdict line, a wrong `toClock`) the row below is the standard, not the examples.

| Skill | Where it shows | 3 looks like |
|---|---|---|
| `reading-goals`: reading proof states and error messages | `MEMO.md`, "What I learned from Lean"; your notes on one step that failed | You name one step where you were stuck, quote what the goal was in your own words, say what the Infoview or the error told you, and what you changed. For option (a), the step of `insert_sorted` where the rule `cons` is in play; for option (b), the step where `omega` failed until the products were multiplied out. |
| `intent`: stating what you mean as a theorem | `STATEMENTS.md`, English column | Every English sentence can be checked against its Lean statement word by word: the same quantifier ("for every list", "for every `n`"), the same hypotheses, nothing added. A reader who sees only the English could write the Lean. |
| `evidence`: knowing what a proof, a test, a decider or a check covers | `MEMO.md`, the evidence table and the verdict | The verdict names the command and the line of its output that decides it. The evidence table says, for each method you used (`#guard`, `decide`, `omega`, a theorem, the kills), what it covers and what it leaves, in your option's terms. You say what `native_decide` would have added. |
| `adversarial-inputs`: edge cases such as 0, the empty list, truncation and junk values | `DECISIONS.md` | You list the inputs where something could go wrong and what each statement says there: the empty list and lists with repeated elements (a); `n = 0`, and the `- 1` in `oddSum`'s step, `2 * (n + 1) - 1`, which is never below 1 and so never stops at zero, unlike `oddSumSlip`'s `2 * 0 - 1`, which is 0 at `n = 1` (b). For the audit, the minutes past one day. |
| `abstraction`: choosing definitions, models and invariants | `DECISIONS.md` | Every modelling choice is named with its reason and one alternative: `Sorted` as three rules rather than `List.Pairwise`; `List.Perm` rather than "same length" or "same members"; `pow2` as your own function rather than `^`; a closed form multiplied by 2 to avoid division. The "Not proved" section is specific (speed, stability, overflow in a real machine type, what the compiled program does). |
| `acceptance`: statements an implementer or an agent cannot game | `STATEMENTS.md`, kill column; `MEMO.md`, "What I would tighten" | Every statement has the wrong version it rejects and why that wrong version is plausible. For the audit contract, you name a wrong `toClock` that still meets all three contract theorems, and the theorem you would add to reject it. For your own contract, you name what an implementer could hand back that meets every statement, and either the statement that rejects it or why no statement can. |
| `search`: finding, reading and applying library facts | `MEMO.md`, "What I learned from Lean" | You name each library fact you used (`List.Perm.swap`, `Nat.mul_add`, …), how you found or checked its statement (`#check`, the lesson card, `exact?`), and why you did not need any other. |

## Reading your score

- **18 to 21**: you can do this on your own work. Start a branch, and keep these four documents as your template.
- **12 to 17**: redo the document for your lowest skill after reading the worked example; that is where the next chapter will push.
- **below 12**, or any cap applied: go back to the lesson named beside your lowest skill: `reading-goals` 04-01 and 11-01; `intent` 12-01; `evidence` 12-05; `adversarial-inputs` 12-03; `abstraction` 09-02; `acceptance` 12-01; `search` 11-03.
