<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12 Engine, site and integrator requests from the chapter 12 lead

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (integrator: §1, §5, §6, §8, §10, §12, §15; engine owner: §2, §3, §4, §7, §9, §13, §14; site: §5, §11). **Blocking: §1 and §8**, which block every chapter 12 item whose learner writes `≤`, `<`, `+`, `*`, `%`, `∈`, `.length`, `.count`, `some`, `none`, `List.nil` or `List.cons` in a GAP (the gate's Part A among them), exactly as `DECISIONS/open-01-construct-rows.md` blocks chapter 01: `./prove check <ID> --reference` cannot pass for those items until the rows land, so the chapter's definition of done (AUTHORING §16.2) cannot be met. Recorded 2026-12-01 by the chapter 12 lead; §9 to §12 added 2026-12-01 by the chapter 12 fixer (round 1); §13 to §15 and the round-2 notes in §6 and §10 added 2026-12-01 by the chapter 12 fixer (round 2). Site requests resolved 2026-12-01 by the site owner (5, 11; a note under each). §6 and §15 resolved 2026-12-01 by the chapter 12 fixer (round 3; "Chapter fixer resolution", below).

## 1. Construct rows chapter 12 needs (integrator)

**Evidence.** Policy spikes on a scratch copy of the course (`./prove --root <scratch> check 12-0L-ex9 --reference`):

```text
policy: `n ≤ 10 * f n` is not part of the course yet, so it cannot be used here (construct `«term_≤_»`) (line 17, Pages.spec)
policy: `amt ≤ bal` is not part of the course yet, so it cannot be used here (construct `«term_≤_»`) (line 27, Spike.a3)
policy: `rfl` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 39, InjEvens.kills_const)
policy: `List.nil` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 49, Spike.a6)
```

The same spikes passed, at 12-01: `unfold … at h`, `simp [f] at h`, `simp`, `constructor`, `contradiction`, `omega`, `exists`, `⟨w, by decide, by decide⟩`, `obtain`, `by_cases`, a `learner_defs` body with `∣` and its kills (vocabulary `Dvd.dvd`), and a mutation-graded statement (`3 written by hand, 5 systematic` mutants ruled out) apart from the `≤` row. At 12-01 the policy refuses `split`, `grind` and `simpa` (not on the Essentials and math-express paths); at 12-04 (core paths only) it allows all three.

**What the chapter does now.** Briefs tell builders to write `by decide` or `by rfl` instead of the term `rfl`, and to put arithmetic comparisons in supplied text where the design allows. Items whose skill is writing a statement (`12-01-ex2`, `12-03-ex2`, `12-04-ex1`, `12-04-ex2`, the review, Gate 12 Part A and its twin) are written as designed and record the check 12 refusal in their AUDIT-LOG entries until the rows land.

**Request.** The rows of `open-01-construct-rows.md` (`+`, `*`, `%`, `<`, `≤`, `>`, `≥`, `true`, `false`, term `rfl`), plus these library constants, which are registered or need registering (first meeting in parentheses):

| Constant | Introducing lesson | Why chapter 12 needs it |
|---|---|---|
| `List.length` | 02-02 (registered, waiting for a row) | the `SortsTo` statement learners write in 12-01 and 12-04 |
| `List.count` | 12-01 (new) | the same statement: each value as often as in the input |
| `some`, `none` | 02-02 (registered, waiting) | the wallet's `tryWithdraw` statements (12-01, 12-03, review) |
| `List.nil`, `List.cons` | 08-01 or 08-02 (registered, waiting) | `induction xs with \| nil … \| cons …` in 12-mx and any list induction |

`List.Pairwise` is already the 12-01 row. `List.replicate`, `List.sum` and `List.getLastD` appear only in supplied code, outside GAPs, and need no row. `axiom` (command) is read, never written, in this chapter (12-05, the AI items, the audits); a reading-only row at 12-05 would let the reference page list it, but nothing is refused without one.

## 2. A message kind for "maximum recursion depth has been reached" (engine owner)

**Evidence.** `chapters/12-honest-statements/demos/DecideRecursionLimit.lean`: `decide` on `(List.range 1000).sum = 499500` fails with "maximum recursion depth has been reached". No rule in `generated/lean-kinds.json` matches it, so `expect = "error <kind>"` cannot name it (`./prove check`: "`error` needs a message kind").

**What the chapter does now.** The demo pins the message with `#guard_msgs` above the theorem; error recovery then adds the theorem with `sorryAx`, so its sidecar says `expect = "sorry DecideRecursionLimit.big_sum"`. 12-05 quotes the message as a fenced fragment of that file, not through `:::read-the-error`.

**Request.** A kind `max-recursion` (text prefix "maximum recursion depth has been reached"). Chapter 10 needs the same message for the looping `simp` of 10-01 (AUTHORING §4.4). When it lands, the demo becomes a plain `expect = "error max-recursion"` file.

## 3. The `native_decide` axiom is named differently by the worker and by `lean` (engine owner, record)

**Evidence.** `demos/NativeDecideAxiom.lean`, `#print axioms big_sum`: `lake env lean` prints `big_sum._native.native_decide.ax_1_1`; the course worker (`./prove check`, `./prove dev facts`) reports `NativeDecideAxiom.big_sum._native.native_decide.ax_1`. A `#guard_msgs` pin written from one fails in the other.

**What the chapter does now.** The demo prints the axiom list without a pin, its sidecar expects the worker's name, and prose may name the axiom only through `{{fact 12-honest-statements/demos/NativeDecideAxiom axioms}}`, adding that the editor may show a different suffix.

**Request.** Confirm which elaboration setting changes the suffix, and whether the worker should match what learners see in the editor. AUTHORING §8.5 check 9 ("`<decl>._native.native_decide.ax_…`") stays true either way.

## 4. Generated outputs for the verdicts 12-05 and 12-06 teach (engine owner)

**Evidence.** `generated/out/` holds one file per demo, example and starter. Nothing generates what `./prove check` prints when a learner edits a locked statement, when a graded proof uses an axiom outside the allow-list, when kernel replay fails, or when a mutant survives, and nothing generates the output of `./prove axioms <file>` or `./prove mutate <file> --spec S --impl I`. The rungs of the trust ladder (12-05) and the evidence commands of the audit (12-06) are exactly these outputs. The verdict lines exist today only inside selftest logs and `DECISIONS/open-04-engine-messages.md`, which prose may not quote.

**What the chapter does now.** 12-05 and 12-06 name each rung's command and send the learner to run it in the Warm-up and the Core, which are built to produce each verdict on the learner's own machine; the prose describes what to look for without quoting the text. `:::read-the-error` in those lessons uses Lean messages that are generated (`demos/SorryInHelper`, `demos/HallucinatedLemma`).

**Request.** A way for a chapter to generate these outputs, for example a demo folder `demos/<Name>/` holding a learner file, its solution and a `check.toml`, which `./prove dev facts` grades and renders into `generated/out/<key>.txt`; and a sidecar key `commands = ["axioms", "mutate --spec S --impl I"]` on a demo whose outputs `dev facts` also renders. Chapter 12 would then quote the statement-lock, axiom, mutation and audit lines through `:::expected`.

## 5. Figures (integrator; site for I39)

Chapter 12 registers three concept figures in its reserved block I1201 to I1209: I1201 (12-01, `Pairwise` checks every later element), I1202 (12-01, the two halves of a spec), I1203 (12-02, hypotheses as regions and a witness as a point in all of them). `node scripts/ci/split-check.mjs` reports no chapter 12 inconsistency. Borrowed figures: I3 (00, exists), I37 (03, exists), I39 (generated by the site from `course.json`; `DECISIONS/open-00-requests.md` §3). Until I39 renders, 12-06 shows the two branches as a table and records the directive it will add.

**Site owner, 2026-12-01: resolved.** I39: see `open-00-requests.md` §3.

## 6. The ℝ live link for 12-03 (integrator, math package)

§2.7 asks every spine chapter from 03 to 12 for a `:::from-math` live-link item that touches ℝ or Mathlib. The math package has no `.lake` on the build machine, so no Mathlib file can be elaborated here. **Proposal:** `math/chapters/12-honest-statements/live/RealQuotient.lean` (namespace `RealQuotient`, `import Mathlib`) with `theorem one_div_zero : (1 : ℝ) / 0 = 0 := div_zero 1`, `theorem div_self_of_ne (x : ℝ) (h : x ≠ 0) : x / x = 1 := div_self h`, and `theorem not_forall_div_self : ¬ ∀ x : ℝ, x / x = 1` (at `x = 0`). 12-03's `:::from-math` then carries `{{live 12-honest-statements/live/RealQuotient#div_self_of_ne}}`. Until the file passes in the math package, the fold states the real-number version in words without a link.

**Round 1 (fixer).** CURRICULUM's 12-03 line asks for "a field quotient (math, `:::from-math` live link)" as the math half of the two-handed pair. The review asked that the math half be a junk case and that the `:::from-math` either cite demos or cut its Mathlib claims to a citation. Deviation, recorded here: the math half of 12-03 is now "a quotient at zero" on `Nat` (`demos/HalvingGuard.lean`, `quotient_at_zero` and `zero_dvd_forces_zero`), and the `:::from-math` says only that the mathematics library makes the same choice for the real numbers, citing Buzzard's FAQ and lesson 31-04, with no lemma names or laws stated. When `RealQuotient.lean` passes, the integrator may add the live link to that fold.

**Round 2 (fixer).** A review found that the `:::from-math` still stated a Mathlib law by hand ("a law such as `x / x = 1` carries the hypothesis `x ≠ 0`"), with no generated fact behind it. The fold now keeps only the design choice, the citation (Buzzard's FAQ, lesson 31-04) and the paper-reading sentence. **Request:** once `RealQuotient.lean` passes in the math package, the law `div_self_of_ne` may be quoted in that fold through the live link or a fact.

## 7. `version_scoped` in a demo sidecar (engine owner)

AUTHORING §9.5 says a demo for a version-scoped behaviour sets `version_scoped = true`; the `check.toml` decoder does not accept the key. `demos/NativeDecideAxiom.check.toml` says so in a comment instead. **Request:** accept the key and copy it into the fact (§9.1 lists the field).

## 8. Integrator pass (2026-12-01): one more construct row, and a simulation of §1

**Evidence.** On a scratch copy of the course, the §1 rows were added to `generated/schedule.constructs.json` (`+`, `*` at 01-01; `%`, `<`, `≤`, `>`, `≥`, `true`, `false` at 01-02; `rfl` at 01-05; `some`, `none`, `List.length` at 02-02; `List.nil`, `List.cons` at 08-01), then `./prove --root <scratch> dev constructs`. With those rows, `./prove --root <scratch> check <ID> --reference` prints "goal met: pass" for `12-01-ex2m`, `12-03-ex2`, `12-04-ex1`, `12-04-ex2`, `12-04-ex2m`, `12-mx`, `12-review`, `12-ai2`, `12-ai3`, and for the Lean half of `12-gate` and `12-gate-twin`. One item still fails:

```text
12-01-ex2: policy: `x ∈ ys` is not part of the course yet, so it cannot be used here (construct `«term_∈_»`) (line 20, UniqueValues.UniqueSortsTo)
```

The core registry has `∀ x ∈ xs,` (06-01) but no row for list membership written on its own, `x ∈ ys`; the only `∈` row is the math package's set membership at 32-01.

**What the chapter does now.** Nothing changes: the learner writes "every value of the input is in the output" exactly this way, and `SortsTo` already reads `∀ x ∈ xs, …` in supplied code.

**Request (integrator of the schedule; engine owner if a registry entry is missing).** A core row for `∈` on lists (`«term_∈_»`, read "is a member of", typed `\in`), at 06-01 beside `∀ x ∈ xs,`, or at 12-01 if the earlier chapters should not gain it. Then rerun `./prove check 12-01-ex2 --reference`.

## 9. A policy line for `set_option maxHeartbeats 0` on a file check (engine owner)

**Evidence.** A scratch file holding `set_option maxHeartbeats 0 in` before a theorem, checked with `./prove check <file>` on 2026-12-01, prints "goal met: pass (no sorry; axioms: none)" and no policy line. `native_decide` shows only as an extra axiom (`demos/NativeDecideAxiom.lean`: "as expected: axioms NativeDecideAxiom.big_sum._native.native_decide.ax_1"). AUTHORING §7.9 bans both in graded regions, but a file check (the command an auditor runs on a pull request) reports neither as a banned construct.

**What the chapter does now.** The 12-06 audit table names the evidence for question 6 per construct: `native_decide` through its axiom in `./prove axioms`, and `set_option` by reading the file. Card `12-06-a`, figure I64 and CONCEPTS say the same. No prose claims a policy line.

**Request.** Have `./prove check <file>` (and `./prove ai-check`) print a policy line for each §7.9 construct it finds, outside graded regions too, for example "banned construct: `set_option maxHeartbeats 0` (line N)". When it lands, the 12-06 table can name `./prove check` as the evidence for question 6 again.

## 10. `.github/CODEOWNERS` (integrator)

**Evidence.** `.github/` holds only `workflows/`; there is no `CODEOWNERS` file. AUTHORING §13.7 assigns `**/check.toml`, `solutions/**`, `**/Hidden.lean` and the other protected paths to the maintainers through that file.

**What the chapter does now.** Round 2: 12-06's `:::from-code` and CONCEPTS say "A `CODEOWNERS` file plus branch protection is how a team protects question 1; this repository does not have one yet." The chapter does not create the file (outside its ownership).

**Request.** Add `.github/CODEOWNERS` with the §13.7 paths and enable "require review from Code Owners" on the default branch. Then 12-06 may say "the course uses one".

## 11. Mutation Arena at phone width (site)

**Evidence.** At 390 px, the Mutation Arena on 12-01 (`SortLadder`) and 12-04 (`InsertArena`) and the Proof Theater on 12-02 (`LimiterClash`) are very tall: each systematic mutant repeats the whole changed definition, the source panel is open by default, and the tick list sits far below the statement selector.

**What the chapter does now.** The lab models' header docstrings were shortened (`SortLadder.lean`, `InsertArena.lean` and their hand mutants, `examples/LimiterClash.lean`), and the instance docstrings were removed. The definitions themselves are unchanged, because the hand mutants copy them.

**Request.** In the arena, show only the changed token or line of a systematic mutant (the lab data already carries `before` and `after`), collapse the source panel by default, and put the tick list beside the statement selector.

**Site owner, 2026-12-01: resolved.** A systematic mutant shows only its changed part with a little context (`… x ≤ y …` → `… x < y …`), the implementation folds (closed on a phone), and the tick list replaces the static list of mutants right under the statements and the selector.

## 12. CURRICULUM 23-03 says `bv_decide` uses the standard axioms only (integrator)

**Evidence.** A review of chapter 12 checked a `bv_decide` proof on the pin (Lean 4.36.0): its `#print axioms` lists a native axiom (`…._native.bv_decide.ax_…`), because the LRAT checker runs as compiled code. CURRICULUM 23-03 reads "the axiom list on this pin is generated (standard axioms only [V], …)".

**What the chapter does now.** 12-05's evidence table moves `bv_decide` into a fold, "Met later in the software branch", which says the checker runs as compiled code and the proof carries a native axiom, without naming the axiom (no chapter 12 demo pins it).

**Request.** Correct CURRICULUM 23-03's "[V] standard axioms only", and have chapter 23 pin the axiom list in a demo.

## 13. A regression list for the vacuity guard (engine owner)

**Evidence.** `./prove dev vacuity` tries three fixed variants on a kills item (always true, always false, lists the reference objects; `tools/Prove/Dev/Vacuity.lean`). A round-2 review of `12-01-ex2m` found a weak candidate those variants do not represent: "reaches 0 and 2 and is unbounded", `(∃ n, f n = 0) ∧ (∃ n, f n = 2) ∧ ∀ m, ∃ n, m ≤ f n`, which passed every locked theorem the item had (`double` and `subtractC c` hold; `quadruple` misses 2, `shiftDouble` and `shiftBy c` miss 0, `capAt k` is bounded) while accepting maps that miss 4. No finite set of families pins a definition: a scratch proof (`.prove-out/scratch`, recorded in `AUDIT-LOG/12.md`) shows that "covers the evens, or misses exactly 2 and 4 and reaches 0 and every even number from 6", `CoversEvens f ∨ ((∀ n, f n ≠ 2) ∧ (∀ n, f n ≠ 4) ∧ (∃ n, f n = 0) ∧ ∀ m, 2 ∣ m → 6 ≤ m → ∃ n, f n = m)`, passes all of them, `kills_skip` included.

**What the chapter does now.** `12-01-ex2m` gains `skipAt k n := if n ≤ k then 2 * n else 2 * n + 2` and a locked `kills_skip (k : Nat) : ¬ CoversEvens (skipAt k)`, which rejects the unbounded candidate at `k = 1`. Both weak candidates are listed in the item's `check.toml` maintainer comment with the theorem that rejects them (or, for the second, that none does). Lesson 12-04, card 12-04-b, CONCEPTS and the item's EXPLAIN say that families rule out the listed stand-ins and that no finite set pins a definition.

**Request.** Let an item list extra wrong definitions for the guard to try, for example `solutions/<item>/vacuity/extra/<Name>.lean` holding a definition body plus an optional `refute_…`, each reported "caught" or "NOT CAUGHT" like the fixed three. `12-01-ex2m` would list the two candidates above: the first must be caught (by `kills_skip`), the second is a documented survivor.

## 14. No generated `./prove mutate` transcript yet; the lab's S7 mutant shows a diff that does not match its text (engine owner)

**Evidence.** A round-2 review asked 12-04 for a generated `:::expected` block of `./prove mutate` on `examples/MinSecSpec.lean`, and 12-06 for a box that reuses it. Nothing renders a mutate transcript into `generated/out/` (`open-12-04-mutate-output.md`). Separately, in `generated/labs/mutation-arena/12-honest-statements/InsertArena.json`, systematic mutant `S7` has `before` `| [] => [x]` and `after` `| [] => []`, while its `text` replaces both arms: `| [] => []` and `| y :: ys => []`. A learner who reads the diff and the source panel sees two different mutants.

**What the chapter does now.** 12-04 describes the report in three parts (header, one line per systematic mutant with its line before and after and its fate, a count) without quoting it, and 12-06 has a `:::deeper` box, "Reading a `./prove mutate` report", that says how to read a survivor, warns that an equivalent mutant can survive, and says that a kill by hand is the Essentials route for question 2. No transcript is typed by hand.

**Request.** (a) Land `open-12-04-mutate-output.md` (a sidecar such as `commands = ["mutate --spec weakSpec --impl toMinSec"]`, rendered to `generated/out/<key>.mutate.txt`); give `examples/MinSecSpec.lean` an `inputs` list first, since without one the command decides over the whole domain and reports every mutant "not decided". The chapter then adds `:::expected` in 12-04 and reuses it in the 12-06 box. (b) Make each mutant's `before`/`after` describe the same edit as its `text`, or show the whole replaced body when an operator rewrites more than one line.

## 15. Restore the `six_of_two_three (12 * k)` alternative in HINTS 12-05-ex2m (integrator)

**Evidence.** HINTS 12-05-ex2m hint 3 said "do not apply `six_of_two_three` to `12 * k`, which the 12-05 policy does not accept yet in a GAP", a temporary engine gap (the missing `*` row, §1) worded as course policy.

**What the chapter does now.** Round 2: the hint says only "For `twelve`, `omega` closes it directly." It does not claim that the alternative works.

**Request.** When the `*` row of §1 lands, check `exact six_of_two_three (12 * k) …` in `12-05-ex2m` with `--reference` on a scratch copy and, if it passes, add one sentence to hint 3 offering it as a second route.

## Integrator resolution (2026-12-01)

- **§1: resolved.** The 01 operator, `true`/`false` and `rfl` rows; `List.length` at 02-03 (and 07-05), `some`/`none` and `List.nil`/`List.cons` at 02-02 (all before 08-01 on every path); `List.count` at 12-01 (registered by the engine).
- **§8: resolved.** `∈` on lists (`«term_∈_»`, registry entry `mem`, read "is a member of") is introduced at 06-01; `12-01-ex2` passes `--reference`.
- **§10: resolved in the repository.** `.github/CODEOWNERS` assigns the §13.7 paths to `@Indicogni/maintainers`. "Require review from Code Owners" is a repository setting the owner turns on (CONTRIBUTING.md checklist). Once it is on, 12-06 may say the course uses one; until then the file exists but does not bind.
- **§12: resolved.** CURRICULUM 23-03 now says the generated axiom list holds the standard axioms plus a per-proof native axiom (checked on the pin: `bv_decide` on `BitVec 8` gives `[propext, Classical.choice, Quot.sound, <name>._native.bv_decide.ax_1_5]`), version-scoped, pinned in a demo by chapter 23.
- Verified: `./prove check chapters/12-honest-statements --reference` reports 0 not met; `--gate 12` and its twin pass.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§2:** **Resolved** with open-10-engine-requests §1 (`max-recursion`).
- **§3:** **Resolved (record).** The worker elaborates with the file's own module name (`Environment.setMainModule`, ARCHITECTURE §7), which prefixes auxiliary names (`NativeDecideAxiom.big_sum._native…`), and Lean numbers the auxiliary axiom per compilation unit, so the suffix differs from `lake env lean`. Names of that axiom are forgeable anyway (§8.5 check 9); the worker keeps its names, and prose quotes them only through `{{fact … axioms}}`.
- **§4:** **Deferred, with an estimate.** Generated transcripts of check verdicts, `./prove axioms` and `./prove mutate` through a commands sidecar: about 60 lines (`dev facts`). Planned before chapter 20; demo folders cover most cases today.
- **§7:** **Resolved.** A sidecar `check.toml` accepts `version_scoped = true`, and `dev facts` copies it into the fact's `version_scoped` field.
- **§9:** **Resolved.** `./prove check <file>` prints an advice line for each §7.9 construct of the file (`set_option maxHeartbeats 0`, `debug.*`, `native_decide`, `decide +native`, imports outside `Init` and `Std`), outside graded regions too (selftest row 236). `ai-check` will reuse it.
- **§13:** **Resolved.** `./prove dev vacuity` also tries each `solutions/<item>/vacuity/extra/<Name>.lean` (the lines before its first `theorem` are the body; its `refute_…` theorems follow) and reports "extra <Name>: caught" or NOT CAUGHT; a line `-- survivor: <why>` marks a documented survivor, reported but not failed.
- **§14:** **(a) deferred** with open-12-04-mutate-output (about 40 lines). **(b) deferred, with an estimate:** the arena's `before`/`after` of a mutant that rewrites several arms should show every changed line; about 15 lines in `Prove.Mutation`.

## Chapter fixer resolution (2026-12-01, round 3)

- **§6: resolved.** The math package now has a Mathlib build, so `math/chapters/12-honest-statements/live/RealQuotient.lean` exists as proposed (namespace `RealQuotient`, `import Mathlib`): `one_div_zero : (1 : ℝ) / 0 = 0 := div_zero 1`, `div_self_of_ne (x : ℝ) (h : x ≠ 0) : x / x = 1 := div_self h`, and `not_forall_div_self : ¬ ∀ x : ℝ, x / x = 1` (specialise at 0, `rw [div_zero]`, `zero_ne_one`). `cd math && lake env lean chapters/12-honest-statements/live/RealQuotient.lean`: exit 0, no output; a probe copy printed `[propext, Classical.choice, Quot.sound]` for `not_forall_div_self` and rejected a wrong `(1 : ℝ) / 0 = 1`, so the file is really elaborated. 12-03's `:::from-math` now states the law (`x / 0` is `0`, so `x / x = 1` carries `x ≠ 0`, and fails without it at `x = 0`) and links the whole file with `{{live 12-honest-statements/live/RealQuotient}}`. It names no Mathlib constant in prose.
- **§15: resolved.** The `*` row is at 01-01. On a scratch copy, `twelve` proved by `exact six_of_two_three (12 * k) (by omega) (by omega)`: `./prove check 12-05-ex2m --reference` and the learner walk both print "goal met: pass … tactics within the 12-05 policy". HINTS 12-05-ex2m hint 3 now offers it as a second route; the solution keeps `omega`.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Deferred, later: §4 (transcripts of check verdicts, `./prove axioms` and `./prove mutate` through a commands sidecar, about 60 lines) and §14 (a) with it, §14 (b) (the arena diff of a mutant that rewrites several arms, about 15 lines). Reason: demo folders cover the cases the chapters quote; with the consolidation pass. Every other engine item has its 2026-12-01 resolution.
