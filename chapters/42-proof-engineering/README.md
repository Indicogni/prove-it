---
chapter: 42
title: Proof engineering at scale
part: ""
branch: mastery
package: core
skills: [evidence, abstraction]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 42 · Proof engineering at scale

A small quota library (a usage quota: units used against a limit) ships version 2. One thing changed: the lemma `remaining_charge` is no longer tagged `@[simp]`. Your proof, which passed against version 1, is unchanged:

```lean
theorem two_charges_bound (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp
  omega
```

Against version 2, `demos/QuotaHook.lean` pins what Lean says:

```lean
/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  f ≥ 0
  e ≥ 0
  d ≥ 0
  c ≥ 0
  c - d - e - f ≥ 1
where
 c := ↑(remaining q)
 d := ↑(remaining (charge (a + b) q))
 e := ↑a
 f := ↑b
-/
```

The error is on the `omega` line. Which line was fragile, and how do you write proofs that keep passing when the library, the toolchain or your teammates change things under them? This chapter treats a proof as code that other code depends on: it must be stable, fast enough, built on an interface, organized into a project, and upgraded on purpose.

## Before you start

**Assumed knowledge:** `simp`, `simp?` and `@[simp]` (10-01); `@[grind]` (10-03); heartbeats and the minimal working example (11-06); the trust ladder (12-05); `@[irreducible]` (41-04); your own Lake project (09-06 or 30-01).

**Time:** about {{time 42 code}} on the Code lens, {{time 42 math}} on the Math lens and {{time 42 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

Software engineers know the habits, but in Lean the "API" includes which lemmas `simp` uses. Mathematicians meet decay: a formal proof cites names and automation that move. Students meet many tools at once, always on the same two small libraries. The main misconception: a proof that passes today is finished (M69).

## Lessons

Two small libraries run through every lesson: the **quota** (Code lens) and the **triangular numbers** `tri n = 0 + 1 + ⋯ + n` (Math lens). Most exercises are graded against several versions of one of them.

| ID | Lesson | What it covers |
|---|---|---|
| 42-01 | Stable and fast proofs | pinning `simp`; cases by name; what a proof costs |
| 42-02 | Designing a lemma API | simp normal form; characterizing lemmas and sealing; `@[grind =]` |
| 42-03 | Projects | lakefiles; `module` files and `@[expose]`; tests; import graphs |
| 42-04 | Upgrades | pinned versions; deprecations as the migration guide |
| 42-05 | Working at community scale | blueprints and `sorryAx`; contributions; CI |

Also here: a Mixed item (`42-mx`), a review (`42-review`), an AI item (`42-ai1`), and Gate 42 against two versions of a stock library, with its twin. Checkpoint CP4 follows. More detail is in `CONCEPTS.md`.

## Run it

```sh
./prove check 42-01
./prove check --gate 42
```

## Skills

`evidence` and `abstraction`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/42-proof-engineering/
- `CONCEPTS.md`, `HINTS.md`, `PREDICT.md`; `./prove notes 42` writes your `NOTES.md`.
- Math-lens files that need Mathlib: `math/chapters/42-proof-engineering/`.
