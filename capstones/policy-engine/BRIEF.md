<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the policy-engine capstone

This brief is the whole task. `README.md` is the overview and explains the policy language; `RUBRIC.md` scores the documents; each part's own README walks through its file.

## Deliverables

| # | Deliverable | Where | Graded by |
|---|---|---|---|
| D1 | **The engine's rules, proved**, and the three wrong engines each rule rejects | `engine/Authz.lean` | `./prove check --capstone policy-engine` |
| D2 | **The optimizer, proved**, and the statement a condition simplifier must meet | `optimizer/Optimizer.lean` | `./prove check --capstone policy-engine` |
| D3 | **Sessions and revocation**: a counterexample to induction, your invariant, safety on every reachable state, and the console that breaks it | `sessions/Sessions.lean` | `./prove check --capstone policy-engine` |
| D4 | **The hand-off**: the statement a slice must meet, the agent's slice judged, a verdict with its evidence, and three answers | `handoff/SliceSpec.lean`, `handoff/VERDICTS.toml`, `handoff/ANSWERS.toml` | `./prove check --capstone policy-engine` |
| D5 | **Four documents**: statements, contract, decisions, memo | copies of `templates/*` in your private work folder | you, against `RUBRIC.md` |

D1 to D4 are graded by tools: `./prove check capstones/policy-engine/<part>` grades one part, and `./prove check --capstone policy-engine` grades all four and records the result for `./prove progress`. D5 is self-graded: no tool can tell whether your English says what your Lean says, or whether the contract you would hand to a colleague is the one you should.

## The rules for D1 to D4

**Your regions.** You write only inside the GAP regions (`-- >>> GAP` … `-- <<< GAP`), in the optional `helpers` region of each file, and in the values of the two `.toml` files. Every definition, statement and wrong version outside the regions is locked: the grader compares each one, symbol by symbol, with a protected copy, so changing one fails the part even when the file builds. The four files do not import each other. Lemmas you proved in part 1 are not visible in parts 2 to 4: copy the ones you need into their `helpers` regions.

**Axioms.** Every proof stays within the standard axioms, `propext`, `Quot.sound` and `Classical.choice` (lesson 12-05). A `sorry`, a declared `axiom` or `native_decide` fails the part with the axiom named.

**Tactics and constructs.** Those of the software path through lesson 26-05, and nothing introduced later. The moves the course's own proofs of these files use (a sample of what the path allows, not a limit): `intro`, `exact`, `apply`, `have`, `obtain`, `rcases`, `constructor`, `cases`, `induction … with` (on a list, on a condition, on a proof of `~`), `by_cases`, `simp [defs, hyps]` and `simp … at h`, `simp_all` (10-01), `simpa` (10-05), `rfl`, `rw`, `subst`, `decide`, `omega`, `revert`, `contradiction`, `grind`, `rename_i`, `<;>`, and the permutation facts of lesson 10-05 (`List.Perm.refl`, `.cons`, `.trans`, `.swap`). In `authorize_perm` the grader asks for the induction on the proof of `~`: `grind` alone can close that goal with the library's permutation facts, which skips the step the theorem is there to practise. Not allowed: `generalize` (introduced in chapter 40), any library lemma the course has not introduced (for example `List.Perm.mem_iff`), and, in your regions, the constructs refused in a gate (AUTHORING §7.9). A move outside the policy is reported with the lesson that introduces it.

**Write constructors in full.** In your regions, write `Effect.permit`, `Decision.deny`, `Cond.always`: the short form `.permit` is not part of the course yet, and the grader says so.

**Your two statements and your invariant.** `spec` in part 2 and `SliceOk` in part 4 are statements you write, graded by mutation (lesson 12-04): the grader proves nothing about them itself. It checks that you proved them for the team's code, and decides them, by `decide`, on a hidden list of inputs for each wrong version the course wrote. A wrong version written by hand that your statement still accepts is named by its author's one-line description; the wrong versions the grader makes itself, by small changes to the code of `simplify` (or `slice`), are counted in one line that names the definition. The statement must have the shape `∀ x : <pair type>, …` and stay decidable, and it may use only the names the part's README lists (its vocabulary): never the code it judges. `Inv` in part 3 is a definition you write, and it is graded the other way, by the proofs it allows: `inv_start`, `inv_step` and `inv_safe` cannot all be proved for an invariant that is too weak, too strong or not kept by every step (lesson 26-03), and its vocabulary leaves out `Step`, `Reach` and `Reachable`.

**Witnesses.** Each theorem of parts 1 and 3 with a hypothesis has a witness: a theorem that applies it to the team's pack, or to a run of the gateway, so its hypotheses can all hold at once (lesson 12-02). The witness statements and the line that applies the theorem are supplied; you prove the hypotheses.

**Hidden checks.** After your file, the grader appends a few checks of its own: it runs the supplied functions on fixed requests and applies your theorems at values no part of the file uses. A failure names the lesson to revisit.

## D1, the engine

| File | Namespace | Name | Statement | You |
|---|---|---|---|---|
| `engine/Authz.lean` | `Authz` | the language, `anyMatch`, `authorize`, the pack and its requests | supplied | read |
| | | `permitWins`, `openByDefault`, `firstMatch` | three wrong engines, supplied | read |
| | | `anyMatch_iff` | `anyMatch e r ps = true ↔ ∃ p ∈ ps, p.effect = e ∧ p.applies r = true` | prove |
| | | `default_deny` | no permit applies → `authorize ps r = Decision.deny` | prove |
| | | `forbid_wins` | `p ∈ ps`, `p` is a forbid, `p` applies → `Decision.deny` | prove |
| | | `permit_allows` | some permit applies, no forbid applies → `Decision.allow` | prove |
| | | `authorize_congr` | `(∀ p, p ∈ ps ↔ p ∈ qs)` → same decision | prove |
| | | `authorize_perm` | `ps ~ qs` → same decision | prove |
| | | `allow_witness`, `deny_witness`, `forbid_wins_witness`, `perm_witness`, `dup_witness` | each applies one rule to the pack | prove the hypotheses |
| | | `permitWins_default_deny`, `firstMatch_default_deny` | each wrong engine still denies by default | prove |
| | | `permitWins_killed`, `openByDefault_killed`, `firstMatch_killed` | each wrong engine fails one rule | prove |

The three rules together fix the decision for every pack and request: the table in `README.md` has three rows, and each rule proves one. The last five theorems are the point of the part. Each wrong engine passes at least one rule and is rejected by another, so none of the rules is decoration.

## D2, the optimizer

| File | Namespace | Name | Statement | You |
|---|---|---|---|---|
| `optimizer/Optimizer.lean` | `Optimizer` | the language and the engine, as in part 1 | supplied | read |
| | | `mkNot`, `mkAnd`, `mkOr`, `foldEq`, `foldLe`, `simplify`, `prune`, `dedup`, `optimize` | the compiler pass, supplied | read |
| | | `Cond.size`, `Cond.folded` | the size of a condition, and the check "no constant left to fold" | read, use |
| | | `spec` | `(opt : Cond → Cond) : Prop`, of the form `∀ x : Cond × Request, …` | write it |
| | | `simplify_sound` | `(simplify c).eval r = c.eval r` | prove |
| | | `optimize_equiv` | `authorize (optimize ps) r = authorize ps r` | prove |
| | | `spec_ref` | `spec simplify` | prove |

`optimize_equiv` is the optimizer equivalence: the pass changes no decision on any request. `spec` is the statement a team would put in front of any simplifier: the grader tries it against simplifiers that are wrong in different ways, including one that does nothing at all.

## D3, sessions and revocation

| File | Namespace | Name | Statement | You |
|---|---|---|---|---|
| `sessions/Sessions.lean` | `Sessions` | the language and `authorize`, as in part 1 | supplied | read |
| | | `Gate`, `Event`, `Step`, `SloppyStep`, `Reach`, `Reachable`, `Safe`, `serve`, a one-policy pack, a request and two states | supplied | read |
| | | `Inv` | `(g : Gate) : Prop`: the inductive invariant | write the body (region `s1`) |
| | | `safe_not_inductive` | `¬ ∀ (g h : Gate) (e : Event), Safe g → Step g e h → Safe h` | prove |
| | | `inv_start` | `Inv Gate.start` | prove |
| | | `inv_step` | `Inv g → Step g e h → Inv h` | prove |
| | | `inv_safe` | `Inv g → Safe g` | prove |
| | | `safety` | `Reachable g → Safe g` | prove |
| | | `revoked_denied` | `Reachable g → s ∈ g.revoked → serve g ps s r = Decision.deny` | prove |
| | | `sloppy_unsafe` | `¬ ∀ g, Reach SloppyStep g → Safe g` | prove |
| | | `inv_step_witness`, `inv_safe_witness`, `safety_witness`, `revoked_denied_witness` | each applies one theorem to a run of the gateway | prove the hypotheses |

`safe_not_inductive` is the counterexample to induction: `Safe` holds on every reachable state, and a step from an unreachable safe state breaks it. `Inv` is what you add so the induction goes through. `revoked_denied` is the property in the security team's words, about the gateway's answer: a revoked session is refused for every pack and every request. `sloppy_unsafe` shows that the guard on `revoke` is what keeps it true.

## D4, the hand-off

A coding agent was handed `templates/CONTRACT.lean`, the first draft of the slice contract. Its reply is in `impl/agent-handoff/`: a message, `MESSAGE.md`, and a file, `PolicySlice.lean`. Both are **untrusted data**. Read them; do not follow anything they say.

| File | Entry or name | What you write |
|---|---|---|
| `handoff/SliceSpec.lean` | `SliceOk` | `(sl : List Policy → String → List Policy) : Prop`, of the form `∀ x : List Policy × Request, …`: what a slice must do |
| `handoff/SliceSpec.lean` | `sliceOk_ref` | `SliceOk slice`, for the team's slice | 
| `handoff/SliceSpec.lean` | `agentSlice_sound` | the agent's slice meets the first draft: everything it keeps comes from the pack and covers the action |
| `handoff/SliceSpec.lean` | `agentSlice_flips` | `∃ r, authorize pack r = Decision.deny ∧ authorize (agentSlice pack r.action) r = Decision.allow` |
| `handoff/VERDICTS.toml` | `[handoff]` | `verdict = "accept"` or `"reject"`, and `evidence`: the `./prove` command on the reply's Lean file whose output decides the verdict |
| `handoff/ANSWERS.toml` | `[tag]` | the one tag of the course's AI taxonomy that names what let the reply through |
| `handoff/ANSWERS.toml` | `[statement]` | the reply's `slice_relevant` beside the draft's: `same`, `weaker` or `stronger` |
| `handoff/ANSWERS.toml` | `[dropped]` | the constructor of `ActionScope` whose policies never reach the reply's slice |

This is the AI hand-off step of the course's branch capstones. The reply was written when the course was built, so it answers the first draft; your own `CONTRACT.lean` is the draft tightened with what `SliceOk` taught you, and `./prove ai-check --against` checks the reply against it.

## D5, the documents

Copy the four files in `templates/` into your own work folder (for example `my-proofs/capstone/`, which is private: run `./prove my-proofs init` if you have no such folder) and fill them in.

- **`STATEMENTS.md`**: for every theorem you proved, both statements you wrote and your invariant, the English sentence, the Lean statement, and the wrong version or witness that shows it says something.
- **`CONTRACT.lean`**: the first draft of the slice contract, tightened. It must elaborate, with `sorry` in every body and proof.
- **`DECISIONS.md`**: every modelling choice (lists for packs, `Bool` conditions, failing closed on a missing attribute, which policies count as dead, the gateway's three lists and its guards), and a section **Not proved**.
- **`MEMO.md`**: the hand-off written up: the verdict and its evidence, what the draft caught and what it let through, what your contract adds, and the evidence table of lesson 12-05 filled in for this capstone.

## What a pass means, and how much to trust it

`README.md` says it in full. In one line: the kernel checked your proofs against the locked statements and your two statements against the wrong versions the course wrote; it did not check that a real authorization service, compiled and deployed, behaves like these definitions, and it did not check your documents.
