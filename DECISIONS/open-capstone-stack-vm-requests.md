<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-capstone-stack-vm Requests from the stack-VM capstone builder

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner §2, §3, §8 and §9, site owner §5 and §6); §1 and §4 resolved (below). None is blocking: every part of `capstones/stack-vm/` grades with the workarounds below, and `./prove check --capstone stack-vm --reference` passes. Recorded 2026-12-02 by the stack-VM capstone builder. Verdict lines and commands: `AUDIT-LOG/stack-vm-capstone.md`.

## 1. Check 11 refuses a matcher that Lean shares with a supplied definition

**Evidence.** In `capstones/stack-vm/fold/FoldSpec.lean`, an honest `isFolded` written with `match e with | … | Expr.bin _ (Expr.lit _) (Expr.lit _) => false | …` failed the reference run with "vocabulary: `isFolded` uses `FoldSpec.optimize._sparseCasesOn_1`, a definition the exercise supplies that its vocabulary does not include". A second honest shape (a nested `match a, b with | Expr.lit _, Expr.lit _ => false | _, _ => true`) failed with `FoldSpec.optimize.match_1` and `FoldSpec.instReprExpr.repr.match_1`. Lean reuses an existing matcher or sparse `casesOn` when a new `match` has the same shape, so which auxiliary a learner's definition reaches depends on the shapes in the supplied code, not on what the learner wrote. In `tools/Grade/Vocabulary.lean` the branch `if c.inChallenge k then unless vocabAllows vocab k do bad := …` runs before `special k`, so the `match` plumbing exemption (`.match_<n>`) never applies to an auxiliary that the challenge defines.

**What the capstone does now.** `fold/check.toml` lists the suffixes `match_1` to `match_4` and `_sparseCasesOn_1` to `_sparseCasesOn_3` in `vocabulary`. `vocabAllows` matches a suffix after a dot, so these admit only matcher auxiliaries, which carry no meaning of their own. Both shapes above then pass (AUDIT-LOG, "fold").

**Request.** Apply `special k` (or a test for `Lean.Meta.isMatcherCore`/`_sparseCasesOn_`/`.match_<n>` names) before the `inChallenge` branch, so a supplied definition's matcher reached through a learner's own `match` is plumbing, not vocabulary. Then the suffix entries can be removed from `fold/check.toml`.

## 2. A statement region holds one definition, and `helpers` may not precede a supplied `main`

**Evidence.** `diff/DiffTest.lean` ends with a supplied `main` that runs the learner's generator, so `main` must come after the learner's `genCase`. With a `helpers` region before `genCase`, the reference failed "syntax-lints: course problem: the `helpers` region (closing at line 284) comes before this supplied definition; supplied definitions come first (AUTHORING §7.5)". With the generator's helper definitions inside region `s1` instead, `Gap.reconstructChallenge` kept only the region's first `def` (`genLit`), `genCase` was missing from the challenge, and the hidden checks failed ("the course's hidden checks write `genCase`, and inside the file's namespace that name now means your `genCase`").

**What the capstone does now.** No `helpers` region in `diff/DiffTest.lean`. The generator is two `learner_defs`, `genExpr` (region `s1`) and `genCase` (region `s2`), and helper functions live inside their bodies as `let leaf := fun (t : Nat) => …`. The README says so (step 5).

**Request.** Either let the §7.5 layout lint accept a supplied definition after `helpers` when it is not defined by well-founded recursion (the reason for the rule, AUTHORING §7.5, is the `_proof_1` of a well-founded definition), or let a statement region declare several definitions, with the one named in `learner_defs` reconstructed as its placeholder and the others dropped from the challenge.

## 3. `./prove dev vacuity` and helper lemmas about a learner definition

**Evidence.** The case already recorded as `DECISIONS/open-25-gate.md` §3 (b): with the folding lemmas in `fold/FoldSpec.lean`'s `helpers` region (they unfold `isFolded`), `./prove dev vacuity capstone-stack-vm-fold` printed "spec always true: NOT CAUGHT (check 17 must fail)", because every variant failed to elaborate once `isFolded` was `sorry`.

**What the capstone does now.** The reference proves its three lemmas inside `spec_ref` with `have`, as gate 25 does. `./prove dev vacuity capstone-stack-vm-fold` then reports every applicable probe caught; the identity probe does not fit `isFolded`'s type.

**Request.** As open-25-gate §3 (b).

## 4. No CI step runs `ai-check` on the hand-off reply

**Evidence.** The protected verdict of the hand-off part (`solutions/capstones/stack-vm/handoff/VERDICTS.toml`) rests on what `./prove ai-check capstones/stack-vm/impl/agent-handoff/RuleVM.lean --against <contract>` reports. `scripts/ci/evidence-check.mjs` runs `./prove check` on `*Evidence.lean` files only, and nothing in CI runs `ai-check`. A change to the reply or to the template could make the verdict wrong without any check failing.

**What the capstone does now.** The filled reference contract is `solutions/capstones/stack-vm/handoff/contract/CONTRACT.lean` (sidecar `expect = "sorry"`). The builder ran `ai-check` against it, and against a copy with the size statement set back to `True`, and recorded both outputs in `AUDIT-LOG/stack-vm-capstone.md`.

**Request.** A CI step, or an evidence-file convention, that runs `./prove ai-check <reply> --against <reference contract>` and requires a given failed check (here `definition-bodies` on `size`), for every capstone hand-off and for 26-05's replies.

## 5. Capstone pages cannot show a figure

**Evidence.** `site/build.mjs` `buildCapstones` renders `README.md`, `BRIEF.md` and `RUBRIC.md` through `renderDoc`, whose context has no `figure` function (`site/lib/md.mjs`: "figures are not available here"), and `renderDoc` strips Markdown images.

**What the capstone does now.** The two pictures the README would use, the pipeline and a run of the stack machine, are tables ("The pipeline in one table", "If you have never met a stack machine"). The machine run's values were checked with `#eval` on the reference (AUDIT-LOG).

**Request.** Allow `:::figure` on capstone pages, with figures registered under the capstone folder (`capstones/<name>/figures/figures.json`), so that the pipeline and the stack trace of the `bin` case of `compile_exec` (where the left operand's value sits under the right one's code) can be drawn.

## 6. The prose lint does not run on capstone documents

**Evidence.** A line "This is simply a test, and it is guaranteed." appended to `capstones/stack-vm/README.md` produced no finding in `node site/build.mjs`; capstone documents go through `lintCommandClaimsTree` only.

**What the capstone does now.** The builder ran `lintProse` and `lintHandTyped` from `site/lib/lint.mjs` over every `.md` file of the capstone by hand and fixed every banned word. What is left are "hand-typed number near a count word" findings on numbers that are the task's own parameters (300 cases, 150 distinct, at most 3 nodes, 1000 cases), which no generated fact holds; the essentials capstone's documents have the same kind.

**Request.** Run the prose lint (§2.8, §12.7) on `capstones/**/*.md` outside `impl/`, and decide whether task parameters in capstone documents need `lint-allow: number`.

## 7. Integrator: nothing to add to the paths

`site/paths.json` already lists `stack-vm` in the software path's `capstone_choice`, and `Prove.setStep` resolves the policy point `capstone-stack-vm` from it (every reference reports "tactics within the capstone-stack-vm policy"). The capstone adds no construct or tactic row. The capstone page builds (`dist/learn/prove-it/capstones/stack-vm/index.html`); its time is the sum of the four required parts' front matter and the README's documents row.

## 8. A learner statement can be tested on fixed rules instead of stated for every rule

**Evidence (review round, 2026-12-02).** In part `fold`, a `spec` made of the value and size clauses and three fixed test rules (`size (opt (1 + 2)) = 1`, `size (opt (x * (1 + 2))) = 3`, `size (opt (if x < 1 then 1 + 1 else 0)) = 5`), proved by `decide`, killed every hand mutant and every systematic mutant of the build. Mutation decides `spec` on `Hidden.inputs`, so a clause about fixed rules and a clause about `p.2` look the same to it.

**What the capstone does now.** Two hand mutants, `fold/mutants/M8` (the left operand of an operation not optimized) and `M9` (the compared values of a comparison not optimized), and two hidden inputs that show them. The point-test `spec` above is `fold/cheats/C5` and is refused ("`spec` still accepts a wrong version of `optimize`", twice). `fold/README.md` says that mutation cannot tell a clause about every rule from tests on chosen rules, and that each clause must be about `opt p.2` and `p.2`. A learner who reads the published mutants can still fit tests to them; reading them counts as "passed with help" (`HINTS.md` hint 4).

**Request (engine owner).** A `check.toml` key for `learner_statements`, for example `must_use = [["isFolded", "opt p.2"], ["size", "opt p.2"]]`, or a check that every conjunct of the statement's body depends on the bound pair `p`, so that clauses about fixed rules are refused by the vocabulary check (check 11) and not left to the mutants.

## 9. The comparator does not run on the capstone's references

**Evidence.** CURRICULUM §4.12's stack-VM row names "comparator in CI on the reference". `./prove check --all --sandbox` is the CI job that would run it, and `--sandbox` is still a stub, so no reference of this capstone goes through `lake comparator`.

**What the capstone does now.** Nothing beyond the default grading (statement lock, kernel replay in a clean process, axioms). The gap is recorded here and in `AUDIT-LOG/stack-vm-capstone.md`.

**Request (engine owner).** Close this item when the sandbox release lands; the capstone needs no change of its own for it.

## Resolution of §1 and §4 (master fixer, 2026-12-02)

- **§1: resolved in the engine.** `tools/Grade/Vocabulary.lean`: a `.match_<n>` or `._sparseCasesOn_<n>` auxiliary of a supplied definition, reached through a learner's own `match`, is plumbing when the vocabulary has `"match"`. The seven suffix entries are gone from `fold/check.toml`; the reference and a second honest `isFolded` (a nested `match a, b with`) pass fold without them.
- **§4: resolved in the engine.** A protected verdict may carry `shows` (strings) and `reference_against` (`tools/Prove/Audit.lean`). With `shows`, the grader reruns the learner's `ai-check` evidence command (its target and its `--against` contract, nothing else) and requires one output line holding every string. With `reference_against`, `--reference` and `./prove check --all` write the reference evidence against the filled reference contract and rerun it, so CI now runs `ai-check` on the reply on every `check --all`, and a change to the reply, the template or `ai-check` that hides the changed `size` fails the reference run. The hand-off's protected verdict uses `shows = ["definition-bodies:", "size`"]`.
- **The executable (CURRICULUM §4.12), new.** `scripts/ci/evidence-check.mjs` runs `solutions/**/RUN.json` programs; `solutions/capstones/stack-vm/diff/RUN.json` runs the reference `main` on 200 cases and requires "run: 200 of 200 cases agree with eval".

## Site owner, 2026-12-02 (branch round): resolution

§5 landed: capstone documents (README, BRIEF, RUBRIC, the parts) may use `:::figure`, with figures registered in `<capstone folder>/figures/figures.json` (an ID registered twice anywhere is an error). §6: the prose lint already runs on every capstone document outside `impl/`; ruling: task parameters need no `lint-allow: number`, because the hand-typed-number check does not run on capstone documents (no generated fact can hold a task's own parameters). The page's time line leaves out zero-minute terms ("0 min for the option" is gone).

## Engine owner resolution (branch fixes, 2026-12-02)

- §3: resolved: the helpers region of a variant goes back to its placeholder, and a variant that does not elaborate is "not applicable" (`capstone-stack-vm-diff`'s `default` probes now say so).
- Found by `./prove dev vacuity --all` once check 11 stopped reading `sorryAx` arguments: `capstone-stack-vm-fold`'s "inlines a copy of the implementation" probe had passed on that noise, since the shared vocabulary admits everything `optimize` needs. `capstones/stack-vm/fold/check.toml` now gives `spec` its own list (`vocabulary_by_name`: the types, `eval`, `size`, `isFolded` and the pair projections); the reference passes, the six attacks are refused, and the guard catches the copy.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1, §3, §4 done. §9 **resolved 2026-12-08**: `./prove check --capstone stack-vm --reference --sandbox` runs every part that passed through `lake comparator` (`Prove.Sandbox`; core items, Linux with `bwrap`): on the build machine `diff`, `handoff`, `refine`, `stretch` and `vm` print "checked in a sandbox: comparator accepts …", and `fold` (`learner_statements`) is said to be graded by Layer A only; exit 0. CI's `comparator` job runs `./prove check --all --sandbox`.
- Deferred, later: §2 (several definitions in one statement region, or a supplied `main` after `helpers`; reason: the capstone's layout works, and the rule protects well-founded definitions, AUTHORING §7.5); §8 (`must_use` for learner statements; reason: with open-CP3S-requests §4's form checks, the hand mutants M8, M9 close the gap meanwhile).
