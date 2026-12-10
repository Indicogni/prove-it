<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the your-theorem capstone

This brief is the whole task. `README.md` is the overview; `RUBRIC.md` scores the work; `worked/` shows two finished capstones. Every path below is written for the core folder, `my-proofs/`; on the mathematics path read `math/my-proofs/` instead.

## Deliverables

The deliverables are numbered Y1 to Y5, Y for "your theorem". They are not the mastery drills D1 and D2, which are separate timed exercises.

| # | Deliverable | Where | Checked by |
|---|---|---|---|
| Y1 | **The claim, proved**: your definitions, tests, statements and proofs, a witness for every theorem with a hypothesis, and at least two kills | `my-proofs/<Claim>.lean`, one file per claim | you: `./prove check`, `./prove axioms`, and `./prove mutate` where it applies |
| Y2 | **The blueprint**: the paper argument sentence by sentence, the graph, and `./prove deps` at three stages | `my-proofs/BLUEPRINT.md` | you, against the rubric |
| Y3 | **The contract**: what an implementer or a coauthor must meet, two wrong implementations it rejects, and one implementation it accepts | `my-proofs/CONTRACT.lean`, `my-proofs/CONTRACT_KILLS.lean` | you: `./prove axioms`, `./prove ai-check --against` |
| Y4 | **The documents**: the statements, the decisions with what is not proved, the memo, and your milestone notes | `my-proofs/STATEMENTS.md`, `DECISIONS.md`, `MEMO.md`, `MILESTONES.md` | you, against the rubric |
| Y5 | **The standalone project**: exported, built, its pins checked, in a private repository | a folder outside the course | `lake build`, `./prove doctor --project <dir>` |

**Which deliverables, on which path.**

| Your path | Y1 | Y2 | Y3 | Y4 | Y5 |
|---|---|---|---|---|---|
| software (milestones 6 and 7 at 21-05 and 26-05) | yes | yes | yes: you wrote its first draft at 26-05 | yes | yes |
| mathematics (milestones 6 and 7 at 31-04 and 36-05) | yes | yes: you wrote its first stage at 36-05 | if someone else will prove a node (a coauthor, a student, an agent); otherwise optional | yes | yes |
| Essentials (milestones 1 to 5) | yes | yes; `./prove deps` is described below | optional | yes, without the milestone 6 and 7 entries | yes |

If you skipped a milestone, do it now from its lesson's YOUR THEOREM section: each one is short, and the capstone builds on all of them. The table at the end of this brief says what each milestone produced and where it goes.

**Lessons your route may have skipped.** The capstone leans on lessons that not every route takes; read the ones yours skipped before the deliverable that needs them:

| Lesson | Needed for | Skipped by |
|---|---|---|
| 01-05 (milestone 1, tests) | Y1, the tests | the fast lane, lesson 01-00, on the routes that offer it (Essentials, math-express, Mastery mathematics); your claim's file then starts at milestone 2, in 03-04 |
| 09-03 (a definition by `termination_by` does not unfold under `decide`) | Y1, if your function uses `termination_by` | math-express |
| 09-06 (the export of a core project) | Y5, on the core path | Essentials, math-express (30-01 covers the Mathlib export) |
| 12-04 (kills and `./prove mutate`) | Y1, the kills; Y3, the contract's kills | Essentials, math-express |
| 36-05 (`./prove deps` and blueprints) | Y2 | every route but the mathematics branch; Y2 below describes `./prove deps` in full |

## Choosing the claim

You chose a claim at milestone 1. Keep it if it still interests you; you may also widen it, narrow it, or replace it with a better one now that you know what Lean asks for. Whatever you pick, it must meet three conditions.

1. **It is yours.** A property of code you wrote or maintain, a result from a course you took or teach, a lemma from your own research. A textbook exercise is allowed if it came from your coursework; say so in `MEMO.md`. A result Lean's library already proves is allowed as long as you prove it yourself: cite the library version in `MEMO.md` and do not call it.
2. **It needs a plan.** Besides the result, at least one lemma of your own, so that the blueprint has two nodes or more. A claim that one tactic closes in one line by itself (`omega`, `simp`, `decide`, `nlinarith` with no facts from you) is too small: add the next property you would want, or a second claim about the same definitions. If a tactic closes it only once you hand it the facts of an argument, as `nlinarith [fact₁, fact₂, fact₃]` can, those facts are a plan of their own: say so in `MEMO.md`, and keep the blueprint of the argument you meant (the mathematics worked example does this).
3. **It fits.** About ten hours of Lean. If your real claim is bigger, cut it: prove the result for a special case (lists without duplicates, `n ≤ 64`, two variables instead of `n`), or prove the lemmas and leave the result with `sorry`. Both are honest partial results, as long as `DECISIONS.md` says exactly what is left (see the rules).

Claims of about the right size, to give a sense of scale: a rounding helper never loses or gains a cent over a whole invoice; a pagination function covers every item exactly one time and never returns an empty page before the last; a retry schedule never waits longer than its cap; a parser and a printer round-trip on every value of a type; the sum of the first `n` cubes is the square of the sum of the first `n` numbers; a composition of injective functions is injective; a bound from a homework set on the number of edges of a graph without triangles, for a fixed small number of vertices.

## The rules

**Statements are yours.** You write every statement, every definition the statements mention, and every wrong version in your files. This is the skill the capstone practises; the course's AI-use policy (lesson 00-05) does not change here. You may use an AI assistant for explanations, and, if your organization allows it, for proofs of statements you wrote, as lessons 26-05 and 36-05 did. A proof an assistant wrote counts the same as yours once `./prove axioms` shows its axioms and you have compared its statement with yours; `MEMO.md` names every node an assistant proved.

**Axioms.** Every theorem you present as proved stays within the standard axioms: `propext`, `Quot.sound` and `Classical.choice` (lesson 12-05). No `sorry`, no declared `axiom`, no `native_decide` in it. `bv_decide` is refused in the same way: a proof by `bv_decide` that does real work adds an axiom of its own (`./prove axioms` names it, ending in `bv_decide.ax_1`), because it trusts compiled code as `native_decide` does. Keep such a run as evidence in `MEMO.md`, and prove the statement with `decide` at a small bit width, or by hand. If your claim needs an assumption about the world (the clock is monotone, the network delivers every message, a constant is prime), write it as a **hypothesis** of the theorem, never as an `axiom`: a hypothesis is visible at every use, and a witness shows it can hold.

**Partial results.** A node may stay `sorry` at the end if three places say so: `BLUEPRINT.md` marks it, `DECISIONS.md` lists it under "Not proved" with the reason, and no theorem you present as proved depends on it (`./prove deps` shows it as `blocked` otherwise). Then `./prove check` on the file does not say "goal met": it ends "goal not met: expected pass, got a proof that still has `sorry` (…)", and the names in the brackets are exactly the open nodes and the theorems that use them. When that list is the one your "Not proved" section names, Y1 holds as a partial result (the rubric's C1 says the same). An honest `sorry` in the open is a result. A `sorry` anyone has to search for is a defect.

**Witnesses.** Every theorem with a hypothesis has a witness: a theorem that applies it to concrete values where every hypothesis holds, such as `my_claim 9 3 (by decide) (by decide)` (lessons 12-02 and 12-06). If no such values exist, the theorem is vacuous: fix the statement.

**Kills.** At least two theorems that prove a plausible wrong version false. Each one is either a wrong statement (your claim without a hypothesis, with the quantifiers swapped, with a cast in the wrong place) or a wrong implementation that your statement rejects (lesson 12-04). Pick wrong versions someone could write by mistake, not absurd ones: the point is to show what each part of your statement is for. A wrong implementation that one statement accepts and another rejects is the best kind, because it shows why you need both.

**Tests stay.** Keep the `#guard` lines and the test theorems from milestone 1. They are evidence of a different kind, and `MEMO.md` says what each kind covers.

**Tactics and library facts.** Anything Lean and, on the mathematics path, Mathlib offer. Nothing is refused here; you are past the course's budgets. The rubric's `search` row asks you to name the library facts you used and how you checked each one.

**Files.** One `namespace` per file, named like the file, as the template asks: `Claim.lean` opens `namespace Claim`, a stage copy `ClaimPlan.lean` opens `namespace ClaimPlan`. The one exception is the contract: `CONTRACT.lean` and `CONTRACT_KILLS.lean` keep a descriptive namespace (the template's `YourContract`, the worked example's `SettleContract`), and an implementation keeps its own (`Settle`), which `./prove ai-check` matches to the contract's by the names it declares. Distinct namespaces matter at the export, which imports every `.lean` file of the folder into one project: two files that declare the same name in the same namespace stop its build. The files in your folder cannot import each other inside the course, because the course checks each file on its own; copy a definition you need into a second file, as `CONTRACT_KILLS.lean` copies the contract's.

## Y1: the claim, proved

Your file holds, in this order, with a doc comment on each definition and each main theorem:

1. the definitions your claim is about;
2. the tests from milestone 1, as theorems proved by `decide` or `rfl`, and at least one `#guard` that sweeps a range of inputs (for a function defined with `termination_by`, which `decide` and `rfl` do not unfold, prove the tests with `decide +kernel`, as lesson 09-03 shows);
3. the statements and their proofs, in the order of your blueprint, leaves first;
4. a witness for every theorem with a hypothesis;
5. the kills;
6. on the software path, the invariant inside or beside a type from milestone 6, if you kept it; on the mathematics path, the guards and casts from milestone 6 are already in your statements.

**When `./prove mutate` applies.** If your claim is about a function whose inputs Lean can list (natural numbers, lists of them, a small inductive type), write a **decidable** statement that takes the function as an argument, and a list of inputs named `inputs`, as lesson 12-04 shows. The software worked example's pair, for its function `deal`:

```lean src=capstones/your-theorem/worked/software/Split.lean
/-- Inputs `(n, q, extra)` to decide the statement on. -/
def inputs : List (Nat × Nat × Nat) :=
  [(0, 5, 0), (1, 5, 0), (1, 5, 1), (3, 33, 1), (3, 33, 2), (4, 0, 3), (5, 7, 5), (6, 2, 0)]

/-- `deal n q extra`, said without its code: `n` shares, adding up to `n * q + extra` when
`extra ≤ n`, any two within one cent of each other. -/
def dealSpec (f : Nat → Nat → Nat → List Nat) : Prop :=
  ∀ p : Nat × Nat × Nat,
    (f p.1 p.2.1 p.2.2).length = p.1 ∧
    (p.2.2 ≤ p.1 → (f p.1 p.2.1 p.2.2).sum = p.1 * p.2.1 + p.2.2) ∧
    ∀ a ∈ f p.1 p.2.1 p.2.2, ∀ b ∈ f p.1 p.2.1 p.2.2, a ≤ b + 1
```

Then run `./prove mutate my-proofs/Claim.lean --spec mySpec --impl myFunction`, with your own names for the statement and the function. Each survivor is a one-line wrong version your statement accepts. Either it is equivalent to your function (say why in `STATEMENTS.md`), or your statement has a gap. Prove `mySpec myFunction` as a theorem too: a statement that rejects your own function is false, and mutation on a false statement kills everything and means nothing. With two functions over different inputs in one file, name the list for each run: `--inputs otherInputs` decides the statement over the list `otherInputs` instead of `inputs`.

Mutation decides the statement with `decide`, so it needs a function `decide` can run. For a function defined with `termination_by`, each mutant is reported "not decided", and the report says why. Then write a structurally recursive copy of the function (with a fuel argument, as lesson 09-03 does), prove that it agrees with yours on your `inputs` with `decide +kernel`, and mutate the copy; or rely on your kills, and say so in `MEMO.md`. For a result about the real numbers, mutation does not apply; your kills and witnesses do that job.

**Done when** `./prove check my-proofs/Claim.lean` prints "goal met: pass", and `./prove axioms my-proofs/Claim.lean` lists only the standard axioms for every theorem you present as proved. For a partial result, the check's "still has `sorry` (…)" list is instead exactly the nodes your "Not proved" section names and the theorems that use them (see the rules).

## Y2: the blueprint

Copy `templates/BLUEPRINT.md` to `my-proofs/BLUEPRINT.md`. A blueprint is the plan of a proof: one Lean statement per sentence of the paper argument, and arrows that say which statement's proof uses which (lesson 36-05 on the mathematics path). Write it **before** you finish the proofs; the point is to commit to a plan that Lean has checked, then to see whether you kept to it.

`./prove deps <file>` prints the plan as Lean sees it. For each declaration of the file, one line with its name (relative to the file's namespace, so `Bill.even` for a definition inside a structure's namespace), its kind and line, its status, and the declarations its source names:

- `proved`: a theorem whose proof is complete;
- `sorry`: a theorem whose own proof still has `sorry`;
- `blocked`: a theorem whose own proof is complete but uses one that has `sorry`, directly or further down;
- `defined`: a definition.

An arrow comes from a name written in the declaration's source. A `sorry` reached another way, through an instance that type class search found, has no arrow; `./prove deps` then says that the `sorry` comes through a declaration the source does not name.

The three stages:

1. **Every statement written, every node `sorry`**, and the result proved from the nodes it cites, so that `./prove deps` shows the result `blocked` and its arrows to the nodes. A statement that does not typecheck fails here, while it is one line long.
2. **Leaves proved**: one or more of the nodes whose proofs use no other node, starting with the one that carries the idea of the argument. A leaf whose proof is one library fact may wait for stage 3; `./prove deps` shows which nodes are left.
3. **Everything proved**, or, for a partial result, everything but the nodes your "Not proved" section names.

Keep each stage: either as the output of `./prove deps` pasted into `BLUEPRINT.md`, or as a copy of the file in its own namespace (`ClaimPlan.lean` with `namespace ClaimPlan`, `ClaimLeaves.lean` with `namespace ClaimLeaves`). A copy left in the claim's namespace stops the export's build (Y5), because the export imports every file of the folder; pasting the output is the choice that cannot. A stage-1 output pasted after the proofs were written is not a plan, and the rubric caps it.

**When a node changes.** A plan that meets Lean often changes: a node turns out false, or too weak for its proof. Keep the stage 1 you first wrote, as it was, and add the restated stage 1 beside it (a second output, or a second copy such as `ClaimFirstPlan.lean` and `ClaimPlan.lean`). "Did the plan hold?" in `BLUEPRINT.md` then says which is which, and what changed.

On the mathematics path you wrote stage 1 at milestone 7; carry it on. On the software path the blueprint of a claim about code is often short: a lemma about a helper with more arguments (the generalization of milestone 4), then the claim. That is a blueprint too.

## Y3: the contract

On the software path, start from your `CONTRACT.lean` and `CONTRACT_KILLS.lean` of milestone 7 (lesson 26-05); `templates/` has fresh copies if you need them. On the mathematics path, the contract is your blueprint's statements with `sorry` as their proofs and nothing else: the statements a coauthor or a student would have to prove.

1. **The contract.** Definitions, statements with `sorry`, a witness, and a header that says what the implementer may and may not do. Keep the template's rules paragraph: replace every `sorry`; helper definitions and lemmas are allowed; `./prove ai-check` refuses `private`, `local` and `scoped` commands, `instance` and `attribute` commands, macros, `syntax` and `notation`, `partial`, `opaque`, `unsafe`, `set_option`, a declared `axiom` and `native_decide`; and a definition the contract asks for must run, so no `noncomputable` and no `Classical.choose` in it. No statement can say "this function runs": a definition read off the rules with `Classical.choose` meets every statement and never computes anything, and only the rules paragraph and `ai-check`'s advice line for a `noncomputable` definition rule it out. `./prove axioms my-proofs/CONTRACT.lean` lists `sorryAx` for each statement you leave open, and nothing else outside the standard axioms. Copy `templates/CONTRACT.check.toml` next to your contract as `my-proofs/CONTRACT.check.toml`: with it, `./prove check` reports the contract "as expected: sorry" instead of "goal not met".
2. **Two kills or more** in `CONTRACT_KILLS.lean`: wrong implementations, and for each one the contract's statement that rejects it, proved false. Look for one that meets some of your statements and fails another; the worked software example has an implementation that refuses every event, which is sound and safe and rejected only by completeness and the witness. The kills file copies the contract's definitions and statements by hand, and a copy that drifts (a weaker rule, a different guard) proves its kills about another contract. Check the copy with `./prove ai-check my-proofs/CONTRACT_KILLS.lean --against my-proofs/CONTRACT.lean`: the run fails, because the kills file does not implement the contract, but a `definition-bodies` line that names anything other than the definition you leave to the implementer means the copy has drifted.
3. **One implementation the contract accepts.** A contract no implementation can meet accepts nothing, and its kills prove nothing. Write an implementation yourself, in its own file with its own namespace, or have one written, and run

   ```sh
   ./prove ai-check my-proofs/Implementation.lean --against my-proofs/CONTRACT.lean
   ```

   Its last line says whether the implementation meets every statement of the contract. An "advice: hypotheses-used" line names a hypothesis the implementation's proof never needed: check whether the statement is vacuous or the hypothesis is not needed for that implementation, and say which in `DECISIONS.md`.

**The hand-off, if you use an agent.** If your organization allows it, give `CONTRACT.lean` to a coding agent and judge its reply with the same `ai-check` command, as you did with the course's canned replies in 26-05 or 36-05. `MEMO.md` then records the verdict, the line of output that decides it, and what your contract caught and could not catch. No canned reply ships with this capstone, because the contract is yours. An agent is never required: an implementation you wrote yourself is enough for Y3.

## Y4: the documents

Copy the templates you do not have yet into your folder, from the repository root:

```sh
cp capstones/your-theorem/templates/BLUEPRINT.md capstones/your-theorem/templates/STATEMENTS.md capstones/your-theorem/templates/MEMO.md my-proofs/
```

Do not copy `DECISIONS.md` over yours: your folder's `DECISIONS.md` already holds entries from milestones 5 and 7. Open the template and add its three sections at the end of your file. (In a terminal without `cp`, copy the files in your editor.)

- `STATEMENTS.md`: one block per theorem: English, Lean, the wrong version it rejects or the witness of its hypotheses, and why that wrong version is plausible.
- `DECISIONS.md`: every modelling choice with its reason and one alternative; the edge cases and what each statement says there; and "Not proved", as specific as you can make it.
- `MEMO.md`: what you proved and the command that shows it; the evidence table of lesson 12-05 in your claim's terms; the contract; the hand-off if there was one; the hints and help you used; what Lean taught you.
- `MILESTONES.md`: an answer under every heading you reached, including "8 · capstone": the name of your project's private repository (not its contents), the date of your last `./prove doctor --project` run, and your score from `RUBRIC.md`.

## Y5: the standalone project

```sh
./prove my-proofs export ../my-claim
cd ../my-claim
lake build
cd -
./prove doctor --project ../my-claim
```

On the mathematics path, export with `--math`, and in the project run `lake exe cache get` before `lake build`, as the export's last line says: it fetches Mathlib's source at the course's tag, writes `lake-manifest.json`, and unpacks Mathlib's build into the project, because a standalone project cannot use the course's copy. The project then takes about 7.5 GB of disk. The download is Mathlib's compressed build, about 0.5 GB, and `lake exe cache get` keeps it in a cache folder in your home directory, so on the machine where you ran lesson 30-01 it can reuse what is already there. `./prove doctor --project` says which step is missing.

`export` refuses a folder inside the course and a folder that already holds files, so it never overwrites anything. It copies every `.lean` file of your folder, subfolders included, as a module `MyProofs.<File>`, writes a root `MyProofs.lean` that imports them all, and copies your `.md` documents. So every file must build beside every other: give each file its own namespace (see the rules), or move a stage copy out of the folder before you export. Lessons 09-06 (core) and 30-01 (Mathlib) walk through the setup.

**After you change a file.** You will fix files after the first export: a test that `lake build` refuses, a document you rewrite. Export again into a new empty folder, then copy its `MyProofs/` folder, its `MyProofs.lean` and your `.md` files over the working tree of your repository, and commit there; or, before the folder is a repository, delete it and export again.

**Done when** `lake build` ends without an error (warnings for the `sorry`s of `CONTRACT.lean` are expected), `./prove doctor --project` ends with `Ready.`, and the project is in a **private** repository: create a new private repository and push the exported folder, never a fork of this course.

## Order of work

1. **Collect.** Re-read `MILESTONES.md`. Decide the final claim. Copy the templates.
2. **Plan.** Write the paper argument as numbered sentences, then stage 1 of the blueprint. Run `./prove deps`.
3. **Prove**, leaves first. Stage 2, then stage 3. Run `./prove check` and `./prove axioms` after each node.
4. **Test the statements.** Witnesses, kills, and `./prove mutate` where it applies. A kill that fails to close may mean your statement accepts the wrong version: that is a finding, and it goes in `DECISIONS.md`.
5. **Contract.** Update it, write its kills and one implementation, run `ai-check`.
6. **Documents.** `STATEMENTS.md` while the statements are fresh, then `DECISIONS.md`, then `MEMO.md`.
7. **Export**, build, check the pins, push to a private repository.
8. **Score** yourself with `RUBRIC.md`, then read one worked example and compare.

Spread it over several sessions. The documents are better written a day after the proofs, when you have forgotten how the proof felt and can read what the statements say.

## When you are stuck

- **A proof will not close.** Triage it as in chapter 11: is the goal false (find a counterexample with `#eval`), too weak (generalize, as at milestone 4), or missing a fact (state the fact as a node of its own, with `sorry`, and move on)? A node with `sorry` is progress you can see in `./prove deps`.
- **A statement is hard to write.** Write the English sentence first, then the quantifiers in order (milestone 3), then the Lean. If two readings of the sentence exist, write both in Lean and prove that they differ: that kill is one of your two.
- **The claim is too big.** Cut it now, not at the end: the rules above say how. Record the cut in `DECISIONS.md` as a modelling choice.
- **You found that the claim is false.** This happens, and it is the most useful thing a formalization can find. Keep the counterexample as a kill, state the corrected claim, and tell the story in `MEMO.md`.

## The milestones, and where each goes

| Milestone | Lesson | What it produced | Where it goes in the capstone |
|---|---|---|---|
| 1 | 01-05 | a function or claim, three tests, a `#guard` | Y1, the tests; `MEMO.md`, the evidence table |
| 2 | 03-04 | the claim in prose, in logic and in Lean | `STATEMENTS.md`, English and Lean |
| 3 | 06-05 | the quantifier order, checked; a swapped version | Y1, a kill if the swapped version is false; `STATEMENTS.md` |
| 4 | 08-04 | the induction it needs, or why it needs none | Y2, the nodes; often the generalized lemma is a node |
| 5 | 12-06 | a witness, the junk values, the axioms, a verdict | Y1, witnesses; `DECISIONS.md`, edge cases |
| 6 | 21-05 or 31-04 | an invariant inside or beside a type; or the guards and casts | Y1; `DECISIONS.md`, modelling choices |
| 7 | 26-05 or 36-05 | `CONTRACT.lean` and its kills; or stage 1 of a blueprint | Y3; or Y2 |
| 8 | this capstone | everything above, exported | Y5 |
