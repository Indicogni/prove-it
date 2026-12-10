<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: the audit-tool capstone

The tools grade D1 and D2 (`BRIEF.md`). This rubric scores your contract and the four documents of D3, and through them the judgement the tools cannot see: what your tool's findings mean, and what they do not. Score yourself honestly: the score is recorded nowhere, and its only use is to show you which skill to practise next.

## The caps come first

A tool whose limits are not written down cannot earn credit for explaining them. Apply these caps before you score:

| If … | then … |
|---|---|
| `./prove check --capstone audit-tool` does not pass | every skill scores at most 1 |
| a check of the tool in `STATEMENTS.md` has an empty "Wrong tool it rules out" line | **acceptance** scores at most 1 |
| your hand-off verdict in `MEMO.md` has no `./prove` command as its evidence | **evidence** scores 0 |
| `MEMO.md` does not say, for the vacuity line, which outcomes are proofs and which are not | **evidence** scores at most 1 |
| your `CONTRACT.lean` is the first draft unchanged, or does not elaborate | **acceptance** scores 0 |
| `DECISIONS.md` has no "Not checked" section, or the section is empty | **abstraction** and **evidence** score at most 1 |

## The seven skills

Each skill scores 0, 1, 2 or 3. A 3 is what the row describes; a 2 is solid work with one gap; a 1 is present but thin; a 0 is missing.

| Skill | Where it shows | 3 looks like |
|---|---|---|
| `reading-goals`: reading proof states and error messages | `MEMO.md`, "What I learned from Lean" | You name one step where you were stuck and what Lean told you: the `Expr` of a proof that a `have` turned into a `let`, printed and read; the message a probe that ran out of time gave before you caught it; the error "Unknown attribute" in your bench, and why the module split removes it. You say what you changed and why it worked. |
| `intent`: stating what you mean as a theorem | `STATEMENTS.md`; `CONTRACT.lean` | Each check of your tool has a sentence that says exactly what it claims about a theorem, with the same words the code uses ("a variable of the statement whose type is a proposition", "after dead bindings are removed"), and nothing more. The three theorems of `WindowFix.lean` and your contract say in Lean what their English says. |
| `evidence`: knowing what a proof, a test, a decider or a check covers | `MEMO.md`, the evidence table and the verdict | The verdict names the command and the line of its output that decides it, and says what your `#audit` added to it. The evidence table says, for each check of the tool, whether its finding is a proof (a contradiction found, an axiom in the closure), a strong hint (an unused hypothesis) or nothing at all (a probe that found nothing, a probe that gave up), and why, with the course's other methods (`./prove axioms`, the linter, `ai-check`, a witness, `lake comparator`) beside them. |
| `adversarial-inputs`: edge cases such as 0, the empty case, overflow and missing data | `DECISIONS.md` | You list the theorems on which your tool could be wrong or say too little, and what it says on each: a statement with no hypothesis; a hypothesis hidden behind a definition (`¬ p` is `p → False` only after unfolding); a proof that is a lemma applied to the variables, with no binder of its own; a hypothesis used only to build a dead `have`; a hypothesis `omega` or `simp_all` reads and the proof does not need (it is mentioned, so it is never reported); a `sorry`; contradictory hypotheses the probe's tactic cannot see (non-linear arithmetic); a probe on the edge of its budget; a `private` theorem; a theorem in a `section` with `variable`. |
| `abstraction`: choosing definitions, models and invariants | `DECISIONS.md` | Every design choice is named with its reason and one alternative: why "unused" is read in the proof term and not in the text; why the probe's tactic is fixed and its budget too; why a probe that gave up is no finding; why an error, not a warning, for a stale `@[audited]`; why the attribute is a tag and not a record of who reviewed what and when. The "Not checked" section is specific: whether a statement says what its author meant; whether a hypothesis that the probe did not refute can hold; anything about definitions; what the kernel and the compiler are trusted for; what a tool that runs inside Lean can be fooled by. |
| `acceptance`: statements an implementer or an agent cannot game | `STATEMENTS.md`; `CONTRACT.lean`; `MEMO.md`, "The hand-off" | Each check has the wrong tool it rules out, by its behaviour, and why that wrong tool is a plausible first version (one that follows only the axioms a proof names, one that counts `have _ := h` as a use, one that catches the time-out with `try … catch`). Your contract no longer asks for a hypothesis that no proof needs, and you name one reply that meets every statement of your contract, is clean to `#audit`, and is still not what the team wants, with the statement you would add or why none can. |
| `search`: finding, reading and applying library facts | `MEMO.md`, "What I learned from Lean" | You name each Lean function your tool uses that the lessons did not show, how you found it (the source of `#print axioms`, `#check`, the Infoview's hover, a search of Lean's source for `isMaxHeartbeat`), and one you tried and dropped, with the reason. |

## Reading your score

- **18 to 21**: you can do this on your own work. Run your tool on your next file of proofs before anyone else reads it.
- **12 to 17**: redo the document for your lowest skill. The lessons beside each skill below are where to look.
- **below 12**, or any cap applied: go back to the lesson named beside your lowest skill: `reading-goals` 44-01 and 44-03; `intent` 12-01; `evidence` 41-05 and 45-03; `adversarial-inputs` 12-02 and 43-05; `abstraction` 40-05 and 44-01; `acceptance` 45-02; `search` 11-03.
