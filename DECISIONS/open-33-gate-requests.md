<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-33-gate Requests from the Gate 33, twin, review and AI-item builder

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: §1; engine owner: §2, §3, §6; integrator, CI: §4, **blocking** for the gate's definition of done, fixer round 1, 2026-12-02). Recorded 2026-12-02 by the chapter 33 gate builder. Not blocking: each section says what the items do meanwhile, and every item meets its outcome today.

## 1. Integrator: `^` in learner lines (adds to open-33-requests.md §1)

**Evidence.** The first gate reference put the squares-mod-4 helper in `helpers`, as the brief planned:

```text
policy: `a ^ 2` is not part of the course yet, so it cannot be used here (construct `^`) (line 24, PrimesAndResidues.sq_mod_four)
```

(`PROVE_MATH_JOBS=1 ./prove check --gate 33 --reference`, 2026-12-02; `search = true` covers library constants, not the `^` construct). A learner who writes the natural helper, or a `have` that states `Nat.pow_mod` at their numbers, gets the same refusal.

**What the items do now.** The square steps are supplied, locked statements with proof GAPs: `sq_mod_four` (gate part B, step 1) and `sq_mod_eight` (twin part B, step 1). The references prove them without typing `^` (`rw [Nat.pow_mod]`, then `interval_cases`). Both READMEs say that today's check refuses `^` in a line the learner writes. In 33-ai2 the header with `^` sits inside the region (shape 2, §3 below) and the reference passes check 12, so headers inside a region are not policed; the repair proves it with `rw [Nat.pow_mod]` for the same reason.

**Restore once the `^` row lands.** Keep both steps supplied (they are good scaffolding for stage III) but drop the README sentences about `^` (gate and twin, "Tactic policy" paragraph) and the matching clause in `ai/2-checked-to-1000/README.md` step 5; rerun `--reference` for 33-gate, 33-gate-twin and 33-ai2.

## 2. Engine owner: vacuity guard and `ℕ` (same as open-32-integrator-requests.md §10)

**Evidence.** With `def NoCommonFactor (a b : ℕ) : Prop`, `./prove dev vacuity 33-gate` printed "lists the reference objects: NOT CAUGHT (no object of the right type found in the `kills` statements)": `Prove.referenceObjects` treats numerals as objects only for a binder type spelled `Nat` or `Int`.

**What the items do now.** The headers are `def NoCommonFactor (a b : Nat)` and `def IsGcd (d a b : Nat)`; both READMEs say `ℕ` and `Nat` are the same type. The guard then catches all three variants for both items, plus five regression variants for the gate and four for the twin (`math/solutions/chapters/33-number-theory/gate[/twin]/vacuity/extra/`).

**Restore.** Headers back to `ℕ` in starter, solution and the twelve mutants; drop the README sentence.

## 3. Engine owner: no message kind for "unknown tactic"

**Evidence.** A demo with `ring` under the gate's three imports fails with `error: unknown tactic`; no kind in `generated/lean-kinds.json` has that prefix (`parse-error` is "unexpected"), so `expect = "parse-error unknown tactic"` reported "got an error in your file".

**What the chapter does now.** `demos/GateImports.lean` pins, with `#guard_msgs`, that the syntax declarations `Mathlib.Tactic.RingNF.ring` and `Mathlib.Tactic.linarith` are unknown identifiers under the gate's imports while `Mathlib.Tactic.intervalCases` exists. The READMEs cite it.

**Request.** A kind `unknown-tactic` (prefix "unknown tactic"). Not needed by this chapter once the demo stands; recorded for later chapters with narrow import lists.

## 4. Integrator, CI: math gates in `scripts/ci/gate-attacks.mjs` (same as open-32-integrator-requests.md §11)

**Evidence.** The script lists attacks under `solutions/chapters/…` only. The twelve mutants under `math/solutions/chapters/33-number-theory/gate/{mutants,twin/mutants}/M1`–`M6` are never run by it.

**What the items do now.** The builder ran each one on a scratch copy (`./prove --root <copy> check 33-gate` and `33-gate-twin`, the mutant file copied over the starter): all twelve fail for their stated reason (AUDIT-LOG/33.md, gate and twin entries).

## 5. Note: 33-ai2 uses shape 2, not a shipped theorem

The brief put the assistant's bounded theorem inside a `-- @shipped` region at the header. On the pin that starter fails its own frame ("starter state not as expected: you changed the statement of `pow_five_mod_ten` … statement-lock: statement was changed"), as `open-08-ai-statement-lock.md` found for shape 1. The item uses shape 2 (owner ruling 0006 #8, as 08-ai1 and 32-ai2): the region starts at the claim's header with `sorry`, and the learner pastes the assistant's theorem from `output/Proof.lean.txt`.

## Chapter integrator check (2026-12-02)

§4 workaround rerun: the twelve hand mutants (gate M1–M6, twin M1–M6), each copied over its starter on a scratch copy and graded with `PROVE_MATH_JOBS=1 ./prove --root <copy> check 33-gate` or `33-gate-twin`, all fail for their stated reason; `./prove dev vacuity 33-gate 33-gate-twin` catches all fifteen variants. §1 to §4 stay open with their owners.

## Fixer round 1 (chapter 33 fixer, 2026-12-02)

- **§1:** the gate and twin READMEs ("Tactic policy") and 33-ai2 step 5 no longer mention the refusal of `^`; they say that the square steps are stated for you. The restore line above now has nothing to delete; once the row lands, the READMEs may add that helpers may use `^`.
- **§4 is blocking** for the gate: `scripts/ci/gate-attacks.mjs` still skips math gates, and the gate now has a seventh mutant (`gate/mutants/M7`, a definition that checks only the primes 2 and 3). The fixer ran all thirteen mutants by hand on a scratch copy (AUDIT-LOG/33.md, fixer round 1).
- **Part C strengthened.** `kills_m4 : ¬ NoCommonFactor 35 49` (common factor 7 only), `necessary` in its general form `(h : NoCommonFactor a b) (ha : d ∣ a) (hb : d ∣ b) : d = 1`, and `holds_family (n k : ℕ) : NoCommonFactor n (n * k + 1)` in place of `n (n + 1)`, which was the 33-02 Core statement renamed. The twin's family is `IsGcd 1 n (n * k + 1)` for the same reason. `./prove dev vacuity 33-gate 33-gate-twin`: every variant caught, including the new extras `SmallPrimesOnly` (both items).

## 6. Engine owner: a review with one region still shipped reads as "starter state" (fixer round 1, 2026-12-02)

**Evidence.** Learner walk on a scratch copy (`./prove --root <copy> check 33-review`): with `prime_59` and `coprime_5` fixed and `prime_509` left as shipped (`native_decide -- GAP`), the report is "starter state: as shipped, as expected (policy native_decide); fill the GAP regions next", although two of the three regions changed. With every proof fixed and only g1's `-- GAP` marker left, the report is "starter state not as expected: expected policy native_decide, got pass". Exercises in the same state print "your answers are in, but GAP markers are left".

**What the chapter does now.** Nothing in the item depends on it; the README's last line asks the learner to delete the marker in each region.

**Request.** Classify a review file as "answers in, markers left" when any region differs from the starter, as for exercises, and name the regions that still carry a marker.

## Integrator, branch fixes (2026-12-02)

§1 resolved: `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). Restore applied as this file proposes: the square steps stay supplied; the gate and twin READMEs and 33-ai2 step 5 no longer say that `^` is refused, and say that power facts may be stated in a `have` or a helper. §4: the CI `math` job runs Gate 33 attacks. Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

- §2: resolved: reference objects of a binder typed `ℕ`/`ℤ` are found as for `Nat`/`Int`.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 and §3 done. §6 (a review with one region still shipped reads as "starter state"): **deferred, later**. Reason: wording only (the review's README asks for each marker to go); with the other starter-state messages in the consolidation pass.
