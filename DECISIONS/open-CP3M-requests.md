<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-CP3M CI, site, integrator and engine requests from the CP3-M builder

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (CI owner: §1; site owner: §2, §9; integrator and engine owner: §3; engine owner: §4, §5, §8; integrator or owner: §6, §7). Nothing here blocks: every graded part of CP3-M passes `./prove check --checkpoint 3M --reference` and `--twin --reference`, its starters read "in its starter state", and every attack was refused on a scratch copy (`AUDIT-LOG/CP3M.md`). Recorded 2026-12-02 by the CP3-M builder. Nothing in `tools/`, `site/`, `scripts/` or global data was edited.

## 1. `gate-attacks.mjs` does not run attacks under `math/solutions/` (CI owner)

**Evidence.** `scripts/ci/gate-attacks.mjs` builds its list from `solutions/chapters`, `solutions/checkpoints` and `solutions/capstones` only (`attacks()`, lines 46 to 61). `node scripts/ci/gate-attacks.mjs --only CP3M` prints "gate-attacks: no attacks found". The same holds for the math chapter gates (`math/solutions/chapters/3x-*/gate/mutants/`).

**What the checkpoint does now.** Fourteen hand mutants, `math/solutions/checkpoints/CP3M-after-33/spec/mutants/M1`–`M7` and `spec/twin/mutants/M1`–`M7`, each with a `WHAT.md`, in the shape the script expects. They were run by hand with the same procedure (copy over the starter on a scratch copy, `./prove --root <copy> check CP3M-spec[-twin]`, restore); all fourteen were refused for the reason their `WHAT.md` names. The runner is `.prove-out/scratch/cp3m/bin/attacks.sh` (not committed).

**Request.** Add `math/solutions/checkpoints/CPn*/spec[/twin]` (graded as `CPnX-spec[-twin]`, the scope being the folder's first word with the hyphen removed, `CP3M`) and `math/solutions/chapters/NN-*/gate[/twin]` to `attacks()`. Math items need `PROVE_MATH_JOBS` respected and the engine checkout's `math/.lake`; `--root <copy>` already reads it from the checkout.

## 2. Part anchors use the paths key `CP3-M`, engine IDs use `CP3M` (site owner)

**Evidence.** `site/build.mjs` `partId` falls back to `${setId}-${dir}` with `setId` the `site/paths.json` key, so a part without a front-matter `id` gets `CP3-M-classify`, `CP3-M-transfer`, `CP3-M-paper` and, before the workaround, `CP3-M-review`, while the engine's ID of the graded review is `CP3M-review` (`Common.setScope?` accepts `CP3M`, not `CP3-M`). `dist/_redirects` then had `/x/CP3-M-review` and no `/x/CP3M-review`. For CP1 and CP2 the two spellings coincide.

**What the checkpoint does now.** `math/checkpoints/CP3M-after-33/review/REVIEW.md` carries front matter (`id: CP3M-review`, `tier: review`, `minutes: 20`, `lesson: 12-02`), so the review's anchor and short URL are `CP3M-review`, as the engine names it. Since the master fixer round, the three ungraded parts carry front matter too (`CP3M-transfer`, `CP3M-classify`, `CP3M-paper`, as CP3-S's parts do), so every part has the `CP3M-` spelling. AUTHORING §7.11 asks for `REVIEW.md`'s first line to be the task-text sentence; with the front matter it is the first line after it.

**Request.** Derive the fallback part ID from the set folder's scope (`CP3M-after-33` gives `CP3M`), or from the engine's `generated/short-urls.json`, so that every part of a branch checkpoint has one spelling. Then the front matter of `REVIEW.md` can go (restore: delete its first six lines).

## 3. `^` in learner lines (integrator and engine owner; existing request)

**Evidence.** `generated/schedule.constructs.json` still has no `^` row on any path (`DECISIONS/open-31-construct-rows.md` §1). Every CP3-M reference avoids typing `^`: the cube steps state the power fact with `have hp := Nat.pow_mod n 3 3` and no type.

**What the checkpoint does now.** `spec/README.md`, `spec/twin/README.md` and the README's tactic-policy rule tell the learner that `^` is not accepted in typed lines yet, and how to let Lean state a power fact.

**Restore when the row lands.** Delete the paragraph "One limit of the checker: …" in both spec READMEs, and the clause "and no part accepts `^` in a line you type yet" in `README.md`.

## 4. `linarith` failures have no message kind (engine owner; existing request)

`states/1-the-cast-in-the-mean/attempt/MeanAttempt.check.toml` expects `error unclassified linarith failed`, as chapter 31's demos do (`DECISIONS/open-31-engine-requests.md` §1). When a kind lands, the sidecar takes it.

## 5. Checkpoint attempts in `generated/states/` (engine owner; existing request)

The two `EXPLAIN.md` files quote goals and line numbers read with `./prove goals` on the attempts, as CP1 and CP2 do (`DECISIONS/open-CP2-requests.md` §5). When `dev facts` covers checkpoint attempts, the line numbers in the protected `ANSWERS.toml` files and the goals in the `EXPLAIN.md` files should be checked against generated data.

## 6. Where the paths place CP3-M (integrator, or an owner ruling)

Added by the master fixer, 2026-12-02. **Evidence.** CURRICULUM §4.8 (the CP3-M row, "After 33") and the AUTHORING §4 course diagram ("CP3-M after 33") place the checkpoint after chapter 33. `site/paths.json` puts the CP3-M step after chapters 30 to 36 on `math` and `math-express`, and the CP3-S step after chapters 20 to 26 on `software`. No ruling in `DECISIONS/` covers either placement. The CP3-M README states what `paths.json` does ("The paths place it after chapter 36 … you may take it as soon as you finish chapter 33"); the CP3-S README says "after chapter 23". The grader's CP3-M policy stops at chapter 33 either way (`wlog`, 34-03, is refused with "not available yet at CP3-M").

**Request.** Either move the two checkpoint steps in `site/paths.json` to sit after chapters 33 and 23 (splitting the chapter step), or record a ruling that branch checkpoints sit at the end of their branch and update CURRICULUM §4.8 and the AUTHORING diagram. Then make the CP3-S and CP3-M READMEs say the same thing (restore: the sentence "The paths place it after chapter 36, before the blueprint capstone" in `math/checkpoints/CP3M-after-33/README.md`).

## 7. States task 2 refuses every library name (ruling requested)

Added by the master fixer, 2026-12-02. **Evidence.** `states/2-the-factor-that-had-to-be-even/check.toml` has `search = false`. AUTHORING §4 and §7.8 ask a math item that forbids a library result to do so by absence (its imports). Here that is impossible: `Nat.two_dvd_mul_add_one` and `Nat.even_mul_succ_self` exist under every import that brings `ring` or `interval_cases` (a `forbid_constants` spike with `Mathlib.Tactic.IntervalCases` was refused as "present under this item's imports", `AUDIT-LOG/CP3M.md`, build entry, Deviations). Refusing a short list with `constructs_deny` would leave other names (`Even.mul_right`, `Nat.even_mul_self_pred`, …) open.

**What the checkpoint does now.** The task README says that this proof may not name a library lemma, that the refusal covers names the lessons taught, and what the grader's message means for those (§8).

**Request.** A ruling that a states task may refuse library names with `search = false` when the result it proves is present under every usable import, or a different mechanism.

## 8. Two engine messages that mislead in CP3-M (engine owner)

Added by the master fixer, 2026-12-02. Reproduced on a scratch copy of `EvenFix.lean` (`.prove-out/scratch/cp3m-fix/course`):

(a) With `search = false`, `exact dvd_mul_of_dvd_left (by omega) (n + 1)` gets "policy: `dvd_mul_of_dvd_left` is a real library name, but it is not introduced in the course yet, so it cannot be used here". Lesson 30-02 teaches that name, and the checkpoint's classify answer 2 gives it; `Dvd.dvd.mul_left` gets the same message. The refusal is the item's rule, not the course's schedule. `constructs_deny_reason` attaches only to "is not allowed in this exercise" lines (`Grade/Policy.lean`, line 394), so the item cannot word it. Request: when `search = false`, say "this exercise refuses library names (see its task text)", or let `constructs_deny_reason` (or a new `search_reason`) follow this message too.

(b) `rw [show n + 1 = 1 + n by ring]` gets "policy: `by ring` is not part of the course yet, so it cannot be used here (construct `byTactic'`)", although `by` and `ring` are both allowed; the same identity stated with `have e : … := by ring` and `rw [e]` passes. Request: name the construct the learner wrote ("the term form `show T by tac` is not introduced yet; state it with `have`"). The states task 2 README says this in the meantime (restore: its sentence "To rewrite with an equation, … the grader names it `by ring`." once the message changes, and the sentence about the grader's message in (a)).

## 9. The README's time estimate is typed (site owner)

Added by the master fixer, 2026-12-02. CURRICULUM §4.8 asks for a checkpoint README's time estimate to be generated. Every part now has `minutes` front matter, so the page's generated figure covers the whole checkpoint (10 + 30 + 12 + 12 + 20 + 55 + 30 = 169 minutes); the README's front matter (`minutes: 190`) and its Time section are typed, and add the reading of the README and the task texts. CP2 and CP3-S do the same. Request: a `{{time}}`-style macro for a set's generated sum (the chapter macro is `{{time NN lens}}`, `site/build.mjs` line 1427), so the README can quote the generated figure.

## Site owner, 2026-12-02 (branch round): resolution

§2 landed: a part without a front-matter `id` takes its set folder's scope (`CP3M-after-33` gives `CP3M`), as `Common.setScope?` spells it. `review/REVIEW.md` lost its `id:` line; its `tier`, `minutes` and `lesson` stay, because the page's generated time reads the review's minutes (CP3-S's review has the same front matter). The README title now reads "Checkpoint 3, Mathematics: after chapter 33", as CP3-S's does.

## Integrator, branch fixes (2026-12-02)

§3 (`^`) resolved: `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). The CP3-M README and the spec and twin READMEs no longer say that `^` is refused. §1: the CI `math` job runs `./prove check --checkpoint 3M --reference` (and `--twin`) and the CP3-M attacks (`gate-attacks.mjs` now reads `math/solutions/checkpoints/CP3M-*/spec[/twin]`). §7: ruled in `DECISIONS/0007-owner-rulings-branches.md` #3 (a states task may set `search = false` when the result exists under every usable import, and its text says so). Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

Engine owner, branch fixes: §4 (kinds) resolved: the CP3-M attempt sidecar is `expect = "error linarith-failed"` and passes.

## CP3-M fixer, branch fixes (2026-12-02): §6 and §9 resolved

§6: `site/paths.json` now splits the branch chapter steps at the checkpoint: on `software`, chapters 20 to 23 (with 23-00, without 22-05), then CP3-S, then 24 to 26 (with 26-00); on `math` and `math-express`, chapters 30 to 33, then CP3-M, then 34 to 36 (with 35-00 and 36-00). The expanded lists are unchanged (the engine and `site/lib/paths.mjs` already placed a checkpoint after the last lesson of its `after` chapter): every path's step list, before and after, compared equal. CURRICULUM §4.8 and the AUTHORING diagram already said after 23 and after 33, so no ruling was needed; AUTHORING §4.2's paths paragraph now says that a checkpoint step follows the chapter step ending at its `after` chapter. The CP3-M README says "The paths place it after chapter 33, before chapter 34."

§9: `{{time CPn}}` (`site/lib/md.mjs`, `checkpointTime` in `site/build.mjs`) renders a checkpoint's generated time, the sum of its parts' `minutes` as its page shows it; a part without `minutes` fails the build where the macro is used. A checkpoint README with `minutes` in its front matter now fails the build, so the page shows one time. The CP1, CP2, CP3-S and CP3-M READMEs lost their typed totals (130, 170, 185, 190) and quote `{{time CPn}}`; the CP1 review and the CP2 transfer, classify, review and paper parts gained `minutes` front matter with the figures their READMEs already gave (15; 10, 25, 20, 30). Pages: CP1 2 h 10 min, CP2 2 h 30 min, CP3-S 3 h 5 min, CP3-M 2 h 49 min. AUTHORING §3.2 and `site/README.md` document the form.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §3 done (`^` row), §4 done, §8 (b) done (`show T by tac`). Deferred, later: §5 (checkpoint attempts in `generated/states/`; reason: the EXPLAIN files read `./prove goals` with a dated note, and the site side needs the facts too; it goes with CP4's states task when its builder files it); §8 (a) (a `search_reason` for the library-name refusal; reason: wording, the README explains it).
