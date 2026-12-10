<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12-04 Vocabulary and vacuity-guard findings from lesson 12-04

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); §3 resolved 2026-12-01 by the owner (DECISIONS/0006 #14); otherwise open question (engine owner). Not blocking: every 12-04 item ships with the workaround below and passes `./prove dev vacuity`. Recorded 2026-12-01 by the 12-04 lesson builder.

## 1. Check 11's logical core admits `Dvd.dvd`

**Evidence.** `tools/Grade/Vocabulary.lean`, `logicalCore`, lists ``Dvd.dvd`` beside the arithmetic classes. On a scratch copy, `12-04-ex2m` (define "divides" without `∣`) with the learner body `a ∣ b` and `vocabulary = []` passed check 11; the only failure was the construct policy refusing `Nat.dvd_zero` in a proof the learner can write differently. AUTHORING §5.1 kind 5 and the 12-04 brief expect an empty vocabulary to refuse `∣`.

**What the chapter does now.** `12-04-ex2m/check.toml` sets `constructs_deny = ["dvd"]`, so `a ∣ b` anywhere in the learner's regions fails with "`a ∣ b` (`dvd`) is not allowed in this exercise". `Dvd.dvd a b` written as a name is refused by the construct policy (not introduced), and `Nat.dvd` does not exist. Verified on a scratch copy.

**Request.** Either drop `Dvd.dvd` from `logicalCore` (it is a relation an item may want to forbid, not an arithmetic class), or add a key that removes a core name from one item's vocabulary.

## 2. `vocabulary = []` is reported as missing

**Evidence.** `./prove dev gen --check`: "an item with `learner_defs` or `learner_statements` needs `vocabulary`" for `vocabulary = []`, although an empty list ("the logical core only") is the intended setting for `12-04-ex1` and `12-04-ex2m`. The same message appears for the chapter 12 gate and twin.

**What the chapter does now.** Both items set `vocabulary = ["Nat"]`, a type their statements mention anyway (allowed through the signature), so nothing extra is admitted.

**Request.** Accept an explicit empty list; report only a missing key.

## 3. The "inlines a copy" probe cannot fail for a pure-arithmetic implementation

**Evidence.** With the brief's `roundToTen n := (n + 5) / 10 * 10`, `./prove dev vacuity 12-04-ex1` reported "inlines a copy of the implementation: NOT CAUGHT (check 11 must fail)": the copy uses only `+`, `/`, `*` and numerals, all in the logical core, so no vocabulary can refuse it. `scripts/ci/check-all.sh` runs `dev vacuity --all`, so the item would fail CI.

**What the chapter does now.** `roundToTen` is written with an `if` on the last digit (`if n % 10 < 5 then n - n % 10 else n - n % 10 + 10`), which computes the same function; `ite` is outside the core, so the probe is caught. The hand mutants keep the brief's arithmetic forms, and the item gains systematic mutants (12 tried, all killed by the reference statement). A learner can still type an arithmetic re-implementation such as `∀ n, f n = (n + 5) / 10 * 10` and pass; the lesson says that a statement copying the code inherits its bugs. `12-04-ex2` is caught only because its copy uses `Prod.mk`; `∀ s, (f s).1 = s / 60 ∧ (f s).2 = s % 60` passes there.

**Request.** Decide whether the probe should accept a policy failure as "caught", or whether pure-arithmetic implementations are exempt from it (with the item README saying so).

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #14).** A policy failure never counts as catching the copy. When the implementation's body uses only the logical core of check 11, the probe is reported as not applicable, and the item README says that a statement which recomputes the function passes the grader and inherits its bugs (AUTHORING §7.10, amended). The engine owner implements the report; 12-04-ex1 may then return to the brief's `roundToTen n := (n + 5) / 10 * 10`.

## 4. Construct rows

`12-04-ex1` (`%`), `12-04-ex2` (`*`) and `12-04-ex2m` (`*`) are refused only by the rows `open-12-requests.md` §1 asks for; each is otherwise met on `--reference` (mutation: "4 written by hand, 12 systematic" and "4 written by hand, 4 systematic"; every kill proved).

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved by a key.** `vocabulary_deny = ["Dvd.dvd"]` removes logical-core names for one item (check 11); the core itself keeps `Dvd.dvd`, so no other item changes. 12-04-ex2m can replace its `constructs_deny` with it.
- **§2:** **Resolved.** An explicit `vocabulary = []` is accepted ("the logical core only"); only a missing key is reported.
- **§3 (owner ruling 0006 #14, engine applied):** `./prove dev vacuity` reports "inlines a copy of the implementation: not applicable (the implementation uses only the logical core of check 11, …)" when a copy passes check 11 even with an empty vocabulary, and counts only a check-11 failure as catching a copy (selftest row 226). 12-04-ex1 may return to `roundToTen n := (n + 5) / 10 * 10`; its README needs the sentence of AUTHORING §7.10.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
