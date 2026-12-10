<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12-01 The vacuity guard's object list, and `--reference` on an answers item

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Not blocking. Chapter side resolved 2026-12-01 by the chapter 12 fixer (round 3): §1's workaround is dropped ("Chapter fixer resolution", below). Recorded 2026-12-01 by the 12-01 lesson builder.

## 1. "Lists the reference objects" builds an ill-typed definition in two cases

**Evidence.** `./prove dev vacuity 12-01-ex2m` with `holds_family` listed in `kills`:

```text
12-01-ex2m  OntoEvens  lists the reference objects: NOT CAUGHT (no locked theorem was refuted; prove one false in solutions/…/vacuity/ListsObjects.lean as `theorem refute_… : ¬ …`)
```

The kept workspace (`PROVE_KEEP=1`) showed the variant body `f = double ∨ f = subtractC`. `subtractC (c n : Nat) : Nat` takes a parameter, so `f = subtractC` does not typecheck, the variant definition fails to elaborate, and no author refutation in `vacuity/ListsObjects.lean` can help (it would be about a definition with an error). `Prove.referenceObjects` collects every `def` name that a non-negated `kills` theorem mentions, including a family object applied to the family's variable (`holds_family (c : Nat) : OntoEvens (subtractC c)`).

The same happens with numerals: for `12-01-ex2` (`UniqueSortsTo (xs ys : List Nat)`), a first draft had `holds_ref : UniqueSortsTo [3, 1, 2, 1] [1, 2, 3]`. A closed statement's numerals are collected as objects, giving `xs = 3 ∨ xs = 1 ∨ xs = 2`, which does not typecheck for a list.

**What the chapter does now.**

- `12-01-ex2m`: `holds_family` stays in `locked` (so it is graded) but is left out of `kills`; the object list is then `double`, and `solutions/…/01-ex2m-onto-the-evens/vacuity/ListsObjects.lean` refutes `holds_family` for the variant. All three variants are caught.
- `12-01-ex2`: the reference objects are named definitions, `sample` and `sampleAnswer`, and `holds_ref` is `UniqueSortsTo sample sampleAnswer`; the kills keep their literal lists. `vacuity/ListsObjects.lean` refutes `holds_pair`. All three variants are caught.

**Request.** In `referenceObjects`, keep only names whose type matches the first binder of the guarded definition (or skip an object applied to arguments, and numerals when that binder is not a number), and report "no object of the right type" rather than building a variant that cannot elaborate. When it lands, put `holds_family` back into `kills` in `chapters/12-honest-statements/exercises/01-ex2m-onto-the-evens/check.toml` (the comment there points here).

## 2. `./prove check <ID> --reference` on an answers item grades the protected file as a learner file

**Evidence.** `./prove check 12-01-st --reference`:

```text
goal not met: expected pass, got 3 failed checks
  syntax-lints: `false_goal_step.lesson` is not a field of an answer; keep `answer` only
  markers: `false_goal_step` has no answer yet
  syntax-lints: `failing_x.lesson` is not a field of an answer; keep `answer` only
```

The protected `ANSWERS.toml` follows the selftest format (`answer` may be a list of accepted strings, plus `lesson`), and `gradeAnswers` reads the same file as the learner's. The selftest course's `05-06-ex3` has the same shape, so `check --all` would report it too.

**What the chapter does now.** The learner walk on a scratch copy is the evidence: a learner file with `answer = "t5"` and `answer = "3"` prints "goal met: every answer matches the protected answers (2 questions)", and `failing_x = "0"` prints "`failing_x`: `0` is not the answer; look at the proof state again" with the 12-01 remediation link.

**Request.** With `--reference` (and in `check --all`), grade an answers item by checking that the protected file parses, that each table has a non-empty `answer`, and that the starter has the same tables; or take the first accepted answer of each table as the learner's.

### Integrator note (2026-12-01)

The same cause makes `--reference` fail or read as a starter for every answers item of the chapter that gives lists: `12-01-st` (as above), and `12-03-st`, `12-04-st`, `12-05-st`, `12-06-st` ("starter state: no answer yet", a list reads as empty). `12-02-st` gives single strings and passes. Chapters 07 and 11 cut their protected answers to one string with no `lesson` key; chapter 10 kept lists. Chapter 12 keeps lists, because the grader compares case and spelling exactly (`Prove/Audit.lean`: "case counts"), and one string would mark `No`, `xs != []` or `case right` wrong where the README accepts them. Learner walk on a scratch copy, the first accepted answer of each table written as the learner's: all six items print "goal met: every answer matches the protected answers"; one wrong answer in each prints the question's name and, where the table has `lesson`, the remediation link. Blocking for `check --all` on these five items only, until the request above lands.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved.** The object-listing variant uses only data definitions whose declared type is the definition's argument type (`def flat (_ : Nat) : Nat` fits `Nat → Nat`; `def cappedAt (c _ : Nat) : Nat` does not), numerals only for a number argument, and reports "no object of the right type found" otherwise (`Prove.referenceObjects`, `declaredType` with `#guard`s).
- **§2:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221). (blocking: `check --all` for 12-01-st, 03-st, 04-st, 05-st, 06-st).

## Chapter fixer resolution (2026-12-01, round 3)

- **§1 restore: resolved.** `holds_family` is back in `kills` in `chapters/12-honest-statements/exercises/01-ex2m-covers-the-evens/check.toml` (the folder was renamed from `01-ex2m-onto-the-evens` in round 2); the comment there now says why `subtractC` is not a reference object. `./prove dev vacuity 12-01-ex2m`: "always true: caught", "always false: caught", "lists the reference objects: caught (a locked theorem is false for it: `¬∀ (c : Nat), CoversEvens.CoversEvens (CoversEvens.subtractC c)`)", so `vacuity/ListsObjects.lean` stays. `12-01-ex2` keeps its named objects `sample` and `sampleAnswer`: with literal lists the guard would now report "no object of the right type found" instead of testing the variant, so the names are kept on purpose, not as a workaround; its three variants are caught.
- **§2:** nothing for the chapter to change; `./prove check chapters/12-honest-statements --reference` reports 0 not met, answers items included.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
