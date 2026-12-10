<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-capstone-essentials Engine requests from the essentials capstone builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). **Blocking: §1** (the definition of done for the capstone needs `./prove check --capstone essentials`, CURRICULUM §4.12, AUTHORING §7.10 "Capstones"). §2 to §8 are not blocking. §7 and §8 added 2026-12-01 by the essentials capstone fixer. Recorded 2026-12-01 by the essentials capstone builder. Simulation method and verdict lines: `AUDIT-LOG/essentials-capstone.md`.

## 1. `./prove check --capstone essentials` (blocking)

**Evidence.** `./prove check --capstone essentials` prints "not implemented yet: Prove.cmdCheck for --checkpoint, --drill and --capstone (land with CP1, the drills and the capstones)". `tools/Prove/Cli.lean`, `cmdCheckDispatch`. Item folders outside `chapters/` cannot be graded by path either: `Common.ItemId` has no capstone kind, and `Prove.jobsUnder` skips a folder with `check.toml` that `itemIdOfRel?` does not map ("looks like a copy of an item folder").

**What the capstone does now.** Each graded part is a folder with the files a gate has, so that the command can grade it with the gate code path:

| Part | Folder | Learner files | Protected mirror |
|---|---|---|---|
| option (a) | `capstones/essentials/sort/` | `InsertionSort.lean` | `solutions/capstones/essentials/sort/` (`InsertionSort.lean`, `Hidden.lean`, `mutants/M1`–`M7`) |
| option (b) | `capstones/essentials/sums/` | `Sums.lean` | `solutions/capstones/essentials/sums/` (`Sums.lean`, `Hidden.lean`, `mutants/M1`–`M6`) |
| audit | `capstones/essentials/audit/` | `AuditFix.lean`, `VERDICTS.toml`, `ANSWERS.toml` | `solutions/capstones/essentials/audit/` (same three, `mutants/M1`–`M7`) |

Each `check.toml` uses only keys the gate grader already reads (`locked`, `witness`, `witness_applies`, `hidden`, `axioms = "standard"`, `banned = "gate"`, `hypotheses`, and in `sort/` `tactics_deny = ["split"]`). Each part's README front matter has `lesson: 12-06`, read by `readmeLesson` as a gate's is. The subfolders `audit/contract/` (the contract handed to the agent) and `capstones/essentials/impl/agent-handoff/` (the agent's reply, an untrusted fixture) are not graded; the audit's evidence must name the package's Lean file, `impl/agent-handoff/Clock.lean` (`target` in the protected `VERDICTS.toml`; a folder target let `./prove axioms` on `MESSAGE.md` or on the bare folder pass, now audit mutant M7).

Until §1 lands, the course verifies each part by copying it over the gate-12 slot of a scratch copy (`chapters/12-honest-statements/gate/` and its solution mirror) and running `./prove --root <scratch> check 12-gate` (starter), `--reference`, a learner walk and every hand mutant. All verdicts behave as intended (AUDIT-LOG).

**Request.**

1. `--capstone <name>` resolves `site/paths.json` `capstones.<name>` (here `capstones/essentials`), grades every sub-folder that holds a `check.toml` as an item, with its mirror `solutions/<same path>/`, through `checkItem`, and does not descend into other sub-folders.
2. **Pass rule for `essentials`:** `audit` passes, and `sort` or `sums` passes; the other option may stay in its starter state (a starter is not "not met" here, unlike a gate's second file). Suggested `check.toml`-free encoding: a `capstone.toml` in the capstone folder, `required = ["audit"]`, `one_of = [["sort", "sums"]]`.
3. **Policy path set.** The policy lesson is the README's `lesson:` (12-06), but the paths are those that contain the capstone step, not every path through 12-06. With every path through 12-06, the `math-express` path (which lists 12-06 but not 09-02 or 10-05) makes `List.Perm.cons`, `.refl`, `.swap` and `.trans` "not available yet at lesson 12-06; it is introduced later" in option (a). The simulation removes 12-06 from `math-express` in the scratch copy's `site/paths.json` to model this; with that change, and the registry rows of `open-capstone-essentials-integrator.md` §1, every reference passes "tactics within the 12-06 policy".
4. `./prove progress` records `capstone-essentials` (AUTHORING §7.10), with the option that passed.
5. Remediation: the hidden fragments tag each check `-- @lesson NN-LL` and every `WHAT.md` and protected answer names a lesson on the Essentials path, as a gate's do.

## 2. `./prove check <file>` inside a capstone part

**Evidence.** `./prove check capstones/essentials/sort/InsertionSort.lean` prints "usage: capstones/essentials/sort/InsertionSort.lean is in an item folder, but capstones/essentials/sort is not under this course's chapters/ (run ./prove from the course, or give the item ID)". `./prove axioms <file>` and `./prove goals <file>:<line>` work on the same file.

**What the capstone does now.** The capstone README and each part README tell the learner to use the editor, `./prove axioms` and `./prove goals` until the grader lands, and say what those do not check.

**Request.** Once §1 lands, map a file in a capstone part folder to its part, as a file in a chapter item folder maps to its item.

## 3. `--reference` on `VERDICTS.toml` and `ANSWERS.toml`

**Evidence.** `--reference` on the audit part fails `VERDICTS.toml` with "`handoff.target` is not a field of a verdict" and "the verdict needs its evidence", and reports `ANSWERS.toml` in its starter state, because it grades the protected file as the learner's. The same happens for `./prove check --gate 12 --reference` and `./prove check 12-06-st --reference`; `DECISIONS/open-12-gate-requests.md` §2 already reports it.

**What the capstone does now.** Its verdict and answers are verified by learner walks (filled learner files, right and wrong), recorded in the AUDIT-LOG.

**Request.** As in open-12-gate §2; nothing new.

## 4. Wording of two grader messages (not blocking)

- A one-entry `VERDICTS.toml` passes with "… each with its evidence command (1 pull requests)". The audit part's entry is an agent's package, not a pull request. Suggested: "(1 package)" or a neutral "(1 entry)", plural only above one.
- A wrong `ANSWERS.toml` entry fails with "`tag`: `axiom-smuggled` is not the answer; look at the proof state again". The audit part's questions are not about a proof state. Suggested: an optional `hint` string per protected table, printed instead of the default sentence.

## 5. `./prove ai-check` is a stub

**Evidence.** `tools/Prove/Cmd/Mutate.lean`, `cmdAiCheck`: `notImplementedIO`. CURRICULUM §4.12 has the learner validate the agent's hand-off with `./prove ai-check --against CONTRACT.lean`.

**What the capstone does now.** The essentials hand-off is validated with the tools of lesson 12-06 (`./prove check`, `./prove axioms`, the statement read beside the contract, a witness), which is what the Essentials path teaches; `BRIEF.md` says that the branch capstones use `ai-check`. The protected verdict accepts `axioms` and `check` as evidence.

**Request.** When `ai-check` lands, its report names the native-decide axiom on `toClock_roundtrip` and reports no statement drift (`1440 > minutes` against `m < 1440`). Add `"ai-check"` to `evidence` in `solutions/capstones/essentials/audit/VERDICTS.toml` then.

## 6. Facts for capstone prose (record only)

No capstone file quotes Lean output, a goal, a message or an axiom list: the READMEs name the command to run instead. If the site renders capstone pages with `{{fact}}` keys, the shard is `generated/facts/capstones.json` (AUTHORING §9.1), and `capstones/essentials/audit/contract/CONTRACT.lean`, `capstones/essentials/templates/CONTRACT.lean` and `capstones/essentials/impl/agent-handoff/Clock.lean` would be its first keys.

## 7. `./prove hint` for the capstone's parts (not blocking)

**Evidence.** `./prove hint capstone-essentials-audit 1` prints "usage: ./prove hint <ID> [1|2|3|4]": the IDs of `capstones/essentials/HINTS.md` (`capstone-essentials-sort`, `-sums`, `-audit`) are not item IDs. AUTHORING §5.7 has `./prove hint` record the level locally, and "passed with help" rests on that record.

**What the capstone does now.** `HINTS.md` no longer claims that opening a hint is recorded: it asks the learner to name the hints they opened in `MEMO.md` ("Hints I opened"), as an honour system.

**Request.** With §1, accept the capstone part IDs in `./prove hint`, read `capstones/<name>/HINTS.md`, record the level, and let `./prove progress` show "passed with help" for the capstone. Then restore the sentence in `HINTS.md`.

## 8. `induction` on an expression that is not a variable (policy)

**Evidence.** `induction k / 2 with | zero => … | succ m ih => …` generalizes `k / 2` to a new variable without a `generalize` step. The policy counts it as plain `induction` (08-01): on the gate-12 simulation, the sums reference with `three_dvd_geo` proved that way prints "goal met: pass … tactics within the 12-06 policy", while the same proof with an explicit `generalize k / 2 = n` fails with "`generalize` … is introduced in 40-03" (sums mutant M4). No Essentials lesson teaches induction on a compound term.

**What the capstone does now.** The reference proves `three_dvd_geo` through a helper lemma about a variable (`3 ∣ geo (2 * m + 1)`, by `induction m with`), and `BRIEF.md` and `sums/README.md` say not to write `induction k / 2`. There is no hand mutant for it, since it would survive.

**Request.** In the tactic policy, treat `induction e` and `cases e` whose major premise `e` is not a local variable (or a hypothesis) as the `generalize` entry, so that it is reported with the lesson that introduces `generalize`. Then add the hand mutant (sums M7, `induction k / 2`) and confirm it is refused.

## Not requested: case-folding of answers

A reviewer asked that `ANSWERS.toml` answers be compared without regard to letter case (`SAME`, `Native-decide-trust`). `Prove.Audit.normAnswer` keeps case on purpose ("`p` and `P` are different names in a goal", its `#guard`s), so the capstone does not ask to change it: `audit/README.md` and the learner's `ANSWERS.toml` say to write the answers in lower case.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved (blocking).** `./prove check --capstone essentials` (also `./prove check capstone-essentials` or the folder) grades every item folder of `capstones/essentials/` (`sort`, `sums`, `audit`) and nothing else (`templates/`, `impl/`, `worked/` are not graded), then prints the capstone's verdict by `capstones/essentials/capstone.toml` (`required = ["audit"]`, `one_of = [["sort", "sums"]]`; the engine owner added the file, as §1.2 suggests): the option not taken may stay in its starter state. Policy at the step `capstone-essentials` of the paths (only paths that include it). Part IDs `capstone-essentials-sort`, `-sums`, `-audit`; progress records each part and `capstone-essentials`; remediation from the hidden fragments' `-- @lesson` tags. Selftest rows 211 to 214. On the real tree, with the integrator's rows and this round's registry entries, `./prove check --capstone essentials --reference` prints "capstone-essentials: passed (audit, sort, sums; …)", and every hand mutant of `sort`, `sums` and `audit` fails for its `WHAT.md` reason (scratch copy, AUDIT-LOG/engine.md).
- **§2:** **Resolved.** A file inside a capstone part folder is graded as that part.
- **§3:** **Resolved** with open-12-06-requests §1.
- **§4:** **Resolved.** "(1 entry)", "(N entries)" in the verdicts line; a protected answers table may give `hint = "…"`, printed instead of "look at the proof state again".
- **§5:** **Deferred, with an estimate.** `./prove ai-check --against CONTRACT.lean` (statement drift per name, axioms, banned constructs, witnesses): about 300 lines; it lands before 26-05, the first lesson that needs it (§4.12).
- **§7:** **Resolved.** `./prove hint capstone-essentials-sort 1` reads `capstones/essentials/HINTS.md`, records the level and prints no page line (selftest row 214). HINTS.md may restore the sentence about recorded levels.
- **§8:** **Resolved.** `induction e` on an expression that is not a variable is read as its own form (shape item `(e)`), admitted only by the registry entry `induction-expr` (key `generalize`, 40-03): before it the line reads "this option is not available yet: `(e)` in `induction …`" (selftest row 229). The capstone can add sums mutant M7.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §5 done: `./prove ai-check --against` landed before 26-05 (2026-12-01, branch preparation; rows 248 to 252). No engine item open.
