<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-31 Message kinds for Mathlib failures

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator for `generated/lean-kinds.json`; engine owner for the kinds' demos, §5 and §6; CI owner for §4 b). §1 to §3, §5 and §6 are not blocking. **§4 (b), math gates in `gate-attacks.mjs`, is BLOCKING for chapter 31's definition of done** (fixer round 1, 2026-12-02). Recorded 2026-12-01 by the chapter 31 lead.

## §1 Kinds the chapter's demos need

**Evidence.** `./prove dev facts --only 31` records `first_error_kind: ""` for five demos of `math/chapters/31-numbers-and-casts/demos/`, because no entry of `generated/lean-kinds.json` matches their first error. Each message, as `generated/out/31-numbers-and-casts/demos/<Name>.txt` shows it:

| Demo | Tactic or command | Message starts | Proposed kind |
|---|---|---|---|
| `RealNoEval` | `#eval (1 / 3 : ℝ)` | `failed to compile definition, consider marking it as 'noncomputable'` (tag `lean.dependsOnNoncomputable`) | `noncomputable` |
| `LinarithIsLinear`, `MidpointWrongTool`, `NlinarithNeedsAHint` | `linarith`, `nlinarith` | `linarith failed to find a contradiction` | `linarith-failed` |
| `PositivityReadsShape` | `positivity` | `failed to prove positivity/nonnegativity/nonzeroness`, and `failed to prove strict positivity, but it would be possible to prove nonnegativity if desired` | `positivity-failed` |
| `LinearCombinationResidue` | `linear_combination` | `ring failed, ring expressions not equal` | `ring-failed` |

`ring` itself fails with "unsolved goals" (kind `unsolved-goals`) plus a "Try this: ring_nf" info line (`RingTerritory`), and `field_simp`, `gcongr`, `ring_nf`, `push_cast`, `zify` and `nth_rw` leave unsolved goals too, so those need no new kind.

**What the chapter does now.** Each sidecar uses the outcome grammar's `unclassified` kind with a regex on the text, for example `expect = "error unclassified linarith failed"` (`tools/Common/Outcome.lean` accepts `unclassified` for an empty kind). Every demo meets its outcome: `./prove check math/chapters/31-numbers-and-casts/demos` prints "0 in starter state, 11 passed, 20 as expected, 0 not met".

**Request.** Add the four kinds to `generated/lean-kinds.json`. The three Mathlib ones need a demo that imports Mathlib, so they belong in a math-package kinds file beside `tools/registry/math/Tactics.lean`. Chapters 32 to 36 will meet the same `linarith` and `positivity` messages. When the kinds land, the chapter changes its five sidecars from `error unclassified <regex>` to `error <kind>` and appends "Chapter applied" here.

## §2 Width of pinned `#check` cards

**Evidence.** Mathlib lemma types are long (`Nat.cast_div`, `Nat.cast_le`, `div_mul_cancel₀`, `sq_nonneg`), and the worker (100 columns) and the editor (120 columns) wrap them at different places, so an exact `#guard_msgs` pin fails in one of the two. `set_option format.width … in` before `#check` does not change the wrapping on this pin (tried in a scratch file).

**What the chapter does now.** `demos/CastLemmas.lean` and `demos/JunkValues.lean` pin those cards with `#guard_msgs (whitespace := lax) in`, which passes under both widths (checked with `lake env lean` and with `./prove check`).

**Request.** None; recorded so that later math chapters reuse the pattern. If the site should render lax pins differently (it shows the doc comment as written), the site owner may say so here.

## §3 A one-line answer that keeps its GAP marker reads as a starter (31-04 builder, 2026-12-02)

**Evidence.** Learner walk of `31-04-ex1` on a scratch copy (`.prove-out/scratch/31-04/course`, deleted after the run): the reference file with its one-line answer in GAP `g1` written as `field_simp -- GAP` (every other GAP answered, no `sorry` left) printed `starter state not as expected: expected sorry, got pass`. The same file with the marker on the second line of the two-line GAP `g2` (`ring -- GAP`) printed the intended `goal not met: your answers are in, but GAP markers are left` and `g2 still has its GAP marker; delete it when you have written your answer.` (`tools/Prove/Verdict.lean`, the `markers` branch). Chapter 32's items behave the same way.

**What the chapter does now.** Nothing; the learner still sees a red line, only a less helpful one.

**Request.** Engine owner: treat a GAP region whose only line is `<anything but sorry> -- GAP` as answered-with-marker, so the markers message fires for one-line answers too. Not blocking.

## §4 Gate builder, 2026-12-02: two requests already open for chapter 32 apply here too (b is BLOCKING since fixer round 1)

**Evidence.** (a) The vacuity guard counts numerals as reference objects only when the first binder type is spelled `Nat` or `Int` (DECISIONS/open-32-integrator-requests.md §10). (b) `scripts/ci/gate-attacks.mjs` lists attacks under `solutions/chapters/NN-*/gate/…` only, so `math/solutions/chapters/31-numbers-and-casts/gate/{mutants,twin/mutants}/M1`–`M7` never run in CI (open-32 §11).

**What the chapter does now.** (a) `def Shortfall (paid fee : Nat)` and `def Oversold (stock sold : Nat)` (starter, solution, mutants); both gate READMEs say that `Nat` in the header is `ℕ`. `./prove dev vacuity 31-gate` and `31-gate-twin` catch every probe and every `vacuity/extra/` variant. (b) The gate builder ran all fourteen mutants on a scratch copy (AUDIT-LOG/31.md, gate and twin entries); each is refused for its stated reason.

**Request.** None beyond open-32 §10 and §11. Restore table for (a): the two headers back to `ℕ` in `gate/CastGate.lean`, `gate/twin/CastGateTwin.lean`, their solutions and the mutants `M1`–`M7` of each, and the sentence "`Nat` in its header is `ℕ`" in both READMEs.

**Fixer round 1, 2026-12-02.** (b) is now **BLOCKING for chapter 31's definition of done**: verified in `scripts/ci/gate-attacks.mjs`, only `solutions/chapters` is scanned, so Gate 31's fourteen mutants never run in CI. Request: `gate-attacks.mjs` should also scan `math/solutions/chapters`. Until it lands, every change to `gate/` or `gate/twin/` is followed by a hand run of all fourteen mutants on a scratch copy (AUDIT-LOG/31.md records each run).

## §5 The `^` refusal message (fixer round 1, 2026-12-02; engine owner, not blocking)

**Evidence.** A learner line with `^` is refused with "policy: `(a - b) ^ 2` is not part of the course yet, so it cannot be used here (construct `^`)" (open-31-construct-rows §1). The lessons and statements of chapter 31 use `^` everywhere, so "not part of the course yet" reads as a contradiction.

**What the chapter does now.** Lessons 31-04 and 31-05 and every 31-04/31-05 exercise README say that statements may use `^` and proof lines may not, yet.

**Request.** Reword the refusal for constructs that occur in locked statements: "`^` is not yet allowed in your own proof text (statements may use it)". Remove once the `^` row lands (open-31-construct-rows §1).

## §6 `./prove path <name> --list` writes the learner's path (fixer round 1, 2026-12-02; engine owner, not blocking)

**Evidence.** Verified in `tools/Prove/Cmd/Path.lean`: `./prove path <name> --list` calls `writeJson` on `path.json` before it prints, so listing a path also sets it as the learner's saved path.

**What the chapter does now.** Nothing in chapter 31 tells learners to run `--list`.

**Request.** Make `--list` read-only, or document that it sets the path.

## Integrator, branch fixes (2026-12-02)

§5 (`^`) resolved: `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). §4(b): the CI `math` job now elaborates every math reference and runs the math attacks. Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: math kinds `linarith-failed`, `positivity-failed`, `ring-failed`, `tauto-failed`, `interval-cases-failed` are generated from `tools/registry/math/Kinds.lean`, and `needs-noncomputable` from core; the eleven demos and the CP3-M attempt that pinned `error unclassified …` now name their kinds and pass.
- §4 (a): resolved (`ℕ`/`ℤ` in the vacuity guard). §6: `./prove path <name> --list` only lists; it never sets the path.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1, §4 (a), §6 done; §5 is obsolete since the `^` row landed (the refusal no longer occurs). No engine item open.
