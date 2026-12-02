<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01 Construct rows chapter 01 needs: arithmetic, comparisons, literals, `=`, `==`, term `rfl`

Status: resolved 2026-12-01 (integrator: rows; chapter 01 fixer round 3: round-2 swaps undone, "Round 2 restore applied", below). Before: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); engine half (registry entries and demos) resolved 2026-12-01 by the engine owner (below); otherwise open question (integrator: schedule rows in `generated/schedule.constructs.json` and the matching `constructs` lists in `chapters/01-values-types-functions/chapter.json`, in one change; engine owner: registry demo regions in `tools/registry/core/Constructs.lean`). **Blocking** for two items, `01-03-ex2` and `01-03-ex2m`; every other chapter 01 item is designed to need none of these rows. Recorded 2026-11-30 by the chapter 01 lead.

## Evidence

A policy spike on a scratch copy of the course (`./prove --root <scratch> check 01-LL-ex9 --reference`, one candidate reference line per GAP) refused, at lessons 01-02, 01-03 and 01-05:

```text
policy: `1 + 2` is not part of the course yet, so it cannot be used here (construct `«term_+_»`)
policy: `2 * 3` is not part of the course yet, so it cannot be used here (construct `«term_*_»`)
policy: `-3` is not part of the course yet, so it cannot be used here (construct `«term-_»`)
policy: `7 % 2` is not part of the course yet, so it cannot be used here (construct `«term_%_»`)
policy: `1 < 2` is not part of the course yet, so it cannot be used here (construct `«term_<_»`)
policy: `1 ≤ 2` is not part of the course yet, so it cannot be used here (construct `«term_≤_»`)
policy: `2 > 1` is not part of the course yet, so it cannot be used here (construct `«term_>_»`)
policy: `2 ≥ 1` is not part of the course yet, so it cannot be used here (construct `«term_≥_»`)
policy: `1 == 1` (`beq`) is not available yet at lesson 01-05: it is introduced in 03-01
policy: `1 != 2` is not part of the course yet, so it cannot be used here (construct `«term_!=_»`)
policy: `true && false` is not part of the course yet, so it cannot be used here (construct `«term_&&_»`)
policy: `true || false` is not part of the course yet, so it cannot be used here (construct `«term_||_»`)
policy: `!true` is not part of the course yet, so it cannot be used here (construct `term!_`)
policy: `Bool.true` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced
policy: `"a"` is not part of the course yet, so it cannot be used here (construct `str`)
policy: `"a" ++ "b"` is not part of the course yet, so it cannot be used here (construct `«term_++_»`)
policy: `rfl` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced
```

The same spike passed `by rfl` and `by decide` at 01-05, `(α := Nat)` and `@f` at 01-04, `if … then … else`, `fun` and application at 01-03, and `/` and binary `-` at 01-02. The schedule's 01-02 cell already says "`Nat`, `Int`, `Bool`, `String` literals", so string and Boolean literals were meant to arrive there; no row anywhere schedules `+`, `*`, `<` or `≤` (also `DECISIONS/open-05-integrator-requests.md` §1 and `DECISIONS/open-04-integrator-requests.md` §7).

## What the chapter does now

Every exercise except `01-03-ex2` (a quota check that compares before it subtracts) and `01-03-ex2m` (the closed form n(n + 1)/2) is built so that the learner writes only numerals, applications of supplied functions, `fun`, `if` on a supplied `Bool`, `(α := …)`, `@f`, `by rfl` and `by decide`. Those two items are written as designed; their AUDIT-LOG entries record the check 12 findings above as the only failures of `--reference`, with a restore line. Examples and demos use the operators freely (check 12 does not police them). Lessons gloss each operator at first use with its reading.

## Request

Add these rows (core package). Each is a first meeting; a later lesson that explains the construct in depth keeps its own row.

| Construct | Syntax kind or constant | Introducing lessons | Reading | Plain meaning |
|---|---|---|---|---|
| `+` | `«term_+_»` | 01-01, 01-00 | plus | addition |
| `*` | `«term_*_»` | 01-01, 01-00 | times | multiplication |
| `-x` | `«term-_»` | 01-02, 01-00 | minus, negative | negation; on `Int` |
| `%` | `«term_%_»` | 01-02, 01-00 | mod | the remainder of `/` |
| `<`, `≤`, `>`, `≥` | `«term_<_»`, `«term_≤_»`, `«term_>_»`, `«term_≥_»` | 01-02, 01-00 | less than, at most (`\le`), greater than, at least (`\ge`) | comparisons |
| `"…"` | `str` | 01-02, 01-00 | | a `String` literal |
| `true`, `false` | `Bool.true`, `Bool.false` | 01-02, 01-00 | | the two `Bool` values |
| `&&`, `\|\|`, `!` | `«term_&&_»`, `«term_\|\|_»`, `term!_` | 01-02, 01-00 | and, or, not (on `Bool`) | Boolean operations |
| `!=` | `«term_!=_»` | 01-02, 01-00 | is not equal to (as a `Bool`) | |
| `++` | `«term_++_»` (02-02 has it for lists) | add 01-02, 01-00 | append | joins two strings |
| `=` | `«term_=_»` (03-01 has it) | add 01-05, 01-00 | equals | first meeting: "read `:` here as *has type*; chapter 03 explains why an equation is a type" (the 01-05 schedule text) |
| `==` | `«term_==_»` (03-01 has it) | add 01-05, 01-00 | | first meeting in `#guard`; M4 is previewed in 01-05 and placed in 03-01 |
| `rfl` | constant `rfl` | 01-05, 01-00 | | the term form of the `rfl` tactic the same lessons introduce; chapter 02's README assumes `example … := rfl` |

`^` is not needed. Once the rows land, the chapter 01 builders rerun `./prove check 01-03-ex2 --reference` and `01-03-ex2m`, and the 00-02 and 00-03 READMEs can name 01-02 as the lesson that introduces negative numbers (`DECISIONS/open-00-requests.md` §7).

## Engine half, resolved (engine owner, 2026-12-01)

Every row of the table above is registered in `tools/registry/constructs.core.json` with a demo region in `tools/registry/core/Constructs.lean` that `./prove dev constructs` checks on the pin: `+` (`plus`), `*` (`times`), `-x` (`neg`), `%` (`mod`), `<` `≤` `>` `≥` (`lt`, `le`, `gt`, `ge`), `"…"` (`str-lit`, kind `str`), `true` and `false` (`Bool.true`, `Bool.false`), `&&` `||` `!` (`band`, `bor`, `bnot`), `!=` (`bne`), and the term `rfl` (`rfl-term`, constant `rfl`); `++`, `=` and `==` were already registered. The registry key of each entry is the token in the first column of the table (for example `-x`, `"…"`, `true`), which is what the schedule row must list.

`dev constructs` now accepts an entry whose key is in no schedule row yet: it prints "registered, waiting for a schedule row" and leaves the entry out of `generated/constructs.core.json`, so the policy keeps refusing it until the integrator adds the rows (this file's integrator half). After adding them, run `./prove dev constructs` and re-run `./prove check 01-03-ex2 --reference` and `01-03-ex2m`.

## Round 1 arbiter (2026-12-01, chapter 01 fixer)

Still **blocking**, for `01-03-ex2`, `01-03-ex2m` and for chapter 01's definition of done (§16.2). The engine half is done; only the integrator half is missing: the rows of the table above in `generated/schedule.constructs.json` and the matching `constructs` lists in `chapters/01-values-types-functions/chapter.json`, in one change, including `true` and `false` at 01-02 (a learner reaches for them in `if … then false else true`). Then `./prove dev constructs`.

Evidence, from the repository as it stands:

```text
$ ./prove check 01-03-ex2 --reference
  policy: `cost ≤ remaining` is not part of the course yet, so it cannot be used here (construct `«term_≤_»`) (line 16, QuotaFix.canCharge)
$ ./prove check 01-03-ex2m --reference
  policy: `n * (n + 1)` is not part of the course yet, so it cannot be used here (construct `«term_*_»`) (line 20, TriangleForm.triangle)
```

The fixer simulated the rows on a scratch copy (`+`, `*` at 01-01; `-x`, `%`, `<`, `≤`, `>`, `≥`, `"…"`, `true`, `false`, `&&`, `||`, `!`, `!=`, `++` at 01-02; `=`, `==`, `rfl` at 01-05, in both files, then `./prove --root <scratch> dev constructs`). On that copy every chapter 01 reference passes, `01-03-ex2` and `01-03-ex2m` included, and the copy-the-expression denials of round 1 still hold (`constructs_deny` in `00-ex1`, `01-ex1`, `01-ex2`, `02-ex1`, `02-ex2`; `app` in `03-ex2m`, so `sumTo n` is refused: "policy: `sumTo n` (`app`) is not allowed in this exercise"). The chapter files are written for that final state: the READMEs and 01-03 PRACTICE no longer mention a pending change.

One more thing for the integrator. Fourteen of these rows land on 01-02, whose schedule row already holds eight items and fails the cap of six (`open-01-02-construct-count.md`). Either the lint counts only syntax that the registry marks `counts: true` and the operator rows are marked otherwise, or the rows are spread (for example `+`, `*`, `-x`, `%` at 01-01, the comparisons at 01-02, the literals and Boolean operators at 01-03). Pick one in the same change, so that 01-02 does not gain a second lint error.

After the rows land: rerun `./prove check 01-03-ex2 --reference` and `./prove check 01-03-ex2m --reference` (both must print "goal met: pass"), and strike the restore row in `AUDIT-LOG/01.md`.

## Round 2 (2026-12-01, chapter 01 fixer)

Still **blocking** for chapter 01's definition of done (§16.2): the engine half is done, and **the integrator half is the remaining blocker**. Re-verified today, before any change:

```text
$ ./prove check 01-03-ex2 --reference
  policy: `cost ≤ remaining` is not part of the course yet, so it cannot be used here (construct `«term_≤_»`) (line 16, QuotaFix.canCharge)
$ ./prove check 01-03-ex2m --reference
  policy: `n * (n + 1)` is not part of the course yet, so it cannot be used here (construct `«term_*_»`) (line 20, TriangleForm.triangle)
```

**Proposals now in `chapter.json` and front matter (§4.3, §16.1).** In one change, the chapter added these registry keys to the `constructs` of `chapters/01-values-types-functions/chapter.json` and to the matching lesson front matter: `+`, `*` at 01-01 and 01-00; `<`, `≤`, `≥`, `true`, `false`, `-x` at 01-02 and 01-00. `node scripts/ci/split-check.mjs` now reports that 01-00, 01-01 and 01-02 (and 01-06, see `open-01-construct-schedule-round2.md`) disagree with `generated/schedule.constructs.json`: that is the proposal waiting for promotion. Promotion means copying the same items into the schedule rows (a new 01-00 row, see `open-01-integrator-requests.md` §7), then `./prove dev constructs`.

**Temporary swap, so that no README promises an unreachable "Done when".**

- `01-03-ex2`: the comparison is supplied outside the GAPs as `atMost (a b : Nat) : Bool := a ≤ b`; `canCharge` is `atMost cost remaining` and `charge` an `if` on it. `./prove check 01-03-ex2 --reference` → "goal met: pass".
- `01-03-ex2m`: `mul a b := a * b` and `next n := n + 1` are supplied, `sumTo` moved below `triangle` (so `sumTo n` in the GAP is an unknown identifier), and `constructs_deny = ["app"]` dropped; the reference is `mul n (next n) / 2`. `./prove check 01-03-ex2m --reference` → "goal met: pass".

The restore rows in `AUDIT-LOG/01.md` say how to undo both once the rows land. The rest of the round-1 request (`%`, `>`, `"…"`, `&&`, `||`, `!`, `!=`, `++` at 01-02; `=`, `==`, `rfl` at 01-05) is unchanged; the chapter proposed only the rows its items and lessons use today.

## Integrator resolution (2026-12-01)

**Integrator half resolved.** Scheduled (core): `+`, `*` at 01-01; `-x`, `%`, `<`, `≤`, `>`, `≥`, `true`, `false` and string literals at 01-02; `=`, `==` and the term `rfl` at 01-05; each also at 01-00 (the union row). Not scheduled: `&&`, `||`, `!` go to 02-01, where they are first glossed (02-00 on the fast lane); `!=` and string `++` have no lesson that teaches them and no reference that needs them, so `!=` stays "waiting for a schedule row" and `++` keeps its 02-02 row. The string-literal registry key is respelled `string literal` (a key `"…"` cannot be written in front matter by either reader).

To keep 01-02 within six counted constructs (`open-01-construct-schedule-round2.md` item 6), the registry counts families once: `≤`, `>`, `≥` count with `<`, and `-x` and `string literal` count with their types (`counts: false`). 01-02 then counts `#check`, `(e : T)`, `/`, `%`, `-`, `<`.

Verified on the real tree: `./prove check 01-03-ex2 --reference` and `01-03-ex2m --reference` pass, as does `./prove check chapters/01-values-types-functions --reference` (0 not met). The chapter may now restore the round-2 swaps in `AUDIT-LOG/01.md` (the supplied `atMost`, `mul`, `next`). Rows land in `generated/schedule.constructs.json`, the lesson's `constructs` in `chapter.json` and the lesson's front matter in one change; `./prove dev constructs` regenerated `generated/constructs.core.json`, and `node scripts/ci/split-check.mjs` reports "all data files agree". The engine owner added the registry entries for the new constants and kinds in the same round.

## Round 2 restore applied (2026-12-01, chapter 01 fixer, round 3)

**Resolved.** The temporary swaps of round 2 are undone, starter and solution together:

- `01-03-ex2`: `atMost` is gone from `QuotaFix.lean`; the reference `canCharge` is `cost ≤ remaining`. README steps, hints 2 and 3, `EXPLAIN.md`, the `check.toml` comment and 01-03 PRACTICE say "a comparison such as `a ≤ b` can be the whole body" again.
- `01-03-ex2m`: `mul` and `next` are gone; `sumTo` is back above `triangle`; the reference is `n * (n + 1) / 2`; `constructs_deny = ["app"]` is back, with the new `constructs_deny_reason` (`open-01-engine-messages.md` §6.1). README, hints 1 to 3, `EXPLAIN.md` and 01-03 PRACTICE name `*`, `+` and `/`; 01-05's COMMIT text no longer quotes the `mul` form.

Verdicts on the real tree:

```text
$ ./prove check 01-03-ex2 --reference
goal met: pass  (no sorry; definitions unchanged; hidden checks pass; constructs within the 01-03 policy)
$ ./prove check 01-03-ex2m --reference
goal met: pass  (no sorry; definitions unchanged; hidden checks pass; constructs within the 01-03 policy)
```

Learner walk on a scratch copy: `sumTo n` in 01-03-ex2m's GAP prints "policy: `sumTo n` (`app`) is not allowed in this exercise: write the closed form with *, + and /; calling sumTo copies the sum instead of the shortcut"; `n * ((n + 1) / 2)` fails three hidden checks; `remaining ≤ cost` and `cost < remaining` fail hidden checks in 01-03-ex2. The restore row in `AUDIT-LOG/01.md` is struck.
