<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-CP3S Requests from checkpoint CP3-S (construct rows, path placement, engine wording)

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, nothing release-blocking. §1 and §2 were resolved on 2026-12-02 by the CP3-S fixer (round 1); §3 and §4 are open and not blocking. Recorded 2026-12-02 by the CP3-S checkpoint builder, updated by the CP3-S fixer. Owners: integrator (§1), engine owner (§2–§4).

## 1. The 23-01 construct rows (resolved, 2026-12-02)

**Was.** `./prove check --checkpoint 3S --reference` on the repository reported "4 passed, 2 not met": check 12 refused the 23-01 constants (`UInt64`, `UInt64.toNat`, `UInt64.toNat_add`, `UInt64.toNat_sub_of_le`, `UInt64.toNat_div`, `UInt64.le_iff_toNat_le`, `UInt64.lt_iff_toNat_lt`, `UInt64.toNat_lt`) in the references of `CP3S-spec`, its twin and `CP3S-st2`, and a learner who followed the task texts could not pass three of the four graded parts.

**Done.** The rows of `open-23-integrator-requests.md` §1 (23-00, 23-01, 23-03, 23-04) landed in `generated/schedule.constructs.json`, `chapters/23-bits/chapter.json`, `tools/registry/constructs.core.json` and `tools/registry/core/Constructs.lean`, and `./prove dev constructs` regenerated `generated/constructs.core.json` (that section records the chapter's runs). On the repository, with no simulated row: `./prove check --checkpoint 3S --reference` and `--twin --reference` both print "0 in starter state, 6 passed, 0 not met" and "CP3-S: passed"; `node scripts/ci/gate-attacks.mjs --only CP3S` "25 attacks run, 25 refused". The scratch simulation (`.prove-out/scratch/cp3s/bin/simrows.py`) is no longer needed.

## 2. Starter-state wording for a part whose files are in different states (resolved in the engine, 2026-12-02)

**Was.** (a) A states task's Lean file left as shipped, next to a filled `ANSWERS.toml`, printed "starter state not as expected: expected sorry …, got a proof that still has `sorry` (…)" and the starter's own axiom and witness lines (§7.8 counts the file as not met once a sibling left its starter state). (b) A file with every gap answered but one, whose `expect` is a bare `sorry` (the spec item's `Gateway.lean`), printed "starter state: as shipped, as expected (sorry)", which hid every verdict on the answered regions, the mutation verdict on the learner's statement included.

**Done (engine, `tools/Prove`).**

- `Verdict.lean`: `ItemResult.waiting` marks a file still as shipped whose item has another file out of its starter state (set in `Check.checkItem`). It prints "starter state: not started yet, while another file of this item has your work; fill its GAP regions next" and none of the starter's own failure lines. The verdict is unchanged (not met), as §7.8 asks.
- `Verdict.lean`: a starter file with some gaps answered prints its progress line even when the left gaps' `sorry` is what `expect` names ("starter state: partly done; s1, s2, g2, g3 done; g1 still has its GAP marker (fill it next)"), never "as shipped", and lists the failed checks of the answered regions (not the `sorry` of the gaps left).
- `Refine.lean`: a mutation verdict on a finished statement is kept while other gaps are left, so a learner can test `spec` before proving `spec_ref`; a vocabulary or mutation verdict on a statement or definition whose own gap still has its marker is dropped (it judges the starter's `sorry`).
- Selftest: `tools/selftest/variants/142-either-neither` now expects "starter state: partly done; g5 done; …" in place of "as shipped" (its verdict class, `starter`, is unchanged). `./prove dev selftest`: "320 rows; 0 failing".

Walks on a scratch copy of the course (`.prove-out/scratch/cp3s-fix/`): states task 1 with the right answers and `RetryFix.lean` as shipped prints the new "not started yet" line and nothing else for the Lean file; `Gateway.lean` with everything but `g1` prints the progress line; the same with a soundness-only `spec` also prints the five mutants it lets through.

**Request (not blocking).** Add selftest rows for the two new lines (a two-file item with its answers filled and its Lean file as shipped; a file with a finished statement, a wrong version it accepts, and an unproved locked theorem), so the behaviour is pinned.

## 3. Checkpoint attempts as generated states (as open-CP2-requests.md §5)

The two `EXPLAIN.md` files describe goals and `omega` reports read with `./prove goals <file>:<line>` on `attempt/RetryAttempt.lean` and `attempt/SeqAttempt.lean`, in prose (no hand-typed `⊢` block, AUTHORING §3.2), with a dated note. They become `{{goals …}}` facts once `dev facts` covers checkpoint attempts; the request is open-CP2-requests §5, unchanged.

## 4. One vocabulary per learner name (not blocking)

`spec` and `pages` (and the twin's `spec` and `ticks`) share one `vocabulary` list, and the logical core always allows order and arithmetic, so the grader lets `spec` use `if` and arithmetic and `pages` use `%`. The READMEs now say what the grader enforces ("one shared list"). Request: a per-name vocabulary in `check.toml` (for example `vocabulary_by_name = { spec = […], pages = […] }`), and optionally a check that a `learner_statements` statement starts with an unguarded `∀ q`, so that a guard such as `q.1 < 10 →` is refused by form and not only by the mutants that happen to reach it (cheats C12–C14 of the spec item are refused today by mutants M9–M11).

## Notes for the integrator (no request)

- **First-time lessons.** CP3-S's `covers` lists 23-00, the first-time lesson on the Math lens: classify question 1 rests on its wrap-around (the answer file names it as the Math-lens option, after 23-01). 26-00 comes after the checkpoint and is not covered.
- **Policy point, checked.** `site/paths.json` lists CP3-S after the step of chapters 20 to 26, but the engine places a checkpoint after the last lesson of its `after` chapter, so CP3-S is graded at the policy after 23-05 (`injection`, introduced in 24-03, is refused). The task texts say "the Software path has introduced by this checkpoint", which matches.
- **No figure.** As in CP1 and CP2, the checkpoint draws no figure of its own.
- **Vocabulary decision.** `∀ b, f q.1 q.2 = some b → …` is decidable on a concrete input (Lean reads it as membership in an `Option`, instance `Option.decidableForallMem`); the spec README now says so in its "Hidden inputs" paragraph, and names `∃ b : Nat, (q.1, b) ∈ q.2` as the undecidable form (cheat C4). The twin is list-bounded since round 1; its cheat C4 writes the membership second, `∃ p, ¬ p ∈ q.1 ∧ p ∈ q.2`, which is not the bounded form `decide` evaluates.
- **Part-order on the set page.** `site/build.mjs` (`readmeOrder`) now lists a set's parts in the order of its README's table of parts, so the transfer probes come first, as the README asks; this applies to every checkpoint page.

## Integrator, branch fixes (2026-12-02)

Lemma family (engineer review): `UInt64.ofNat`, `UInt64.toNat_mul`, `UInt64.toNat_mod`, `UInt64.toNat_ofNat`, `UInt64.toNat_inj` and `UInt64.toNat.inj` registered at 23-01 (the pin has no `UInt64.ext`; `UInt64.toNat.inj` is its injectivity). A `%`-based `pages` with its proof is pinned as an accepted variant, `solutions/checkpoints/CP3S-after-23/spec/accepts/A1/` (`gate-attacks.mjs` now runs `accepts/` folders and requires "goal met: pass"): `gate-attacks.mjs --only CP3S-spec` "25 attacks run, 1 accepted variants run, 0 failed". `search` stays off on the checkpoint.

## Engine owner resolution (branch fixes, 2026-12-02)

- §4: two of the keys landed: `vocabulary_by_name = { spec = [...] }` gives one learner definition or statement its own vocabulary in place of `vocabulary` (selftest row 283), and `max_tactics = { thm = N }` refuses more than N tactics in the learner's part of `thm` (row 282). The `must_use` check for learner statements, the "unguarded ∀" form check, a structure admitted without its projections and an explicit-application requirement remain open.
- §2: the two CP3-S starter lines have no selftest rows yet.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 done (the fixer). §4: `vocabulary_by_name` and `max_tactics` done. Deferred, later: §3 (as open-CP3M-requests §5); §4's `must_use` for learner statements, the unguarded-`∀` form check, a structure without its projections, explicit application (reason: the hand mutants refuse the recorded cheats; these are new check keys for one checkpoint, planned with the consolidation pass); the two CP3-S starter lines' selftest rows (reason: covered by the checkpoint's own `--checkpoint 3S` runs in CI).
