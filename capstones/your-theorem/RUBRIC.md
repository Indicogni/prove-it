<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: the your-theorem capstone

No tool grades this capstone, so this rubric is the whole of the grading, and you are the grader. Score yourself honestly: the score is recorded nowhere, and its only use is to show you which skill to practise next. Run the checklist first, apply the caps, then score the seven skills. Compare with a worked example (`worked/`) after you score, not before.

## The checklist: commands first

Run each command from the repository root, on every Lean file of your folder (`my-proofs/` or `math/my-proofs/`), and tick the line when its output says what the right column says.

| Check | Command | Its output says |
|---|---|---|
| C1 | `./prove check my-proofs/Claim.lean` | "goal met: pass"; for a partial result (`BRIEF.md`, the rules), "goal not met: expected pass, got a proof that still has `sorry` (…)", with exactly the nodes your "Not proved" section names and the theorems that use them in the brackets |
| C2 | `./prove axioms my-proofs/Claim.lean` | only `propext`, `Quot.sound` and `Classical.choice` (or none) for every theorem you present as proved; `sorryAx` only for nodes your "Not proved" section names |
| C3 | `./prove deps my-proofs/Claim.lean` | no theorem you present as proved is `sorry` or `blocked` |
| C4 | `./prove axioms my-proofs/CONTRACT.lean` | `sorryAx` and nothing else outside the standard axioms, for each statement left to the implementer (Y3) |
| C5 | `./prove check my-proofs/CONTRACT_KILLS.lean`, then `./prove ai-check my-proofs/CONTRACT_KILLS.lean --against my-proofs/CONTRACT.lean` | the check: "goal met: pass". The `ai-check` run fails, since the kills file implements nothing, but no `definition-bodies` line names a definition other than the ones you leave to the implementer: the copied definitions match the contract's (Y3) |
| C6 | `./prove ai-check my-proofs/Implementation.lean --against my-proofs/CONTRACT.lean` | its last line reports no problem (Y3) |
| C7 | `./prove mutate my-proofs/Claim.lean --spec S --impl I`, where it applies | every survivor is explained in `STATEMENTS.md`; for a function defined with `termination_by`, run it on the structurally recursive copy the section Y1 of `BRIEF.md` describes |
| C8 | `lake build` in the exported project, then `./prove doctor --project <dir>` | the build ends without an error; the doctor ends with `Ready.` |

Rows C4 to C6 apply when you wrote Y3 (`BRIEF.md` says on which path it is required); C7 applies when your claim is about a function on data Lean can list. Copy `templates/CONTRACT.check.toml` next to your contract and `./prove check my-proofs/CONTRACT.lean` reports "as expected: sorry"; that is not a row, since C4 says more.

## The caps come first

A capstone whose statements say nothing cannot earn credit for explaining them. Apply these caps before you score:

| If … | then … |
|---|---|
| C1, C2 or C3 does not hold (a partial result that meets C1's second reading holds) | every skill scores at most 1 |
| a theorem with a hypothesis has no witness | **intent** and **acceptance** score 0 |
| fewer than two kills, or a kill proves an absurd version false (one nobody would write) rather than a plausible one | **acceptance** scores at most 1 |
| `BLUEPRINT.md` has no stage 1, or its stage 1 was written after the proofs | **abstraction** scores at most 1 |
| `DECISIONS.md` has no "Not proved" section, or the section is empty | **abstraction** and **evidence** score at most 1 |
| the exported project does not build, or sits in a public repository | **evidence** scores at most 1, and move it to a private repository before anything else |

## The seven skills

Each skill scores 0, 1, 2 or 3. A 3 is what the row describes; a 2 is solid work with one gap; a 1 is present but thin; a 0 is missing.

| Skill | Where it shows | 3 looks like |
|---|---|---|
| `reading-goals`: reading proof states and error messages | `BLUEPRINT.md`, the stages; `MEMO.md`, "What I learned from Lean" | Under each stage of `./prove deps`, one sentence says what changed and which node comes next, and why. You name one step where you were stuck, say what the goal was in your own words and what the Infoview or the error told you, and what you changed: a generalization, a lemma, a cast moved, a hypothesis added. |
| `intent`: stating what you mean as a theorem | `STATEMENTS.md`, English lines; `MILESTONES.md`, milestones 2 and 3 | Every English sentence can be checked against its Lean statement word by word: the same quantifiers in the same order, the same hypotheses, nothing added. A colleague who reads only the English could write the Lean. Where writing the Lean forced a decision the English left open (the type of a number, what happens at 0, the order of `∀` and `∃`), the English now says it too. |
| `evidence`: knowing what a proof, a test, a decider or a check covers | `MEMO.md`, the evidence table and "What I proved" | "What I proved" names the command and the line of output that shows it. The evidence table says, for each method you used (your `#guard` tests, `decide`, the theorems, the kills, `./prove mutate`, `ai-check`, the export's build), what it covers and what it leaves, in your claim's terms. You say what the theorems say nothing about: the code that runs in production, the compiler, the input your model leaves out. |
| `adversarial-inputs`: edge cases such as 0, the empty list, truncation and junk values | `DECISIONS.md`, edge cases | You list every place where something could go wrong (each `/`, `%`, `-` on natural numbers, `√`, cast, empty list, zero-length input, boundary) and what each statement says there, as at milestones 5 and 6. Each hypothesis you added has the input it rules out next to it, and a kill or a witness that shows it matters. |
| `abstraction`: choosing definitions, models and invariants | `BLUEPRINT.md`; `DECISIONS.md`, modelling choices and "Not proved" | Every modelling choice is named with its reason and one alternative you did not take: the type of each quantity, a recursive definition or a library one, an invariant inside the type or beside it, a hypothesis or a guard. The blueprint was written first, and its "Did the plan hold?" section is honest. "Not proved" is specific: what production does that the model does not, the properties you did not state, the nodes still open. |
| `acceptance`: statements an implementer or an agent cannot game | `STATEMENTS.md`, the wrong-version lines; `CONTRACT_KILLS.lean`; `MEMO.md`, the contract | Every statement has the wrong version it rejects and why that version is plausible. At least one wrong version meets one of your statements and fails another, so each statement earns its place. For the contract, you name what an implementer could hand back that meets every statement, and either add the statement that rejects it or say why none can. |
| `search`: finding, reading and applying library facts | `MEMO.md`, "What I learned from Lean" | You name each library fact you used, how you found it (a guess at the name, `#check`, `exact?`, `apply?`, a lesson card) and how you checked its statement before relying on it. For a fact you proved yourself though the library has it, you say why. |

## Reading your score

- **18 to 21**: you can take a claim from your own work to a checked, documented project without a course around it. Show the contract or the blueprint to the people who own the code or the result.
- **12 to 17**: redo the document for your lowest skill, then score again; that skill is where your next claim will push you.
- **below 12**, or any cap applied: go back to the lesson named beside your lowest skill, then to your work: `reading-goals` 04-01 and 11-01; `intent` 03-04, 06-05 and 12-01; `evidence` 12-05; `adversarial-inputs` 12-03 (and 31-04 on the mathematics path); `abstraction` 21-05 or 36-05, and 09-02; `acceptance` 12-04 and 26-05; `search` 11-03 (and 30-02 on the mathematics path). Not every route took these lessons: Essentials skips 12-04, and the mathematics express route skips 09-02, 11-01 and 12-04. If your route skipped one, read it now; 12-04 is where kills and `./prove mutate` are taught. The capstone itself leans on more lessons than these: `BRIEF.md`, "Lessons your route may have skipped", lists them (09-06 before the export on Essentials, for one).
