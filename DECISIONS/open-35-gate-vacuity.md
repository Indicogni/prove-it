<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35 Gate tooling: the vacuity guard and `noncomputable def`; CI and math gate attacks

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §1; CI owner: §2). Not blocking: the chapter ships the workaround in each section. Recorded 2026-12-02 by the chapter 35 gate builder.

## 1. The vacuity guard does not see objects declared with `noncomputable def`

**Evidence.** `./prove dev vacuity 35-gate` with the reference objects declared as `noncomputable def threeOver (n : ℕ) : ℝ := 3 / ((n : ℝ) + 1)` (the chapter's convention for real sequences) printed

```text
35-gate  ConvergesTo  lists the reference objects: NOT CAUGHT (no object of the right type found in the `kills` statements)
```

and the same for `35-ai2` with `noncomputable def recip`. `Prove.referenceObjects` (`tools/Prove/Dev/Vacuity.lean`) collects the data definitions from lines whose first token is `def`, so a line that starts `noncomputable def` is skipped; `defRegion?` in the same file already drops a leading `noncomputable`. Over ℝ almost every object needs `noncomputable` (real division and `Int.fract` have no compiled code), so every math kills item with a real-valued object meets this.

**What the chapter does now.** `math/chapters/35-limits/gate/OwnLimit.lean`, `gate/twin/OwnLimitAtInfinity.lean` and `ai/2-exists-before-forall/SettleContract.lean` declare their real-valued objects inside `noncomputable section` … `end`, as plain `def`s, with a module comment that says what the section does. With that, the guard finds the objects and reports every variant caught (`35-gate`, `35-gate-twin`, `35-ai2`: always true, always false and lists the reference objects, plus the `vacuity/extra/` variants).

**Request.** In `referenceObjects`, skip a leading `noncomputable` (and `protected`, as `defRegion?` does) before matching `def`. When it lands, the three files can go back to `noncomputable def` one at a time, as the lessons write them; nothing else changes.

## 2. CI does not run the math package's gate attacks

**Evidence.** `node scripts/ci/gate-attacks.mjs --only 35` prints "gate-attacks: no attacks found": `attacks()` lists `solutions/chapters/*/gate[/twin]/{mutants,cheats}` at the repository root only, not `math/solutions/chapters/*/gate/…`. Chapters 32, 34 and 35 keep their mutants under `math/solutions/`.

**What the chapter does now.** The gate builder copied each of the twelve mutants (`math/solutions/chapters/35-limits/gate/mutants/M1`–`M6`, `gate/twin/mutants/M1`–`M6`) over the starter on a scratch copy and ran `./prove --root <copy> check --gate 35 [--twin]`: every one is refused for the reason its `WHAT.md` states (AUDIT-LOG/35.md, gate entry).

**Request.** Scan `math/solutions/chapters/*/gate[/twin]` as well (target `math/chapters/<ch>/gate[/twin]`), with `PROVE_MATH_JOBS` respected.

## Integrator, branch fixes (2026-12-02)

§2: the CI `math` job runs the Gate 35 attacks (`gate-attacks.mjs --math`).

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: resolved: `noncomputable def` (and `protected def`) objects are found; real-valued objects need no `noncomputable section` any more.
- Consequence applied by the engine owner: with `noncomputable def recip` now listed, the listing variant of `35-02-ex2` is `b = recip ∨ b = late`; `math/solutions/chapters/35-limits/exercises/02-ex2-the-squeeze/vacuity/ListsObjects.lean` refutes `holds_const` at x = 1 for both objects (`./prove dev vacuity 35-02-ex2`: every variant caught).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 done. No engine item open.
