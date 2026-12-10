<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35 `names_used` should require an applied occurrence

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: recorded as a known gap of 35-02-ex1. Recorded 2026-12-02 by the chapter 35 fixer (round 1).

## Evidence

`math/chapters/35-limits/exercises/02-ex1-assemble-a-limit/check.toml` sets `names_used = { four_plus_tendsTo = ["tendsTo_add", "tendsTo_const_mul"] }`, so that the Warm-up assembles the limit from the laws instead of writing a fresh ε–N proof. A reviewer passed it with a fresh ε–N proof plus two unused lines, `have _u := @tendsTo_add` and `have _v := @tendsTo_const_mul`: the names occur in the learner's part, so the check is met. `forbid_local` on `recip_tendsTo_zero` cannot close the gap, because the assembled proof feeds `recip_tendsTo_zero` to the scalar law as an argument.

## What the chapter does now

Nothing changes in the item; the gap is recorded in `AUDIT-LOG/35.md` (fixer round 1).

## Request

`names_used` counts a name only when it occurs in the elaborated proof term of the theorem after dead `have`/`let` bindings are removed (the same pruning `hypotheses = "all-used"` already applies, AUTHORING §7.8), so an unused `have _u := @tendsTo_add` does not satisfy it.

## Round 2 (2026-12-02, chapter 35 fixer): 35-05-ex2, and alternatives

**Evidence.** `35-05-ex2` sets `names_used = { climb_sup = ["tendsto_atTop_ciSup"] }` (now `rise_sup`). The arbiter passed it without monotone convergence: an unused `have _u := @tendsto_atTop_ciSup ℝ ℕ` satisfied `names_used`, and `ge_antisymm`, `ciSup_le_iff` and `le_ciSup_of_le` routed around the denied names. An honest proof through `tendsto_atTop_isLUB` (with `isLUB_ciSup`) is refused, because `names_used` takes no alternatives: "`rise_sup` must use `tendsto_atTop_ciSup` in your part of its proof".

**What the chapter does now.** The deny list adds `ge_antisymm`, `le_antisymm_iff`, `ciSup_le'`, `ciSup_le_iff`, `le_ciSup_of_le`, `le_of_tendsto`, `le_of_tendsto'`, `ge_of_tendsto`, `ge_of_tendsto'`, `csSup_le`, `le_csSup`, `csSup_le_iff`; the attack (unused `have` plus `ge_antisymm`, `le_of_tendsto'`, `ciSup_le_iff`) is refused on a scratch copy. The README says that the card's theorem is required. The unused-`have` gap itself remains.

**Request (in addition to the applied-occurrence request above).** Let `names_used` accept alternatives, for example `names_used = { rise_sup = [["tendsto_atTop_ciSup", "tendsto_atTop_isLUB"]] }` (an inner list means "one of these"), so that an honest second route is not refused.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Resolved 2026-12-08**: `names_used` counts a name only when it is in the elaborated proof after dead `have`/`let` bindings are removed (rows 291, 292), and an inner list gives alternatives: `names_used = { rise_sup = [["tendsto_atTop_ciSup", "tendsto_atTop_isLUB"]] }` is met by either (`CheckConfig.namesUsed`, `Grade.skillProblems`). Every one of the 46 items that set `names_used` or `constructs_deny_by_name` still passes `--reference`.
- Restore step (chapter 35): 35-05-ex2 may take the alternative list and drop the deny names that only closed the unused-`have` route; rerun `--reference` and the recorded attacks.
