<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10-01 Lesson 10-01 (`simp` is `rw` in a loop): requests and workarounds

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); chapter requests §2 and §5 resolved 2026-12-01 by the chapter 10 fixer (round 3, below); no open request. Not blocking: §1 is resolved and the build reports no 10-01 error. Recorded 2026-12-01 by the 10-01 lesson builder.

## 1. `@[simp]` cannot be written in lesson front matter

**Evidence.** `constructs: [@[simp], …]` and `constructs: ["@[simp]", …]` both fail. `node site/build.mjs`: "flow list for "constructs" may hold only scalars" (`site/lib/md.mjs` rejects any `[` or `]` inside a list item, quoted or not), after which the whole front matter is lost. `./prove dev gen`: "front matter does not parse" (`tools/Common/FrontMatter.lean`, `scalar` refuses a value starting with `@`). Lesson 10-03 has the same problem with `@[grind]`.

**What the lesson does now.** `constructs` lists the eight library constants and leaves out `@[simp]`. The build reports one error: "constructs [...] differs from the schedule in chapter.json [@[simp], ...]", and `./prove dev gen` the matching problem line.

**Request.** Let both parsers accept a quoted item containing brackets (`"@[simp]"`), or give attributes a bracket-free construct id (the registry already has `attr-simp`) that front matter and `chapter.json` both use. Then restore `"@[simp]"` (or `attr-simp`) as the first item of 10-01's `constructs`.

## 2. Library names in prose wait on construct rows

**Evidence.** `{{name Nat.gcd}}` fails the build ("unknown constant in {{name Nat.gcd}}"): `generated/schedule.constructs.json` has no 10-01 constant rows yet (`open-10-integrator-requests.md` §1), and `List.length_append` and `List.append_nil` wait on chapter 07's rows.

**What the lesson does now.** Registered names use `{{name …}}` (`Nat.add_zero`). The others are code spans. Restore table, once the rows land, in `lessons/01-simp-is-rw-in-a-loop.md` prose (not inside fences, `#check` cards or two-handed code):

| Code span now | Becomes |
|---|---|
| `` `Nat.gcd` is the greatest common divisor `` (two-handed math) | `{{name Nat.gcd}}` |
| `` `List.length_singleton` `` (two-handed code, "never used") | `{{name List.length_singleton}}` |
| `` `List.length_nil` ``, `` `List.append_nil` `` (read-the-error bullet 4) | `{{name …}}` each |
| `` `Nat.dvd_mul_right` `` ("`simp` is not a search") | `{{name Nat.dvd_mul_right}}` |

## 3. Demos this lesson added (please add to the chapter's demo inventory)

- `demos/SimpOnlyAddZero.lean` + `.check.toml` (`expect = "unsolved"`). The lead's brief said the fix for `demos/SimpOnlyMissing.lean` is "add `List.length_nil`". On the pin that is not enough: `simp only [List.length_append, List.length_nil]` leaves `xs.length + ys.length + 0 = xs.length + ys.length` (generated `out/10-automation/demos/SimpOnlyAddZero.txt`). The two fixes that close it (`… , Nat.add_zero]` and `simp only [List.append_nil, List.length_append]`) are theorems in the same file. The read-the-error and 10-01-st use this.
- `demos/SimpShrink.lean`: pasting the retry-log `simp?` suggestion back triggers Lean's `linter.unusedSimpArgs` warning naming `Nat.add_left_cancel_iff`, pinned with `#guard_msgs`. The lesson quotes it as the motivation for shrinking. 10-04's builder may want it too.
- `demos/SimpUnfoldsListed.lean`: bare `simp` on `totalWait [d] = d` makes no progress (pinned); `simp [totalWait]` closes it. Evidence for "your definition is not in the simp set unless listed", which the exercises rely on.

## 4. Engine wording: a denied tactic is reported as "not available yet"

**Evidence.** 10-01-ex1 sets `tactics_deny = ["simp", "simp?", "simp_all"]`. On a scratch copy, `simp [totalWait]` in a GAP reports "policy: this form of `simp [totalWait]` is not available yet", while `simp? [totalWait]` reports "`simp? [totalWait]` is not allowed in this exercise". `simp` is introduced in 10-01, so "not available yet" misleads.

**What the item does now.** The README says plainly that a bare `simp`, `simp?` and `simp_all` are turned off.

**Request (engine owner).** When the refused registry entry is in `tactics_deny`, use the "not allowed in this exercise" wording for the bare `simp` entry too.

## 5. Choices recorded for the integrator pass

- Core items use `induction xs` (or `k`) followed by `case nil =>` / `case cons x xs ih =>` (or `case zero` / `case succ k ih`), not `induction … with | nil | cons`, so the reference solutions pass the 10-01 policy today: the `with` form resolves `List.nil`/`List.cons` (`Nat.zero`/`Nat.succ`), whose rows are pending (`open-10-integrator-requests.md` §2). `case` is introduced in 05-04, plain `induction` is accepted at 10-01. The supplied working proofs use the same form, so learners copy a shape that passes.
- 10-01-ex2m supplies `@[simp] theorem two_mul_succ (k : Nat) : 2 * (k + 1) = 2 * k + 2` outside the GAPs: the default simp set does not multiply out `2 * (k + 1)`, and writing that arithmetic inside a GAP needs `+` (`«term_+_»`, pending). With the tagged lemma, the GAP is `simp [ih]`.
- `ANSWERS.toml` (10-01-st): the engine refuses a `lesson` field ("`….lesson` is not a field of an answer"), so the protected copy has `answer` lists only. `./prove check 10-01-st --reference` reports the starter; the item was walked by copying answers onto a scratch copy.
- New local tags: none. Figure IDs: none beyond I25 and I1000 (already registered).

## 6. Fixer round 1 (2026-12-01)

- **§1 applied with the bracket-free id.** Front matter and `chapter.json` list `attr-simp` (the registry id of `@[simp]`) first in 10-01's `constructs`. `node site/build.mjs` and `./prove dev gen --check` show no chapter 10 error. `node scripts/ci/split-check.mjs` still reports 10-01 as disagreeing with `generated/schedule.constructs.json`: the schedule row says `@[simp]` and does not list the eight 10-01 constants (`open-10-integrator-requests.md` §1, §8).
- **§5 still open.** The 10-01 Core items keep `induction xs` with `case nil`/`case cons`. When `List.nil`, `List.cons`, `Nat.zero` and `Nat.succ` are registered (`open-10-integrator-requests.md` §2), switch 10-01-ex2 and 10-01-ex2m (starter, solution, HINTS hint 3) to `induction … with | nil => … | cons x xs ih => …`, rerun the learner walk, and drop this note.
- **New demos** (all pinned with `#guard_msgs` unless a sidecar says otherwise): `SimpNumerals` (numerals and the final same-value check), `SimpUnusedTrace` (the trace that explains the unused `Nat.add_left_cancel_iff`), `SimpOnlyFront` and `SimpOnlyFrontNil` (sidecars `expect = "unsolved"`, the new 10-01-st goals); `SimpNoProgress` gained the commutativity example; `examples/GcdZero.lean` gained `#eval Nat.gcd 0 0` (anchor `z0`); `examples/RetryLog.lean` gained the two commits' goals for the lab.

## Integrator resolution (2026-12-01)

- **§1: resolved.** The registry key `@[simp]` is respelled `attr-simp` in the registry and the schedule; 10-01's row equals its `chapter.json` and front matter.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§4:** **Resolved** with open-03-03-decide-deny-message: a form whose entry is denied reads "not allowed in this exercise".

## Chapter fixer round 3 (2026-12-01): resolved

- **§2: resolved.** The rows landed (integrator resolution of `open-10-integrator-requests.md` §1; `List.append_nil` at 07-02). In `lessons/01-simp-is-rw-in-a-loop.md` the restore table is applied: `{{name Nat.gcd}}` (two-handed math "gcd with zero"), `{{name List.length_singleton}}` ("never used"), `{{name List.length_nil}}` and `{{name List.append_nil}}` (read-the-error bullet 4), `{{name Nat.dvd_mul_right}}` ("`simp` is not a search"). `node site/build.mjs`: 0 errors; each renders as a reference link on the built page.
- **§5: resolved, note dropped.** 10-01-ex2 and 10-01-ex2m (starter, solution) and HINTS hint 3 of both use `induction xs with | nil => … | cons x xs ih => …` and `induction k with | zero => … | succ k ih => …`. Walk on a scratch copy (`AUDIT-LOG/10.md`, fixer round 3): both references pass "tactics within the 10-01 policy"; the old `case` form still passes; the `totalWait` proof copied unchanged into `tries_append` fails with `omega`'s constraints; `tries_snoc` with bare `simp` leaves goals; the ex2m step without `ih` leaves goals; a GAP marker left is reported by name.
