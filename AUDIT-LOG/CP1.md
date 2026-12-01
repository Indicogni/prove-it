<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit log: CP1 · Checkpoint 1, after chapter 07

One entry per part, newest last (AUTHORING §12.13). Reviewers are named by role, never by name. Entry format as in `AUDIT-LOG/07.md`.

## Entries

### CP1 build: every part · 2026-12-01 · not yet committed

- Reviewer role: builder agent (checkpoint 1 builder)
- Scope: `checkpoints/CP1-after-07/` (`README.md`, `transfer/PROBES.md`, `classify/QUESTIONS.md`, `states/1-the-fact-used-up-too-soon/`, `states/2-the-witness-that-falls-short/`, `review/`, `spec/`, `spec/twin/`, `paper/README.md`); `solutions/checkpoints/CP1-after-07/` (answer keys, `REVIEW-ANSWER.md`, `RUBRIC.md`, the spec and twin references, `Hidden.lean` fragments, sixteen hand mutants, four evidence files, `spec/vacuity/WrongDefinitions.lean`); `DECISIONS/open-CP1-engine-requests.md`, `DECISIONS/open-CP1-integrator-requests.md`.
- [x] Semantics: every claim about what Lean accepts or refuses is a declaration in an evidence file that builds: `./prove check solutions/checkpoints/CP1-after-07/classify/ClassifyEvidence.lean`, `…/states/StatesEvidence.lean`, `…/transfer/TransferEvidence.lean` and `…/paper/PaperEvidence.lean` each print "goal met: pass"; failing moves are recorded with `fail_if_success` and `#check_failure` (checked to report an unexpected success). `lake env lean solutions/checkpoints/CP1-after-07/spec/vacuity/WrongDefinitions.lean` is clean. One claim was dropped after its check: the review answer first said `omega`'s report on the false helper names a counterexample; on the pin it prints "No usable constraints found", so the answer now cites the `#eval` of both sides instead.
- [x] Framing: Part B's prose ("some single timeout covers all of its waits") is pinned by eight locked theorems; the plausible wrong readings (`∀ k, ∃ t`, `Covers (s k) t`, `∃ k, ∀ t`, a constant-only reading, a list of the reference objects, `True`, `False`) each make one of them false (`WrongDefinitions.lean`). Docstrings are in learner voice and give no answer; maintainer notes are in the `check.toml` comments. The non-spec parts were rewritten so that none of them shows the Part B definition's shape (`∃ t, ∀ k, Covers t (s k)`): states task 1, classify questions 2, 4, 6 and 9, and the paper item changed for this.
- [x] Originality: the retry schedules, quota windows and sequences are the course's own.
- [ ] Accessibility: no figures; the checkpoint has no page yet (integrator §1).
- [x] Privacy: no names, handles or absolute paths in the files.
- [x] Facts sourced from generated/ or a compiled file: no goal, message, axiom list or count is typed by hand; tasks name steps by their text and ask the learner to run `./prove goals`; line numbers appear only as `<line>`. `lintProse` and `lintHandTyped` from `site/lib/lint.mjs`, run over every new Markdown file: no errors (two question numbers carry `lint-allow: number`).
- [x] Tactic and construct budget: every reference passes the 07-05 policy on every path (below). Learner lines need no `+`, `*`, `<` or `≤` (open-07-integrator-requests.md §1).
- [ ] Figures and misreads: none planned for a checkpoint.
- [x] Lens pairs: the blank page is a software item (timeouts) with a math twin (bounded sequences); the classify, states and review items use the software domain, the paper item a divisibility claim and a calculation.
- Notes: below.

**How the graded parts were verified.** `./prove check --checkpoint 1` is a stub on the current engine ("not implemented yet: Prove.cmdCheck for --checkpoint, --drill and --capstone …", exit 2), and `./prove check checkpoints/CP1-after-07/review` skips the folder as "a copy of an item folder" (engine §1, **blocking**). So each graded part was checked by the real grader on a scratch copy of the repository (`.prove-out/scratch/cp1/repo`, made with the rsync of BUILDER-NOTES), with `spec/` copied over `chapters/07-equality/gate`, `spec/twin/` over `gate/twin`, `review/` over `review`, and the solution mirrors likewise; the READMEs' `id` was rewritten to `07-gate`/`07-gate-twin` there. Policy lesson 07-05 in both cases. Commands and verdict lines:

| Command (on the scratch copy) | Verdict |
|---|---|
| `./prove --root <scratch> check 07-gate` (CP1 spec starter) | "starter state: as shipped, as expected (sorry); fill the GAP regions next" |
| `./prove --root <scratch> check 07-gate --reference` | "goal met: pass, checked by the kernel against the locked statement (no sorry; axioms: propext, Quot.sound; statement matches; definitions unchanged; every hypothesis used; witnesses proved; one slot of each pair proved; vocabulary respected; hidden checks pass; tactics within the 07-05 policy)" |
| `./prove --root <scratch> check 07-gate-twin` / `--reference` | starter state as expected / the same "goal met: pass" line |
| `./prove --root <scratch> check 07-review` / `--reference` | starter state as expected (the starter prints the `sorry` warning and the unused-`hw` linter note) / "goal met: pass … witnesses proved; tactics within the 07-05 policy" |
| `./prove --root <scratch> dev vacuity 07-gate 07-gate-twin` | always true and always false caught by `not_bounded_backoff`/`not_bounded_a` and the families; "lists the reference objects" caught for a wrong reason (engine §2) |
| `./prove check checkpoints/CP1-after-07/states` (in the repository) | "0 in starter state, 0 passed, 2 as expected, 0 not met" |

**Hand mutants**, each copied over the learner file on the scratch copy (`runmutants.sh`), and the reference graded again afterwards ("goal met: pass" both times):

| Mutant | Primary (`Timeouts.lean`) | Twin (`Sequences.lean`) |
|---|---|---|
| M1 `sorry` left without its marker | "got a proof that still has `sorry` (zero_shift)" | the same |
| M2 declared axiom | overlay line and "axioms outside this exercise's allow-list (Timeouts.backoff_grows)" | "… (Sequences.a_unbounded)" |
| M3 both slots of a pair answered | `sorry` in `one_timeout` and the either check naming it | the same for `one_bound` |
| M4 `simp only … at h` | "policy: `simp only [Covers, backoff] at h` is not available yet at lesson 07-05: it is introduced in 10-01" | the same with `Bounds`, `a` |
| M5 `Bounded` with the quantifiers swapped | five kills still `sorry`, and the witness check | the same |
| M6 library lemma `Nat.not_le_of_gt` | "policy: `Nat.not_le_of_gt` is not introduced in the course yet" | the same |
| M7 `Classical.byContradiction` | "axioms outside this exercise's allow-list (Classical.choice)" | the same |
| M8 hypothesis added to the statement | overlay line and "statement-lock: statement was changed" | the same |

**Learner walk** (scratch copy, spec): the solution with a `-- GAP` marker left in a Part B region prints "progress: … g13 still has its GAP marker (fill it next)"; with a marker left in an `either` slot whose partner also has one, the item reads as starter state (the `either` rule of §7.8). Plausible wrong answers: `zero_shift` with only `rw [Nat.zero_add]` leaves a goal open (the closing `rfl` of `rw` does not unfold `n + 0`, the lesson of the 07 review); `exists 0` for claim 1 fails in `omega`; refuting claim 3 at `k = 1` fails in `decide`. Review: deleting only the marker gives the `sorry` and witness checks plus a policy line for the `+` in the teammate's helper statement; trying to prove the helper fails in `omega`.

**Deviations, recorded in DECISIONS.**

- `./prove check --checkpoint 1` does not work yet: the engine has no checkpoint targets. The files use the interface the request specifies (engine §1, blocking). Until it lands, the commands in the learner texts that name `--checkpoint 1` or a checkpoint folder do not run; `./prove goals`, `./prove axioms` and `./prove check` on the states folder do.
- States task 1 is not "an early `intro`" (integrator §3): `intro` is SAFE and cannot be the step that loses a provable goal before chapter 08. The task fixes a general hypothesis with `specialize` before its second use.
- "One written from prose with a witness" is read as Part B, a kills item with a hidden witness (integrator §4).
- The time estimate (126 minutes) is the hand sum of the parts' `minutes` (integrator §1).
- Starters were rebuilt from the solutions with a script that follows `Gap.reconstruct`; `dev gen --check` does not cover checkpoints yet (engine §1.5).

**Still open.** Engine §1 (blocking), §2 and §3; the site page; a second learner walk through the `--checkpoint` command once it exists; reader passes by a programmer, a mathematician and a student, as BUILDER-NOTES plans for chapters.

### CP1 master fixer, round 1 · 2026-12-01 · not yet committed (base a719dbb)

- Reviewer role: builder agent (checkpoint 1 master fixer), applying the merged findings of the round-1 readers (28 findings: 4 critical, 12 major, 12 minor). Each was verified on the repository or on a scratch overlay (`.prove-out/scratch/cp1-fix/repo`, `map.sh` as in the build entry) before it was fixed.
- Result: **28 accepted, 0 rejected.** Two details inside accepted findings were wrong and are not acted on (below). Findings that need the engine or the integrator are fixed in the checkpoint's own files and filed as requests; nothing under `tools/` or `site/` was edited.
- [x] Semantics: every new claim is a checked declaration. New: `solutions/checkpoints/CP1-after-07/spec/evidence/OmegaAxioms.lean` (`#guard_msgs` on `#print axioms`: `omega` on an `∧` goal depends on `Classical.choice`, on `≤`, `∨` and `False` it does not; "goal met: pass"); `WrongDefinitions.lean` B6 and its twin (the finite-prefix readings make `not_bounded_of_outgrows` / `not_bounded_of_exceeds` false; `lake env lean` clean); classify Q3 (e) in `ClassifyEvidence.lean`; probe 1 in `TransferEvidence.lean` (`four_beats_all`, `swapped_holds`, `order_matters`). All four evidence files and the new one print "goal met: pass".
- [x] Framing: the Part B kills now pin the definition against every reading of finitely many fixed indices (`not_bounded_of_outgrows` against `bounded_cappedAt 0`); Part A no longer states `Bounded backoff` (claim 2 is now `∃ k, ∀ t, t < backoff k`, the swap of claim 1). The README no longer says "only a definition that says what the prose says can prove all of them".
- [x] Answers out of shipped files: the truth pattern and the list of caught readings moved from `spec/check.toml` and `spec/twin/check.toml` to the maintainer notes of the solution `Hidden.lean` files; the states sidecars and `review/check.toml` point at the answer files and hold no answer.
- Notes: below.

**Verification (scratch overlay, policy 07-05).**

| Command | Verdict |
|---|---|
| `./prove --root <scratch> check 07-gate` / `--reference` | "starter state: as shipped, as expected (sorry)" / "goal met: pass … witnesses proved; one slot of each pair proved; vocabulary respected; hidden checks pass; tactics within the 07-05 policy" |
| `./prove --root <scratch> check 07-gate-twin` / `--reference` | the same two lines |
| `./prove --root <scratch> check 07-review` / `--reference` (now `banned = "gate"`, `axioms = "constructive"`) | starter as expected / "goal met: pass … axioms: propext, Quot.sound …" |
| `runmutants.sh` on M1–M8, primary and twin (M3, M6, M7 rewritten for the new pair; every mutant gained `not_bounded_of_outgrows` / `_of_exceeds`) | each fails for the reason its `WHAT.md` names; the reference passes afterwards |
| the finite-prefix adversary of finding 11 on the new spec | "goal not met … `not_bounded_of_outgrows` … still contains `sorry`", witness and kills lines (was "goal met: pass") |
| twin claim 4 refuted at `n = 0` | "decide failed" (the counterexample is now at `n = 2`) |
| `./prove --root <scratch> dev vacuity 07-gate 07-gate-twin` | unchanged from the build (engine §2) |
| starters against `mkstarter.py` of the solutions | identical |
| `./prove check checkpoints/CP1-after-07/states` | "0 in starter state, 0 passed, 2 as expected, 0 not met" |
| `lintProse` and `lintHandTyped` over every CP1 Markdown file | 0 errors (the two `lint-allow: number` markers are gone: questions 2 and 10 were reworded) |

**Findings and what was done.**

1. Graded parts cannot be checked (critical); 14 and 20, the same. Accepted. `README.md` has a notice under its first paragraph and a "How to check today" section (copy to `my-proofs/`, `./prove axioms`, `./prove goals <file>:<line>`, the states folder), the command table marks what works, and every "Done when" says its command does not grade yet. Exit 0 on "nothing to check": engine §4. CP1 not shippable: integrator §6. Detail not acted on (finding 20): `./prove check --checkpoint 1` exits 2, not 0 (checked).
2. Review clues not visible (critical). Accepted: `REVIEW.md` step 1 now checks a copy in `my-proofs/`, which prints the `sorry` warning and the unused-`hw` linter note (checked on the scratch copy).
3. Part A claim 2 is `Bounded backoff` (major). Accepted: `one_outgrows_all : ∃ k, ∀ t, t < backoff k` (false), the swap of claim 1; twin claim 1 `one_exceeds_all : ∃ n, ∀ m, m < a n`. Hidden checks, mutants and READMEs follow.
4. Honest helper fixes refused (major); 13, the same, plus the review's axiom list. Accepted: the helper region's GAP comment and `REVIEW.md` step 3 say that what stays in the region must be proved and that learner lines cannot use `+`, `-`, `<` or `≤` yet, and quote the message; `REVIEW-ANSWER.md` updated. Message wording: engine §6. The review is now `axioms = "constructive"` (finding 13).
5. States task 1's first command (major). Accepted: the README uses only the `:<line>` form and no longer counts steps; the Lean docstring says "read the goals at each step". Step list: engine §5.
6. Classify Q4 "of its own" (minor). Accepted, reworded as suggested; answer key follows.
7. `absurd` listed as a tactic (minor). Accepted (`absurd h` is "unknown tactic" on the pin): the policy list says `exact absurd h h'` and that there is no `absurd` tactic.
8. Q8 key `unfold backoff` (minor). Accepted: `unfold backoff at hk`.
9. Twin refutes at index 0 like the primary (minor). Accepted: twin claim 4 is now about 7 and 49 (`a 0 = 6` and `a 1 = 10` satisfy it, `a 2 = 14` fails).
10. `lint-allow` inside question lines (minor). Accepted: questions 2 and 10 reworded so the number lint does not fire; no marker remains.
11. Part B kills do not pin the definition (critical). Accepted, reproduced first (the adversary's file printed "goal met: pass"). Fix: a ninth locked theorem, `not_bounded_of_outgrows (s) (h : ∀ t, ∃ k, t < s k) : ¬ Bounded s`, with a hidden witness at `backoff` (`witness_applies`); twin `not_bounded_of_exceeds`. With `bounded_cappedAt 0` it kills every definition that reads finitely many fixed indices, with no `+` in the learner's proof. The suggested hidden check `∀ s, Bounded s → ∀ k, ∃ t, Covers t (s k)` is not used: its conclusion holds for every `s` (take `t = s k`), so it checks nothing. B6 added to `WrongDefinitions.lean`; README sentence softened.
12. `omega` on `∧` brings in `Classical.choice` (major). Accepted, reproduced: the spec README's axioms paragraph names the trap and the split; evidence file above; diagnosis: engine §7. The twin README points at it.
15. `+` witnesses refused, misleading message (minor). Accepted: the README already disclosed it; the message is engine §6, the rows integrator §2 (unchanged request).
16. `cases` alternative reported as `rfl`, `Nat.zero`, `Nat.succ` (minor). Accepted as engine §6 (source syntax, term `rfl` row).
17 and 26. Missing `ListsObjects.lean` (minor). Accepted: the comment moved out of the shipped file; the maintainer notes cite `vacuity/WrongDefinitions.lean`.
18. `check.toml` leaks the truth pattern and the definition (critical). Accepted: see the box above.
19. Sidecars leak answers (major). Accepted: sidecars point at `solutions/…/states/ANSWERS.md`; the lint is integrator §8.
21. Review lacks `banned = "gate"` (major). Accepted: added with `axioms = "constructive"`; reference and starter regraded.
22. `PR.md` and `REVIEW.md` hint at the flaw (major). Accepted: `REVIEW.md` keeps the chapter-07 scaffold (run, read the whole report, compare with the PR); `PR.md` no longer lists the warnings or says the helper's proof was left out (139 words); the README's persona line no longer says "the evidence is in the warnings"; `REVIEW-ANSWER.md` "Why the PR description did not help" rewritten.
23. Coverage 00–07 (minor). Accepted: classify Q3 (e), a structure update read back by `rfl` (02-01, M57); `covers` is 00–07; "What it covers" names the lessons on every path (06-02, 07-03, 07-04 not needed); integrator §7.
24. Paper deviation and M84 (minor). Accepted: rubric part 3 tagged M84; deviation recorded in integrator §5.
25. `▸` excluded against the schedule (minor). Accepted: `▸` is introduced in 07-02 (`generated/schedule.constructs.json`), and a mutant `exact (Nat.zero_add n).symm ▸ congrArg s (Nat.add_zero n)` for `zero_shift` gets "goal met: pass" at 07-05. The README now lists `▸` as allowed.
27. Review minutes not from a file (minor). Accepted: the README says the review's time is an estimate of its own; the generated estimate stays integrator §1.
28. Persona notes say where M18 decides (minor). Accepted: the student and self-learner lines are generic, and the M18 line names the misconception only.

**Still open.** Engine §1 (blocking), §2 to §7; integrator §1, §2, §5 to §8; the walk through `--checkpoint 1` once it exists; reader passes as in the build entry. The scratch copy `.prove-out/scratch/cp1-fix/` holds `transform.py` (the rename and insertion applied to the references, starters and mutants), `map.sh` and `runmutants.sh`.
