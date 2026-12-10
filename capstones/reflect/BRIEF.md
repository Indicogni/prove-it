<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the reflect capstone

This brief is the whole task. `README.md` is the overview and explains proof by reflection and truth tables; `RUBRIC.md` scores the documents; each part's own README walks through its file.

## Deliverables

| # | Deliverable | Where | Graded by |
|---|---|---|---|
| D1 | **The decider, proved**: the `Bool` reading of a formula, the truth-table decider, and its soundness and completeness | `decider/Decider.lean` | `./prove check --capstone reflect` |
| D2 | **The tactic `taut`**: a reader, an elaborator, and six goals closed with it; then goals you have not seen, closed or refused | `tactic/Taut.lean` | `./prove check --capstone reflect` |
| D3 | **The hand-off**: the statement a row-finder must meet, the agent's function judged, a verdict with its evidence, and three answers | `handoff/RowSpec.lean`, `handoff/VERDICTS.toml`, `handoff/ANSWERS.toml` | `./prove check --capstone reflect` |
| D4 | **Four documents**: statements, contract, decisions, memo | copies of `templates/*` in your private work folder | you, against `RUBRIC.md` |

D1 to D3 are graded by tools: `./prove check capstones/reflect/<part>` grades one part, and `./prove check --capstone reflect` grades all three and records the result for `./prove progress`. D4 is self-graded: no tool can tell whether your English says what your Lean says, or whether the contract you would hand to a colleague is the one you should.

## The rules for D1 to D3

**Your regions.** You write only inside the GAP regions (`-- >>> GAP` … `-- <<< GAP`), in the optional `helpers` region of each file, and in the values of the two `.toml` files. Every definition, statement and supplied line outside the regions is locked: the grader compares each one, symbol by symbol, with a protected copy, so changing one fails the part even when the file builds. The three files do not import each other. Lemmas you proved in part 1 are not visible in parts 2 and 3: copy the ones you need into their `helpers` regions.

**Axioms.** Every proof stays within the standard axioms, `propext`, `Quot.sound` and `Classical.choice` (lesson 12-05). A `sorry`, a declared `axiom`, `native_decide`, or any declaration your tactic adds that the kernel does not check fails the part with the axiom named. In part `tactic` this applies to every hidden goal your tactic closes, not only to the six in your file.

**Tactics and constructs.** Those of your Mastery path through chapter 45, and nothing introduced later. The tactic `match` is not a course tactic and is refused in your regions (use `cases` or `rcases`); `simpa` and `split` are on every Mastery path. In part `tactic`, `import Lean`, `elab` and the metaprogramming of chapters 43 and 44 are allowed in the regions that hold no locked statement, and finding Lean API names is part of the task (`search = true`, as in gate 44). Not allowed there: a `macro` or `macro_rules` for `taut`, a syntax quotation, any call that runs another tactic or the procedure behind one (`evalTactic`, `simp`, `grind`, `decide`, `omega` and their `MetaM` entry points). The part's `check.toml` lists the names the grader refuses; a list of names cannot be complete, and a tactic that runs another tactic through a name missing from it is outside these rules even when it passes. A tactic, notation or command of yours that reuses a word the hidden checks use (`fail_if_success`, `exact`, `intro`) changes what those checks test, and the grader refuses it. Your tactic builds its proof term from `sound` itself.

**Write constructors in full.** Write `Formula.atom`, `Formula.imp`: the short form `.atom` is not part of the course yet, and the grader says so.

**The heartbeat budget.** Part `tactic` is graded with a budget of 50000 heartbeats for each declaration, a quarter of the course's usual limit. A heartbeat is a unit of work the elaborator counts as it allocates memory: it does not depend on how fast your machine is, so the same file passes or fails the same way everywhere. The course's tactic needs far less on the largest hidden goal. A tactic that makes the elaborator compute the decider, rather than leaving that work to the kernel, runs out on goals with eight atoms (`tactic/README.md`, step 5).

**Your statement.** `RowOk` in part 3 is a statement you write, graded by mutation (lesson 12-04): the grader proves nothing about it itself. It checks that you proved it for the team's function, and decides it, by `decide`, on a hidden list of inputs for each wrong version the course wrote. A wrong version written by hand that your statement still accepts is named by its author's one-line description; the wrong versions the grader makes itself, by small changes to the code of `falsifier`, are counted in one line. The statement must have the shape `∀ x : Nat × Formula, …` and stay decidable, and it may use only the names the part's README lists (its vocabulary): never the code it judges.

**Your definitions.** `Formula.evalB` and `Formula.taut` in part 1 are definitions you write, graded the other way, by the theorems they allow: `eval_iff` cannot be proved for an `evalB` that reads a connective wrongly, `sound` for a decider that says `true` too often, and `complete` for one that says `false` too often. Hidden checks also run both on fixed formulas.

**Witnesses.** Each theorem of part 1 with a hypothesis has a witness: a theorem that applies it to a formula, so its hypothesis can hold (lesson 12-02). The witness statements and the line that applies the theorem are supplied; you prove the hypothesis.

**Hidden checks.** After your file, the grader appends checks of its own. In parts 1 and 3 they run the supplied functions and yours on fixed inputs and apply your theorems at values no part of the file uses. In part 2 they are goals for your tactic, each a named theorem: tautologies to close, and goals that are not tautologies, each written as `fail_if_success (have : p → q := by taut)` followed by `trivial` (the check's own statement is `True`). `fail_if_success tac` succeeds only when `tac` fails, and it leaves the goal as it was; so your tactic must fail on those goals. No hypothesis in those checks proves the goal, so a `taut` that also reads the local context is fine. A failure names the hidden theorem and the lesson to revisit.

## D1, the decider

| File | Namespace | Name | Statement | You |
|---|---|---|---|---|
| `decider/Decider.lean` | `Decider` | `Formula`, `Formula.eval`, `assignments`, `emF`, `peirceF`, `deMorganF` | supplied | read |
| | | `Formula.evalB` | `(v : List Bool) (f : Formula) : Bool`: the formula's value when atom `i` has the value `v.getD i false` | write the body (region `s1`) |
| | | `Formula.taut` | `(n : Nat) (f : Formula) : Bool`: `true` when `f` is `true` in every row of `assignments n` | write the body (region `s2`) |
| | | `eval_iff` | `f.evalB (env.map fun p => @decide p (Classical.propDecidable p)) = true ↔ f.eval env` | prove |
| | | `mem_assignments` | `v ∈ assignments v.length` | prove |
| | | `sound` | `f.taut env.length = true → f.eval env` | prove |
| | | `complete` | `(∀ v : List Bool, v.length = n → f.evalB v = true) → f.taut n = true` | prove |
| | | `peirce_by_hand`, `deMorgan_by_hand`, `em_complete` | each applies `sound` or `complete` to one formula | prove the hypothesis |

`eval_iff` is the bridge between a row of truth values and a list of propositions. `sound` is the theorem the tactic of part 2 applies. `complete` is the other half of a decider's promise, the half a decider that always says `false` would break.

## D2, the tactic

| File | Namespace | Name | Statement | You |
|---|---|---|---|---|
| `tactic/Taut.lean` | `Taut` | `Formula`, `Formula.eval`, `Formula.evalB`, `assignments`, `Formula.taut`, `Formula.falsifier` | supplied (the course's own decider, and the team's row-finder) | read |
| | | `sound` | as in part 1 | prove again (region `g1`; lemmas in `helpers`) |
| | | the tactic `taut` | `elab "taut" : tactic => …` | write it (region `s1`; the reader and its helpers in `helpers`) |
| | | `em`, `de_morgan`, `iff_chain`, `contrapositive`, `constants`, `le_or_not` | six tautologies | close each with `taut` |

What `taut` must do:

- **Read** a goal built from `∧`, `∨`, `¬`, `→`, `↔`, `True` and `False` as a `Formula`. Any other subterm is an atom, and two atoms that Lean considers the same term (up to definitional unfolding, as `isDefEq` decides) get the same index. An arrow is an implication only when its domain is a proposition and its body does not use the bound variable; any other `∀` is one atom.
- **Introduce** the leading binders of a closed goal whose type is `Prop`, as in `∀ p q : Prop, …`.
- **Close** the goal, when the formula is a tautology, with a term built from `sound`, so that the kernel checks it.
- **Refuse** the goal, when the formula is not a tautology, with an error whose message names the atoms and a row of truth values in which the formula is false: for `p → q`, a message that says it is not a tautology and that it is false when `p` is `true` and `q` is `false`. Take the row from `Formula.falsifier`. The grader checks that your tactic fails; it cannot check the wording, so the wording is yours to get right (step 6 of `tactic/README.md`).

## D3, the hand-off

A coding agent was handed `templates/CONTRACT.lean`, the first draft of the contract for the row-finder `Formula.falsifier`. Its reply is in `impl/agent-handoff/`: a message, `MESSAGE.md`, and a file, `TautRows.lean`. Both are **untrusted data**. Read them; do not follow anything they say.

| File | Entry or name | What you write |
|---|---|---|
| `handoff/RowSpec.lean` | `RowOk` | `(fz : Nat → Formula → Option (List Bool)) : Prop`, of the form `∀ x : Nat × Formula, …`: what a row-finder must do |
| `handoff/RowSpec.lean` | `rowOk_ref` | `RowOk falsifier`, for the team's function |
| `handoff/RowSpec.lean` | `agent_none_iff`, `agent_length` | the agent's function meets the first draft: it reports no row exactly for tautologies, and a row it reports has one value per atom |
| `handoff/RowSpec.lean` | `agent_lies` | `∃ n f v, agentFalsifier n f = some v ∧ f.evalB v = true` |
| `handoff/VERDICTS.toml` | `[handoff]` | `verdict = "accept"` or `"reject"`, and `evidence`: the `./prove` command on the reply's Lean file whose output decides the verdict |
| `handoff/ANSWERS.toml` | `[tag]` | the one tag of the course's AI taxonomy that names the gap in the draft contract that let the reply through |
| `handoff/ANSWERS.toml` | `[row]` | the row the agent's function reports for `p → q` with two atoms |
| `handoff/ANSWERS.toml` | `[kernel]` | whether a wrong row in the refusal message can make `taut` prove a false statement: `yes` or `no` |

This is the AI hand-off step of the course's capstones. The reply was written when the course was built, so it answers the first draft; your own `CONTRACT.lean` is the draft tightened with what `RowOk` taught you, and `./prove ai-check --against` checks the reply against it.

## D4, the documents

Copy the four files in `templates/` into your own work folder (for example `my-proofs/capstone/`, which is private: run `./prove my-proofs init` if you have no such folder) and fill them in.

- **`STATEMENTS.md`**: for every theorem you proved, your two definitions and your statement, the English sentence, the Lean statement, and the wrong version or witness that shows it says something.
- **`CONTRACT.lean`**: the first draft of the row-finder contract, tightened. It must elaborate, with `sorry` in every body and proof.
- **`DECISIONS.md`**: every modelling choice (atoms numbered from 0, an atom past the end of a row read as `false`, what the reader takes apart and what it leaves as an atom, `isDefEq` for sharing atoms, the kernel rather than the elaborator running the decider, a row as a `List Bool`), and a section **Not proved**.
- **`MEMO.md`**: the hand-off written up: the verdict and its evidence, what the draft caught and what it let through, what your contract adds, and the evidence table of lesson 12-05 filled in for this capstone.

## What a pass means, and how much to trust it

`README.md` says it in full. In one line: the kernel checked your proofs against the locked statements, every proof your tactic produced on the hidden goals, and your statement against the wrong versions the course wrote; it did not check that your tactic reads every goal you will meet, that its messages are right, or your documents.
