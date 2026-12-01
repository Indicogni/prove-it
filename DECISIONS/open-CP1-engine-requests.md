<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-CP1 Engine requests from the checkpoint 1 builder

Status: open question (engine owner). §1 is **blocking** for checkpoint 1's definition of done ("`./prove check --checkpoint 1` works"); §2 and §3 are not. Recorded 2026-12-01 by the CP1 builder. The builder does not edit `tools/`; every graded part was verified with the real grader on a scratch copy where it stands in for chapter 07's gate, twin and review (AUDIT-LOG/CP1.md).

## 1. `./prove check --checkpoint N [--twin]` and checkpoint folders (blocking)

**Evidence.** On the current engine:

- `./prove check --checkpoint 1` stops in `Prove.cmdCheckDispatch` with "not implemented: Prove.cmdCheck for --checkpoint, --drill and --capstone (land with CP1, the drills and the capstones)", exit 2.
- `./prove check checkpoints/CP1-after-07/review` prints "advice: checkpoints/CP1-after-07/review looks like a copy of an item folder; it was not checked" and "nothing to check": `itemIdOfRel?` accepts only paths under `chapters/`, and `Common.ItemKind` has no checkpoint kinds.
- What already works: `./prove check checkpoints/CP1-after-07/states` (two plain files with sidecar `.check.toml`: "0 in starter state, 0 passed, 2 as expected, 0 not met"), `./prove goals <file>[:line]` and `./prove axioms <file>` on any checkpoint file.

**What the checkpoint does now.** The files are laid out as AUTHORING §4.8 (CURRICULUM.md) and §7.10 say, with the same keys a gate and a review use, so nothing in them changes when the engine lands:

| Part | Folder | `check.toml` | Solution mirror | Front matter of its README |
|---|---|---|---|---|
| blank page | `checkpoints/CP1-after-07/spec/` | gate-like: `either`, `learner_defs`, `kills`, `vocabulary`, `witness_applies`, `hidden = "Hidden.lean"`, `banned = "gate"`, `axioms = "constructive"` | `solutions/checkpoints/CP1-after-07/spec/` (`Timeouts.lean`, `Hidden.lean`, `mutants/M1`–`M8`) | `id: CP1-spec`, `tier: checkpoint`, `lesson: 07-05` |
| its twin | `spec/twin/` | the same keys | `solutions/…/spec/twin/` (`Sequences.lean`, `Hidden.lean`, `mutants/M1`–`M8`) | `id: CP1-spec-twin`, `lesson: 07-05` |
| review | `review/` | review keys (`expect = "sorry"`, `goal = "pass"`, `locked`, `witness_applies`) and `-- @shipped` regions, one of them a `helpers` region | `solutions/…/review/` (`QuotaWindows.lean`, `REVIEW-ANSWER.md`) | none, as chapter reviews (`REVIEW.md` is task text) |
| states | `states/1-…/`, `states/2-…/` | sidecar `X.check.toml` per file (`expect = "sorry …"`, `expect = "error omega-failed"`) | answers and evidence in `solutions/…/states/` | `id: CP1-states-1`, `CP1-states-2` |

Verified on a scratch copy (`checkpoints/…/spec` copied over `chapters/07-equality/gate`, `spec/twin` over `gate/twin`, `review` over `review`, solution mirrors likewise): starters "starter state: as shipped, as expected (sorry)"; `--reference` "goal met: pass … one slot of each pair proved; vocabulary respected; hidden checks pass; tactics within the 07-05 policy" for the spec and its twin, "goal met: pass" for the review; each of the sixteen hand mutants fails for the reason its `WHAT.md` names.

**Request.**

1. `./prove check --checkpoint N` grades every part of the checkpoint folder named by `site/paths.json` `checkpoints.CP<N>.folder` (`CP3-S` and `CP3-M` need a spelling, for example `--checkpoint 3S` and `--checkpoint 3M`): `spec/` as a gate (gate lints, `--deny-io`, remediation lines from the hidden fragment's `-- @lesson` tags), `review/` as a review, and the plain files under `states/` as `check <dir>` does today. `--twin` grades `spec/twin/` instead of `spec/`. A summary line as for a folder check.
2. `./prove check checkpoints/CP1-after-07/<part>` and a file inside a part grade that part, as a chapter item folder is graded today.
3. Item IDs `CP1-spec`, `CP1-spec-twin` and `CP1-review` (the README front matter carries the first two) for `./prove progress` and `./prove hint` (which should answer "a checkpoint has no hints"), and the `hints:` line under a verdict should point at the checkpoint page or be left out; today a chapter item prints `hints: https://indicogni.com/learn/prove-it/x/<ID>`.
4. The policy lesson of every part is the last lesson of the chapter the checkpoint follows on every path (`07-05` for CP1), read from the spec READMEs' `lesson:` or from `paths.json` `after`; the review has no front matter, like chapter reviews.
5. `./prove check --all`, `./prove dev gen --check` (starter equals the solution with its regions replaced) and `./prove dev vacuity --all` include `checkpoints/` and `math/checkpoints/`. The CP1 starters were rebuilt from the solutions by a script that follows `Gap.reconstruct` (proof regions to `sorry -- GAP`, the `s1` header kept, `-- @shipped` regions as shipped); `dev gen --check` should confirm them.
6. Selftest rows for the new targets, as for gates.

## 2. `./prove dev vacuity` on an item with `either` slots and families (not blocking)

**Evidence.** On the scratch copy, `./prove dev vacuity 07-gate` (the CP1 spec in place of Gate 07) prints:

- "always true: caught (a locked theorem is false for it: `¬¬Timeouts.Bounded Timeouts.backoff`)" and "always false: caught (… `¬∀ (c : Nat), Timeouts.Bounded (Timeouts.cappedAt c)`)": right.
- "lists the reference objects: caught (a locked theorem is false for it: `¬¬∀ (s : Nat → Nat) (n : Nat), s (n + 0) = s (0 + n)`)": caught for the wrong reason. With `PROVE_KEEP=1` the variant reads `s = flat ∨ s = cycle ∨ s = cappedAt ∨ s = ramp`, which does not elaborate (`cappedAt` and `ramp` take two arguments), and the probe that succeeded is the one for `zero_shift_neg`, the unchosen slot of an `either` pair, which does not mention `Bounded`.

**What the checkpoint does now.** `solutions/checkpoints/CP1-after-07/spec/vacuity/WrongDefinitions.lean` proves, with `lake env lean` on the pin, that each plausible wrong body makes a locked theorem false: the swapped order `∀ k, ∃ t` and the swapped arguments `Covers (s k) t` (the kill on `backoff`), the list `s = flat ∨ s = cycle` (the family `bounded_cappedAt` at `c = 0`), `∃ k, ∀ t` (`bounded_flat`), a constant-only reading (`bounded_cycle`), `True` and `False`.

**Request.** Probe only theorems that mention the definition, never the unchosen slot of an `either` pair; build the object list only from data definitions whose type matches the definition's argument (so `cappedAt` and `ramp`, used as `cappedAt c` in families, are left out or applied); treat a kill of the form `∀ c, ¬ …` as negated.

## 3. Step lists for checkpoint files (not blocking)

**Evidence.** `./prove dev facts` walks `chapters/` only. The two states tasks therefore ask the learner to run `./prove goals <file>[:line]` (which works today) instead of showing a generated `:::steps` list, and their answer key names steps by their text, never by a generated anchor.

**Request.** When the site renders checkpoint pages (DECISIONS/open-CP1-integrator-requests.md §1), `dev facts` writes `generated/states/` for `checkpoints/*/states/*.lean`, so the page can show the step lists and the CI lint of §4.8 ("any table in them is checked against `generated/states/`") has data to check against.

## 4. `check` on a named path that yields nothing to check exits 0 (not blocking; found by the CP1 review round)

**Evidence.** `./prove check checkpoints/CP1-after-07/review` prints "advice: … looks like a copy of an item folder; it was not checked" and "nothing to check", exit 0. A script or CI step that reads only the exit code treats the unfixed review, which still has a `sorry`, as green. `./prove check checkpoints/CP1-after-07/review/QuotaWindows.lean` exits 2 ("is in an item folder, but … is not under this course's chapters/"), and `./prove check --checkpoint 1` exits 2 ("not implemented yet").

**What the checkpoint does now.** `README.md`, `spec/README.md`, `spec/twin/README.md` and `review/REVIEW.md` say at the top or in "Done when" that these commands do not grade yet, and `README.md` "How to check today" points at what works (a copy in `my-proofs/`, `./prove axioms`, `./prove goals <file>:<line>`, `./prove check …/states`).

**Request.** When every path named on the command line yields nothing to check, exit non-zero (for example 2, as for a usage error), and say which path was skipped and why.

## 5. `./prove goals <file>` step list (not blocking)

**Evidence.** `./prove goals checkpoints/CP1-after-07/states/1-the-fact-used-up-too-soon/TwoLongerWaits.lean` prints seven numbered entries for four tactic lines, among them "1. line 16: by -> 0 goals" and "3. line 17: t -> 1 goals": the `by` block and the binder `t` of `intro h t` are listed as steps of their own, and the entry for `by` reports 0 goals, which is the state after the whole block. The bare form prints no goals at all; the `:<line>` form is right ("line 18: specialize h t", before and after).

**What the checkpoint does now.** The states task 1 README points only at the `:<line>` form and says to run it once per tactic line.

**Request.** Leave `by` and the binder identifiers of `intro`/`rintro` out of the step list, and never print "0 goals" for a `by` node; or print the goals after each listed step, as the `:<line>` form does.

## 6. Policy messages that point at the wrong thing (not blocking)

**Evidence** (scratch copy, policy 07-05):

- `exists t + 1` and a helper `quota (w - 1) + 3` print "`t + 1` is not part of the course yet, so it cannot be used here (construct `«term_+_»`)", and a helper `7 ≤ quota w` prints the same for `≤`. The learner has used `+` since chapter 01 and sees `≤` in the locked statement it is reviewing; the limit is that the construct rows are not registered for learner lines (open-07-integrator-requests.md §1), not that the symbol is new.
- `cases w with | zero => exact absurd rfl hw | succ n => omega` prints three lines: "`rfl` is not introduced in the course yet", and the same for `Nat.zero` and `Nat.succ`. The learner wrote neither constant; they are the elaborated names of the case tags. Term-mode `rfl` is also refused after chapter 07 (`generated/schedule.constructs.json` has the tactic `rfl` from 01-05, but no row for the term).
- A changed statement (hand mutant M8 of the spec and of the twin) prints the headline "got refuted one_outgrows_all_neg" (before this round "refuted one_timeout_neg"), naming an `either` slot the mutant did not touch; the detail lines are right ("statement-lock: statement was changed").

**What the checkpoint does now.** `review/REVIEW.md` step 3 and the helper region's GAP comment say that learner lines cannot use `+`, `-`, `<` or `≤` yet and that the message reads "is not part of the course yet"; `spec/README.md` says how to write witnesses without them.

**Request.** For a symbol the course has used but not registered for learner lines, say "`+` is not allowed in your own lines yet at this lesson" instead of "not part of the course yet". Report constructs by their source syntax (the `cases` tactic, a case tag), not by elaborated constants. Ask the integrator whether term `rfl` gets a row at 01-05 or 07-01. Make the headline name the check that failed.

## 7. Axiom diagnosis when `Classical.choice` comes from `omega` (not blocking)

**Evidence.** `omega` closing a goal that is an `∧` depends on `Classical.choice`; on a comparison, a negation, an `∨` or `False` it does not (`solutions/checkpoints/CP1-after-07/spec/evidence/OmegaAxioms.lean`, `#guard_msgs` on `#print axioms`). An honest learner proof of `bounded_cappedAt` that ends `omega` on a conjunction is refused with "the proof uses classical reasoning (axiom `Classical.choice`) … `by_cases` …, `Classical.em`, `Classical.byContradiction` and `by_contra` bring it in", none of which the learner wrote, and the failure cascades into the `kills` and `witnesses` lines.

**What the checkpoint does now.** `spec/README.md` (axioms paragraph) names the trap and the fix: split the `∧` with `constructor` or `⟨by omega, by omega⟩` first.

**Request.** When the classical axiom of a declaration comes only from an `omega` call, name `omega` on a goal with `∧` and suggest splitting the goal, instead of the generic `by_cases` list.
