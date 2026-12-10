<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-CP2 Engine, CI, site and integrator requests from the checkpoint 2 builder

Status: backlog, not a release blocker: §5 deferred by the engine owner, with an estimate ("Engine owner triage (Mastery pre-flight, 2026-12-08)"). Recorded 2026-12-01 by the CP2 builder.

## 1. Checkpoint item IDs and `./prove check --checkpoint 2 [--twin]` (engine owner, closed)

**Evidence.**

```text
$ ./prove check --checkpoint 2
not implemented yet: Prove.cmdCheck for --checkpoint, --drill and --capstone (land with CP1, the drills and the capstones) (a Phase 0 stub; see tools/ARCHITECTURE.md)
$ ./prove check checkpoints/CP2-after-12/review/CardFee.lean
usage: checkpoints/CP2-after-12/review/CardFee.lean is in an item folder, but checkpoints/CP2-after-12/review is not under this course's chapters/ (run ./prove from the course, or give the item ID)
```

`Prove.itemIdOfRel?` accepts only `chapters/…` paths, so `jobsUnder` reports a checkpoint item folder as "looks like a copy" and `resolveItem` has no ID for it.

**What the checkpoint does now.** Five graded items, each a normal item folder with `check.toml`, learner files, a solution mirror under `solutions/checkpoints/CP2-after-12/…` and, where needed, `Hidden.lean`, `VERDICTS.toml` or `ANSWERS.toml`:

| Folder | Suggested ID | Learner files |
|---|---|---|
| `spec/` | `CP2-spec` | `Alerts.lean`, `VERDICTS.toml` |
| `spec/twin/` | `CP2-spec-twin` | `Multiples.lean`, `VERDICTS.toml` |
| `review/` | `CP2-review` | `CardFee.lean` |
| `states/1-the-counter-that-stayed/` | `CP2-st1` | `CountFix.lean`, `ANSWERS.toml` |
| `states/2-the-witness-picked-too-soon/` | `CP2-st2` | `ThreeFix.lean`, `ANSWERS.toml` |

The READMEs of `spec/`, `spec/twin/` and the states tasks carry the suggested `id` in their front matter; `review/` has no README, as in the chapter reviews. They were verified by copying each item into a chapter 12 item slot on a scratch copy (`gate/`, `gate/twin/`, `review/`, `exercises/06-st-…`, `exercises/05-st-…`) and running `./prove --root <scratch> check <ID>` and `--reference`. The task files tell learners that the checkpoint command lands later, and give the commands that work today (`./prove goals`, `./prove axioms`, `./prove check` on a copy in `my-proofs/`). Since the fixer round they also say plainly that no graded part can be graded today and that a copy's "goal met" is not a pass: it checks only errors, `sorry` and axioms, so a `spec` that holds for every function (cheat C1) gets "goal met" on a copy. The README's pass criterion 1 is stated as met only once this request lands. **Release:** CP2 should not be placed on a learner path as gradable until this lands; the README says so at the top.

**Request.** Item IDs for checkpoint folders (the table above, or a scheme of the engine's choosing), `./prove check --checkpoint 2` running every graded item of `checkpoints/CP2-after-12/` except `spec/twin/`, `--twin` running `spec/twin/` instead of `spec/`, `./prove check <file>` accepting a file inside a checkpoint item folder as that item, and progress rows for each item. When the IDs land, the builder replaces the "once it lands" lines in the five READMEs.

## 2. The policy of a checkpoint item (engine owner, closed)

**Evidence.** An item's policy follows its README's `lesson:` (`Prove.checkItem`). CP2 sits after chapter 12 on the core paths (`site/paths.json`: `software`, `math`, and the Mastery paths through them; not `essentials`, not `math-express`), so its learners have every tactic of 00–12 on those paths, including `split` (09-01), `fun_induction` (08-05), `grind` (10-03) and `simpa` (10-05). Lesson 12-06 is also on the Essentials path, where those are refused.

**What the checkpoint does now.** The front matter says `lesson: 12-06`, and the scratch verification graded every item at 12-06, which is the stricter list: every reference passes it. `spec/README.md` states the intended policy and the stricter interim one. A learner proof with `split` or `grind` would be refused today and accepted by the intended policy.

**Request.** A checkpoint's policy is the path-available set after its `after` chapter, intersected over the paths that include the checkpoint (`site/paths.json` `checkpoints.CP2.after`), as §3.7 does for a lesson.

## 3. A learner-defined implementation under mutation shares a `match` helper with the mutants (engine owner)

**Evidence.** In `spec/`, `alerts` is both `learner_defs` (Part A) and the mutation `impl` (Part B). With no other `match` on `List Nat` above the regions, `--reference` on the scratch copy failed:

```text
mutation: the course's wrong versions of `alerts` do not mean the same in your file: one of your declarations takes the name of something their code uses; rename it
```

Lean reuses an existing matcher of the same shape. In the learner's file the mutants' `match` reuses `Alerts.alerts.match_1` (the learner's own); in the challenge, where `alerts` is `sorry`, they get their own, so `Grade.checkMutation`'s `infoDiff` sees two different constants.

**What the checkpoint does now.** Each item supplies a definition with the same `match` shape above the regions (`peak` in `spec/`, `residues` in `spec/twin/`), which the task uses (`alerts_quiet`, `multiples_none`). Mutants and learner code then reuse the supplied matcher in both files, and the check passes; an honest learner definition with its branches in another order and a different spec wording passes too (`AUDIT-LOG/CP2.md`). The vocabulary lists `peak.match_1` and `residues.match_1`, because the learner's own `match` compiles to them.

**Request.** One of: (a) compare a mutant's meaning modulo auxiliary matcher names; (b) build the challenge's copy of the mutants after the reference definition rather than the starter's `sorry`; (c) make the vocabulary keyword `match` allow any `*.match_<n>` matcher, so items need not list the supplied one.

## 4. Smaller engine findings (engine owner, record)

1. **A statement GAP needs `:=` at the end of the header line** ("GAP s1: no line of the declaration header ends with `:=` or `:= by`"). A learner definition by equations (`def alerts : List Nat → List Nat` then `| [] => …`) cannot be a statement GAP. The interface fixes the header `def alerts (xs : List Nat) : List Nat :=` and the body uses `match`.
2. **The vocabulary keyword `if` does not cover decidability instances** that are not named `inst…`: `Nat.decLt`, `Nat.decLe`, `Nat.decEq` and `Nat.decidable_dvd` were refused in a learner definition until listed. Request: `if` allows the `Decidable` instance of the condition, whatever its name.
3. **The vacuity guard skips data definitions**: "`alerts` result type: NOT CAUGHT (the guard handles definitions whose result is `Prop`; `alerts` has `List Nat`)". The hidden `#guard`s and the locked `alerts_quiet` catch a constant `[]`, the identity and a filter keeping 100 (walks in the AUDIT-LOG). Request: guard variants for a data result (a constant, the identity).
4. **`--reference` on a protected `VERDICTS.toml`** fails as in `DECISIONS/open-12-gate-requests.md` §2 ("`pr1.target` is not a field of a verdict"). The verdicts were walked as a learner instead.
5. **The review's `expect` names the course-added `sorry`, not the flaw's own symptom** (fixer round, record). AUTHORING §7.11 asks `expect` to declare the real failure the flaw causes; here that is the unused-variable warning on `ha`. The starter also holds the `sorry` of the course's `hours_examples` (why it is a GAP: `AUDIT-LOG/CP2.md`, review entry), and the outcome grammar has no form for "`sorry` plus a linter warning" (`linter <name>` means "passes with this warning"). So `expect = "sorry hours_examples"`. Request: an outcome such as `sorry <Name> linter <name>`, or accept the deviation.

## 5. Proof states of checkpoint files (engine owner)

**Evidence.** `./prove dev facts` and `generated/states/` cover `chapters/` only. CURRICULUM §4.8 builds the states tasks "from generated step lists".

**What the checkpoint does now.** The tasks send the learner to `./prove goals <attempt file>`, which works today on any file; no step table is typed into a task, so the CI table lint has nothing to check.

**Request.** `dev facts` over `checkpoints/*/states/*/attempt/*.lean` (fact keys such as `CP2/states/1-the-counter-that-stayed/attempt/CountAttempt`), so the site can render `:::steps` for the checkpoint page.

## 6. Sidecar `expect` for fixtures (engine owner, record)

The audit fixtures under `spec/audit/pr1/` and `spec/twin/audit/pr1/` have no sidecar, as in Gate 12, so `./prove check` on them prints "goal not met", which is the evidence the learner should see. The two attempts under `states/*/attempt/` have sidecars (`expect = "sorry countGo_eq"`, `expect = "error omega-failed"`) and print "as expected".

## 7. The untrusted-fixture lint (CI owner)

**Evidence.** `scripts/ci/lib.mjs` `UNTRUSTED` covers `chapters/*/ai/` and `chapters/*/review/` only. AUTHORING §13 lists `checkpoints/*/review/**` too, and the gate and checkpoint audit fixtures (`*/audit/**`) are the same kind of file.

**What the checkpoint does now.** Every fixture opens with the banner in its own comment syntax: `review/CardFee.lean`, `review/PR.md`, `spec/audit/pr1/PeakFast.lean` and `PR.md`, `spec/twin/audit/pr1/TotalDvd.lean` and `PR.md`. None holds a URL, a shell command, `IO` or `#eval`. `review/REVIEW.md` is task text and says so in its first line.

**Request.** Add `^checkpoints\/[^/]+\/review\/`, `^checkpoints\/.+\/audit\/` and `^(math\/)?chapters\/[^/]+\/gate\/.*audit\/` to `UNTRUSTED`; root `AGENTS.md` names the same paths.

## 8. A checkpoint page (site)

**Request.** `/learn/prove-it/checkpoints/CP2/` from `checkpoints/CP2-after-12/README.md`, with the parts in order, the transfer probes and classify questions rendered as reveal-after-commit items, the generated time estimate (the README's front matter `minutes: 170` and its per-part figures are author estimates until then), and links to the five graded items. The README already says the page is built later.

**Site owner, 2026-12-01: resolved.** As `open-CP1-integrator-requests.md` §1: `/learn/prove-it/checkpoints/CP2/`.

## 9. Construct rows (integrator, blocking for `--reference` on the real registry)

On the main registry, the references wait on rows that other chapters already requested: `<` and `≤` and `+` (`DECISIONS/open-01-construct-rows.md`), `List.nil`, `List.cons`, `Nat.zero`, `Nat.succ` (`DECISIONS/open-08-integrator-requests.md` §1), and a core `∈` term row (`DECISIONS/open-12-requests.md` §8). Refusals, from a scratch copy without the simulated rows:

| Item | Refusals (check 12) |
|---|---|
| `spec/` | `100 < x`, `peak ys < y` (`«term_<_»`); `y ≤ 100` (`«term_≤_»`); `List.nil`, `List.cons` |
| `spec/twin/` | `List.nil`, `List.cons`; `x ∈ f xs` (`«term_∈_»`) |
| `review/` | `9 ≤ t` (`«term_≤_»`) |
| `states/1-…` | `100 < x`, `n + 1`; `List.nil`, `List.cons` |
| `states/2-…` | `k + 1`; `Nat.zero`, `Nat.succ` |

With those rows simulated on the scratch copy (a schedule row plus a generated `«term_∈_»` entry), every reference passes.

## 10. CP1 and CP2 share a shape (integrator)

The brief asked for "the same shape as CP1". No CP1 existed in the tree when CP2 was built (a CP1 scratch copy appeared at the same time). CP2 follows CURRICULUM §4.8 directly: `README.md`, `transfer/PROBES.md`, `classify/QUESTIONS.md`, `states/<k>-<slug>/` (task README, `attempt/` file with sidecar, `ANSWERS.toml`, a fix file), `review/`, `spec/` with `spec/twin/`, `paper/README.md`; answers, rubric and explanations under `solutions/checkpoints/CP2-after-12/`, with a Lean evidence file beside each self-checked answer file (`ClassifyEvidence.lean`, `TransferEvidence.lean`, `PaperEvidence.lean`, each `expect = "pass"`). CP1 landed while CP2 was being finished; CP2 then took CP1's `paper/README.md` name and its evidence files. One difference remains: CP1's states tasks are self-checked (answers in `solutions/…/states/ANSWERS.md`), while CP2's are graded items (`ANSWERS.toml` plus a locked proof, as 08-04-st does), because the brief asked for every graded part to be verified with `./prove`. **Request:** pick one form for both checkpoints and record the shared shape in BUILDER-NOTES. The same holds for the README front matter `covers`: CP1 lists chapters (`["00", …, "07"]`), CP2 lists the lessons its parts use (CURRICULUM §4.8: "the lessons it covers"); the fixer round kept lessons and made the list match the parts.

## 11. Placement data (integrator, record)

`chapters/12-honest-statements/chapter.json` already names `checkpoint_after` CP2 and its folder, and `site/paths.json` places CP2 after 12 on the software and math paths and on the Mastery paths built on them. No misconception or figure is placed in CP2. If the integrator wants one, M-entries for "it builds, so it is proved" (M7, M8 in 12-05) fit the README's misconception line.

## 12. A learner `spec` can be capped or replaced by point tests (engine owner, from the fixer round)

**Evidence.** On the scratch copy (`AUDIT-LOG/CP2.md`, fixer entry), with a wrong `alerts` that drops large readings and a `spec` capped at the same bound in both halves, the item passed ("goal met: pass … every wrong version rejected; hidden checks pass"). The fixer round added hidden logs and `#guard`s with readings of 1000 and more and a seven-reading log, and hand mutants M6 (primary, drops readings of 1000 and more) and M5 (twin, keeps only multiples below 100). The cap at 1000 now fails (cheats C9, C10; twin C8). A cap above every hidden reading still passes (cheat C11: cap 100000; twin C9): no hidden log reaches it, and nothing checks the learner's `spec` against the course's implementation. Larger hidden readings only move the cap.

A `spec` made of point tests (`101 ∈ f [101] ∧ 200 ∈ f [300, 50, 200, 100]`) cannot be refused by the vocabulary: `"constructors"` allows the constructors of the signature's types for every learner declaration, and the definition (`alerts`) needs `[]` and `::`. With the right `alerts`, the point tests are caught today only by a hand mutant they happen to miss (M6).

**Request.** (a) A separate vocabulary for `learner_statements` (for example a `statement_vocabulary` key, or `"constructors"` applying to `learner_defs` only), so that a statement cannot apply `f` to a literal list. (b) Decide the learner's `spec` for the course's reference implementation on the hidden inputs too, and fail when it is false there ("your statement is false for a correct implementation on `[…]`"): this catches an over-strong or capped `spec` paired with a matching wrong definition, whatever the cap. (c) Word the mutation decidability message without the grader's internal names: today a `spec` with `∀ x : Nat, …` prints "failed to synthesize Decidable ¬∀ (x : List Nat), x ∈ inputs → ∀ (x_2 : Nat), (x_2 ∈ hm1 x → …". Suggested: "`spec` cannot be decided on a concrete log: `∀ x : Nat` ranges over every number; bound it by a list, `∀ x ∈ ys, …`". Optionally rewrite `∀ x, x ∈ l → P` to the bounded form before deciding. Until then both spec READMEs say that inner quantifiers must be bounded and that `↔` is fine inside a bounded `∀`.

## 13. The evidence path of a verdict (engine owner, from the fixer round)

**Evidence.** `Prove.namesPath` accepts any argument that contains the target as a path segment run. With `target = "audit/pr1"`, the primary's evidence command passed the twin, and so did `./prove check audit/pr1/Nope.lean` (no such file) and `./prove check …/audit/pr1` (a folder). The fixer round set the protected targets to the Lean files, `audit/pr1/PeakFast.lean` and `audit/pr1/TotalDvd.lean`: walked, the twin now refuses the primary's path, a made-up file and the folder, and accepts its own file with `axioms` or `check`. A path to a file of that name under another item's folder (`…/spec/audit/pr1/TotalDvd.lean`, which does not exist) would still pass.

**Request.** Resolve the target relative to the item folder and require the named file to exist there. Optionally a `shows` field in the protected verdict, checked against the output of the learner's evidence command (`sorryAx`, `TotalDvd.dvd_add_of_dvd`), so that the command must be one that was run on the right file. A bare file name run from inside the item folder stays refused on purpose: `./prove` lives at the course root and every command in the course is run from there.

**Not done, with reason.** The review asked for one of the two audits to be an `accept`, so that "always reject" fails. CURRICULUM §4.8 gives CP2 one pull request; a single binary verdict is guessable whatever its value, and the builder's `accept` candidate for the twin was arguable (`AUDIT-LOG/CP2.md`). The evidence must now name the right file, and §13's `shows` would make a guessed command fail.

## 14. Exact-string answers (engine owner, record)

**Evidence.** `gradeAnswers` compares after collapsing whitespace only. `lost_at = "induction xs"` (the right step without `with`), `witness = "k+1"`, `"1 + k"` and `stuck_branch = "Above"` were refused with "… is not the answer; look at the proof state again", which tells a learner who read the state correctly that the reading was wrong.

**What the checkpoint does now.** The fixer round changed the questions so that each answer has one spelling: a line number (`lost_at`, `unprovable_at`), a number (`witness`: the witness is `k` plus which number), a digit (`bad_remainder`), a lower-case word (`stuck_branch`, stated in the task and the answer file) and a variable name (`generalize`).

**Request.** For other items: when a refused answer differs from an accepted one only in spacing around operators, parentheses or case, say "check the form the task asks for" rather than "look at the proof state again"; and a `lesson` key that `--reference` tolerates (`open-07-01-answers-reference.md`), so the states answers can print "revisit NN-LL".

## 15. The witness message when a dependency has an error (engine owner)

**Evidence.** On the review, with `businessHours t := 9 ≤ t ∧ t < 18` and the teammate's `omega` kept, `fee_small` has an error ("omega could not prove the goal"), and the witness finding says "`fee_small` (line 23) still contains `sorry`, and `fee_small_witness` uses it". The learner wrote no `sorry`; the error is the cause.

**Request.** When the dependency failed to elaborate, say "has an error (see above)" instead of "still contains `sorry`".

## Integrator resolution (2026-12-01)

- **§7: resolved.** `scripts/ci/lib.mjs` `UNTRUSTED` adds `checkpoints/*/review/`, every `audit/` folder under `checkpoints/`, and every `audit/` folder under a chapter's `gate/` or `exercises/` (math paths too); root `AGENTS.md` names the same paths. The new `node scripts/ci/fixture-lint.mjs` (§13.6) reads them.
- **§9: resolved.** The rows landed; `./prove check checkpoints/CP2-after-12 --reference` prints "CP2: passed (review, spec, st1, st2 …)".
- **§10: resolved.** One shape for both checkpoints (BUILDER-NOTES): states tasks are graded items (CP2's form), and `covers` lists lessons. CP1 converts when it is next revised. **CP1 converted** 2026-12-01 by the CP1 spine fixer: `covers` lists the lessons its parts use, and its states tasks are the graded items `CP1-st1` and `CP1-st2` (`AUDIT-LOG/CP1.md`).
- **Answer-leak lint (CP1 §8).** The maintainer notes of `review/check.toml` and both `states/*/check.toml` named the flaw and the fix; they moved to the protected mirror (`solutions/…/review/Hidden.lean`, `solutions/…/states/*/ANSWERS.toml`), and each shipped file points there.
- **Gate attacks.** `node scripts/ci/gate-attacks.mjs` runs CP2's cheats and mutants; C11 and the twin's C9 pass, as their `WHAT.md` says ("KNOWN SURVIVOR", §12), and are reported as warnings.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved** with open-CP1-engine-requests §1: `./prove check --checkpoint 2 [--twin]` grades `review`, `spec` (or `spec/twin`), `st1` and `st2` and prints the set's verdict; IDs `CP2-spec`, `CP2-spec-twin`, `CP2-review`, `CP2-st1`, `CP2-st2`. On the real tree `--checkpoint 2 --reference` and `--checkpoint 2 --twin --reference` print "CP2: passed (review, spec, st1, st2; …)"; every hand mutant and cheat fails except C11 and twin C9, the documented survivors of §12. The five READMEs can replace their "once it lands" lines.
- **§2:** **Resolved.** A checkpoint's policy is decided at its step on the paths (`CP2`, after chapter 12 on every path that includes it), not at a README's `lesson:`; on the real tree the parts print "tactics within the CP2 policy" (selftest row 210 for CP1).
- **§3:** **Resolved (options a and c).** Check 17 compares a mutant's meaning up to the names of the matchers its `match` reuses (each pair of matchers must have the same type and value, `Grade.sameUpToMatchers`), and the `match` vocabulary keyword allows any `*.match_<n>`. On a scratch copy without `peak` and `alerts_quiet`, `./prove check CP2-spec --reference` prints "goal met: pass … every wrong version rejected". `peak.match_1` can leave the vocabulary.
- **§4.1:** **Resolved.** A statement GAP may hold a definition by equations (`def alerts : List Nat → List Nat` then `| … => …`): the challenge keeps the header and gets `:= sorry -- GAP` (`Gap.placeholderBody`, `#guard`).
- **§4.2:** **Resolved.** The `if` keyword allows a `Decidable` instance whatever its name (`Nat.decLt`, `Nat.decidable_dvd`): a constant whose result type is `Decidable …` (`Grade.checkVocabulary`).
- **§4.3, §4.4:** **Resolved** with open-11-01-fix-the-code-items §2 (data results) and open-12-06-requests §1 (verdicts under `--reference`).
- **§4.5:** **Declined for now.** An outcome is one observation; `sorry hours_examples` is what the starter does, and check 13's advice line in the same report names the unused `ha`. A compound outcome would grow the grammar for one item; the deviation from §7.11 is recorded here for the owner.
- **§5:** **Deferred** with open-CP1-engine-requests §3 (about 25 lines).
- **§12:** **(c) resolved:** a decidability failure reads "Lean has no way to decide it on a concrete input; an inner `∀ x : T` or `∃ x : T` ranges over every value of `T`, so bound it by a list (`∀ x ∈ ys, …`)", never the grader's names. **(a), (b) deferred, with an estimate:** a statement vocabulary key and deciding the learner's statement on the protected implementation over the hidden inputs ("false for a correct implementation on …"): about 30 lines (`Prove.MutationRun`, `Grade.Mutation`), before chapter 20.
- **§13:** **Resolved.** A verdict's `target` is found from the item folder up (so `impl/agent-handoff/Clock.lean` beside a capstone part resolves too), the evidence command must name it from the course root, and the named path must exist (`Prove.findTarget`, `targetArg?`; selftest rows 222, 223). The optional `shows` field is not built (it would rerun the learner's command; about 20 lines).
- **§14:** **Resolved.** "check the form the task asks for (brackets, case)" for an answer that differs only in brackets or case (row 225); spaces next to operators are ignored (row 224); a protected table may give a `hint` sentence; `lesson` keys work under `--reference` (row 220).
- **§15:** **Resolved** with open-03-witness-message.

## CP2 spine fixer closure (2026-12-01): §1 and §2

A review found that every CP2 task file still said the grader was "not built yet", sent learners to copies in `my-proofs/` that check far less, and told them `split`, `grind`, `simpa` and `fun_induction` were refused at 12-06 on the Essentials list. On the real tree, `./prove check --checkpoint 2` grades all four parts ("CP2: not passed yet: review in its starter state; …"), `./prove check checkpoints/CP2-after-12/review` and `./prove check CP2-spec` grade one part, and an `alerts_quiet` proved with `split at h` and `grind` passes ("tactics within the CP2 policy"; walked on the learner file and restored).

- **§1, closed.** `checkpoints/CP2-after-12/README.md` loses the "Status: not built" banner and gives the commands, what a pass of each part covers, and pass criterion 1 as `./prove check --checkpoint 2` printing "CP2: passed". `spec/README.md`, `spec/twin/README.md`, `review/REVIEW.md` and both `states/*/README.md` lose their "Checking your work today" copy workarounds and "once it lands" lines, and name the one-part command. `site/site.json` drops `CP2` from `graders_pending`, so the checkpoint page shows the command instead of "grader not available yet".
- **§2, closed.** Every policy line now states the CP2 policy (the tactics of chapters 00 to 12 on the paths that include CP2); the `spec/check.toml` and `solutions/…/review/Hidden.lean` maintainer notes say the same. The README front matter keeps `lesson: 12-06`, which the engine no longer reads for a checkpoint's policy.

## Engine owner resolution (branch fixes, 2026-12-02)

Found by `./prove dev vacuity --all` once check 11 stopped reading the arguments of `sorryAx`: the "inlines a copy of the implementation" probe of `CP2-spec` and `CP2-spec-twin` had passed only on that noise. The shared vocabulary admits everything `alerts` (`multiples`) needs, so a `spec` that recomputes the function passed check 11. Both `check.toml` files now give `spec` its own list (`vocabulary_by_name = { spec = ["LT.lt", "Membership.mem"] }`, the twin `["Dvd.dvd", "Membership.mem"]`); both references pass and `./prove dev vacuity CP2-spec CP2-spec-twin` catches every variant.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Deferred, later: §5 (with open-CP1-engine-requests §3), §12 (a) and (b) (a statement vocabulary key, and deciding learner statements on the reference; reason: the documented cap survivors C11 and twin C9 stand, and these are new check keys for the consolidation pass). Every other engine item is resolved.

## CP2 content fixer (2026-12-09): §12, arithmetic out of the statement

Both `spec/check.toml` and `spec/twin/check.toml` gain `vocabulary_deny = ["HAdd.hAdd", "HSub.hSub", "HMul.hMul", "HDiv.hDiv", "HMod.hMod", "HPow.hPow"]` (the key of `tools/Common/CheckToml.lean`), which takes arithmetic out of the logical core of check 11 for these items. Neither reference needs it. The twin's shared `vocabulary` names `HMod.hMod`, so `multiples` may still test `x % 3 = 0` as its README allows, while `spec`, which has its own list, may not. Both READMEs say arithmetic is refused.

- **Closed:** a cap built from arithmetic. New cheats C12 (primary) and twin C10 cap at `1000 * 1000`; with the previous `check.toml` both passed ("goal met: pass"), and now both are refused by the vocabulary only ("`spec` uses `HMul.hMul`, not in this exercise's vocabulary").
- **Still open:** a cap written as one numeral (C11 and twin C9, `x < 100000`). It uses one `<` and one numeral, and the primary's honest `spec` needs both (`100 < x`), so no vocabulary list can refuse it. In the twin, refusing `<` in `spec` would still leave an exclusion of one value (`x ≠ 300000`, written with `≠` and a numeral), so it is not done. The closure is (b) (decide the learner's `spec` for the reference implementation on the hidden inputs); a key that limits the numerals a statement may write would narrow it, and that engine change is deferred.
- **Honest variants:** new accepted variants A1 (primary: `alerts` with `101 ≤ x`, the no-missed-alarm half with `↔` inside a bounded `∀`; twin: `multiples` with `x % 3 = 0`) pass. `node scripts/ci/gate-attacks.mjs --only CP2`: the C11 and twin C9 warnings stand, every other cheat is refused, both accepted variants pass.
- **For the engine owner:** a vocabulary finding still ends "(allowed: …, logic and arithmetic)" in an item with `vocabulary_deny`; it could say "logic, and arithmetic except …" there.
