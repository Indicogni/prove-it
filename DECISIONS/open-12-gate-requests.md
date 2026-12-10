<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12-gate Engine and integrator requests from the Gate 12, review and AI-item builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (engine owner: §1, §2, §3; integrator: §4; record only: §5). **Blocking: §2 and §3.** §2 blocks `./prove check 12-gate --reference` and `./prove check 12-gate-twin --reference` (and so `check --all` for both); §3 blocks the review's starter verdict (`./prove check chapters/12-honest-statements` reports it as "not met"); §4 is `open-12-requests.md` §1 again. Recorded 2026-12-01 by the chapter 12 gate builder; round-1 fixer notes at the end.

## 1. The vacuity guard cannot catch an inlined copy of a pure-arithmetic implementation (engine owner)

**Evidence.** `./prove dev vacuity 12-gate` (and on a scratch copy before the workaround below):

```text
12-gate  spec  always true: caught (check 17 must fail)
12-gate  spec  always false: caught (a locked theorem is false for it: `¬PageCount.spec PageCount.pagesNeeded`)
12-gate  spec  mentions the implementation: caught (check 11 must fail)
12-gate  spec  inlines a copy of the implementation: NOT CAUGHT (check 11 must fail)
```

The same line reads NOT CAUGHT for `12-gate-twin` (`roundUpTo7 n := (n + 6) / 7 * 7`), `12-review` (`fee a := a / 20`) and `12-ai2` (`evenUp n := n + n % 2`). Each implementation uses only `+ - * / %` and numerals, which `Grade.logicalCore` always allows, so the copy (`vacuityCopy`, or the learner writing `f n = (n + 9) / 10`) passes check 11. `12-04-ex1` is caught only because `roundToTen` uses `if` (`ite` is not core).

**What the chapter does now.** `gate/check.toml` and `review/check.toml` set `constructs_deny = ["div", "mod"]`, and `gate/twin/check.toml` sets `constructs_deny = ["div"]` (its statement needs `%` for "a multiple of 7"). A learner's `f n = (n + 9) / 10` then fails check 12 ("`(n + 9) / 10` (`div`) is not allowed in this exercise"), and the READMEs say "say what the result must satisfy, not how to compute it". The guard still prints NOT CAUGHT, because it looks for check 11 only, and check 12 is honour-system level locally (AUTHORING §8.6). `12-ai2` keeps no deny: its learner judges the assistant's statement rather than writing one. `vocabulary` lists the arithmetic each statement uses (all of it core), because `dev gen` refuses an empty list.

**Request.** One of: (a) a `vocabulary_deny` key (or `vocabulary = { core = false, … }`) that removes named members of the logical core for an item, so check 11 refuses `HDiv.hDiv` and `HMod.hMod` in `spec`; or (b) the guard counts a check 12 refusal that comes from the item's own `constructs_deny` as caught. (a) keeps the hole closed in the clean grader.

## 2. `--reference` grades the protected `VERDICTS.toml` as if it were the learner's (engine owner, bug)

**Evidence.** `./prove check 12-gate --reference`, and the same on the selftest course:

```text
$ ./prove --root tools/selftest/course check 05-06-ex2 --reference
05-06-ex2  VERDICTS.toml  (pr1, pr2)
goal not met: expected pass, got 6 failed checks
  syntax-lints: `pr1.target` is not a field of a verdict; keep `verdict` and `evidence` only
  syntax-lints: `pr1.lesson` is not a field of a verdict; keep `verdict` and `evidence` only
  hidden-checks: `pr1`: the verdict needs its evidence, the `./prove` command whose output shows it
  …
```

`Prove.checkItem` passes `audit` (the protected file) as `learnerAudit` when `opts.reference` is set, and the protected file's `evidence` is a list of subcommands, not a command.

**What the chapter does now.** The verdicts were walked as a learner on a scratch copy: a learner `VERDICTS.toml` with the right verdicts and commands passes; a wrong verdict, and a right verdict whose command names another pull request's file, each fail with the pull request and its lesson named (AUDIT-LOG/12.md, gate entry).

**Request.** For `--reference`, synthesise the learner file from the protected one (first accepted subcommand plus the `target` path), or skip the comparison and report "reference verdicts present".

## 3. No outcome for a review whose flaw is a surviving mutant (engine owner; spec §7.8)

**Evidence.** `./prove check 12-review` as shipped (both regions `-- @shipped`):

```text
starter state not as expected: expected pass, got 4 failed checks
  mutation: `spec` still accepts a wrong version of `fee`: Waives the fee during the launch promotion; it can never overcharge anyone. (line 18, spec)
  …
```

AUTHORING §7.11 lists "a mutant that survives" among the failures a review's `expect` declares, but the outcome grammar has no such outcome, and a starter with `-- @shipped` regions runs check 17.

**What the chapter does now.** `expect = "pass"`, as the brief asked; the starter verdict is "not as expected" until this lands (the policy line in the output is §4). The report itself is what REVIEW.md sends the learner to read.

**Request.** An outcome such as `survives <spec>` ("the statement is proved for the implementation, and check 17 names at least one survivor"), satisfied by the shipped review.

## 4. Construct rows (integrator)

Each item is built as designed and waits on the rows of `open-12-requests.md` §1. Refusals from `./prove check <ID> --reference`:

| Item | Refusal |
|---|---|
| `12-gate` | `n ≤ 10 * f n` (`«term_≤_»`) in `spec`; `a ≤ bal`, `b ≤ r` in `books_balance`'s `by_cases` |
| `12-gate-twin` | `n ≤ f n` (`«term_≤_»`) in `spec` |
| `12-review` | `20 * f a ≤ a` (`«term_≤_»`) in `spec` |
| `12-ai2` | `f n % 2` (`«term_%_»`) in the shipped `spec` |
| `12-ai3` | `v.balance + amt` (`«term_+_»`) in `depositChecked_valid`'s `by_cases` |

`12-ai1` passes today (`decide` and `unfold` only).

## 5. Gate 12 is one learner file (record)

The brief allowed `gate/FixLedger.lean` beside `gate/PageCount.lean`. A spike with two files and one `check.toml` failed: every learner file is graded with the whole header, so `PageCount.lean` failed "the challenge declares no unique `books_balance`" and `FixLedger.lean` failed the same for `spec_ref` and "the solution has no `def pagesNeeded` to mutate". Part B's fix therefore lives in `PageCount.lean`, in `namespace PageCount.FixLedger`, after the `helpers` region (supplied definitions must come before it, AUTHORING §7.5). The twin does the same (`RoundUpSeven.FixMultiples`). If per-file headers are ever wanted for multi-part gates, that is a new request.

## Round 1 (fixer), 2026-12-01

- §1: the twin now denies `div` and `mod`, as the main gate does, and states "a multiple of 7" as `7 ∣ f n` (vocabulary `Dvd.dvd`, no `HMod.hMod`); a bare `∃ c, f n = 7 * c` is not decidable, so the mutation probe could not evaluate it. `12-04-ex2` now sets `constructs_deny = ["div", "mod"]` (its full statement needs neither; a scratch spec `(f s).1 = s / 60 ∧ (f s).2 = s % 60` is refused with "`s / 60` (`div`) is not allowed in this exercise"). `12-04-ex1` and `12-ai2` accept closed forms on purpose: a formula such as `f n = (n + 5) / 10 * 10` is a different, checkable description of rounding, and 12-04 now says when a closed form is a legitimate full statement and when it is the reference in disguise. "inlines a copy: NOT CAUGHT" stays open for the gate, the twin, the review and `12-ai2` until §1(a) lands.
- §3 is blocking for 12-review's definition of done; `review/check.toml` now says so, and no longer claims the starter meets `expect = "pass"`.
- §5: pull request 1 of the main gate now declares `withdraw_refuses` and proves `overdraft_detected` (a successful withdrawal, then a refused one, exceed the balance); `FixLedger.books_balance` is gone. The fix needs a case split on a refusal that appears in no lesson, demo or exercise. Pull request 3 is now `audit/pr3/CacheShard.lean` (a time to live that must be a whole number of minutes between 90 and 110 seconds; the linter names `hEntries`), so the gate no longer reuses the 12-02 limiter numbers.

## Integrator resolution (2026-12-01)

- **§4: resolved** (`open-12-requests.md` §1). 12-gate, the twin, the review, ai2 and ai3 pass `--reference` on the real tree.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved** as open-12-04-vocabulary §1 (`vocabulary_deny`) and owner ruling 0006 #14: a copy built only from the logical core is reported "not applicable" by `dev vacuity`, never caught by a policy failure (selftest row 226).
- **§2:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221).
- **§3:** **Resolved (blocking).** New outcome `survives <Name>`: no error, no `sorry`, no policy failure, and every failed check is check 17 with at least one "`<Name>` still accepts" line (`Common.Outcome`, `#guard`s; selftest row 227). 12-review: `expect = "survives spec"`.

## Chapter fixer resolution (2026-12-01, round 3)

- **§3, chapter side: resolved.** `chapters/12-honest-statements/review/check.toml` now has `expect = "survives spec"`, and its comment no longer calls the item blocked. `./prove check 12-review`: "starter state: as shipped, as expected (survives spec)"; `--reference`: "goal met"; `./prove check chapters/12-honest-statements` ends "0 not met".

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
